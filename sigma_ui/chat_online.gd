extends Node
class_name ChatOnline
## Chat antarpemain eksternal dinonaktifkan; game hanya memakai backend Firebase.
## Isi URL/KUNCI lalu set ChatSigma.AKTIF = true untuk menyambungkan lagi.

const URL := ""
const KUNCI := ""
const TABEL := "chat_global"
const JEDA_TARIK := 3.0
const BATAS_AWAL := 50
const KATA_KASAR := ["anjing", "anjg", "anjir", "bangsat", "bajingan", "kontol", "memek", "ngentot", "goblok", "tolol", "babi", "asu", "jancok", "kampret", "tai"]

signal pesan_masuk(p: Dictionary)
signal gagal(alasan: String)

static var url_uji := ""          # dipakai tes lokal (server tiruan)
static var pesan := []            # pesan sungguhan terakhir (lama -> baru)
static var _inst: ChatOnline

var _tarik: HTTPRequest
var _kirim: HTTPRequest
var _t := 0.0
var _id_akhir := 0
var _sibuk := false
var _antre := []

static func aktif() -> bool:
	return _alamat() != ""

static func _alamat() -> String:
	return url_uji if url_uji != "" else URL

static func pasang(tree: SceneTree) -> ChatOnline:
	if not aktif():
		return null
	if is_instance_valid(_inst):
		return _inst
	_inst = ChatOnline.new()
	_inst.name = "ChatOnline"
	_inst.process_mode = Node.PROCESS_MODE_ALWAYS
	tree.root.add_child.call_deferred(_inst)
	return _inst

## ID unik per HP (acak, disimpan di user://chat_id.cfg) supaya tiap pemain berbeda.
static var _id := ""
static func id_saya() -> String:
	if str(SesiSigma.d.get("uid", "")) != "":
		return str(SesiSigma.d.uid)
	if _id != "":
		return _id
	var c := ConfigFile.new()
	c.load("user://chat_id.cfg")
	_id = str(c.get_value("chat", "id", ""))
	if _id == "":
		var r := RandomNumberGenerator.new()
		r.randomize()
		_id = "p%08x%08x" % [r.randi(), r.randi()]
		c.set_value("chat", "id", _id)
		c.save("user://chat_id.cfg")
	return _id

static func saring(t: String) -> String:
	var hasil := t
	for k in KATA_KASAR:
		var re := RegEx.create_from_string("(?i)\\b" + k + "\\b")
		hasil = re.sub(hasil, "*".repeat(k.length()), true)
	return hasil

func _ready() -> void:
	_tarik = HTTPRequest.new()
	_tarik.timeout = 8.0
	add_child(_tarik)
	_tarik.request_completed.connect(_hasil_tarik)
	_kirim = HTTPRequest.new()
	_kirim.timeout = 8.0
	add_child(_kirim)
	_kirim.request_completed.connect(_hasil_kirim)
	_minta(true)

static var kunci_uji := ""

func _header(json := false) -> PackedStringArray:
	var k := kunci_uji if kunci_uji != "" else KUNCI
	var h := PackedStringArray(["apikey: " + k])
	if not k.begins_with("sb_"):   # kunci anon lama (JWT) juga dikirim sebagai Bearer; kunci publishable cukup apikey
		h.append("Authorization: Bearer " + k)
	if json:
		h.append("Content-Type: application/json")
		h.append("Prefer: return=minimal")
	return h

func _process(delta: float) -> void:
	_t += delta
	if _t >= JEDA_TARIK and not _sibuk:
		_minta(false)

func _minta(awal: bool) -> void:
	_t = 0.0
	_sibuk = true
	var q := "select=*&order=id.desc&limit=%d" % BATAS_AWAL if awal or _id_akhir == 0 \
		else "select=*&id=gt.%d&order=id.asc&limit=50" % _id_akhir
	if _tarik.request("%s/rest/v1/%s?%s" % [_alamat(), TABEL, q], _header()) != OK:
		_sibuk = false

func _hasil_tarik(hasil: int, kode: int, _h, isi: PackedByteArray) -> void:
	_sibuk = false
	if hasil != HTTPRequest.RESULT_SUCCESS or kode >= 300:
		gagal.emit("kode %d" % kode)
		return
	var data = JSON.parse_string(isi.get_string_from_utf8())
	if not data is Array:
		return
	if _id_akhir == 0:
		data.reverse()
	for r in data:
		var id := int(r.get("id", 0))
		if id <= _id_akhir:
			continue
		_id_akhir = id
		var p := ubah(r)
		pesan.append(p)
		if pesan.size() > 80:
			pesan.pop_front()
		pesan_masuk.emit(p)

## Baris tabel -> pesan untuk tampilan ChatSigma.
static func ubah(r: Dictionary) -> Dictionary:
	var p := {"id": int(r.get("id", 0)), "nama": str(r.get("nama", "?")), "jam": _jam(str(r.get("created_at", ""))),
		"avatar": str(r.get("avatar", "")).get_slice(";", 0), "gelembung": str(r.get("avatar", "")).get_slice(";", 1) if ";" in str(r.get("avatar", "")) else "", "saya": str(r.get("uid", "")) == id_saya(), "v": str(r.get("uid", "")) == SesiSigma.UID_AKUN}
	if str(r.get("stiker", "")) != "" and r.get("stiker") != null:
		p.stiker = str(r.stiker)
	elif str(r.get("ajak", "")) != "" and r.get("ajak") != null:
		p.ajak = str(r.ajak)
	else:
		p.teks = saring(str(r.get("teks", "")))
	return p

static func _jam(iso: String) -> String:
	if iso.length() < 19:
		return ChatSigma._jam()
	var unix := Time.get_unix_time_from_datetime_string(iso.substr(0, 19))
	unix += int(Time.get_time_zone_from_system().bias) * 60
	var t := Time.get_datetime_dict_from_unix_time(unix)
	var kini := Time.get_datetime_dict_from_system()
	var hari := "Hari ini" if t.day == kini.day and t.month == kini.month else "%02d/%02d" % [t.day, t.month]
	return "%s %02d:%02d" % [hari, t.hour, t.minute]

## Kirim pesan (teks / stiker / ajak).
func kirim(isi: Dictionary) -> void:
	var d := SesiSigma.d
	var baris := {"uid": id_saya(), "nama": str(d.get("nama", "Pemain")).left(20), "avatar": (SesiSigma.avatar() + ";" + SesiSigma.callsign_mini()).left(64),
		"level": int(d.get("level", 1)), "teks": saring(str(isi.get("teks", ""))).left(80),
		"stiker": str(isi.get("stiker", "")), "ajak": str(isi.get("ajak", ""))}
	_antre.append(JSON.stringify(baris))
	_kirim_berikut()

func _kirim_berikut() -> void:
	if _antre.is_empty() or _kirim.get_http_client_status() != HTTPClient.STATUS_DISCONNECTED:
		return
	var body: String = _antre.pop_front()
	if _kirim.request("%s/rest/v1/%s" % [_alamat(), TABEL], _header(true), HTTPClient.METHOD_POST, body) != OK:
		gagal.emit("tidak bisa mengirim")

func _hasil_kirim(hasil: int, kode: int, _h, _b) -> void:
	if hasil != HTTPRequest.RESULT_SUCCESS or kode >= 300:
		gagal.emit("pesan gagal terkirim (kode %d)" % kode)
	_t = JEDA_TARIK
	_kirim_berikut()
