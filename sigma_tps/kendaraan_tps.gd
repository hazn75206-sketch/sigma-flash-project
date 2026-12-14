extends VehicleBody3D
class_name KendaraanTPS








const DIR: = "res://sigma_tps/kendaraan/"
static var _S: GDScript = load("res://sigma_suara/suara_sigma.gd") if ResourceLoader.exists("res://sigma_suara/suara_sigma.gd") else null
const JENIS: = ["Roadster", "Motobike", "Jeep", "SUV", "Amphibian", "MonsterTruck", "Tutu"]


const DATA: = {
	"Roadster": {"roda": [[[0.694, -0.143, 1.082], 0.259, 0.15], [[-0.694, -0.143, 1.082], 0.259, 0.15], [[0.694, -0.143, -1.012], 0.259, 0.15], [[-0.694, -0.143, -1.012], 0.259, 0.15]], "kursi": [[0.323, -0.07, -0.396], [-0.294, -0.115, -0.296]], "turun": [[1.38, 0.0, 0.153], [-1.342, 0.0, 0.153], [-1.342, 0.0, -0.78], [1.4, 0.0, -0.78]], "massa": 1400, "com": [0.0, -0.273, 0.136]}, 
	"Motobike": {"roda": [[[0.0, -0.181, 0.862], 0.28, 0.122], [[0.0, -0.181, -0.757], 0.266, 0.122]], "kursi": [[0.0, 0.23, -0.185], [0.0, 0.322, -0.515]], "turun": [[-0.98, -0.35, -0.619], [1.015, -0.35, -0.587], [-1.008, -0.35, 0.273], [1.0, -0.35, 0.262]], "massa": 850, "com": [0.0, -0.195, 0.0]}, 
	"Jeep": {"roda": [[[0.662, -0.162, 1.032], 0.312, 0.16], [[-0.662, -0.162, 1.032], 0.312, 0.16], [[0.662, -0.162, -0.918], 0.312, 0.16], [[-0.662, -0.162, -0.918], 0.312, 0.16]], "kursi": [[0.3, 0.202, -0.266], [-0.346, 0.174, -0.266], [-0.237, 0.174, -1.103], [0.203, 0.174, -1.103]], "turun": [[1.352, -0.063, -0.088], [-1.36, -0.063, -0.032], [1.384, -0.063, -1.352], [-1.32, -0.063, -1.304]], "massa": 1800, "com": [0.0, -0.287, 0.0]}, 
	"SUV": {"roda": [[[0.72, -0.262, 1.28], 0.345, 0.2], [[-0.72, -0.262, 1.28], 0.345, 0.2], [[0.72, -0.262, -1.06], 0.345, 0.2], [[-0.72, -0.262, -1.06], 0.345, 0.2]], "kursi": [[0.392, -0.128, 0.199], [-0.392, -0.086, 0.257], [-0.512, -0.128, -1.053], [0.492, -0.128, -1.068]], "turun": [[1.84, 0.0, 0.204], [-1.79, 0.0, 0.204], [-1.79, 0.0, -1.04], [1.867, 0.0, -1.04]], "massa": 1400, "com": [0.0, -0.267, 0.181]}, 
	"Amphibian": {"roda": [[[0.639, -0.097, 0.845], 0.323, 0.075], [[-0.639, -0.097, 0.845], 0.323, 0.075], [[0.639, -0.097, -0.664], 0.323, 0.075], [[-0.639, -0.097, -0.664], 0.323, 0.075]], "kursi": [[0.018, 0.073, 0.131], [0.0, 0.29, -0.602]], "turun": [[1.121, -0.059, 0.445], [-1.095, -0.059, 0.497], [1.181, -0.059, -0.628], [-1.14, -0.059, -0.583]], "massa": 1200, "com": [0.0, -0.269, 0.0]}, 
	"MonsterTruck": {"roda": [[[1.0, -1.082, 1.371], 0.83, 0.35], [[-1.0, -1.082, 1.371], 0.83, 0.35], [[1.0, -1.082, -1.245], 0.83, 0.35], [[-1.0, -1.082, -1.245], 0.83, 0.35]], "kursi": [[0.42, -0.003, 0.176], [-0.368, -0.003, 0.201], [-0.3, -0.003, -1.053], [0.3, -0.003, -1.068]], "turun": [[0.0, -1.953, 0.0], [2.08, -0.753, 0.1], [-2.0, -0.753, 0.07], [-1.95, -0.753, -1.04], [2.07, -0.753, -1.04], [-0.007, -0.753, 2.37], [-0.005, -0.753, -2.45]], "massa": 2800, "com": [0.0, -1.793, 0.07]}, 
	"Tutu": {"roda": [[[0.0, -0.743, 1.135], 0.22, 0.12], [[0.588, -0.636, -1.08], 0.28, 0.12], [[-0.596, -0.636, -1.08], 0.28, 0.12]], "kursi": [[-0.013, -0.133, 0.402], [0.216, -0.198, -0.798], [-0.248, -0.198, -0.788]], "turun": [[0.0, 0.0, 0.0], [1.1, -0.667, 0.369], [-1.1, -0.667, 0.414], [1.2, -0.667, -0.3], [-1.1, -0.667, -0.3]], "massa": 900, "com": [0.0, -0.84, 0.0]}, 
}

const SIFAT: = {
	"Roadster": [115.0, 7.0, 1200, "Roadster"], "Motobike": [125.0, 8.0, 700, "Motor"], "Jeep": [100.0, 6.0, 1600, "Jeep"], 
	"SUV": [105.0, 6.0, 1800, "SUV"], "Amphibian": [85.0, 5.5, 2200, "Amfibi"], "MonsterTruck": [90.0, 5.0, 2600, "Monster Truck"], 
	"Tutu": [95.0, 7.0, 1000, "Tutu"], 
}

const ANIM: = {
	"Roadster": ["Vehicle_Roadster_Default_Driver_", "Vehicle_Roadster_Default_Incar_Idle"], 
	"Motobike": ["Vehicle_MOTO_Driver_", "Vehicle_MOTO_Passenger_Idle01"], 
	"Jeep": ["Jeep_Driver_", "Jeep_Incar_Idle"], "SUV": ["Jeep_Driver_", "Jeep_Incar_Idle"], 
	"MonsterTruck": ["Jeep_Driver_", "Jeep_Incar_Idle"], 
	"Amphibian": ["Vehicle_Amphibian_", "Vehicle_Amphibian_Idle02"], 
	"Tutu": ["Vehicle_TUTU_Driver_", "Vehicle_TUTU_InCar_IdleL"], 
}
const JARAK_NAIK: = 3.2
static var _urut: = 0
static var _awal: = randi() % 7

const KURSI_NAIK: = {}

@export_enum("Roadster", "Motobike", "Jeep", "SUV", "Amphibian", "MonsterTruck", "Tutu") var jenis: = "Roadster"
var hp: = 1000
var hp_maks: = 1000
var hancur: = false
var penumpang: Array = []
var gas: = 0.0
var setir: = 0.0
var otomatis: = false
var model: Node3D
var _kursi: Array[Marker3D] = []
var _turun: Array[Vector3] = []
var _roda: Array[VehicleWheel3D] = []
var _setir_model: Node3D
var _setir_basis: = Basis()
var _maks: = 100.0
var _gaya: = 6000.0
var _mesin: Node
var _t_balik: = 0.0
var _boost: = 0.0
var _boost_cd: = 0.0
var _t_tabrak: = 0.0
var _t_tanpa_putar: = 0.0
var _hud: CanvasLayer
var _jarum: Control
var _lbl_kec: Label
var _ikon_hp: TextureRect
var _api: Node

func _ready() -> void :
	add_to_group("kendaraan")
	var d: Dictionary = DATA[jenis]
	var sf: Array = SIFAT[jenis]
	_maks = sf[0] / 3.6
	hp_maks = sf[2]
	hp = hp_maks
	mass = float(d.massa)
	_gaya = mass * float(sf[1])
	contact_monitor = true
	max_contacts_reported = 4
	body_entered.connect(_tabrak)
	collision_layer = 1
	collision_mask = 1
	_bangun(d)
	penumpang.resize(_kursi.size())
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	var com: Vector3 = _v(d.com)
	center_of_mass = Vector3(0, minf(com.y, _roda_y()) - (0.3 if jenis == "Motobike" else 0.15), com.z)
	angular_damp = 1.0
	can_sleep = false
	continuous_cd = true
	var traksi: = 0
	for w in _roda:
		traksi += int(w.use_as_traction)
	_gaya /= maxf(1.0, traksi)
	linear_damp = 0.05

static func _v(a: Array) -> Vector3:
	return Vector3(a[0], a[1], a[2])

func _roda_y() -> float:
	var y: = 0.0
	for w in _roda:
		y += w.position.y
	return y / maxf(1.0, _roda.size())


func _bangun(d: Dictionary) -> void :
	var path: = DIR + jenis + ".glb"
	if not ResourceLoader.exists(path):
		push_warning("Model kendaraan tidak ada: " + path)
		return
	model = load(path).instantiate()
	model.name = "Model"
	add_child(model)

	var mesh_roda: = []
	var mesh_badan: = []
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		var n: = str(mi.name)
		var t: = _ke_model(mi)
		var bb: AABB = t * (mi as MeshInstance3D).get_aabb()
		if n.to_lower().contains("whee") and not n.to_lower().contains("steer") and not n.to_lower().contains("fender")\
		and not n.to_lower().contains("axle") and not n.to_lower().contains("rotor"):
			mesh_roda.append([mi, bb.get_center(), bb])
		else:
			if n.to_lower().contains("steer"):
				_setir_model = mi
				_setir_basis = mi.basis
			if not n.to_lower().contains("light") and not n.begins_with("L"):
				mesh_badan.append(bb)
	var roda_prefab: Array = d.roda

	var pp: = []
	for r in roda_prefab:
		pp.append(_v(r[0]))
	var ps: = []
	for m in mesh_roda:
		ps.append(m[1])
	var s: = 1.0
	var o: = Vector3.ZERO
	if ps.size() >= 2:
		s = _sebaran(pp) / maxf(0.001, _sebaran(ps))
		o = _rata(pp) - _rata(ps) * s
	model.transform = Transform3D(Basis.from_scale(Vector3.ONE * s), o)

	var dua: = roda_prefab.size() == 2
	var depan_z: = - INF
	for r in roda_prefab:
		depan_z = maxf(depan_z, float(r[0][2]))
	for r in roda_prefab:
		var p: Vector3 = _v(r[0])
		var geser: = [0.0] if not dua else [0.24, -0.24]
		for gx in geser:
			var w: = VehicleWheel3D.new()
			w.position = p + Vector3(gx, 0, 0)
			w.wheel_radius = float(r[1])
			var su: = maxf(0.12, float(r[2]))
			w.wheel_rest_length = su
			w.suspension_travel = su
			w.suspension_stiffness = 45.0 if jenis != "MonsterTruck" else 30.0
			w.suspension_max_force = mass * 9.8
			w.damping_compression = 2.5
			w.damping_relaxation = 3.5
			w.wheel_friction_slip = 3.0 if not dua else 4.0
			w.wheel_roll_influence = 0.02
			var depan: = p.z > depan_z - 0.2
			w.use_as_steering = depan
			w.use_as_traction = not depan or jenis in ["Jeep", "MonsterTruck", "Amphibian"]
			add_child(w)
			_roda.append(w)

	for m in mesh_roda:
		var mi: MeshInstance3D = m[0]
		var c: Vector3 = model.transform * m[1]
		var dekat: VehicleWheel3D = null
		for w in _roda:
			if dekat == null or w.position.distance_to(c) < dekat.position.distance_to(c):
				dekat = w
		if dekat:
			var t: = model.transform * _ke_model(mi)
			mi.get_parent().remove_child(mi)
			dekat.add_child(mi)
			mi.transform = dekat.transform.affine_inverse() * t

	var bb: = AABB()
	var ada: = false
	for b in mesh_badan:
		bb = b if not ada else bb.merge(b)
		ada = true
	if ada:
		bb = Transform3D(Basis.from_scale(Vector3.ONE * s), o) * bb
		var bawah: = _roda_y() + 0.05
		var atas: = bb.end.y
		if dua:
			bb = AABB(Vector3(-0.3, bb.position.y, bb.position.z), Vector3(0.6, bb.size.y, bb.size.z))
		var col: = CollisionShape3D.new()
		var kotak: = BoxShape3D.new()
		kotak.size = Vector3(bb.size.x * 0.92, maxf(0.4, atas - bawah), bb.size.z * 0.95)
		col.shape = kotak
		col.position = Vector3(bb.get_center().x, (atas + bawah) * 0.5, bb.get_center().z)
		add_child(col)
	for k in d.kursi:
		var mk: = Marker3D.new()
		mk.position = _v(k) + Vector3(0, KURSI_NAIK.get(jenis, 0.0), 0)
		add_child(mk)
		_kursi.append(mk)
	for t in d.turun:
		if absf(t[0]) > 0.05 or absf(t[2]) > 0.05:
			_turun.append(_v(t))

static func _rata(a: Array) -> Vector3:
	var s: = Vector3.ZERO
	for v in a:
		s += v
	return s / maxf(1, a.size())

static func _sebaran(a: Array) -> float:
	var m: = 0.0
	for i in a.size():
		for j in a.size():
			m = maxf(m, (a[i] as Vector3).distance_to(a[j]))
	return m

func _ke_model(n: Node3D) -> Transform3D:
	var t: = Transform3D.IDENTITY
	var x: Node = n
	while x and x != model:
		t = (x as Node3D).transform * t
		x = x.get_parent()
	return t



func pengemudi() -> PrajuritTPS:
	return penumpang[0] if not penumpang.is_empty() and is_instance_valid(penumpang[0]) else null

func kursi_kosong(pengemudi_saja: = false) -> int:
	for i in penumpang.size():
		if pengemudi_saja and i > 0:
			break
		if not is_instance_valid(penumpang[i]):
			return i
	return -1


static func terdekat(pohon: SceneTree, p: Vector3) -> KendaraanTPS:
	var hasil: KendaraanTPS = null
	var jarak: = JARAK_NAIK
	for k in pohon.get_nodes_in_group("kendaraan"):
		var kd: = k as KendaraanTPS
		if kd == null or kd.hancur:
			continue
		var j: = kd.global_position.distance_to(p)
		if j < jarak + (1.0 if kd.jenis == "MonsterTruck" else 0.0):
			jarak = j
			hasil = kd
	return hasil

func masuk(pr: PrajuritTPS, kursi: = -1) -> bool:
	if hancur or not is_instance_valid(pr) or pr.get("kendaraan") != null:
		return false
	if kursi < 0 or is_instance_valid(penumpang[kursi]):
		kursi = kursi_kosong()
	if kursi < 0:
		return false
	penumpang[kursi] = pr
	pr.kendaraan = self
	pr.dikendalikan = true
	pr._col.disabled = true
	pr.velocity = Vector3.ZERO
	pr.bidik = false
	pr.jongkok = false
	pr.tiarap = false
	if is_instance_valid(pr.senjata_node):
		pr.senjata_node.visible = false
	SigmaKarakter.lepas_senjata(pr.model, SigmaKarakter.SLOT_PUNGGUNG)
	pr.muat_lib("Vehicle")
	_anim_duduk(pr, kursi)
	if pr is PemainTPS:
		var pm: = pr as PemainTPS
		if pm.kontrol:
			pm.kontrol.atur_mode("kendaraan" if kursi == 0 else "penumpang")
		if pm.kamera:
			pm.kamera.jarak_normal = 5.5 if jenis != "MonsterTruck" else 7.0
			pm.kamera.tinggi = 1.9 if jenis != "MonsterTruck" else 2.8
			pm.kamera.bahu = 0.0
			if pm.kamera._arm:
				pm.kamera._arm.add_excluded_object(get_rid())
		_buat_hud(pm)
		if kursi == 0 and _S:
			_S.main_3d(self, "SFX_Vehicle_AutoMobile_PICKUP_Toyota_Startup", 0.0, 40.0)
	if kursi == 0:
		_mesin_nyala(true)
	return true

func _a(pr: PrajuritTPS, n: String) -> String:
	var a: = pr.anim(pr.gender + "_" + n)
	return a if a != "" else pr.anim(n)

func _anim_duduk(pr: PrajuritTPS, kursi: int) -> void :
	var a: Array = ANIM[jenis]
	var n: String = (a[0] + "Idle") if kursi == 0 else a[1]
	if jenis == "Tutu" and kursi > 0:
		n = "Vehicle_TUTU_InCar_IdleL" if _kursi[kursi].position.x > 0 else "Vehicle_TUTU_InCar_IdleR"
	var nama: = _a(pr, n)
	if nama != "":
		pr.ap.get_animation(nama).loop_mode = Animation.LOOP_LINEAR
		pr._aksi = 0.0
		pr._atas_ikut = true
		pr._main(nama, 0.2)

func keluar(pr: PrajuritTPS) -> void :
	var i: = penumpang.find(pr)
	if i < 0:
		return
	penumpang[i] = null
	pr.kendaraan = null
	pr.set_meta("turun_kendaraan", Time.get_ticks_msec())
	pr.dikendalikan = false
	pr._col.disabled = false
	var p: = global_position + Vector3(0, 1.5, 0)
	var ruang: = get_world_3d().direct_space_state
	var urut: = _turun.duplicate()
	urut.sort_custom( func(a, b): return a.distance_to(_kursi[i].position) < b.distance_to(_kursi[i].position))
	for t in urut:
		var c: Vector3 = global_transform * Vector3(t.x, 0.0, t.z)
		var q: = PhysicsRayQueryParameters3D.create(c + Vector3(0, 1.5, 0), c - Vector3(0, 3, 0))
		q.exclude = [get_rid()]
		var h: = ruang.intersect_ray(q)
		if h:
			var bebas: = PhysicsShapeQueryParameters3D.new()
			var cap: = CapsuleShape3D.new()
			cap.radius = 0.2
			cap.height = 0.9
			bebas.shape = cap
			bebas.transform = Transform3D(Basis.IDENTITY, h.position + Vector3(0, 0.55, 0))
			bebas.exclude = [get_rid()]
			if ruang.intersect_shape(bebas, 1).is_empty():
				p = h.position + Vector3(0, 0.05, 0)
				break
	pr.global_position = p
	pr.rotation = Vector3(0, global_rotation.y, 0)
	pr.titik_aman = p
	if is_instance_valid(pr.senjata_node):
		pr.senjata_node.visible = true
	pr._pasang_slot(pr.slot, false)
	pr._main(pr.anim(pr.gender + "_Idle_Base") if pr.anim(pr.gender + "_Idle_Base") != "" else pr.anim("Idle_Base"), 0.2)
	if pr is PemainTPS:
		var pm: = pr as PemainTPS
		if pm.kontrol:
			pm.kontrol.atur_mode("darat")
		if pm.kamera:
			pm.kamera.jarak_normal = 1.7 * PrajuritTPS.SKALA
			pm.kamera.tinggi = 0.82 * PrajuritTPS.SKALA
			pm.kamera.bahu = 0.3 * PrajuritTPS.SKALA
			if pm.kamera._arm:
				pm.kamera._arm.remove_excluded_object(get_rid())
		_hapus_hud()
	if i == 0:
		_mesin_nyala(false)
		gas = 0.0
		setir = 0.0

func klakson() -> void :
	if _S:
		_S.main_3d(self, "SFX_UI_Training_Horn_Tutu" if jenis == "Tutu" else "SFX_UI_Horn", 2.0, 60.0, 0.4)

func boost() -> void :
	if _boost_cd > 0.0:
		return
	_boost = 3.0
	_boost_cd = 10.0
	if _S:
		_S.main_3d(self, "Vehicle_AccelerationHigh", 0.0, 50.0)



func _physics_process(delta: float) -> void :
	_boost = maxf(0.0, _boost - delta)
	_boost_cd = maxf(0.0, _boost_cd - delta)
	_t_tabrak = maxf(0.0, _t_tabrak - delta)
	var p: = pengemudi()
	if p is PemainTPS:
		_input_pemain(p as PemainTPS, delta)
	elif p == null and not otomatis:
		gas = 0.0
		setir = 0.0
	for i in penumpang.size():
		var pr = penumpang[i]
		if not is_instance_valid(pr):
			penumpang[i] = null
			continue
		if not pr.hidup:
			keluar(pr)
			continue
		pr.global_transform = _kursi[i].global_transform
		if pr is PemainTPS and i > 0:
			_kamera_pemain(pr as PemainTPS, delta)
	var maju: = linear_velocity.dot(global_basis.z)
	var kec: = absf(maju)

	var gaya: = _gaya * (1.7 if _boost > 0.0 else 1.0)
	var maks: = _maks * (1.35 if _boost > 0.0 else 1.0)
	engine_force = 0.0
	brake = 0.0
	if hancur:
		brake = mass * 0.01
	elif gas > 0.05:
		if maju < -1.0:
			brake = mass * 0.012
		elif maju < maks:
			engine_force = gaya * gas
	elif gas < -0.05:
		if maju > 1.0:
			brake = mass * 0.012
		elif maju > - maks * 0.35:
			engine_force = gaya * 0.6 * gas
	else:
		brake = mass * 0.0015

	var maks_setir: = lerpf(0.55, 0.1, clampf(kec / 25.0, 0.0, 1.0))
	steering = move_toward(steering, - setir * maks_setir, delta * 2.5)
	if _setir_model:
		_setir_model.basis = _setir_basis * Basis(Vector3(0, 0, 1), steering * 2.0)
	if jenis == "Motobike" and model:
		model.rotation.z = lerpf(model.rotation.z, steering * clampf(kec / 10.0, 0.0, 1.0) * 0.6, minf(1.0, delta * 5.0))

	var fw: = global_basis.z
	var roll: = global_basis.x.y
	var kuat: = 30.0 if jenis == "Motobike" else 10.0
	if global_basis.y.y > 0.3:
		apply_torque( - fw * (roll * mass * kuat) - fw * fw.dot(angular_velocity) * mass * (5.0 if jenis == "Motobike" else 2.0))

	if global_basis.y.y < 0.35 and kec < 2.0:
		_t_balik += delta
		if _t_balik > 2.5:
			_t_balik = 0.0
			global_transform = Transform3D(Basis(Vector3.UP, global_rotation.y), global_position + Vector3(0, 1.2, 0))
			linear_velocity = Vector3.ZERO
			angular_velocity = Vector3.ZERO
	else:
		_t_balik = 0.0
	if is_instance_valid(_mesin):
		_mesin.pitch_scale = 0.7 + clampf(kec / _maks, 0.0, 1.3) * 0.8 + absf(gas) * 0.1
	if _hud:
		_update_hud(maju)
	if global_position.y < -40.0:
		_meledak(null)

func _input_pemain(pm: PemainTPS, delta: float) -> void :
	var v: = Vector2.ZERO
	if pm.kontrol:
		v = pm.kontrol.arah
	var kb: = Vector2(
		float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)), 
		float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
	if kb != Vector2.ZERO:
		v = kb
	gas = clampf( - v.y * 1.25, -1.0, 1.0)
	setir = clampf(v.x * 1.15, -1.0, 1.0)
	_kamera_pemain(pm, delta)


func _kamera_pemain(pm: PemainTPS, delta: float) -> void :
	if pm.kamera == null:
		return
	var d: = pm.kontrol.ambil_putar() if pm.kontrol else Vector2.ZERO
	if d.length() > 0.0001:
		pm.kamera.putar(d)
		_t_tanpa_putar = 0.0
	else:
		_t_tanpa_putar += delta
	if _t_tanpa_putar > 1.2 and linear_velocity.length() > 2.0:
		var f: = global_basis.z
		var yaw: = atan2( - f.x, - f.z)
		pm.kamera.yaw = lerp_angle(pm.kamera.yaw, yaw, minf(1.0, delta * 2.5))
		pm.kamera.pitch = lerpf(pm.kamera.pitch, -0.18, minf(1.0, delta * 2.0))

func _mesin_nyala(nyala: bool) -> void :
	if nyala and not is_instance_valid(_mesin) and _S:
		_mesin = _S.loop(self, "SFX_Vehicle_AutoMobile_PICKUP_Toyota_Fast_Engine", -4.0, 60.0)
	elif not nyala and is_instance_valid(_mesin):
		_mesin.queue_free()
		_mesin = null



func _tabrak(b: Node) -> void :
	var kec: = linear_velocity.length()
	if b is PrajuritTPS:
		var pr: = b as PrajuritTPS
		if penumpang.has(pr) or not pr.hidup or Time.get_ticks_msec() - int(pr.get_meta("turun_kendaraan", -99999)) < 1500:
			return

		var ke: Vector3 = (pr.global_position - global_position)
		ke.y = 0.0
		kec = linear_velocity.dot(ke.normalized()) if ke.length() > 0.01 else 0.0
		if kec < 4.0:
			return
		var p: = pengemudi()
		if p and pr.tim == p.tim:
			return
		var pelaku: Node = self
		if p:
			pelaku = p
		pr.kena_ledakan(int(kec * 7.0), pelaku)
		return
	if kec > 6.0 and _t_tabrak <= 0.0:
		_t_tabrak = 0.6
		if _S:
			_S.main_3d(self, "SFX_Vehicle_AutoMobile_PICKUP_Toyota_Impact_Concrete" if kec > 12.0 else "SFX_Vehicle_AutoMobile_PICKUP_Toyota_Impact_Body", 0.0, 40.0)
		if kec > 14.0:
			kena_ledakan(int((kec - 14.0) * 12.0), null)


func kena_tembak(dmg: int, _titik: Vector3, penembak: Node) -> bool:
	if hancur:
		return false
	var p: = pengemudi()
	if p and penembak is PrajuritTPS and (penembak as PrajuritTPS).tim == p.tim:
		return false
	hp = maxi(0, hp - dmg)
	if hp == 0:
		_meledak(penembak)
	elif hp < hp_maks * 0.3 and not is_instance_valid(_api) and _S:
		_api = _S.loop(self, "SFX_Car_Burning", -6.0, 30.0)
	return false

func kena_ledakan(dmg: int, pelaku: Node) -> bool:
	return kena_tembak(dmg, global_position, pelaku)

func _meledak(pelaku: Node) -> void :
	if hancur:
		return
	hancur = true
	hp = 0
	if _S:
		_S.main_3d(self, "SFX_Vehicle_AutoMobile_Moto_Explosion", 4.0, 120.0)
	for pr in penumpang.duplicate():
		if is_instance_valid(pr):
			keluar(pr)
			pr.kena_ledakan(120, pelaku)
	for pr in get_tree().get_nodes_in_group("prajurit"):
		if is_instance_valid(pr) and pr.hidup and pr.global_position.distance_to(global_position) < 4.0:
			pr.kena_ledakan(int(lerpf(90.0, 20.0, pr.global_position.distance_to(global_position) / 4.0)), pelaku)
	apply_central_impulse(Vector3(0, mass * 4.0, 0))
	apply_torque_impulse(Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * mass * 0.6)
	_mesin_nyala(false)

	if model:
		for mi in find_children("*", "MeshInstance3D", true, false):
			var m: = StandardMaterial3D.new()
			m.albedo_color = Color(0.08, 0.07, 0.07)
			m.roughness = 1.0
			(mi as MeshInstance3D).material_override = m
	var asap: = GPUParticles3D.new()
	var pm: = ParticleProcessMaterial.new()
	pm.direction = Vector3.UP
	pm.spread = 15.0
	pm.initial_velocity_min = 1.0
	pm.initial_velocity_max = 2.0
	pm.gravity = Vector3(0, 0.6, 0)
	pm.scale_min = 0.8
	pm.scale_max = 1.8
	pm.color = Color(0.15, 0.15, 0.15, 0.7)
	asap.process_material = pm
	var q: = QuadMesh.new()
	q.size = Vector2(1, 1)
	var qm: = StandardMaterial3D.new()
	qm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	qm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	qm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	qm.vertex_color_use_as_albedo = true
	qm.albedo_color = Color(0.2, 0.2, 0.2, 0.6)
	q.material = qm
	asap.draw_pass_1 = q
	asap.amount = 24
	asap.lifetime = 3.0
	asap.position = Vector3(0, 0.8, 0)
	add_child(asap)
	get_tree().create_timer(25.0).timeout.connect( func():
		if is_instance_valid(self):
			queue_free())



func _buat_hud(pm: PemainTPS) -> void :
	if _hud or not ClassDB.class_exists("Control"):
		return
	if not ResourceLoader.exists("res://sigma_ui/ui_sigma.gd"):
		return
	_hud = CanvasLayer.new()
	_hud.layer = 9
	add_child(_hud)
	var akar: = Control.new()
	akar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	akar.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hud.add_child(akar)
	var UI: GDScript = load("res://sigma_ui/ui_sigma.gd")
	var w: = Control.new()
	w.mouse_filter = Control.MOUSE_FILTER_IGNORE
	akar.add_child(w)
	w.anchor_left = 0.5
	w.anchor_right = 0.5
	w.anchor_top = 1.0
	w.anchor_bottom = 1.0
	w.offset_left = -150
	w.offset_top = -118
	var busur: TextureRect = UI.gambar("SG_icon_speed", Vector2(128, 74))
	busur.position = Vector2(0, 0)
	busur.size = Vector2(128, 74)
	w.add_child(busur)
	_jarum = Control.new()
	_jarum.position = Vector2(64, 66)
	w.add_child(_jarum)
	var j: TextureRect = UI.gambar("SG_icon_speed_2", Vector2(12, 40))
	j.position = Vector2(-6, -40)
	j.size = Vector2(12, 40)
	_jarum.add_child(j)
	var t: TextureRect = UI.gambar("SG_icon_speed_1", Vector2(20, 20))
	t.position = Vector2(54, 56)
	t.size = Vector2(20, 20)
	w.add_child(t)
	_lbl_kec = UI.label("0", 20)
	_lbl_kec.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_kec.position = Vector2(24, 74)
	_lbl_kec.size = Vector2(80, 24)
	w.add_child(_lbl_kec)
	_ikon_hp = UI.gambar("SG_icon_car", Vector2(30, 52))
	_ikon_hp.position = Vector2(150, 12)
	_ikon_hp.size = Vector2(30, 52)
	w.add_child(_ikon_hp)
	var nm: Label = UI.label(SIFAT[jenis][3], 14)
	nm.position = Vector2(132, 66)
	w.add_child(nm)

func _update_hud(maju: float) -> void :
	var kmh: = absf(maju) * 3.6
	_lbl_kec.text = "%d km/h" % roundi(kmh)
	_jarum.rotation = lerpf(-1.45, 1.45, clampf(kmh / (_maks * 3.6 * 1.2), 0.0, 1.0))
	var f: = float(hp) / float(hp_maks)
	_ikon_hp.modulate = Color(1, 1, 1).lerp(Color(1, 0.75, 0.1), clampf((1.0 - f) * 2.0, 0.0, 1.0)).lerp(Color(1, 0.2, 0.2), clampf((0.5 - f) * 2.0, 0.0, 1.0))

func _hapus_hud() -> void :
	if _hud:
		_hud.queue_free()
		_hud = null




static func tebar(induk: Node3D, pusat: Vector3, jumlah: int, r1: = 8.0, r2: = 60.0, pilihan: Array = []) -> Array:
	var hasil: = []
	var ruang: = induk.get_world_3d().direct_space_state
	var daftar: Array = pilihan if not pilihan.is_empty() else JENIS
	var coba: = 0
	while hasil.size() < jumlah and coba < jumlah * 30:
		coba += 1
		var c: = pusat + Vector3(randf_range(r1, r2), 0, 0).rotated(Vector3.UP, randf() * TAU)
		var q: = PhysicsRayQueryParameters3D.create(c + Vector3(0, 60, 0), c - Vector3(0, 60, 0))
		var h: = ruang.intersect_ray(q)
		if not h or h.normal.y < 0.92:
			continue
		var yaw: = randf() * TAU
		var bebas: = PhysicsShapeQueryParameters3D.new()
		var kotak: = BoxShape3D.new()
		kotak.size = Vector3(3.2, 2.2, 5.6)
		bebas.shape = kotak
		bebas.transform = Transform3D(Basis(Vector3.UP, yaw), h.position + Vector3(0, 1.35, 0))
		if not ruang.intersect_shape(bebas, 1).is_empty():
			continue
		var terlalu_dekat: = false
		for k in hasil:
			if k.global_position.distance_to(h.position) < 7.0:
				terlalu_dekat = true
		if terlalu_dekat:
			continue
		var k: = KendaraanTPS.new()
		_urut += 1
		k.jenis = daftar[(_urut + _awal) % daftar.size()]
		induk.add_child(k)
		k.global_transform = Transform3D(Basis(Vector3.UP, yaw), h.position + Vector3(0, 1.0 if k.jenis == "MonsterTruck" else 0.6, 0))
		hasil.append(k)
	return hasil
