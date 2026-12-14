extends Node3D


var arena: Node
var pemain: PemainTPS
var kamera: KameraTPS
var target: PrajuritTPS
var aktif: = false

var _kontrol_lama: KontrolSentuh
var _dikendalikan_lama: = false
var _unhandled_lama: = true
var _kamera_physics_lama: = true
var _kamera_current_lama: = false
var _kontrol_visible_lama: = true


func mulai(a: Node, p: PemainTPS) -> void :
	if aktif or a == null or p == null or not is_instance_valid(p) or p.hidup:
		return
	arena = a
	pemain = p
	aktif = true
	_kontrol_lama = p.kontrol
	_dikendalikan_lama = p.dikendalikan
	_unhandled_lama = p.is_processing_unhandled_input()
	p.dikendalikan = true
	p.set_process_unhandled_input(false)
	p.kontrol = null
	if is_instance_valid(p.kamera):
		_kamera_physics_lama = p.kamera.is_physics_processing()
		_kamera_current_lama = p.kamera.cam != null and p.kamera.cam.current
		p.kamera.set_physics_process(false)
		p.kamera.reset_scope()
		if p.kamera.cam:
			p.kamera.cam.current = false
	if is_instance_valid(_kontrol_lama):
		_kontrol_visible_lama = _kontrol_lama.visible
		_kontrol_lama.visible = false
		if _kontrol_lama.has_method("aktifkan"):
			_kontrol_lama.aktifkan(false)
	_buat_kamera()
	_pilih_target(true)


func _buat_kamera() -> void :
	kamera = KameraTPS.new()
	kamera.name = "KameraTonton"
	add_child(kamera)
	if kamera.cam:
		kamera.cam.current = true


func _calon() -> Array[PrajuritTPS]:
	var semua: Array = []
	if arena and arena.has_method("peserta"):
		semua = arena.call("peserta")
	elif arena:
		semua = [pemain]
		var bots = arena.get("bots")
		if bots is Array:
			semua.append_array(bots)
	var out: Array[PrajuritTPS] = []
	for n in semua:
		var q: = n as PrajuritTPS
		if q == null or q == pemain or not is_instance_valid(q) or not q.hidup or q.tumbang:
			continue
		out.append(q)
	out.sort_custom( func(a: PrajuritTPS, b: PrajuritTPS) -> bool:
		var ta: = 0 if a.tim == pemain.tim else 1
		var tb: = 0 if b.tim == pemain.tim else 1
		if ta != tb:
			return ta < tb
		return a.global_position.distance_squared_to(pemain.global_position) < b.global_position.distance_squared_to(pemain.global_position))
	return out


func _pilih_target(awal: = false) -> void :
	var daftar: = _calon()
	if daftar.is_empty():
		berhenti()
		return
	if not awal and is_instance_valid(target) and target.hidup and daftar.has(target):
		return
	target = daftar[0]
	if arena and is_instance_valid(arena):
		arena.set("_target_tonton", target)
	if kamera:
		kamera.set_target(target)
		kamera.yaw = target.global_rotation.y + PI
		kamera.pitch = -0.08


func ganti(arah: int) -> void :
	var daftar: = _calon()
	if daftar.is_empty():
		berhenti()
		return
	var i: = daftar.find(target)
	if i < 0:
		i = 0
	else:
		i = posmod(i + arah, daftar.size())
	target = daftar[i]
	if arena and is_instance_valid(arena):
		arena.set("_target_tonton", target)
	if kamera:
		kamera.set_target(target)
		kamera.yaw = target.global_rotation.y + PI
		kamera.pitch = -0.08


func _process(delta: float) -> void :
	if not aktif:
		return
	if pemain == null or not is_instance_valid(pemain) or pemain.hidup:
		berhenti()
		return
	if target == null or not is_instance_valid(target) or not target.hidup or target.tumbang:
		_pilih_target()
		return
	if kamera == null:
		return
	var yaw_t: float = target.global_rotation.y + PI
	if target.has_method("_yaw_bidik"):
		yaw_t = float(target.call("_yaw_bidik")) + PI
	var pitch_t: float = -0.08
	if target.has_method("_pitch_bidik"):
		pitch_t = float(target.call("_pitch_bidik"))
	kamera.yaw = lerp_angle(kamera.yaw, yaw_t, 1.0 - exp( - 10.0 * delta))
	kamera.pitch = lerpf(kamera.pitch, clampf(pitch_t, deg_to_rad( - 70.0), deg_to_rad(50.0)), 1.0 - exp( - 8.0 * delta))
	kamera.bidik = false


func berhenti() -> void :
	if not aktif:
		return
	aktif = false
	if arena and is_instance_valid(arena):
		arena.set("_target_tonton", null)
	if is_instance_valid(kamera):
		if kamera.cam:
			kamera.cam.current = false
		kamera.queue_free()
	kamera = null
	target = null
	if pemain and is_instance_valid(pemain):
		pemain.dikendalikan = _dikendalikan_lama
		pemain.kontrol = _kontrol_lama
		pemain.set_process_unhandled_input(_unhandled_lama)
		if is_instance_valid(pemain.kamera):
			pemain.kamera.set_physics_process(_kamera_physics_lama)
			if pemain.kamera.cam:
				pemain.kamera.cam.current = _kamera_current_lama
	if is_instance_valid(_kontrol_lama):
		if _kontrol_lama.has_method("aktifkan"):
			_kontrol_lama.aktifkan(_kontrol_visible_lama)
		else:
			_kontrol_lama.visible = _kontrol_visible_lama


func _exit_tree() -> void :
	berhenti()
