extends StaticBody3D
class_name SasaranTembak





const DIR: = "res://sigma_tps/latihan/asli/"
@export_enum("A", "B") var model: = "A"
@export var hp_maks: = 200
@export var bergerak: = false
@export var lebar_rel: = 3.0
@export var kecepatan: = 1.6
@export var jeda_bangkit: = 3.0

var hp: = 200
var kena_kepala: = false
var dmg_terakhir: = 0
var jatuh: = false
var _poros: Node3D
var _t: = 0.0
var _x0: = 0.0
var _suara: AudioStreamPlayer3D

func _ready() -> void :
	add_to_group("sasaran_latihan")
	hp = hp_maks
	_x0 = position.x
	_t = randf() * TAU
	_poros = Node3D.new()
	add_child(_poros)
	var mi: = MeshInstance3D.new()
	mi.mesh = load(DIR + "Shooting_Target_%s.obj" % model)
	_poros.add_child(mi)
	var c: = CollisionShape3D.new()
	var s: = BoxShape3D.new()
	s.size = Vector3(0.84, 1.55 if model == "A" else 1.65, 0.12)
	c.shape = s
	c.position.y = s.size.y * 0.5
	_poros.add_child(c)
	if bergerak:
		var rel: = MeshInstance3D.new()
		var bm: = BoxMesh.new()
		bm.size = Vector3(lebar_rel * 2.0 + 1.0, 0.06, 0.25)
		rel.mesh = bm
		var m: = StandardMaterial3D.new()
		m.albedo_color = Color(0.25, 0.25, 0.28)
		rel.material_override = m
		rel.top_level = true
		add_child(rel)
		rel.global_position = Vector3(_x0, global_position.y + 0.03, global_position.z) if is_inside_tree() else position
	_suara = AudioStreamPlayer3D.new()
	_suara.max_distance = 60.0
	add_child(_suara)

func _physics_process(delta: float) -> void :
	if bergerak and not jatuh:
		_t += delta * kecepatan / maxf(lebar_rel, 0.1)
		position.x = _x0 + sin(_t) * lebar_rel

func _bunyi(nama: String, vol: = 0.0) -> void :
	var p: = DIR + nama + ".wav"
	if ResourceLoader.exists(p):
		_suara.stream = load(p)
		_suara.volume_db = vol
		_suara.play()


func kena_tembak(dmg: int, titik: Vector3, _penembak: Node) -> bool:
	if jatuh:
		return false
	var lokal: = to_local(titik)
	var kepala: = lokal.y > (1.18 if model == "A" else 1.28)
	var d: = dmg * PrajuritTPS.PENGALI_DMG * (2 if kepala else 1)
	hp -= d
	kena_kepala = kepala
	dmg_terakhir = d
	if hp > 0:
		var tw: = _poros.create_tween()
		tw.tween_property(_poros, "rotation:x", deg_to_rad(-6), 0.04)
		tw.tween_property(_poros, "rotation:x", 0.0, 0.1)
		return false
	_roboh()
	return true

func _roboh() -> void :
	jatuh = true
	_bunyi("SFX_UI_Training_TargetDown", -2.0)
	var tw: = _poros.create_tween()
	tw.tween_property(_poros, "rotation:x", deg_to_rad(-88), 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	get_tree().create_timer(jeda_bangkit).timeout.connect(_bangkit)

func _bangkit() -> void :
	if not is_inside_tree():
		return
	_bunyi("SFX_UI_Training_TargetUp", -4.0)
	var tw: = _poros.create_tween()
	tw.tween_property(_poros, "rotation:x", 0.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_callback( func():
		hp = hp_maks
		jatuh = false)

func aa_hidup() -> bool:
	return not jatuh


var _n_angka: = 0
func _angka(d: int, kepala: bool, lokal: = Vector3.ZERO) -> void :
	_n_angka += 1
	var l: = Label3D.new()
	l.text = str(d)
	l.font_size = 64
	l.outline_size = 14
	l.modulate = Color(1.0, 0.85, 0.1) if kepala else Color.WHITE
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.pixel_size = 0.004
	l.top_level = true
	add_child(l)

	var geser: = (0.35 if _n_angka % 2 == 0 else -0.35) + clampf(lokal.x, -0.3, 0.3)
	l.global_position = global_position + global_basis.x * geser + Vector3(0, 1.75 + (_n_angka % 3) * 0.15, 0)
	var tw: = l.create_tween()
	tw.set_parallel()
	tw.tween_property(l, "global_position:y", l.global_position.y + 0.7, 0.7)
	tw.tween_property(l, "modulate:a", 0.0, 0.7).set_delay(0.25)
	tw.chain().tween_callback(l.queue_free)
