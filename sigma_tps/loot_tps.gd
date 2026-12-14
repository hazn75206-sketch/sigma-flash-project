extends Area3D
class_name LootTPS





signal diambil(oleh: Node, teks: String)

const PICKUP: = "res://sigma_senjata/pickup/"
@export_enum("senjata", "medkit", "gloo", "ep", "armor", "helmet", "backpack", "attachment", "throwable", "airdrop") var jenis: = "senjata"
@export var isi: = ""

@export var rak: = false

static var _nama_pickup: = {}
var _model: Node3D
var _t: = randf() * TAU


static func path_pickup(nama: String) -> String:
	if _nama_pickup.is_empty():
		var d: = DirAccess.open(PICKUP)
		if d:
			for f in d.get_files():
				f = f.trim_suffix(".remap").trim_suffix(".import")
				if f.ends_with(".glb"):
					_nama_pickup[f.get_basename().to_lower()] = PICKUP + f
	var alias: = {"baseballbat": "baseballbat_01"}
	return _nama_pickup.get(alias.get(nama.to_lower(), nama.to_lower()), "")

func _ready() -> void :
	monitorable = false
	collision_layer = 0
	collision_mask = 1
	var c: = CollisionShape3D.new()
	var bola: = SphereShape3D.new()
	bola.radius = 0.8
	c.shape = bola
	c.position.y = 0.4
	add_child(c)
	var p: = path_pickup("FAK_1" if jenis == "medkit" else ("Inhaler" if jenis == "ep" else isi.get_file()))
	if jenis == "gloo":
		p = "res://sigma_tps/gloo/Granat_Pungut.glb"
	elif jenis == "armor":
		p = path_pickup("Armor_2")
	elif jenis == "helmet":
		p = path_pickup("Armor_1")
	elif jenis == "backpack":
		p = path_pickup("Bag_2")
	elif jenis == "attachment":
		p = path_pickup(isi.get_file())
	elif jenis == "throwable":
		p = path_pickup(isi.get_file())
	elif jenis == "airdrop":
		p = path_pickup("AirdropBar")
	if p != "" and ResourceLoader.exists(p):
		_model = load(p).instantiate()
		_model.position.y = 0.12
		add_child(_model)

	var m: = MeshInstance3D.new()
	var cyl: = CylinderMesh.new()
	cyl.top_radius = 0.42
	cyl.bottom_radius = 0.42
	cyl.height = 0.01
	cyl.radial_segments = 20
	var mat: = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(1.0, 0.85, 0.3, 0.35) if jenis == "senjata" else (Color(0.45, 0.8, 1.0, 0.35) if jenis == "gloo" else Color(0.4, 1.0, 0.5, 0.35))
	cyl.material = mat
	m.mesh = cyl
	m.position.y = 0.02
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	body_entered.connect(_masuk)

func _process(delta: float) -> void :
	_t += delta
	if _model:
		_model.rotation.y += delta * 0.8
		_model.position.y = 0.14 + sin(_t * 2.0) * 0.04

func _masuk(b: Node3D) -> void :
	if not (b is PemainTPS) or not b.hidup or b.dikendalikan:
		return
	var pm: = b as PemainTPS
	if jenis == "gloo":
		var n: = maxi(1, int(isi)) if isi != "" else 3
		pm.gloo = mini(pm.gloo + n, 10)
		if PrajuritTPS._S:
			PrajuritTPS._S.main("SFX_UI_GlooDisplay_Equip", -2.0)
		diambil.emit(pm, "Gloo Wall +%d" % n)
		queue_free()
		return
	if jenis == "ep":
		if pm.ep >= pm.ep_maks:
			return
		pm.ep = minf(pm.ep_maks, pm.ep + 50.0)
		if PrajuritTPS._S:
			PrajuritTPS._S.main("SFX_Action_Pickup_Medicine", -2.0)
		diambil.emit(pm, "EP +50")
		queue_free()
		return
	if jenis == "medkit":
		pm.medkit += 1
		if PrajuritTPS._S:
			PrajuritTPS._S.main("SFX_Action_Pickup_Medicine", -2.0)
		diambil.emit(pm, "Kotak P3K +1")
		queue_free()
		return
	if jenis == "armor":
		pm.ambil_armor(100.0)
		diambil.emit(pm, "Armor +100")
		queue_free()
		return
	if jenis == "helmet":
		pm.ambil_helmet(75.0)
		diambil.emit(pm, "Helmet +75")
		queue_free()
		return
	if jenis == "backpack":
		pm.ambil_backpack(1.0)
		pm.medkit += 1
		diambil.emit(pm, "Backpack +1")
		queue_free()
		return
	if jenis == "attachment":
		pm.pasang_attachment(isi)
		diambil.emit(pm, "Attachment " + isi.get_file())
		queue_free()
		return
	if jenis == "throwable":
		pm.beri_throwable(isi.get_file(), 2)
		diambil.emit(pm, isi.get_file() + " +2")
		queue_free()
		return
	if jenis == "airdrop":
		pm.medkit += 1
		pm.gloo = mini(pm.gloo + 3, 10)
		pm.beri_throwable("Grenade", 2)
		diambil.emit(pm, "Airdrop loot")
		queue_free()
		return
	var i: = 1 if isi.begins_with("secondary/") else (2 if isi.begins_with("melee/") else 0)
	var ada: String = [pm.senjata_utama, pm.senjata_kedua, pm.senjata_jarak_dekat][i]
	if ada != "" and not rak or ada == isi:
		return
	pm.ambil_senjata(isi)
	if PrajuritTPS._S:
		PrajuritTPS._S.main("SFX_Action_Pickup_Weapon", -2.0)
	diambil.emit(pm, isi.get_file())
	if not rak:
		queue_free()
