extends RefCounted
class_name CahayaSigma










const MATAHARI: = Color(1.0, 0.98, 0.91)
const LUT: = ["", "res://sigma_tps/lut/filter_vivid.png", "res://sigma_tps/lut/filter_ocean.png"]
static var _lut_cache: = {}


static func terapkan(env: Environment, sun: DirectionalLight3D, jenis: = "kota") -> void :
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.tonemap_exposure = 1.0
	sun.light_color = MATAHARI
	sun.light_energy = 1.0
	sun.light_specular = 0.2
	if jenis == "tunggu":
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color = Color(0.5, 0.52, 0.6)
		env.ambient_light_energy = 1.0
		sun.shadow_opacity = 0.25
		env.fog_enabled = true
		env.fog_mode = Environment.FOG_MODE_DEPTH
		env.fog_light_color = Color(0.799, 0.862, 0.877)
		env.fog_density = 0.7
		env.fog_depth_begin = 50.0
		env.fog_depth_end = 550.0
		env.fog_sky_affect = 0.0
	else:
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color = Color(0.528, 0.528, 0.528)
		env.ambient_light_energy = 1.0
		sun.shadow_opacity = 0.38

	env.set_meta("sigma_arena", true)
	sun.set_meta("sigma_arena", true)

	SigmaKarakter.atur_matahari(sun.global_basis.z if sun.is_inside_tree() else sun.basis.z, sun.light_color * sun.light_energy)
	terapkan_pengaturan(env, sun)


static func terapkan_pengaturan(env: Environment, sun: DirectionalLight3D) -> void :
	var g: = clampi(int(SesiSigma.atur("grafis", 2)), 0, 3)
	if sun:
		sun.shadow_enabled = int(SesiSigma.atur("bayangan", 1)) == 1
		sun.directional_shadow_mode = [DirectionalLight3D.SHADOW_ORTHOGONAL, DirectionalLight3D.SHADOW_ORTHOGONAL, 
			DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS, DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS][g]
		sun.shadow_blur = 1.0 if g >= 2 else 0.0
	if env == null:
		return
	var terang: = int(SesiSigma.atur("kecerahan", 0)) == 1
	var f: = clampi(int(SesiSigma.atur("filter", 0)), 0, 2)

	if int(SesiSigma.atur("resolusi_tinggi", 0)) != 1:
		f = 0
	env.adjustment_enabled = terang or f > 0
	env.adjustment_brightness = 1.12 if terang else 1.0
	env.adjustment_contrast = 1.0
	env.adjustment_saturation = 1.0
	env.adjustment_color_correction = lut(f) if f > 0 else null


static func lut(i: int) -> Texture3D:
	if _lut_cache.has(i):
		return _lut_cache[i]
	var t: Texture2D = load(LUT[i]) if i > 0 and i < LUT.size() and ResourceLoader.exists(LUT[i]) else null
	if t == null:
		return null
	var img: = t.get_image()
	if img == null:
		return null
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGB8)
	var irisan: Array[Image] = []
	for b in 32:
		irisan.append(img.get_region(Rect2i(b * 32, 0, 32, 32)))
	var t3: = ImageTexture3D.new()
	if t3.create(Image.FORMAT_RGB8, 32, 32, 32, false, irisan) != OK:
		return null
	_lut_cache[i] = t3
	return t3


static func terapkan_semua(n: Node) -> void :
	if n == null:
		return
	for s in n.find_children("*", "DirectionalLight3D", true, false):
		if s.has_meta("sigma_arena"):
			terapkan_pengaturan(null, s)
	for we in n.find_children("*", "WorldEnvironment", true, false):
		var env: Environment = (we as WorldEnvironment).environment
		if env and env.has_meta("sigma_arena"):
			terapkan_pengaturan(env, null)
