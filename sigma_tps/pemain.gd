extends PrajuritTPS
class_name PemainTPS




var kamera: KameraTPS
var kontrol: KontrolSentuh

var medkit := 2

var _bidik_lama := false
var _tembak_gloo_lama := false


@export var drag_headshot := true
@export var batas_lewat := 0.5
var _kunci: PrajuritTPS
var _lewat := 0.0







@export_enum("Mati", "Normal", "Kuat") var aim_assist := 1


const AA_SUDUT := [0.0, 0.12, 0.17]
const AA_LEBAR := 0.55
const AA_TARIK := [0.0, 9.0, 14.0]
const AA_GESEK := [1.0, 0.7, 0.55]
const AA_SCOPE := [0.0, 0.5, 0.7]
const AA_TUMBANG := 0.3
var _aa_target: Node3D
var _aa_t := 0.0

func _ready() -> void:
	add_to_group("pemain_utama")
	kamera = KameraTPS.new()
	kamera.target = self
	super._ready()
	add_sibling.call_deferred(kamera)


func set_kontrol(k: KontrolSentuh) -> void:
	kontrol = k
	if Engine.has_meta("sigma_hud"):
		gloo_skin = str((Engine.get_meta("sigma_hud") as Dictionary).get("gloo_skin", "Default"))
	k.lompat.connect(_lompat)
	k.jongkok.connect(_toggle_jongkok)
	if k.has_signal("tiarap"):
		k.tiarap.connect(_toggle_tiarap)
	k.reload.connect(_mulai_reload)
	k.ganti_senjata.connect(ganti_senjata)
	k.bidik.connect(func(): bidik = not bidik)
	if k.has_signal("aksi"):
		k.aksi.connect(_aksi_tombol)


func _aksi_tombol(n: String) -> void:

	if n == "NAIK" or n == "PENUMPANG":
		var k := KendaraanTPS.terdekat(get_tree(), global_position)
		if k and kendaraan == null and not tumbang and menolong == null:
			k.masuk(self, 0 if n == "NAIK" else maxi(1, k.kursi_kosong()))
		return
	if n == "GLOO":
		gloo_mode(not mode_gloo)
		return
	if n == "LEMPAR":
		pakai_throwable()
		return
	if kendaraan:
		match n:
			"TURUN": kendaraan.keluar(self)
			"KLAKSON": kendaraan.klakson()
			"BOOST": kendaraan.boost()
			"PINDAH": kendaraan.pindah_kursi(self)
		return
	if n == "SKILL" and skill:
		skill.pakai()
	elif n == "TOLONG":
		mulai_tolong(teman_tumbang_dekat())


const SCOPE_SMG := ["UMP45", "MP40", "MP5", "P90", "Vector", "Thompson", "Mac10", "PP19", "HealingSub"]
const SCOPE_2X := ["FAL", "SKS", "M14", "MINI", "M60", "Kord", "Machinegun", "Gatling"]
const FOV_SCOPE := {"holo": 44.0, "reddot": 38.0, "2x": 30.0, "4x": 18.0, "8x": 11.0}

func kamera_scope() -> void:
	if not kamera:
		return
	var n := nama_senjata()
	var sc := ""
	match _jenis():
		"primary":
			if n in SNIPER:
				sc = "4x" if n in ["SVD", "VSS", "M21A5"] else "8x"
			elif n in SHOTGUN:
				sc = ""
			elif n in SCOPE_SMG:
				sc = "holo"
			elif n in SCOPE_2X:
				sc = "2x"
			else:
				sc = "reddot"
	kamera.scope = sc
	kamera.fov_scope = FOV_SCOPE.get(sc, 0.0)

func _baca_input(_delta: float) -> void:
	_aim_assist(_delta)
	if kontrol:
		var d := _drag_kepala(kontrol.ambil_putar())
		if _aa_target and _kunci == null:
			d *= AA_GESEK[aim_assist]
		kamera.putar(d)
		kontrol.sedang_bidik = bidik
		kontrol.tangan_kosong = not _bersenjata()
		if "tanpa_scope" in kontrol:
			kontrol.tanpa_scope = (_jenis() == "primary" and nama_senjata() in SHOTGUN) or (kontrol.get("fo") == true and _jenis() == "secondary")
		cepat = kontrol.lari_otomatis
		if "skill_sisa" in kontrol:
			kontrol.skill_sisa = maxf(skill.sisa, 0.0) if skill else -1.0
			kontrol.boleh_tolong = menolong == null and not tumbang and teman_tumbang_dekat() != null
		if "boost_cd" in kontrol:
			kontrol.boost_cd = kendaraan.boost_cd() if kendaraan and kendaraan.has_method("boost_cd") else 0.0
		if "jumlah_gloo" in kontrol:
			kontrol.jumlah_gloo = 99 if gloo_tak_terbatas else gloo
			kontrol.mode_gloo = mode_gloo
		if "jumlah_lempar" in kontrol:
			var n_lempar := 0
			for v in throwables.values():
				n_lempar += int(v)
			kontrol.jumlah_lempar = n_lempar
		if "boleh_naik" in kontrol:
			var k := KendaraanTPS.terdekat(get_tree(), global_position) if not tumbang and menolong == null else null
			kontrol.boleh_naik = k != null and k.kursi_kosong(true) == 0
			kontrol.boleh_penumpang = k != null and k.penumpang.size() > 1 and k.penumpang.slice(1).any(func(x): return not is_instance_valid(x))
	if bidik and nama_senjata() in SHOTGUN:
		bidik = false
	kamera.bidik = bidik
	if bidik != _bidik_lama:
		_bidik_lama = bidik
		if bidik and _aa_target and _kunci == null:
			_putar_ke(_titik_bidik(_aa_target), AA_SCOPE[aim_assist])
		if _S and _bersenjata():
			_S.main("Weapon_Aiming_01" if bidik else "Weapon_Aiming_8xscope_ZoomOut", -6.0)

	if not dikendalikan:
		kamera.tinggi = lerpf(kamera.tinggi, (0.38 if tiarap else (0.62 if jongkok else 0.82)) * SKALA, minf(1.0, _delta * 6.0))
	var v := Vector2.ZERO
	if kontrol:
		v = kontrol.arah
	var kb := Vector2(
		float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)),
		float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
	if kb != Vector2.ZERO:
		v = kb.normalized() * (0.5 if Input.is_physical_key_pressed(KEY_SHIFT) else 1.0)
	masuk_arah = Vector3(v.x, 0, v.y).rotated(Vector3.UP, kamera.yaw)
	var m := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	masuk_tembak = m or (kontrol != null and kontrol.tembak)

	if mode_gloo:
		_perbarui_pratinjau_gloo()
		if masuk_tembak and not _tembak_gloo_lama:
			lempar_gloo()
		_tembak_gloo_lama = masuk_tembak
		masuk_tembak = false
	else:
		_tembak_gloo_lama = masuk_tembak

func _yaw_bidik() -> float:
	var f := kamera.depan_datar()
	return atan2(f.x, f.z)

func _pitch_bidik() -> float:
	return kamera.pitch

func _titik_bidik_laras() -> Vector3:
	var r := _sinar()
	return (r[0] as Vector3) + (r[1] as Vector3) * 30.0

func _sinar() -> Array:
	var r := kamera.sinar_tengah()
	if _kunci:
		return [r[0], (_kunci.titik_kepala() - r[0]).normalized()]
	return r


func _drag_kepala(d: Vector2) -> Vector2:
	if not drag_headshot or not kontrol.tembak or _tangan():
		_kunci = null
		return d
	var r := kamera.sinar_tengah()
	if _kunci and not _masih_sejajar(_kunci, r):
		_kunci = null
	if _kunci == null:
		_lewat = 0.0
		if d.y >= 0.0:
			return d
		_kunci = _cari_kunci(r)
		if _kunci == null:
			return d
	var p_kepala := kamera.pitch + _beda_pitch(_kunci, r)
	var p_baru := kamera.pitch - d.y
	if p_baru > p_kepala:
		_lewat += p_baru - maxf(kamera.pitch, p_kepala)
		if _lewat > batas_lewat:
			_kunci = null
			return d
		d.y = kamera.pitch - p_kepala
	elif d.y > 0.004:
		_kunci = null
	elif kamera.pitch < p_kepala:
		d.y = (kamera.pitch - p_kepala) * 0.35
	return d

func _beda_pitch(p: PrajuritTPS, r: Array) -> float:
	var arah: Vector3 = (p.titik_kepala() - r[0]).normalized()
	return asin(clampf(arah.y, -1, 1)) - asin(clampf((r[1] as Vector3).y, -1, 1))


func _masih_sejajar(p: PrajuritTPS, r: Array) -> bool:
	if not is_instance_valid(p) or not p.hidup:
		return false
	var dari: Vector3 = r[0]
	var kepala := p.titik_kepala()
	var datar := Vector2((r[1] as Vector3).x, (r[1] as Vector3).z).normalized()
	var ke := Vector2(kepala.x - dari.x, kepala.z - dari.z)
	return absf(datar.cross(ke)) < 0.45 + ke.length() * 0.015 and datar.dot(ke) > 0.0

func _faktor_sebar() -> float:
	return 0.25 if _kunci else 1.0


func _cari_kunci(r: Array) -> PrajuritTPS:
	var dari: Vector3 = r[0]
	var arah: Vector3 = r[1]
	var jarak_maks := float(_statistik().jarak)
	var terbaik: PrajuritTPS = null
	var skor := INF
	for n in get_tree().get_nodes_in_group("prajurit"):
		var p := n as PrajuritTPS
		if p == null or p == self or not p.hidup or p.tim == tim:
			continue
		var kepala := p.titik_kepala()
		var d := dari.distance_to(kepala)
		if d > jarak_maks or arah.dot(kepala - dari) <= 0.0:
			continue

		var t := arah.dot(kepala - dari)
		var titik := dari + arah * t
		var samping := Vector2(titik.x - kepala.x, titik.z - kepala.z).length()
		var lebar := 0.35 + d * 0.012
		if samping > lebar:
			continue
		var y_kaki := p.global_position.y - 0.1 * SKALA
		if titik.y < y_kaki or titik.y > kepala.y + 0.18 * SKALA:
			continue
		var q := PhysicsRayQueryParameters3D.create(dari, kepala)
		q.exclude = [get_rid()] + (skill.rid_kecuali() if skill else [])
		var h := get_world_3d().direct_space_state.intersect_ray(q)
		if h and h.collider != p:
			continue
		if samping + d * 0.01 < skor:
			skor = samping + d * 0.01
			terbaik = p
	return terbaik




func _titik_bidik(n: Node3D) -> Vector3:
	var p := n as PrajuritTPS
	if p == null:
		return n.global_position + Vector3(0, 0.62 * SKALA, 0)
	var k := p.titik_kepala()
	var kaki := p.global_position
	return kaki.lerp(k, 0.35 if p.tiarap or p.tumbang else 0.72)

func _aa_hidup(n: Node3D) -> bool:
	if not is_instance_valid(n):
		return false
	if n is PrajuritTPS:
		return (n as PrajuritTPS).hidup
	return n.call("aa_hidup") if n.has_method("aa_hidup") else true

func _aim_assist(delta: float) -> void:
	if aim_assist <= 0 or dikendalikan or not hidup or tumbang or kamera == null or kamera.cam == null or not kamera.is_inside_tree():
		_aa_target = null
		return
	_aa_t -= delta
	if _aa_t <= 0.0:
		_aa_t = 0.1
		_aa_target = _cari_aa()
	if _aa_target == null or not _aa_hidup(_aa_target):
		_aa_target = null
		return
	if _kunci:
		return
	var aktif := masuk_tembak or bidik
	if not aktif:
		return
	var r := kamera.sinar_tengah()
	var dari: Vector3 = r[0]
	var t := _titik_bidik(_aa_target)
	var d: float = maxf(0.3, dari.distance_to(t))
	if (r[1] as Vector3).angle_to(t - dari) > AA_SUDUT[aim_assist] * (1.3 if bidik else 1.0) + atan(AA_LEBAR / d):
		return
	var k := 1.0 - exp(-AA_TARIK[aim_assist] * (1.15 if bidik else 1.0) * delta)

	var ikut_pitch := true
	var p := _aa_target as PrajuritTPS
	if p:
		var arah: Vector3 = r[1]
		var tj := arah.dot(t - dari)
		var y_bidik := dari.y + arah.y * tj
		if y_bidik >= t.y and y_bidik <= p.titik_kepala().y + 0.12 * SKALA:
			ikut_pitch = false
	_putar_ke(t, k, ikut_pitch)


func _putar_ke(titik: Vector3, bagian: float, ikut_pitch := true) -> void:
	var dari := kamera.cam.global_position
	var arah := (titik - dari).normalized()
	var yaw_t := atan2(-arah.x, -arah.z)
	var pitch_t := asin(clampf(arah.y, -1.0, 1.0))
	var dy := wrapf(yaw_t - kamera.yaw, -PI, PI)
	kamera.yaw += dy * bagian
	if ikut_pitch:
		kamera.pitch = clampf(kamera.pitch + (pitch_t - kamera.pitch) * bagian, deg_to_rad(-70), deg_to_rad(50))


func _cari_aa() -> Node3D:
	var r := kamera.sinar_tengah()
	var dari: Vector3 = r[0]
	var arah: Vector3 = r[1]
	var jarak_maks := minf(float(_statistik().jarak), 120.0) if _bersenjata() else 4.0
	var sudut_maks: float = AA_SUDUT[aim_assist] * (1.3 if bidik else 1.0)
	var terbaik: Node3D = null
	var skor := INF
	var calon := get_tree().get_nodes_in_group("prajurit") + get_tree().get_nodes_in_group("sasaran_latihan")
	for n in calon:
		var p := n as Node3D
		if p == null or p == self or not _aa_hidup(p):
			continue
		if p is PrajuritTPS and (p as PrajuritTPS).tim == tim:
			continue
		var t := _titik_bidik(p)
		var d := dari.distance_to(t)
		if d > jarak_maks or d < 0.3:
			continue

		var sudut := arah.angle_to(t - dari)
		var batas := sudut_maks + atan(AA_LEBAR / d)
		if sudut > batas:
			continue
		var q := PhysicsRayQueryParameters3D.create(dari, t)
		q.exclude = [get_rid()] + (skill.rid_kecuali() if skill else [])
		var h := get_world_3d().direct_space_state.intersect_ray(q)
		if h and h.collider != p:
			continue
		if SkillTPS.Asap.menghalangi(get_tree(), dari, t):
			continue
		var sk := sudut / batas + d / jarak_maks * 0.3
		if p is PrajuritTPS and (p as PrajuritTPS).tumbang:
			sk /= AA_TUMBANG
		if p == _aa_target:
			sk *= 0.7
		if sk < skor:
			skor = sk
			terbaik = p
	return terbaik

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		kamera.putar(e.relative * 0.0025)
	elif e is InputEventMouseButton and e.pressed:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not DisplayServer.is_touchscreen_available():
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		elif e.button_index == MOUSE_BUTTON_RIGHT:
			bidik = not bidik
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_ESCAPE: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			KEY_SPACE: _lompat()
			KEY_C, KEY_CTRL: _toggle_jongkok()
			KEY_Z: _toggle_tiarap()
			KEY_R: _mulai_reload()
			KEY_Q: ganti_senjata()
			KEY_1: ganti_senjata(0)
			KEY_2: ganti_senjata(1)
			KEY_3: ganti_senjata(2)
			KEY_E:
				if skill:
					skill.pakai()
			KEY_F: mulai_tolong(teman_tumbang_dekat())
			KEY_G: pakai_throwable()
