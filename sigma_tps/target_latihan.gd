extends StaticBody3D
class_name TargetLatihan


@export_enum("Male", "Female") var gender: = "Female"
@export var outfit: = ""
@export var hp_maks: = 200
@export var waktu_muncul: = 3.0
@export var bergerak: = false
@export var jarak_gerak: = 2.0

var hp: = 200
var model: Node3D
var ap: AnimationPlayer
var _label: Label3D
var _mati: = false
var _awal: = Vector3.ZERO
var _t: = 0.0
var _anim: = {}

func _ready() -> void :
	add_to_group("sasaran_latihan")
	var col: = CollisionShape3D.new()
	var cap: = CapsuleShape3D.new()
	cap.radius = 0.18 * PrajuritTPS.SKALA
	cap.height = 0.95 * PrajuritTPS.SKALA
	col.shape = cap
	col.position.y = 0.475 * PrajuritTPS.SKALA
	add_child(col)
	var K: = "res://sigma_karakter/" + gender.to_lower() + "/"
	model = load(K + gender + "_Character.glb").instantiate()
	add_child(model)
	model.scale = Vector3.ONE * PrajuritTPS.SKALA
	if outfit != "":
		SigmaKarakter.pasang(model, load(K + "outfits/" + gender + "_Outfit_" + outfit + ".glb"))
	ap = SigmaKarakter.anim_player(model)
	SigmaKarakter.muat_animasi(model, load(K + "animations/" + gender + "_Anim_DeathHit.glb"), "DeathHit")
	for full in ap.get_animation_list():
		_anim[full.get_slice("/", 1) if "/" in full else full] = full
	for n in ["Rifle_Idle", "Walk_F_Common"]:
		if _anim.has(n):
			ap.get_animation(_anim[n]).loop_mode = Animation.LOOP_LINEAR
	_label = Label3D.new()
	_label.position.y = 1.15 * PrajuritTPS.SKALA
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.font_size = 40
	_label.pixel_size = 0.004
	_label.outline_size = 10
	add_child(_label)
	_awal = position
	_hidup()

func _hidup() -> void :
	SigmaKarakter.pulihkan_hantu(model)
	hp = hp_maks
	_mati = false
	for c in get_children():
		if c is CollisionShape3D:
			c.disabled = false
	_main("Walk_F_Common" if bergerak else "Rifle_Idle")
	_update_label()

func _main(n: String) -> void :
	if _anim.has(n):
		ap.play(_anim[n], 0.15)

func _update_label() -> void :
	var p: = float(hp) / float(hp_maks)
	_label.text = "♥ %d" % hp if not _mati else "X"
	_label.modulate = Color(1.0 - p, 0.3 + p * 0.7, 0.3)


var kena_kepala: = false
var dmg_terakhir: = 0
func kena_tembak(dmg: int, titik: Vector3, _penembak: Node) -> bool:
	if _mati:
		return false

	kena_kepala = titik.y - global_position.y > 0.78 * PrajuritTPS.SKALA
	dmg *= PrajuritTPS.PENGALI_DMG
	if kena_kepala:
		dmg *= 2
	dmg_terakhir = dmg
	hp = maxi(0, hp - dmg)
	if hp == 0:
		_mati = true

		for n in PrajuritTPS.nama_anim_mati(self, _penembak, gender, kena_kepala) + [gender + "_Death_Front"]:
			if _anim.has(n):
				ap.play(_anim[n], 0.1)
				break
		SigmaKarakter.efek_hantu(model)
		for c in get_children():
			if c is CollisionShape3D:
				c.set_deferred("disabled", true)
		get_tree().create_timer(waktu_muncul).timeout.connect(_hidup)
	else:
		if _anim.has("Hit_Common"):
			ap.play(_anim["Hit_Common"], 0.05)
			ap.seek(0.0, true)
			get_tree().create_timer(0.35).timeout.connect( func(): if not _mati: _main("Walk_F_Common" if bergerak else "Rifle_Idle"))
	_update_label()
	return _mati

func _physics_process(delta: float) -> void :
	if not bergerak or _mati:
		return
	_t += delta * 0.6
	var x: = sin(_t) * jarak_gerak
	var arah: = cos(_t)
	position = _awal + Vector3(x, 0, 0)
	model.rotation.y = PI * 0.5 if arah > 0.0 else - PI * 0.5


func aa_hidup() -> bool:
	return not _mati
