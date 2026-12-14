extends Node3D
class_name PetaLatihan







const DIR: = "res://assets/maps/"
const PETA: = "BombMap03"
const RGBM_RANGE: = 5.0

const MINIMAP: = "res://assets/maps/BombMap03_minimap.png"
const MINI_PUSAT: = Vector2(24.0, -15.0)
const MINI_LEBAR: = 150.0

static var _shader: Shader
static var _shader_laut: Shader

var titik: = {}
var spawn_pemain: = Vector3(25.95, 13.96, -15.99)
var spawn_asli: = Vector3.ZERO

func _ready() -> void :
	name = "Dunia"
	_muat_titik()
	var m: Node3D = load(DIR + PETA + ".glb").instantiate()
	m.name = "Peta"
	add_child(m)
	var lm: = []
	for i in 4:
		var p: = DIR + "lm/%s_LM%d.png" % [PETA, i]
		lm.append(load(p) if ResourceLoader.exists(p) else null)
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		_siapkan_mesh(mi as MeshInstance3D, lm)
	_buat_lingkungan()

func _muat_titik() -> void :
	var f: = FileAccess.open(DIR + "points/" + PETA + ".json", FileAccess.READ)
	if f == null:
		return
	var d = JSON.parse_string(f.get_as_text())
	if not d is Dictionary:
		return
	for mode in (d.get("mode", {}) as Dictionary).values():
		for t in mode:
			var p: Array = t.get("pos", [0, 0, 0])
			var v: = Vector3(p[0], p[1], p[2])
			if v.length() < 0.01 or v.z > 500.0:
				continue
			var nm: String = t.get("nama", "")


			if nm == "PlayerSpawnPoint" and t.get("grup", "") == "Team_A" and spawn_asli == Vector3.ZERO:
				spawn_asli = v
			var g: String = t.get("grup", "")
			if not titik.has(g):
				titik[g] = []
			if not v in titik[g]:
				titik[g].append(v)
	if spawn_asli != Vector3.ZERO:
		spawn_pemain = spawn_asli


func titik_grup(awalan: String) -> Array:
	var out: = []
	for g in titik:
		if (g as String).begins_with(awalan):
			for v in titik[g]:
				if not v in out:
					out.append(v)
	return out

func _siapkan_mesh(mi: MeshInstance3D, lm: Array) -> void :
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var laut: = false
	var daun: = false
	for s in mi.mesh.get_surface_count():
		var asal: = mi.mesh.surface_get_material(s)
		var nm: String = asal.resource_name if asal else mi.name
		if nm == "":
			nm = mi.name
		laut = laut or "Ocean" in nm
		daun = daun or "Tree" in nm or "Bush" in nm or "Railing" in nm
		mi.set_surface_override_material(s, _material(nm, asal, lm))
	if not laut and not daun:
		var body: = StaticBody3D.new()
		body.name = "Collision"
		var c: = CollisionShape3D.new()
		c.shape = mi.mesh.create_trimesh_shape()
		body.add_child(c)
		mi.add_child(body)

func _material(nm: String, asal: Material, lm: Array) -> Material:
	var tint: = Vector3.ONE
	var idx: = -1
	for bag in nm.split("|"):
		if bag.begins_with("LM"):
			idx = int(bag.substr(2))
		elif bag.begins_with("T"):
			var c: = bag.substr(1).split(",")
			if c.size() == 3:
				tint = Vector3(float(c[0]), float(c[1]), float(c[2]))
	var tex: Texture2D = (asal as BaseMaterial3D).albedo_texture if asal is BaseMaterial3D else null
	if "Ocean" in nm:
		if _shader_laut == null:
			_shader_laut = Shader.new()
			_shader_laut.code = "\nshader_type spatial;\nrender_mode unshaded, cull_disabled;\nuniform sampler2D tex : source_color, filter_linear_mipmap, repeat_enable;\nvoid fragment() {\n\tvec2 uv = UV * 6.0 + vec2(TIME * 0.01, TIME * 0.006);\n\tvec3 t = texture(tex, uv).rgb;\n\tvec3 dalam = vec3(0.05, 0.36, 0.52), dangkal = vec3(0.18, 0.62, 0.72);\n\tALBEDO = mix(dalam, dangkal, clamp(t.g * 1.3, 0.0, 1.0)) + vec3(0.02);\n}\n"










		var mo: = ShaderMaterial.new()
		mo.shader = _shader_laut
		mo.set_shader_parameter("tex", tex)
		return mo
	if _shader == null:
		_shader = Shader.new()
		_shader.code = "\nshader_type spatial;\nrender_mode unshaded, cull_back, depth_draw_opaque;\nuniform sampler2D albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;\nuniform sampler2D lightmap : filter_linear, repeat_disable;\nuniform bool pakai_lm = false;\nuniform vec3 tint = vec3(1.0);\nuniform bool alpha_cut = false;\nuniform float rgbm_range = 5.0;\nuniform float terang = 1.0;\nuniform int mode_uji = 0;\nvoid fragment() {\n\tvec4 a = texture(albedo, UV);\n\tif (alpha_cut && a.a < 0.5) { discard; }\n\tvec3 cahaya = vec3(1.0);\n\tif (pakai_lm) {\n\t\tvec2 uv2 = UV2;\n\t\tif (mode_uji == 0) { uv2.y = 1.0 - uv2.y; }   // UV2 Unity (V terbalik)\n\t\tvec4 l = texture(lightmap, uv2);\n\t\tcahaya = pow(l.rgb * l.a * rgbm_range, vec3(2.2));    // RGBM gamma -> linear\n\t\tcahaya = max(cahaya, vec3(0.22));                      // ruangan tertutup tidak hitam pekat\n\t} else {\n\t\tcahaya = vec3(0.85);\n\t}\n\tALBEDO = a.rgb * tint * cahaya * terang;\n}\n"


























	var m: = ShaderMaterial.new()
	m.shader = _shader
	m.set_shader_parameter("albedo", tex)
	m.set_shader_parameter("tint", tint)
	m.set_shader_parameter("rgbm_range", RGBM_RANGE)
	m.set_shader_parameter("alpha_cut", "_DA" in (tex.resource_path if tex else "") or "Tree" in nm or "Railing" in nm or "Bush" in nm)
	if idx >= 0 and idx < lm.size() and lm[idx]:
		m.set_shader_parameter("pakai_lm", true)
		m.set_shader_parameter("lightmap", lm[idx])
	return m

func _buat_lingkungan() -> void :
	var env: = Environment.new()
	var sky_tex: Texture2D = load(DIR + PETA + "_sky.jpg") if ResourceLoader.exists(DIR + PETA + "_sky.jpg") else null
	if sky_tex:
		var sky: = Sky.new()
		var pm: = PanoramaSkyMaterial.new()
		pm.panorama = sky_tex
		sky.sky_material = pm
		env.background_mode = Environment.BG_SKY
		env.sky = sky
	else:
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color(0.55, 0.72, 0.9)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.64, 0.68)
	env.ambient_light_energy = 1.0
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var we: = WorldEnvironment.new()
	we.name = "Lingkungan"
	we.environment = env
	add_child(we)
	var sun: = DirectionalLight3D.new()
	sun.name = "Matahari"
	sun.rotation_degrees = Vector3(-55, 35, 0)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 30.0
	CahayaSigma.terapkan(env, sun, "kota")
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	add_child(sun)
