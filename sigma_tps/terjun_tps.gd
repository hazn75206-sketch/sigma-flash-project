extends Node3D
class_name TerjunTPS










signal mendarat(pos: Vector3)
signal fase_berubah(fase: String)

const DIR: = "res://sigma_tps/terjun/"
const LAUT: = -2.2
@export var tinggi: = 320.0
@export var kecepatan_pesawat: = 75.0
@export var tinggi_buka: = 70.0

var pemain: PemainTPS
var kontrol: KontrolSentuh
var dari: = Vector3(0, 0, -900)
var ke: = Vector3(0, 0, 900)
var fase: = "pesawat"
var pesawat: Node3D

var _parasut: Node3D
var _angin: Node
var _papan: Node3D
var _S: GDScript = PrajuritTPS._S
var _t: = 0.0
var _t_fase: = 0.0
var _arah_pesawat: = Vector3.FORWARD
var _baling: = []

const LAMA_INTRO: = 4.6
var _kam_intro: Camera3D

var percepat: = false
var bebas: = false

func _ready() -> void :
	_arah_pesawat = (Vector3(ke.x, 0, ke.z) - Vector3(dari.x, 0, dari.z)).normalized()
	pesawat = Node3D.new()
	pesawat.name = "Pesawat"
	var m: Node3D = load(DIR + "pesawat.glb").instantiate()
	m.rotation_degrees.y = 180.0
	pesawat.add_child(m)
	for n in ["airscrew01a", "airscrew01b", "airscrew01c", "airscrew01d"]:
		var b: = m.find_child(n, true, false)
		if b:
			_baling.append(b)
	add_child(pesawat)
	if _S:
		_S.loop(pesawat, "SFX_Vehicle_Airplane_EnginePropeller", 4.0, 400.0)
		_S.musik("BGM_Ingame_Jump")
	pesawat.global_position = Vector3(dari.x, tinggi, dari.z)
	pesawat.look_at(pesawat.global_position + _arah_pesawat, Vector3.UP)
	pemain.muat_lib("VehicleParachute")
	for n in ["Parachute_Idle", "Parachute_F", "Parachute_B", "Parachute_L", "Parachute_R", 
			"Parachute_SkyDivingMin", "Parachute_SkyDivingMax", "Parachute_SkySurfingMin", "Parachute_SkySurfingMax", "Falling_Base", "Surf_Idle"]:
		var a: = _a(n)
		if a != "":
			pemain.ap.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	pemain.dikendalikan = true
	pemain.visible = false
	pemain._col.disabled = true
	pemain.velocity = Vector3.ZERO
	_kamera(46.0, 7.0, 0.0)
	pemain.kamera.pitch = -0.22
	if pemain.kamera.cam:
		pemain.kamera.cam.far = 12000.0
	else:
		pemain.kamera.ready.connect( func(): pemain.kamera.cam.far = 12000.0, CONNECT_ONE_SHOT)
	pemain.kamera.yaw = atan2( - _arah_pesawat.x, - _arah_pesawat.z)

	_kam_intro = Camera3D.new()
	_kam_intro.fov = 55.0
	_kam_intro.far = 12000.0
	add_child(_kam_intro)
	_kam_intro.current = true
	_update_intro(0.0)
	if kontrol:
		kontrol.atur_mode("pesawat")
		kontrol.aksi.connect(_aksi)
	_ganti_fase("pesawat")


func _a(n: String) -> String:
	var a: = pemain.anim(pemain.gender + "_" + n)
	return a if a != "" else pemain.anim(n)

func _main(n: String, blend: = 0.2, speed: = 1.0) -> void :
	var a: = _a(n)
	if a != "":
		pemain._main(a, blend, speed)


func _kamera(jarak: float, t: float, bahu: float, lama: = 0.0) -> void :
	var k: = pemain.kamera
	if lama <= 0.0:
		k.jarak_normal = jarak
		k.tinggi = t
		k.bahu = bahu
		return
	var tw: = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(k, "jarak_normal", jarak, lama)
	tw.tween_property(k, "tinggi", t, lama)
	tw.tween_property(k, "bahu", bahu, lama)

func _ganti_fase(f: String) -> void :
	fase = f
	_t_fase = 0.0
	fase_berubah.emit(f)

func _aksi(n: String) -> void :
	if n == "EJECT" and fase == "pesawat" and _t > LAMA_INTRO:
		eject()
	elif n == "PARASUT" and fase == "terjun":
		buka_parasut()
	elif n == "PERCEPAT" and fase == "terjun" and not bebas:
		percepat = not percepat
		if kontrol and "percepat_aktif" in kontrol:
			kontrol.percepat_aktif = percepat
		if _S and percepat:
			_S.main("SFX_Parachute_Accelerate_Cloud", -2.0)
	elif n == "TERJUN" and fase == "terjun" and not bebas and _t_fase > 1.0:
		_mulai_bebas()

func _unhandled_input(e: InputEvent) -> void :
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode in [KEY_SPACE, KEY_F]:
		if fase == "pesawat":
			eject()
		elif fase == "terjun":
			buka_parasut()



func eject() -> void :
	if fase != "pesawat":
		return

	pemain.global_position = pesawat.global_position - _arah_pesawat * 5.0 + Vector3(0, -3.6, 0)
	pemain.velocity = _arah_pesawat * 40.0 + Vector3(0, 2.0, 0)
	pemain.rotation.y = atan2(_arah_pesawat.x, _arah_pesawat.z)
	pemain.visible = true
	pemain._col.disabled = false
	pemain._atas_ikut = true
	pemain._aksi = 0.0
	_main("Jump_Up_Base", 0.0, 1.2)
	if _S:
		_S.main("SFX_Parachute_Accelerate_Cloud", -2.0)
		_angin = _S.loop(self, "SFX_Parachute_Wind", -4.0, 0.0, true)
	_kamera(2.6 * 1.8, 0.55 * 1.8, 0.0, 1.8)
	if kontrol:
		kontrol.atur_mode("terjun")
		if "percepat_aktif" in kontrol:
			kontrol.percepat_aktif = false
	percepat = false
	bebas = false
	_ganti_fase("terjun")

func buka_parasut() -> void :
	if fase != "terjun":
		return
	_lepas_papan()
	_parasut = load(DIR + "parasut.glb").instantiate()
	pemain.add_child(_parasut)
	_normalkan_parasut()

	var penuh: = _parasut.scale
	var pos: = _parasut.position
	_parasut.scale = Vector3(penuh.x * 0.08, penuh.y * 0.35, penuh.z * 0.08)
	_parasut.position = Vector3(pos.x * 0.1, 0.9 * PrajuritTPS.SKALA, pos.z * 0.1)
	var tw: = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).set_parallel()
	tw.tween_property(_parasut, "scale", penuh, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_parasut, "position", pos, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_main("Parachute_Open", 0.12)
	if _S:
		_S.main("SFX_Parachute_SlowDown_Cloud", 0.0)
		if is_instance_valid(_angin):
			_angin.create_tween().tween_property(_angin, "volume_db", -18.0, 1.0)

	pemain.kamera.pitch -= 0.12
	_kamera(4.2 * 1.8, 1.3 * 1.8, 0.0, 0.8)
	if kontrol:
		kontrol.atur_mode("parasut")
	_ganti_fase("parasut")


func _normalkan_parasut() -> void :
	var ab: = AABB()
	var ada: = false
	for mi in _parasut.find_children("*", "MeshInstance3D", true, false):
		var b: AABB = pemain.global_transform.affine_inverse() * mi.global_transform * mi.get_aabb()
		ab = b if not ada else ab.merge(b)
		ada = true
	if not ada:
		return
	var s: = 3.6 * PrajuritTPS.SKALA / maxf(maxf(ab.size.x, ab.size.z), 0.001)
	_parasut.scale *= s
	var c: = ab.get_center() * s
	_parasut.position += Vector3( - c.x, 0.85 * PrajuritTPS.SKALA - (ab.position.y * s), - c.z)


func _pasang_papan() -> void :
	if is_instance_valid(_papan) or not ResourceLoader.exists(DIR + "papan.glb"):
		return
	_papan = load(DIR + "papan.glb").instantiate()
	pemain.model.add_child(_papan)
	_papan.scale = Vector3.ONE * 0.05
	create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).tween_property(_papan, "scale", Vector3.ONE, 0.3)\
	.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _lepas_papan() -> void :
	pemain.model.rotation.z = 0.0
	if is_instance_valid(_papan):
		var p: = _papan
		_papan = null
		var tw: = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
		tw.tween_property(p, "scale", Vector3.ONE * 0.05, 0.25)
		tw.tween_callback(p.queue_free)

func _mendarat() -> void :
	_lepas_papan()
	if is_instance_valid(_parasut):

		var kanopi: = _parasut
		var gt: = kanopi.global_transform
		pemain.remove_child(kanopi)
		add_child(kanopi)
		kanopi.global_transform = gt
		var tw: = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).set_parallel()
		tw.tween_property(kanopi, "scale", Vector3(kanopi.scale.x * 1.1, kanopi.scale.y * 0.05, kanopi.scale.z * 1.1), 0.6).set_ease(Tween.EASE_IN)
		tw.tween_property(kanopi, "position", kanopi.position + pemain.global_basis.z * 1.5 - Vector3(0, 1.0, 0), 0.6)
		tw.chain().tween_callback(kanopi.queue_free)
		_parasut = null
	if is_instance_valid(_angin):
		_angin.queue_free()
	if _S:
		_S.musik("")
	pemain.velocity = Vector3.ZERO
	pemain.dikendalikan = false
	pemain._di_udara = false

	var zero: bool = pemain.skill != null and pemain.skill.hero == "Zero"
	pemain._mendarat = 0.0 if zero else 0.55
	var a: = _a("Jump_Land_Base") if zero else _a("JumpLanding_Base")
	pemain._main(a if a != "" else _a("Jump_Land_Base"), 0.05)
	pemain.titik_aman = pemain.global_position
	_kamera(1.7 * 1.8, 0.82 * 1.8, 0.3 * 1.8, 0.6)
	pemain.kamera.cam.far = 1500.0
	if kontrol:
		kontrol.atur_mode("darat")
	_ganti_fase("darat")
	mendarat.emit(pemain.global_position)



func _physics_process(delta: float) -> void :
	_t += delta
	_t_fase += delta

	if is_instance_valid(pesawat):
		for b in _baling:
			b.rotate_object_local(Vector3.UP, delta * 30.0)
		var total: = Vector2(dari.x, dari.z).distance_to(Vector2(ke.x, ke.z)) / kecepatan_pesawat
		var p: = _t / total
		pesawat.global_position = Vector3(dari.x, tinggi, dari.z).lerp(Vector3(ke.x, tinggi, ke.z), p)
		if fase == "pesawat" and p >= 1.0:
			eject()
		elif p > 1.4:
			pesawat.queue_free()
	match fase:
		"pesawat":
			pemain.global_position = pesawat.global_position + Vector3(0, 2, 0)
			if kontrol:
				pemain.kamera.putar(kontrol.ambil_putar())
			_update_intro(delta)
		"terjun":
			_fisika_terjun(delta)
		"parasut":
			_fisika_parasut(delta)
		"darat":
			if not is_instance_valid(pesawat):
				queue_free()

func _update_intro(_delta: float) -> void :
	if not is_instance_valid(_kam_intro):
		return
	if _t >= LAMA_INTRO or fase != "pesawat" or not is_instance_valid(pesawat):
		_kam_intro.queue_free()
		_kam_intro = null
		if pemain.kamera and pemain.kamera.cam:
			pemain.kamera.cam.current = true
		return
	var samping: = _arah_pesawat.cross(Vector3.UP).normalized()
	var k: = _t / LAMA_INTRO
	var pos: = pesawat.global_position + samping * lerpf(26.0, 34.0, k) + Vector3(0, lerpf(-2.0, 6.0, k), 0) + _arah_pesawat * lerpf(14.0, -6.0, k)
	_kam_intro.global_position = pos
	_kam_intro.look_at(pesawat.global_position + _arah_pesawat * 4.0 - Vector3(0, 8.0, 0), Vector3.UP)


func _mulai_bebas() -> void :
	bebas = true
	percepat = false
	_lepas_papan()
	_main("Parachute_SkyDivingMin", 0.3)
	if kontrol:
		kontrol.atur_mode("terjun_bebas")
	if _S:
		_S.main("SFX_Parachute_Dive_Cloud", -4.0)

func _tinggi_dari_tanah() -> float:
	var p: = pemain.global_position
	var q: = PhysicsRayQueryParameters3D.create(p + Vector3(0, 0.5, 0), p - Vector3(0, 1500, 0))
	q.exclude = [pemain.get_rid()]
	var h: = get_world_3d().direct_space_state.intersect_ray(q)
	return p.y - h.position.y if h else p.y

func _fisika_terjun(delta: float) -> void :
	var depan: = pemain.kamera.depan_datar()
	if _t_fase < 1.0:

		var v0: = pemain.velocity
		var tuju: = depan * 10.0
		v0.x = move_toward(v0.x, tuju.x, 30.0 * delta)
		v0.z = move_toward(v0.z, tuju.z, 30.0 * delta)
		v0.y = move_toward(v0.y, -22.0, 20.0 * delta)
		pemain.velocity = v0
		pemain.move_and_slide()
		pemain.rotation.y = lerp_angle(pemain.rotation.y, atan2(depan.x, depan.z), minf(1.0, delta * 2.0))
		if _t_fase > 0.3 and _t_fase - delta <= 0.3:
			_pasang_papan()
			_main("Surf_transition", 0.15)
		elif _t_fase > 0.7 and _t_fase - delta <= 0.7:
			_main("Parachute_SkySurfingMin", 0.4)
		if pemain.kontrol:
			pemain.kamera.putar(pemain.kontrol.ambil_putar())
		return
	pemain._baca_input(delta)
	var masuk: = pemain.masuk_arah
	var kuat: = masuk.length()
	var lokal: = masuk.rotated(Vector3.UP, - atan2(depan.x, depan.z)) if kuat > 0.1 else Vector3.ZERO

	var target: = depan * 8.0
	var turun: = -24.0
	var nama: = "Parachute_SkySurfingMin"
	if bebas:

		target = masuk * 12.0
		turun = -50.0 if (kuat > 0.3 and lokal.z > 0.5) else -38.0
		nama = "Parachute_SkyDivingMax" if turun < -45.0 else "Parachute_SkyDivingMin"
	elif percepat:
		target = depan * 30.0 + masuk * 6.0
		turun = -30.0
		nama = "Parachute_SkySurfingMax"
	elif kuat > 0.3 and lokal.z > 0.5:
		target = depan * 26.0
		turun = -42.0
		nama = "Parachute_SkySurfingMax"
	elif kuat > 0.3:
		target = masuk * 14.0 + depan * 4.0
		turun = -18.0 if lokal.z < -0.5 else -24.0
	var v: = pemain.velocity
	v.x = move_toward(v.x, target.x, 20.0 * delta)
	v.z = move_toward(v.z, target.z, 20.0 * delta)
	v.y = move_toward(v.y, turun, 25.0 * delta)
	pemain.velocity = v
	pemain.move_and_slide()
	pemain.rotation.y = lerp_angle(pemain.rotation.y, atan2(depan.x, depan.z), minf(1.0, delta * 4.0))
	pemain.model.rotation.z = lerpf(pemain.model.rotation.z, 0.0 if bebas else - lokal.x * 0.35, minf(1.0, delta * 5.0))
	_main(nama, 0.35)
	if _S and nama == "Parachute_SkySurfingMax" and _t_fase > 1.2:
		_S.main("SFX_Parachute_Dive_Cloud", -6.0, "Efek", 3.0)
	if pemain.is_on_floor() or pemain.global_position.y < LAUT:
		_mendarat()
	elif _tinggi_dari_tanah() < tinggi_buka:
		buka_parasut()

func _fisika_parasut(delta: float) -> void :
	pemain._baca_input(delta)
	var masuk: = pemain.masuk_arah
	var v: = pemain.velocity
	var target: = masuk * 9.0
	v.x = move_toward(v.x, target.x, 10.0 * delta)
	v.z = move_toward(v.z, target.z, 10.0 * delta)
	v.y = move_toward(v.y, -6.5 if masuk.length() < 0.3 else -8.0, 30.0 * delta)
	pemain.velocity = v
	pemain.move_and_slide()
	if masuk.length() > 0.2:
		pemain.rotation.y = lerp_angle(pemain.rotation.y, atan2(masuk.x, masuk.z), minf(1.0, delta * 3.0))
	if _t_fase > 1.1:
		var nama: = "Parachute_Idle"
		if masuk.length() > 0.3:
			var lokal: = masuk.rotated(Vector3.UP, - pemain.rotation.y)
			if absf(lokal.x) > absf(lokal.z):
				nama = "Parachute_L" if lokal.x > 0.0 else "Parachute_R"
			else:
				nama = "Parachute_F" if lokal.z > 0.0 else "Parachute_B"
		_main(nama, 0.3)
	if pemain.is_on_floor() or pemain.global_position.y < LAUT or (_t_fase > 0.5 and _tinggi_dari_tanah() < 0.25):
		_mendarat()
