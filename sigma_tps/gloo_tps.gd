extends StaticBody3D
class_name GlooTPS





const DIR: = "res://sigma_tps/gloo/"
const SKIN: = ["Default", "Bubble", "Love", "Star", "Sparky", "UFO", "Devourer", "Halloween"]

const KHUSUS: = {"Halloween": ["Default", "halloween", "halloween_motif.png"]}

const INFO: = {
	"Default": ["Gloo Wall", "SG_Icon_IceWall_Bunker"], "Bubble": ["Gloo Wall Gelembung", "SG_Icon_IceWall_Bunker_Bubble"], 
	"Love": ["Gloo Wall Cinta", "SG_Icon_IceWall_Bunker_Love"], "Star": ["Gloo Wall Bintang", "SG_Icon_IceWall_Bunker_Star"], 
	"Sparky": ["Gloo Wall Sparky", "SG_Icon_IceWall_Bunker_Sparky"], "UFO": ["Gloo Wall UFO", "SG_Icon_IceWall_Bunker_UFO"], 
	"Devourer": ["Gloo Wall Devourer", "SG_Icon_IceWall_Bunker_Devourer"], 
	"Halloween": ["Gloo Wall Halloween", "SG_Icon_IceWall_Bunker_Halloween"], 
}
const HP: = 600
const LAMA: = 25.0
const SKALA_Y: = 1.193
const TURUN: = 0.487


const TINGGI_SKIN: = {"Halloween": 0.5}
const TINGGI_ASLI: = 2.48
const TINGGI_KARAKTER: = 1.71


static func skala_skin(s: String) -> float:
	return TINGGI_SKIN[s] * TINGGI_KARAKTER / TINGGI_ASLI if TINGGI_SKIN.has(s) else 1.0
const JARAK: = 1.9

@export var skin: = "Default"
var hp: = HP
var pemilik: Node
var _model: Node3D
var _hancur: = false

static var _S: GDScript = load("res://sigma_suara/suara_sigma.gd") if ResourceLoader.exists("res://sigma_suara/suara_sigma.gd") else null

func _ready() -> void :
	add_to_group("gloo")
	add_to_group("navmesh")


	var isi: Node3D = load(path_model(skin)).instantiate()
	warnai(isi, skin)
	_model = Node3D.new()
	_model.add_child(isi)
	add_child(_model)
	var k: = skala_skin(skin)
	isi.scale = Vector3(k, SKALA_Y * k, k)

	var bb: = AABB()
	var ada: = false
	for mi in _model.find_children("*", "MeshInstance3D", true, false):
		var t: = _ke_akar(mi)
		var b: AABB = t * (mi as MeshInstance3D).get_aabb()
		bb = b if not ada else bb.merge(b)
		ada = true
	if ada:
		isi.position.y = - bb.position.y - TURUN * k
	for mi in _model.find_children("*", "MeshInstance3D", true, false):
		var m: = (mi as MeshInstance3D).mesh
		if m == null:
			continue
		var col: = CollisionShape3D.new()
		col.shape = m.create_trimesh_shape()
		add_child(col)
		col.transform = _ke_akar(mi)

	_model.scale = Vector3(1.0, 0.05, 1.0)
	var tw: = create_tween()
	tw.tween_property(_model, "scale", Vector3(1.04, 1.08, 1.04), 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(_model, "scale", Vector3.ONE, 0.12)
	if _S:
		_S.main_3d(self, "SFX_Generate_FoamGrenade", 0.0, 40.0)
	get_tree().create_timer(LAMA).timeout.connect( func(): if is_instance_valid(self): pecah(false))


static func path_model(s: String) -> String:
	var dasar: String = KHUSUS[s][0] if KHUSUS.has(s) else s
	var p: = DIR + "Dinding_" + dasar + ".glb"
	return p if ResourceLoader.exists(p) else DIR + "Dinding_Default.glb"

static var _mat_khusus: = {}

static func warnai(model: Node, s: String) -> void :
	if model == null or not KHUSUS.has(s):
		return
	if not _mat_khusus.has(s):
		var k: Array = KHUSUS[s]
		var m: = ShaderMaterial.new()
		m.shader = load(DIR + k[1] + ".gdshader")
		m.set_shader_parameter("motif", load(DIR + k[2]))
		m.set_shader_parameter("es", load(DIR + "Dinding_" + k[0] + "_IceWall_Bunker_D.png"))
		_mat_khusus[s] = m
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).material_override = _mat_khusus[s]

func _ke_akar(n: Node3D) -> Transform3D:
	var t: = Transform3D.IDENTITY
	var x: Node = n
	while x and x != self:
		t = (x as Node3D).transform * t
		x = x.get_parent()
	return t


func kena_tembak(dmg: int, _titik: Vector3, _penembak: Node) -> bool:
	if _hancur:
		return false
	hp = maxi(0, hp - dmg)

	var f: = float(hp) / HP
	for mi in _model.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).transparency = (1.0 - f) * 0.35
	if hp == 0:
		pecah(true)
	return false

func kena_ledakan(dmg: int, pelaku: Node) -> bool:
	return kena_tembak(dmg, global_position, pelaku)

func pecah(dihancurkan: bool) -> void :
	if _hancur:
		return
	_hancur = true
	for c in get_children():
		if c is CollisionShape3D:
			c.queue_free()
	if _S:
		_S.main_3d(self, "SFX_Crack_Icewall" if dihancurkan else "SFX_Broken_FoamGrenade", 0.0, 50.0)
	var tw: = create_tween().set_parallel()
	tw.tween_property(_model, "scale", Vector3(1.1, 0.02, 1.1), 0.35).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(queue_free)





const MIN: = 1.6
const MAKS: = 6.0

static func titik_pasang(pr: PrajuritTPS) -> Transform3D:
	var depan: Vector3 = pr.global_basis.z
	var jarak: = JARAK
	var ruang: = pr.get_world_3d().direct_space_state
	var kam = pr.get("kamera")
	if kam != null and is_instance_valid(kam) and kam.cam:
		depan = kam.depan_datar()
		var r: Array = kam.sinar_tengah()
		var q0: = PhysicsRayQueryParameters3D.create(r[0], r[0] + r[1] * 40.0)
		q0.exclude = [pr.get_rid()]
		var h0: = ruang.intersect_ray(q0)
		var datar: = Vector2(pr.global_position.x, pr.global_position.z)
		if h0 and h0.normal.y > 0.6:
			jarak = clampf(datar.distance_to(Vector2(h0.position.x, h0.position.z)), MIN, MAKS)
		else:
			jarak = MAKS if (r[1] as Vector3).y > -0.25 else MIN + 1.0
	depan.y = 0.0
	depan = depan.normalized()
	var dada: = pr.global_position + Vector3(0, 1.0, 0)
	var q: = PhysicsRayQueryParameters3D.create(dada, dada + depan * (jarak + 0.6))
	q.exclude = [pr.get_rid()]
	var h: = ruang.intersect_ray(q)
	if h:
		jarak = clampf(dada.distance_to(h.position) - 0.6, 0.8, jarak)
	var titik: = pr.global_position + depan * jarak
	var qb: = PhysicsRayQueryParameters3D.create(titik + Vector3(0, 1.5, 0), titik - Vector3(0, 4.0, 0))
	qb.exclude = [pr.get_rid()]
	var hb: = ruang.intersect_ray(qb)
	if hb:
		titik = hb.position
	return Transform3D(Basis(Vector3.UP, atan2(depan.x, depan.z)), titik)


static func pasang(pr: PrajuritTPS, skin_dinding: = "Default", t = null) -> GlooTPS:
	var g: = GlooTPS.new()
	g.skin = skin_dinding
	g.pemilik = pr
	pr.get_parent().add_child(g)
	g.global_transform = t if t is Transform3D else titik_pasang(pr)
	return g


static func buat_pratinjau(_skin_dinding: = "Default") -> Node3D:
	var n: Node3D
	var p: = DIR + "Pratinjau.glb"
	n = load(p).instantiate() if ResourceLoader.exists(p) else load(DIR + "Dinding_Default.glb").instantiate()
	var m: = StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(0.35, 0.45, 1.0, 0.45)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.no_depth_test = false
	var bb: = AABB()
	var ada: = false
	for mi in n.find_children("*", "MeshInstance3D", true, false):

		var ms: = (mi as MeshInstance3D).mesh
		if mi.name == "IceWallModel" or (ms and ms.resource_name == "Cube"):
			(mi as MeshInstance3D).mesh = null
			continue
		(mi as MeshInstance3D).material_override = m
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var t: = Transform3D.IDENTITY
		var x: Node = mi
		while x and x != n:
			t = (x as Node3D).transform * t
			x = x.get_parent()
		var b: AABB = t * (mi as MeshInstance3D).get_aabb()
		bb = b if not ada else bb.merge(b)
		ada = true
	var w: = Node3D.new()
	w.name = "PratinjauGloo"
	w.add_child(n)
	if ada:
		n.position.y -= bb.position.y

	w.add_to_group("gloo_pratinjau")
	return w
