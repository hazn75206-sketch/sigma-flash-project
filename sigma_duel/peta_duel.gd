extends Node3D
class_name PetaDuel


const DATA := {
	"bounce_park": {
		"peta": ["res://sigma_duel/duel_tanah.glb", "res://sigma_duel/duel_peta.glb"],
		"pusat": Vector3(-1000.0, 6.3, -500.0),
		"muncuk": [
			[Vector3(-2.5, 0.0, 35.0), Vector3(2.5, 0.0, 35.0)],
			[Vector3(2.5, 0.0, -35.0), Vector3(-2.5, 0.0, -35.0)],
		],
		"batas_z": 29.6,
		"lebar_penghalang": 18.0,
		"ground": [Vector3(0, -6.0, 0), Vector3(80, 1, 120)],
		"dinding": [
			[Vector3(0, 10, 39.5), Vector3(50, 30, 1)],
			[Vector3(0, 10, -39.5), Vector3(50, 30, 1)],
			[Vector3(21.5, 10, 0), Vector3(1, 30, 80)],
			[Vector3(-21.5, 10, 0), Vector3(1, 30, 80)],
		],
		"nav_aabb": AABB(Vector3(-22, -3, -40), Vector3(44, 9, 80)),
		"area_patroli": AABB(Vector3(-18, -2, -28), Vector3(36, 6, 56)),
		"kaca": true,
		"collision_ground": "PVP_RiverTown_Ground*",
	},
	"lone_wolf": {
		"peta": ["res://assets/maps/Lone wolf/map.glb"],
		"pusat": Vector3.ZERO,
		"muncuk": [
			[Vector3(-3.0, 0.0, 16.0), Vector3(3.0, 0.0, 16.0)],
			[Vector3(3.0, 0.0, -16.0), Vector3(-3.0, 0.0, -16.0)],
		],
		"batas_z": 12.0,
		"lebar_penghalang": 32.0,
		"ground": [Vector3(0, -0.6, 0), Vector3(34, 1, 44)],
		"dinding": [
			[Vector3(0, 6, 20.5), Vector3(34, 12, 1)],
			[Vector3(0, 6, -20.5), Vector3(34, 12, 1)],
			[Vector3(15.8, 6, 0), Vector3(1, 12, 42)],
			[Vector3(-15.8, 6, 0), Vector3(1, 12, 42)],
		],
		"nav_aabb": AABB(Vector3(-17, -2, -22), Vector3(34, 18, 44)),
		"area_patroli": AABB(Vector3(-15, -1, -20), Vector3(30, 8, 40)),
		"kaca": false,
		"collision_ground": "",
	},
}

const NAMA := "Bounce Park"
@export var nama_peta := "bounce_park"
var nav_aabb := AABB()
var area_patroli := AABB()
var fokus: Node3D
var _penghalang: Array[StaticBody3D] = []
var _pusat := Vector3.ZERO
var _muncuk: Array = []
var _batas_z := 0.0
var _lebar_penghalang := 18.0

func _ready() -> void:
	name = "PetaDuel"
	var d: Dictionary = DATA.get(nama_peta, DATA["bounce_park"])
	_pusat = d.pusat
	_muncuk = d.muncuk
	_batas_z = d.batas_z
	_lebar_penghalang = d.lebar_penghalang
	nav_aabb = d.nav_aabb
	area_patroli = d.area_patroli

	var isi := Node3D.new()
	isi.name = "Isi"
	isi.position = -_pusat
	add_child(isi)
	for p in d.peta:
		isi.add_child(load(p).instantiate())

	var pola: String = str(d.collision_ground)
	if pola == "":
		pola = "*"
	for mi in isi.find_children(pola, "MeshInstance3D", true, false):
		var m := (mi as MeshInstance3D).mesh
		if m == null:
			continue
		var sb := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		cs.shape = m.create_trimesh_shape()
		sb.add_child(cs)
		mi.add_child(sb)
	for m in isi.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if mi.mesh == null:
			continue
		if bool(d.kaca):
			for s in mi.mesh.get_surface_count():
				var mat := mi.mesh.surface_get_material(s)
				if mat and "Glass" in mat.resource_name:
					mi.set_surface_override_material(s, _kaca(mat))
					mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var gp: Vector3 = d.ground[0]
	var gs: Vector3 = d.ground[1]
	_kotak(gp, gs)
	for b in d.dinding:
		var bp: Vector3 = b[0]
		var bs: Vector3 = b[1]
		_kotak(bp, bs)

func _kaca(asli: Material) -> StandardMaterial3D:
	var k := StandardMaterial3D.new()
	k.resource_name = asli.resource_name
	if asli is BaseMaterial3D:
		k.albedo_texture = (asli as BaseMaterial3D).albedo_texture
	k.albedo_color = Color(0.75, 0.9, 1.0, 0.28)
	k.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	k.cull_mode = BaseMaterial3D.CULL_DISABLED
	k.metallic_specular = 0.8
	k.roughness = 0.15
	return k


func buat_penghalang() -> void:
	for s in [1, -1]:
		_penghalang.append(_kotak(Vector3(0, 3, _batas_z * s), Vector3(_lebar_penghalang, 8, 0.5)))

func _kotak(pos: Vector3, uk: Vector3) -> StaticBody3D:
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var b := BoxShape3D.new()
	b.size = uk
	cs.shape = b
	sb.add_child(cs)
	sb.position = pos
	add_child(sb)
	return sb


func tutup_markas(tutup: bool) -> void:
	for p in _penghalang:
		p.process_mode = Node.PROCESS_MODE_INHERIT if tutup else Node.PROCESS_MODE_DISABLED
		(p.get_child(0) as CollisionShape3D).disabled = not tutup

func titik_tim(tim: int, ke := 0) -> Vector3:
	var daftar: Array = _muncuk[tim]
	var p: Vector3 = daftar[ke % daftar.size()]
	return global_transform * _lantai(p)


## Titik baris regu (Fight Out 4v4): 4 tempat berjajar di markas tim.
func titik_regu(tim: int, ke: int) -> Vector3:
	var x := -4.5 + 3.0 * float(ke % 4)
	return global_transform * _lantai(Vector3(x if tim == 0 else -x, 0.0, 34.5 if tim == 0 else -34.5))

func yaw_tim(tim: int) -> float:
	return 0.0 if tim == 0 else PI

func _lantai(p: Vector3) -> Vector3:
	var ruang := get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(global_transform * (p + Vector3(0, 2.5, 0)), global_transform * (p - Vector3(0, 12, 0)))
	var h := ruang.intersect_ray(q)
	return (global_transform.affine_inverse() * h.position) if h else p
