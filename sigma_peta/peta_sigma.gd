extends Node3D
class_name PetaSigma










const DIR: = "res://sigma_peta/"


const GAMMA_ASLI: = true
@export var dengan_terrain: = true
@export var fokus: Node3D
@export var radius_dekat: = 170.0
@export var radius_jauh: = 650.0
@export var dengan_pohon: = true
@export var kawasan: = []

const SETENGAH: = 141.0
var _pusat: = {}
var _dekat: = {}
var _jauh: = {}
var _pohon: = {}
var _kunci: = {}
var _antre: = {}
var _data_pohon: = {}
var _mesh_pohon: = {}
var _t: = 0.0
var _rd: = 170.0

func _ready() -> void :
	if dengan_terrain:
		var dasar: Node3D = load(DIR + "paradise_dasar.glb").instantiate()
		add_child(dasar)
		_pasang_shader_terrain(dasar)
		ke_gamma(dasar)
	_buat_laut()
	var f: = FileAccess.open(DIR + "potongan/info.json", FileAccess.READ)
	if f:
		var info: Dictionary = JSON.parse_string(f.get_as_text())
		for n in info:
			_pusat[n] = Vector2(float(info[n][0]), float(info[n][1]))
	else:
		for k in kawasan:
			var path: String = DIR + "kawasan/" + k + ".glb"
			if ResourceLoader.exists(path):
				var kw: Node = load(path).instantiate()
				add_child(kw)
				ke_gamma(kw)
	if dengan_pohon:
		var fp: = FileAccess.open(DIR + "vegetasi/pohon.json", FileAccess.READ)
		if fp:
			_data_pohon = JSON.parse_string(fp.get_as_text())
			for n in _data_pohon:
				if not _pusat.has(n):
					var c: PackedStringArray = str(n).split("_")
					_pusat[n] = Vector2( - (int(c[1]) + 0.5) * 200.0, (int(c[2]) + 0.5) * 200.0)
			_siapkan_mesh_pohon()


func muat_sekitar(pos: Vector3, r: = 150.0, kunci: = false) -> void :
	for n in _pusat:
		if _jarak(n, pos) < r:
			if kunci:
				_kunci[n] = true
			if not _dekat.has(n) and ResourceLoader.exists(_path(n, "potongan")):
				_pasang(n, "potongan", load(_path(n, "potongan")))

func _path(n: String, jenis: String) -> String:
	return DIR + jenis + "/" + n + ".glb"

func _jarak(n: String, pos: Vector3) -> float:
	return maxf(0.0, (_pusat[n] as Vector2).distance_to(Vector2(pos.x, pos.z)) - SETENGAH)

func _pasang(n: String, jenis: String, ps: PackedScene) -> void :
	var node: Node3D = ps.instantiate()
	ke_gamma(node)
	add_child(node)
	if jenis == "potongan":
		_buang_lod_jauh(node)
		_batas_tampil(node)
		_dekat[n] = node
		if _jauh.has(n):
			_jauh[n].visible = false
	else:
		_jauh[n] = node
		node.visible = not _dekat.has(n)
		for gi in node.find_children("*", "GeometryInstance3D", true, false):
			gi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF







const BATAS_TAMPIL: = [[1.5, 45.0], [4.0, 110.0], [12.0, 260.0]]
func _batas_tampil(akar: Node) -> void :
	for g in akar.find_children("*", "GeometryInstance3D", true, false):
		var gi: = g as GeometryInstance3D
		if not (gi is VisualInstance3D):
			continue
		var ab: = (gi as VisualInstance3D).get_aabb()
		var sk: = gi.global_basis.get_scale()
		var besar: = maxf(ab.size.x * sk.x, maxf(ab.size.y * sk.y, ab.size.z * sk.z))
		for b in BATAS_TAMPIL:
			if besar < b[0]:
				gi.visibility_range_end = b[1]
				gi.visibility_range_end_margin = 4.0
				if b[0] <= 1.5:
					gi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				break




static var _re_lod: RegEx
func _buang_lod_jauh(akar: Node) -> void :
	if OS.get_environment("SIGMA_LOD") == "1":
		return
	if _re_lod == null:
		_re_lod = RegEx.create_from_string("(?i)^LOD[1-9](_sb\\d*)?$")
	var lod: = []
	var detail: = []
	for mi: MeshInstance3D in akar.find_children("*", "MeshInstance3D", true, false):
		var ab: AABB = mi.global_transform * mi.get_aabb()
		if _re_lod.search(str(mi.name)):
			lod.append([mi, ab])
		else:
			detail.append(ab)
	for it in lod:
		var a: AABB = it[1]
		var batas: = a.get_volume() * 0.2
		for d: AABB in detail:
			if d.intersects(a) and d.get_volume() > batas:
				(it[0] as Node).queue_free()
				break

func _buang(n: String, jenis: String) -> void :
	var d: Dictionary = _dekat if jenis == "potongan" else _jauh
	if d.has(n):
		d[n].queue_free()
		d.erase(n)
		if jenis == "potongan" and _jauh.has(n):
			_jauh[n].visible = true

func _process(delta: float) -> void :

	for path in _antre.keys():
		var st: = ResourceLoader.load_threaded_get_status(path)
		if st == ResourceLoader.THREAD_LOAD_LOADED:
			var it: Array = _antre[path]
			_antre.erase(path)
			var ps: = ResourceLoader.load_threaded_get(path) as PackedScene
			var ingin: = fokus != null and is_instance_valid(fokus) and _jarak(it[0], fokus.global_position) < (_rd if it[1] == "potongan" else radius_jauh) + 60.0
			var sudah: bool = (_dekat if it[1] == "potongan" else _jauh).has(it[0])
			if ps and (ingin or _kunci.has(it[0])) and not sudah:
				_pasang(it[0], it[1], ps)
			break
		elif st != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			_antre.erase(path)
	_t -= delta
	if _t > 0.0 or fokus == null or not is_instance_valid(fokus):
		return
	_t = 0.4
	var pos: = fokus.global_position

	var rd: = radius_dekat + clampf(pos.y - 60.0, 0.0, 200.0) * 0.4
	_rd = rd
	for n in _pusat:
		var d: = _jarak(n, pos)
		_atur(n, "potongan", d < rd, d > rd + 100.0)
		_atur(n, "jauh", d < radius_jauh, d > radius_jauh + 150.0)
		if dengan_pohon and _data_pohon.has(n):
			if d < JARAK_POHON and not _pohon.has(n):
				_tanam(n)
			elif d > JARAK_POHON + 150.0 and _pohon.has(n):
				_pohon[n].queue_free()
				_pohon.erase(n)

func _atur(n: String, jenis: String, perlu: bool, buang: bool) -> void :
	var d: Dictionary = _dekat if jenis == "potongan" else _jauh
	if perlu and not d.has(n):
		var path: = _path(n, jenis)
		if not _antre.has(path) and ResourceLoader.exists(path):
			ResourceLoader.load_threaded_request(path)
			_antre[path] = [n, jenis]
	elif buang and d.has(n) and not _kunci.has(n):
		_buang(n, jenis)






const JENIS_POHON: = [["Greentree_A_LOD2", "Greentree_A_LOD3", 0.42], ["Tree_cypress_LOD2", "Tree_cypress_LOD3", 0.45], 
	["Tree_Coco_Grounp_01_LOD2", "", 0.36], ["Bushcover_LOD2", "", 1.0]]
const JARAK_POHON_DETAIL: = 90.0
const JARAK_POHON: = 450.0

func _siapkan_mesh_pohon() -> void :
	if not ResourceLoader.exists(DIR + "vegetasi/vegetasi.glb"):
		return
	var v: Node3D = load(DIR + "vegetasi/vegetasi.glb").instantiate()
	for mi in v.find_children("*", "MeshInstance3D", true, false):
		var m: Mesh = mi.mesh
		for i in m.get_surface_count():
			var mat: = m.surface_get_material(i)
			if mat is BaseMaterial3D:
				mat = mat.duplicate()
				mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
				mat.alpha_scissor_threshold = 0.4
				mat.cull_mode = BaseMaterial3D.CULL_DISABLED
				var g: = _gamma_dari(mat)
				m.surface_set_material(i, g if g else mat)
		_mesh_pohon[str(mi.name)] = m
	v.free()

func _tanam(n: String) -> void :
	var akar: = Node3D.new()
	akar.name = "Pohon_" + n
	add_child(akar)
	_pohon[n] = akar
	var data: Array = _data_pohon[n]
	var ruang: = get_world_3d().direct_space_state
	var kelompok: = {}
	for i in range(0, data.size(), 5):
		var x: float = data[i]
		var z: float = data[i + 1]
		var q: = PhysicsRayQueryParameters3D.create(Vector3(x, 300, z), Vector3(x, -10, z))
		var h: = ruang.intersect_ray(q)
		if not h or h.position.y < -1.5 or h.normal.y < 0.6:
			continue
		var j: = int(data[i + 2])
		var s: float = data[i + 3] * float(JENIS_POHON[j][2])
		var t: = Transform3D(Basis(Vector3.UP, data[i + 4]).scaled(Vector3.ONE * s), h.position - Vector3(0, 0.15, 0))
		if not kelompok.has(j):
			kelompok[j] = []
		kelompok[j].append(t)
	for j in kelompok:
		var info: Array = JENIS_POHON[j]
		_multimesh(akar, info[0], kelompok[j], 0.0, JARAK_POHON_DETAIL if info[1] != "" else 220.0)
		if info[1] != "":
			_multimesh(akar, info[1], kelompok[j], JARAK_POHON_DETAIL - 10.0, JARAK_POHON + 150.0)

func _multimesh(akar: Node3D, nama: String, ts: Array, mulai: float, akhir: float) -> void :
	if not _mesh_pohon.has(nama):
		return
	var mm: = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _mesh_pohon[nama]
	mm.instance_count = ts.size()
	for i in ts.size():
		mm.set_instance_transform(i, ts[i])
	var mmi: = MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.visibility_range_begin = mulai
	mmi.visibility_range_end = akhir
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if mulai == 0.0 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	akar.add_child(mmi)

func _pasang_shader_terrain(root: Node) -> void :
	var sh: Shader = load(DIR + "terrain/terrain_splat.gdshader")
	var t: = DIR + "terrain/"
	for mi in root.find_children("Main_Large_Terrain*", "MeshInstance3D", true, false):
		var m: = ShaderMaterial.new()
		m.shader = sh
		m.set_shader_parameter("light_map", load(t + "AllTerrain_Lightmap.png"))
		if mi.name.begins_with("Main_Large_Terrain08"):
			m.set_shader_parameter("satu_tekstur", true)
			m.set_shader_parameter("splat1", load(t + "Terrain_Sand_04.png"))
		else:
			m.set_shader_parameter("mask_map", load(t + "AllTerrainMask.png"))
			m.set_shader_parameter("splat1", load(t + "Terrain_Ground_02_D.png"))
			m.set_shader_parameter("splat2", load(t + "Terrain_Ground_01_D.png"))
			m.set_shader_parameter("splat3", load(t + "Terrain_Mud_04.png"))
		mi.material_override = m

func _buat_laut() -> void :
	var air: = StandardMaterial3D.new()
	air.albedo_color = Color(0.13, 0.42, 0.62, 0.88)
	air.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	air.roughness = 0.15
	air.metallic_specular = 0.8
	var laut: = MeshInstance3D.new()
	var pm: = PlaneMesh.new()
	pm.size = Vector2(20000, 20000)
	laut.mesh = pm
	laut.material_override = air
	laut.position = Vector3(-550, -2.6, 100)
	laut.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(laut)
	for mi in find_children("River_Water*", "MeshInstance3D", true, false):
		mi.material_override = air


func tinggi_tanah(x: float, z: float) -> float:
	var q: = PhysicsRayQueryParameters3D.create(Vector3(x, 200, z), Vector3(x, -50, z))
	var h: = get_world_3d().direct_space_state.intersect_ray(q)
	return h.position.y if h else 0.0







static var _shader_gamma: = {}
static var _mat_gamma: = {}


static func _shader_varian(dua_sisi: bool, alfa: int) -> Shader:
	var k: = int(dua_sisi) * 3 + alfa
	if _shader_gamma.has(k):
		return _shader_gamma[k]
	var dasar: Shader = load(DIR + "peta_gamma.gdshader")
	var sh: = dasar
	if dua_sisi or alfa > 0:
		var c: = dasar.code
		if dua_sisi:
			c = c.replace("cull_back", "cull_disabled")
		if alfa == 1:
			c = c.replace("// @ALFA", "ALPHA = t.a;\n\tALPHA_SCISSOR_THRESHOLD = ambang_alpha;")
		elif alfa == 2:
			c = c.replace("// @ALFA", "ALPHA = t.a;")
		sh = Shader.new()
		sh.code = c
	_shader_gamma[k] = sh
	return sh


static func ke_gamma(akar: Node) -> void :
	if not GAMMA_ASLI:
		return
	for mi: MeshInstance3D in akar.find_children("*", "MeshInstance3D", true, false):
		if mi.material_override != null or mi.mesh == null:
			continue
		for i in mi.mesh.get_surface_count():
			var g: = _gamma_dari(mi.mesh.surface_get_material(i))
			if g:
				mi.set_surface_override_material(i, g)

static func _gamma_dari(m: Material) -> Material:
	if not GAMMA_ASLI or not (m is BaseMaterial3D):
		return null
	var b: = m as BaseMaterial3D
	var alfa: = 0
	match b.transparency:
		BaseMaterial3D.TRANSPARENCY_DISABLED:
			alfa = 0
		BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR:
			alfa = 1
		BaseMaterial3D.TRANSPARENCY_ALPHA:
			alfa = 2
		_:
			return null
	var dua: = b.cull_mode == BaseMaterial3D.CULL_DISABLED
	var tex: = b.albedo_texture
	var kunci: = "%d|%s|%d|%d|%s|%s" % [tex.get_instance_id() if tex else 0, b.albedo_color.to_html(), alfa, int(dua), str(b.uv1_scale), str(b.uv1_offset)]
	if _mat_gamma.has(kunci):
		return _mat_gamma[kunci]
	var sm: = ShaderMaterial.new()
	sm.shader = _shader_varian(dua, alfa)
	if tex:
		sm.set_shader_parameter("tekstur", tex)
	sm.set_shader_parameter("warna", b.albedo_color)
	sm.set_shader_parameter("uv_skala", b.uv1_scale)
	sm.set_shader_parameter("uv_geser", b.uv1_offset)
	sm.set_shader_parameter("ambang_alpha", b.alpha_scissor_threshold)
	_mat_gamma[kunci] = sm
	return sm
