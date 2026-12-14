extends Node3D
class_name AirdropTPS

signal mendarat

const MODEL: = "res://sigma_senjata/pickup/AirdropBar.glb"

@export var tinggi: = 65.0
@export var lama_turun: = 5.0

var _lokasi: Vector3

func _ready() -> void :
	_lokasi = global_position
	var kotak: = MeshInstance3D.new()
	var balok: = BoxMesh.new()
	balok.size = Vector3(1.8, 1.2, 1.8)
	var mat: = StandardMaterial3D.new()
	mat.albedo_color = Color(0.85, 0.62, 0.25)
	mat.roughness = 0.7
	balok.material = mat
	kotak.mesh = balok
	add_child(kotak)
	if ResourceLoader.exists(MODEL):
		var p: PackedScene = load(MODEL) as PackedScene
		if p:
			var m: Node3D = p.instantiate() as Node3D
			if m:
				m.position.y = 0.8
				add_child(m)
	global_position.y += tinggi
	if PrajuritTPS._S:
		PrajuritTPS._S.main_3d(self, "SFX_AirSupply_Falling", 0.0, 120.0)
	var tw: = create_tween()
	tw.tween_property(self, "global_position", _lokasi, lama_turun).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(_mendarat)

func _mendarat() -> void :
	global_position = _lokasi
	if PrajuritTPS._S:
		PrajuritTPS._S.main_3d(self, "SFX_AirSupply_Landing", 0.0, 90.0)
	mendarat.emit()
	var senjata: Array = BotTPS.SENJATA_BOT.duplicate()
	senjata.shuffle()
	var isi: Array = [["senjata", senjata[0]], ["armor", ""], ["helmet", ""], ["medkit", ""],
		["gloo", "2"], ["throwable", "Grenade"], ["attachment", "Scope_1"], ["backpack", ""]]
	for i in isi.size():
		var l: = LootTPS.new()
		var sudut: = i * TAU / isi.size()
		var n: Array = isi[i]
		l.jenis = str(n[0])
		l.isi = str(n[1])
		l.position = _lokasi + Vector3(cos(sudut) * 1.6, 0.0, sin(sudut) * 1.6)
		get_parent().add_child(l)
	var t: = create_tween()
	t.tween_property(self, "scale", Vector3.ZERO, 0.25)
	t.tween_callback(queue_free)
