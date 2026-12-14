extends Node

signal state_berubah
signal online_berubah(online: bool)

const AUTH_FILE := "user://sigma_auth_flash_v2.cfg"
const CADANGAN := "/storage/emulated/0/data-sigmaflash-v2.json"
const TARIK_INTERVAL := 30.0
const CEK_INTERVAL := 5.0
const JEDA_GAGAL := 30.0

const SELALU := ["unlocks", "banned", "verifikasi"]
const ADMIN_FIELDS := [
	"nama", "level", "exp", "emas", "token", "berlian", "milik", "item", "boost",
	"avatar_milik", "emote_milik", "skin_milik", "gloo_milik", "kode_dipakai",
	"total_kill", "total_main", "total_tumbang", "kill_terbaik", "total_menit",
	"skor_kehormatan", "stat_mode", "verifikasi",
]

var uid := ""
var id_token := ""
var refresh_token := ""
var online := false

var _token_exp := 0.0
var _auth_siap := false
var _sedang_masuk := false
var _sibuk := false
var _perlu_kirim := false
var _t_kirim := 0.0
var _t_tarik := 0.0
var _t_cek := 1.0
var _t_cadangan := 0.0
var _gagal_terakhir := 0.0
var _epoch := 0
var _akun_baru := false
var _dipaksa := false
var _kontrol_sibuk := false
var _cadangan_kotor := false
var _cadangan_gagal := false
var _cfg_sibuk := false
var _t_cfg := 5.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_muat_auth()
	_t_tarik = TARIK_INTERVAL

func _notification(what: int) -> void:
	if what == MainLoop.NOTIFICATION_APPLICATION_RESUMED or what == Node.NOTIFICATION_WM_WINDOW_FOCUS_IN:
		_t_tarik = 0.01
		_t_cek = 0.01
	if what == MainLoop.NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		_simpan_cadangan(true)

func _process(delta: float) -> void:
	if _t_cfg > 0.0:
		_t_cfg -= delta
		if _t_cfg <= 0.0:
			_t_cfg = 60.0
			muat_pengaturan()
	if _t_cadangan > 0.0:
		_t_cadangan -= delta
		if _t_cadangan <= 0.0 and _cadangan_kotor:
			_simpan_cadangan(true)
	if _sibuk:
		return
	if _t_kirim > 0.0:
		_t_kirim -= delta
		if _t_kirim <= 0.0 and _perlu_kirim:
			_sinkron()
			return
	if _auth_siap:
		_t_cek -= delta
		if _t_cek <= 0.0:
			_t_cek = CEK_INTERVAL
			_cek_akun()
		_t_tarik -= delta
		if _t_tarik <= 0.0:
			_t_tarik = TARIK_INTERVAL
			_tarik_sekarang()

func tandai_berubah() -> void:
	_perlu_kirim = true
	_t_kirim = 5.0

func masuk() -> bool:
	if _sedang_masuk:
		return _auth_siap
	if Time.get_unix_time_from_system() - _gagal_terakhir < JEDA_GAGAL and not _auth_siap:
		return false
	_sedang_masuk = true
	var ok: bool = await _pastikan_auth()
	if ok:
		var kontrol: Dictionary = await _muat_kontrol()
		if kontrol.get("ok", false):
			if _akun_dihapus(kontrol):
				_paksa_keluar("Akun kamu dihapus admin. Silakan buat akun baru.")
				_sedang_masuk = false
				return false
			var e := int(kontrol.get("epoch", 0))
			if not _akun_baru and e > _epoch:
				_paksa_keluar("Akun sudah direset admin. Silakan buat akun baru.")
				_sedang_masuk = false
				return false
			if _akun_baru or e != _epoch:
				_epoch = e
				_akun_baru = false
				_simpan_auth()
			SesiSigma.muat()
		SesiSigma.d.uid = uid
		await tarik()
		if _perlu_kirim:
			await _tulis_doc()
	else:
		_gagal_terakhir = Time.get_unix_time_from_system()
	if ok and not _dipaksa:
		_simpan_cadangan(true)
	_sedang_masuk = false
	return ok

func daftar(nama: String) -> bool:
	SesiSigma.muat()
	SesiSigma.d.nama = nama
	var ok: bool = await _pastikan_auth()
	if not ok:
		_gagal_terakhir = Time.get_unix_time_from_system()
		_perlu_kirim = true
		SesiSigma.simpan_lokal()
		return false
	SesiSigma.d.uid = uid
	await tarik()
	await _tulis_doc()
	return true

func tarik() -> bool:
	if _dipaksa:
		return false
	if not _auth_siap:
		if not (await _pastikan_auth()):
			return false
		if _dipaksa:
			return false
	var r: Dictionary = await _get_doc()
	if _dipaksa:
		return false
	if not r.get("ok", false):
		if int(r.get("code", 0)) == 404:
			_set_online(true)
			SesiSigma.d.id_pemain = 0
			SesiSigma.d.verifikasi = false
			return await _tulis_doc()
		_set_online(false)
		return false
	_set_online(true)
	var data: Dictionary = r.get("data", {})
	var fields: Dictionary = data.get("fields", {})
	if fields.is_empty():
		SesiSigma.d.id_pemain = 0
		SesiSigma.d.verifikasi = false
		return await _tulis_doc()
	var server := {}
	for k in fields:
		server[str(k)] = _dari_fs(fields[k])
	_terapkan(server)
	return true

func _sinkron() -> void:
	if _sibuk or _sedang_masuk:
		return
	_sibuk = true
	if await _pastikan_auth():
		await tarik()
		if _perlu_kirim:
			await _tulis_doc()
	else:
		_gagal_terakhir = Time.get_unix_time_from_system()
	_sibuk = false

func _tarik_sekarang() -> void:
	if _sibuk or _sedang_masuk:
		return
	_sibuk = true
	await tarik()
	_sibuk = false

func _muat_kontrol() -> Dictionary:
	var url := (ServerConfig.FS_BASE % ServerConfig.PROJECT_ID) + "/config/akun_kontrol"
	var r: Dictionary = await _kirim_http(url, HTTPClient.METHOD_GET, {})
	if r.get("ok", false):
		var data: Dictionary = r.get("data", {})
		var fields: Dictionary = data.get("fields", {})
		var hasil := {}
		for k in fields:
			hasil[str(k)] = _dari_fs(fields[k])
		var daftar = hasil.get("dihapus", [])
		if not (daftar is Array):
			daftar = []
		return {"ok": true, "epoch": int(hasil.get("epoch", 0)), "dihapus": daftar}
	if int(r.get("code", 0)) == 404:
		return {"ok": true, "epoch": 0, "dihapus": []}
	return {"ok": false, "epoch": 0, "dihapus": []}

func _urai_doc(data: Dictionary) -> Dictionary:
	var fields: Dictionary = data.get("fields", {})
	var hasil := {}
	for k in fields:
		hasil[str(k)] = _dari_fs(fields[k])
	return hasil

func muat_pengaturan() -> bool:
	if _cfg_sibuk:
		return false
	_cfg_sibuk = true
	var url := (ServerConfig.FS_BASE % ServerConfig.PROJECT_ID) + "/config/pengaturan"
	var hasil := {}
	var req := HTTPRequest.new()
	req.timeout = 6.0
	add_child(req)
	var err := req.request(url, PackedStringArray(["Content-Type: application/json"]), HTTPClient.METHOD_GET)
	if err == OK:
		var res: Array = await req.request_completed
		if int(res[0]) == HTTPRequest.RESULT_SUCCESS:
			var code := int(res[1])
			if code >= 200 and code < 300:
				var parsed = JSON.parse_string((res[3] as PackedByteArray).get_string_from_utf8())
				if parsed is Dictionary:
					hasil = _urai_doc(parsed)
			elif (code == 401 or code == 403) and _auth_siap:
				var r: Dictionary = await _kirim_http(url, HTTPClient.METHOD_GET, {})
				if r.get("ok", false):
					hasil = _urai_doc(r.get("data", {}))
	req.queue_free()
	_cfg_sibuk = false
	if hasil.is_empty():
		return false
	SesiSigma.atur_pengaturan(hasil)
	state_berubah.emit()
	return true

func _akun_dihapus(kontrol: Dictionary) -> bool:
	for u in kontrol.get("dihapus", []):
		if str(u) == uid:
			return true
	return false

func _cek_akun() -> void:
	if _kontrol_sibuk or _dipaksa or _sedang_masuk or not _auth_siap or uid == "":
		return
	_kontrol_sibuk = true
	var kontrol: Dictionary = await _muat_kontrol()
	if _dipaksa:
		_kontrol_sibuk = false
		return
	if kontrol.get("ok", false):
		if _akun_dihapus(kontrol):
			_paksa_keluar("Akun kamu dihapus admin. Silakan buat akun baru.")
		else:
			var e := int(kontrol.get("epoch", 0))
			if not _akun_baru and e > _epoch:
				_paksa_keluar("Akun sudah direset admin. Silakan buat akun baru.")
			elif _akun_baru or e != _epoch:
				_epoch = e
				_akun_baru = false
				_simpan_auth()
				tandai_cadangan()
	_kontrol_sibuk = false

func _paksa_keluar(alasan: String) -> void:
	if _dipaksa:
		return
	_dipaksa = true
	_sedang_masuk = false
	_auth_siap = false
	_sibuk = false
	_kontrol_sibuk = false
	_perlu_kirim = false
	_cadangan_kotor = false
	_t_kirim = 0.0
	_t_tarik = 0.0
	_t_cadangan = 0.0
	_gagal_terakhir = 0.0
	online = false
	uid = ""
	id_token = ""
	refresh_token = ""
	_token_exp = 0.0
	_akun_baru = false
	_epoch = 0
	_hapus_auth()
	SesiSigma.hapus_lokal()
	SesiSigma.pesan = alasan
	online_berubah.emit(false)
	call_deferred("_ke_menu")

func _ke_menu() -> void:
	if not is_inside_tree():
		return
	SesiSigma.ke_scene(get_tree(), SesiSigma.menu())

func keluar() -> void:
	_auth_siap = false
	_perlu_kirim = false
	_cadangan_kotor = false
	_t_kirim = 0.0
	_t_tarik = 0.0
	_t_cek = 0.0
	online = false
	uid = ""
	id_token = ""
	refresh_token = ""
	_token_exp = 0.0
	_akun_baru = false
	_epoch = 0
	_hapus_auth()
	for p in [CADANGAN, CADANGAN + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)
	online_berubah.emit(false)

func _hapus_auth() -> void:
	var p: = ProjectSettings.globalize_path(AUTH_FILE)
	if FileAccess.file_exists(p):
		DirAccess.remove_absolute(p)

func _terapkan(server: Dictionary) -> void:
	if _dipaksa:
		return
	var d: Dictionary = SesiSigma.d
	var rev_server := int(server.get("admin_rev", 0))
	var rev_lokal := int(d.get("admin_rev", 0))
	var penuh := rev_server > rev_lokal
	for k in server:
		if k == "uid" or k == "updated_at":
			continue
		if k in SELALU or (penuh and k in ADMIN_FIELDS):
			d[k] = server[k]
	var unlocks_server = server.get("unlocks", {})
	d.unlocks = (unlocks_server as Dictionary).duplicate(true) if unlocks_server is Dictionary else {}
	d.admin_rev = maxi(rev_server, rev_lokal)
	d.uid = uid
	d.verifikasi = bool(server.get("verifikasi", false))
	d.id_pemain = int(server.get("id_pemain", 0))
	if int(d.id_pemain) <= 0:
		_perlu_kirim = true
	SesiSigma.simpan_lokal()
	state_berubah.emit()

func _set_online(v: bool) -> void:
	if online != v:
		online = v
		online_berubah.emit(v)

func _pastikan_auth() -> bool:
	if id_token != "" and Time.get_unix_time_from_system() < _token_exp:
		_auth_siap = true
		return true
	if refresh_token != "" and await _refresh_token():
		_auth_siap = true
		return true
	if await _signup():
		_auth_siap = true
		return true
	_auth_siap = false
	return false

func _signup() -> bool:
	var r: Dictionary = await _post_json(ServerConfig.AUTH_SIGNUP % ServerConfig.API_KEY, {"returnSecureToken": true})
	if not r.get("ok", false):
		return false
	var d: Dictionary = r.get("data", {})
	uid = str(d.get("localId", ""))
	id_token = str(d.get("idToken", ""))
	refresh_token = str(d.get("refreshToken", ""))
	_token_exp = Time.get_unix_time_from_system() + float(d.get("expiresIn", 3600)) - 60.0
	_akun_baru = true
	_epoch = 0
	_simpan_auth()
	SesiSigma.muat()
	var kontrol: Dictionary = await _muat_kontrol()
	if kontrol.get("ok", false):
		_epoch = int(kontrol.get("epoch", 0))
		_akun_baru = false
		_simpan_auth()
	_dipaksa = false
	_simpan_cadangan(true)
	return uid != ""

func _refresh_token() -> bool:
	var body := {"grant_type": "refresh_token", "refresh_token": refresh_token}
	var r: Dictionary = await _post_json(ServerConfig.AUTH_REFRESH % ServerConfig.API_KEY, body)
	if not r.get("ok", false):
		return false
	var d: Dictionary = r.get("data", {})
	id_token = str(d.get("id_token", ""))
	var baru := str(d.get("refresh_token", ""))
	if baru != "":
		refresh_token = baru
	_token_exp = Time.get_unix_time_from_system() + float(d.get("expires_in", 3600)) - 60.0
	_simpan_auth()
	SesiSigma.muat()
	_simpan_cadangan(true)
	return id_token != ""

func _pastikan_token() -> bool:
	if id_token != "" and Time.get_unix_time_from_system() < _token_exp:
		return true
	return await _pastikan_auth()

func _post_json(url: String, body: Dictionary) -> Dictionary:
	var req := HTTPRequest.new()
	req.timeout = 8.0
	add_child(req)
	var err := req.request(url, PackedStringArray(["Content-Type: application/json"]), HTTPClient.METHOD_POST, JSON.stringify(body))
	if err != OK:
		req.queue_free()
		return {"ok": false, "code": 0, "data": {}}
	var res: Array = await req.request_completed
	req.queue_free()
	var code := int(res[1])
	var text := (res[3] as PackedByteArray).get_string_from_utf8()
	var data := {}
	if text != "":
		var parsed = JSON.parse_string(text)
		if parsed is Dictionary:
			data = parsed
	return {"ok": code >= 200 and code < 300, "code": code, "data": data}

func _kirim_http(url: String, method: int, body: Dictionary) -> Dictionary:
	if not (await _pastikan_token()):
		return {"ok": false, "code": 0, "data": {}}
	var req := HTTPRequest.new()
	req.timeout = 15.0
	add_child(req)
	var headers := PackedStringArray([
		"Content-Type: application/json",
		"Authorization: Bearer " + id_token,
	])
	var payload := "" if method == HTTPClient.METHOD_GET else JSON.stringify(body)
	var err := req.request(url, headers, method, payload)
	if err != OK:
		req.queue_free()
		return {"ok": false, "code": 0, "data": {}}
	var res: Array = await req.request_completed
	req.queue_free()
	var code := int(res[1])
	var text := (res[3] as PackedByteArray).get_string_from_utf8()
	var data := {}
	if text != "":
		var parsed = JSON.parse_string(text)
		if parsed is Dictionary:
			data = parsed
	return {"ok": code >= 200 and code < 300, "code": code, "data": data}

func _get_doc() -> Dictionary:
	var url := (ServerConfig.FS_BASE % ServerConfig.PROJECT_ID) + "/players/" + uid
	return await _kirim_http(url, HTTPClient.METHOD_GET, {})

func _tulis_doc() -> bool:
	if _dipaksa or uid == "":
		return false
	var kontrol: Dictionary = await _muat_kontrol()
	if kontrol.get("ok", false):
		if _akun_dihapus(kontrol):
			_paksa_keluar("Akun kamu dihapus admin. Silakan buat akun baru.")
			return false
		var e := int(kontrol.get("epoch", 0))
		if not _akun_baru and e > _epoch:
			_paksa_keluar("Akun sudah direset admin. Silakan buat akun baru.")
			return false
		if _akun_baru or e != _epoch:
			_epoch = e
			_akun_baru = false
			_simpan_auth()
	var body := {"fields": {}}
	var mask := []
	var d: Dictionary = SesiSigma.d
	if int(d.get("id_pemain", 0)) <= 0:
		var baru: int = await _alokasi_id()
		if baru > 0:
			d.id_pemain = baru
			SesiSigma.simpan_lokal()
	if _dipaksa:
		return false
	for k in d:
		if k in ["hasil", "admin_rev", "verifikasi", "unlocks", "banned", "pemilik"]:
			continue
		body.fields[str(k)] = _fs(d[k])
		mask.append(str(k))
	body.fields["uid"] = _fs(uid)
	mask.append("uid")
	body.fields["updated_at"] = _fs(int(Time.get_unix_time_from_system()))
	mask.append("updated_at")
	var url := (ServerConfig.FS_BASE % ServerConfig.PROJECT_ID) + "/players/" + uid
	var q := ""
	for m in mask:
		q += ("&" if q != "" else "?") + "updateMask.fieldPaths=" + str(m)
	url += q
	var r: Dictionary = await _kirim_http(url, HTTPClient.METHOD_PATCH, body)
	if _dipaksa:
		return false
	if r.get("ok", false):
		_set_online(true)
		_perlu_kirim = false
		_simpan_cadangan(true)
		return true
	if int(r.get("code", 0)) == 403:
		await _get_doc()
	_set_online(false)
	return false

func _alokasi_id() -> int:
	if _dipaksa:
		return 0
	var url := (ServerConfig.FS_BASE % ServerConfig.PROJECT_ID) + ":commit"
	var body := {
		"writes": [{
			"transform": {
				"document": "projects/%s/databases/(default)/documents/config/id_pemain" % ServerConfig.PROJECT_ID,
				"fieldTransforms": [{
					"fieldPath": "nilai",
					"increment": {"integerValue": "1"},
				}],
			},
		}],
	}
	var r: Dictionary = await _kirim_http(url, HTTPClient.METHOD_POST, body)
	if not r.get("ok", false):
		return 0
	var wr = (r.get("data", {}) as Dictionary).get("writeResults", [])
	if not (wr is Array) or wr.is_empty():
		return 0
	var tr = (wr[0] as Dictionary).get("transformResults", [])
	if not (tr is Array) or tr.is_empty():
		return 0
	var v: Dictionary = tr[0]
	if v.has("integerValue"):
		return int(str(v["integerValue"]))
	if v.has("doubleValue"):
		return int(float(v["doubleValue"]))
	return 0

func _fs(v):
	if v == null:
		return {"nullValue": null}
	if v is bool:
		return {"booleanValue": v}
	if v is int:
		return {"integerValue": str(v)}
	if v is float:
		return {"doubleValue": v}
	if v is String:
		return {"stringValue": v}
	if v is Array:
		var vals := []
		for x in v:
			vals.append(_fs(x))
		return {"arrayValue": {"values": vals}}
	if v is Dictionary:
		var f := {}
		for k in v:
			f[str(k)] = _fs(v[k])
		return {"mapValue": {"fields": f}}
	return {"stringValue": str(v)}

func _dari_fs(v):
	if not (v is Dictionary):
		return null
	if v.has("nullValue"):
		return null
	if v.has("booleanValue"):
		return bool(v.booleanValue)
	if v.has("integerValue"):
		return int(v.integerValue)
	if v.has("doubleValue"):
		return float(v.doubleValue)
	if v.has("stringValue"):
		return str(v.stringValue)
	if v.has("arrayValue"):
		var out := []
		var vals = v.arrayValue.get("values", [])
		for x in vals:
			out.append(_dari_fs(x))
		return out
	if v.has("mapValue"):
		var out := {}
		var f = v.mapValue.get("fields", {})
		for k in f:
			out[str(k)] = _dari_fs(f[k])
		return out
	if v.has("timestampValue"):
		return str(v.timestampValue)
	return null

func _muat_auth() -> void:
	var c := ConfigFile.new()
	if c.load(AUTH_FILE) == OK:
		uid = str(c.get_value("auth", "uid", ""))
		refresh_token = str(c.get_value("auth", "refresh_token", ""))
		id_token = str(c.get_value("auth", "id_token", ""))
		_token_exp = float(c.get_value("auth", "exp", 0.0))
		_epoch = int(c.get_value("auth", "epoch", 0))
		_akun_baru = bool(c.get_value("auth", "akun_baru", false))
	if uid == "":
		var cad: Dictionary = _baca_cadangan()
		var a = cad.get("auth", null)
		if a is Dictionary and str((a as Dictionary).get("uid", "")) != "":
			uid = str((a as Dictionary).get("uid", ""))
			refresh_token = str((a as Dictionary).get("refresh_token", ""))
			id_token = str((a as Dictionary).get("id_token", ""))
			_token_exp = float((a as Dictionary).get("exp", 0.0))
			_epoch = int(cad.get("epoch", 0))
			_akun_baru = bool(cad.get("akun_baru", false))
			_simpan_auth()
	if uid != "":
		SesiSigma.muat()
		SesiSigma.d.uid = uid
		_auth_siap = true

func _simpan_auth() -> void:
	var c := ConfigFile.new()
	c.set_value("auth", "uid", uid)
	c.set_value("auth", "refresh_token", refresh_token)
	c.set_value("auth", "id_token", id_token)
	c.set_value("auth", "exp", _token_exp)
	c.set_value("auth", "epoch", _epoch)
	c.set_value("auth", "akun_baru", _akun_baru)
	c.save(AUTH_FILE)

func _baca_cadangan() -> Dictionary:
	for path in [CADANGAN, CADANGAN + ".tmp"]:
		if not FileAccess.file_exists(path):
			continue
		var f: = FileAccess.open(path, FileAccess.READ)
		if f == null:
			continue
		var teks: = f.get_as_text()
		f.close()
		var j = JSON.parse_string(teks)
		if j is Dictionary:
			return j
	return {}

func tandai_cadangan() -> void:
	if _dipaksa or uid == "":
		return
	_cadangan_kotor = true
	if _t_cadangan <= 0.0:
		_t_cadangan = 2.0

func _simpan_cadangan(paksa: bool = false) -> void:
	if _dipaksa or uid == "":
		return
	if not paksa and _t_cadangan > 0.0:
		_cadangan_kotor = true
		return
	var pemain: Dictionary = {}
	var data := {
		"versi": 1,
		"epoch": _epoch,
		"akun_baru": _akun_baru,
		"auth": {
			"uid": uid,
			"refresh_token": refresh_token,
			"id_token": id_token,
			"exp": _token_exp,
		},
		"pemain": pemain,
	}
	for k in SesiSigma.d:
		if k != "hasil":
			pemain[k] = SesiSigma.d[k]
	var teks: = JSON.stringify(data)
	var tmp: = CADANGAN + ".tmp"
	var f: = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		if not _cadangan_gagal:
			_cadangan_gagal = true
			push_warning("Cadangan gagal ditulis: " + tmp)
		return
	f.store_string(teks)
	f.close()
	if FileAccess.file_exists(CADANGAN):
		DirAccess.remove_absolute(CADANGAN)
	var err: = DirAccess.rename_absolute(tmp, CADANGAN)
	if err != OK:
		var g: = FileAccess.open(CADANGAN, FileAccess.WRITE)
		if g != null:
			g.store_string(teks)
			g.close()
	_t_cadangan = 2.0
	_cadangan_kotor = false
	_cadangan_gagal = false
