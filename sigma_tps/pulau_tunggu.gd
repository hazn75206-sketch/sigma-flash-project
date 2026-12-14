extends Node3D





signal selesai

const DIR: = "res://sigma_tps/terjun/"
const SPAWN: = [Vector3(-4.57, 7.92, 0.98), Vector3(4.73, 7.92, 0.98)]

@export_enum("Male", "Female") var gender: = "Male"
@export var outfit: = ""
@export var pakaian: = {}
@export var senjata_utama: = "primary/SCAR"
@export var senjata_kedua: = "secondary/USP45"
@export var kota: = "kota_a"
@export var jumlah_musuh: = 5
@export var jumlah_teman: = 1
@export var akurasi_bot: = 0.5
@export var waktu_tunggu: = 20.0
@export var arena_berikut: = "res://sigma_tps/arena_bot.tscn"

var fase: = "tunggu"
var hitung_mundur: = 20.0
var pemain: PemainTPS
var kontrol: KontrolSentuh
var bots: Array = []
var _berangkat: = false


class Boneka extends PrajuritTPS:
	var asal: = Vector3.ZERO
	var _t: = 0.0
	var _arah: = Vector3.ZERO
	func _baca_input(delta: float) -> void :
		_t -= delta
		if _t <= 0.0:
			_t = randf_range(1.5, 4.0)
			_arah = Vector3.ZERO if randf() < 0.4 else Vector3(0, 0, randf_range(0.3, 1.0)).rotated(Vector3.UP, randf() * TAU)
			if global_position.distance_to(asal) > 6.0:
				_arah = (asal - global_position) * Vector3(1, 0, 1)
				_arah = _arah.normalized() * 0.5
			if randf() < 0.15:
				_lompat()
		masuk_arah = _arah

func _ready() -> void :
	hitung_mundur = waktu_tunggu
	_buat_lingkungan()
	add_child(load(DIR + "pulau_tunggu.glb").instantiate())
	await get_tree().physics_frame
	await get_tree().physics_frame
	pemain = PemainTPS.new()
	pemain.gender = gender
	pemain.outfit = outfit
	pemain.pakaian = pakaian
	pemain.senjata_utama = ""
	pemain.senjata_kedua = ""
	pemain.medkit = 0
	pemain.tim = 0
	pemain.nama_tampil = "Kamu"
	pemain.position = _lantai(SPAWN[0] + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)))
	add_child(pemain)
	kontrol = KontrolSentuh.new()
	add_child(kontrol)
	pemain.set_kontrol(kontrol)
	pemain._pasang_slot(2, false)
	for i in jumlah_teman + 5:
		var b: = Boneka.new()
		b.tim = 0 if i < jumlah_teman else i + 1
		b.gender = ["Male", "Female"].pick_random()
		b.outfit = Array(SigmaKarakter.daftar_outfit(b.gender)).pick_random()
		b.senjata_utama = ""
		b.senjata_kedua = ""
		b.nama_tampil = ("Teman " if b.tim == 0 else "Pemain ") + str(i + 1)
		var asal: Vector3 = SPAWN[i % 2] + Vector3(randf_range(-3, 3), 0, randf_range(-3, 3))
		b.position = _lantai(asal)
		b.asal = b.position
		b.rotation.y = randf() * TAU
		add_child(b)
		b.mati.connect( func(_p): get_tree().create_timer(3.0).timeout.connect( func():
			if is_instance_valid(b):
				b.bangkit(b.asal)))
		bots.append(b)
	pemain.mati.connect( func(_p): get_tree().create_timer(3.0).timeout.connect( func():
		if is_instance_valid(pemain):
			pemain.bangkit(_lantai(SPAWN[0]))))

func _buat_lingkungan() -> void :
	var env: = Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky: = Sky.new()
	var sm: = ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.25, 0.55, 0.95)
	sm.sky_horizon_color = Color(0.75, 0.88, 1.0)
	sm.ground_bottom_color = Color(0.45, 0.62, 0.85)
	sm.ground_horizon_color = Color(0.75, 0.88, 1.0)
	sky.sky_material = sm
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.7, 0.72, 0.78)
	env.ambient_light_energy = 0.75
	var we: = WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun: = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, 40, 0)
	sun.shadow_enabled = true
	CahayaSigma.terapkan(env, sun, "tunggu")
	sun.directional_shadow_max_distance = 40.0
	add_child(sun)


func _lantai(p: Vector3) -> Vector3:
	var q: = PhysicsRayQueryParameters3D.create(p + Vector3(0, 4, 0), p - Vector3(0, 20, 0))
	var h: = get_world_3d().direct_space_state.intersect_ray(q)
	return (h.position if h else p) + Vector3(0, 0.1, 0)

func _process(delta: float) -> void :
	if pemain == null or _berangkat:
		return
	var sebelum: = hitung_mundur
	hitung_mundur -= delta
	if sebelum > 5.0 and hitung_mundur <= 5.0 and PrajuritTPS._S:
		PrajuritTPS._S.main("SFX_Ingame_WaitingCountDown", 0.0)
	if hitung_mundur <= 0.0:
		_berangkat = true
		_lanjut()

func _lanjut() -> void :
	if not selesai.get_connections().is_empty():
		selesai.emit()
		return
	var s: Node = (load(arena_berikut) as PackedScene).instantiate()
	for k in ["gender", "outfit", "pakaian", "senjata_utama", "senjata_kedua", "kota", "jumlah_musuh", "jumlah_teman", "akurasi_bot"]:
		s.set(k, get(k))
	s.set("terjun", true)
	var tree: = get_tree()
	tree.root.add_child(s)
	tree.current_scene = s
	queue_free()
