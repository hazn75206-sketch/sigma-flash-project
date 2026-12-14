class_name SigmaKarakter





static func skeleton(karakter: Node) -> Skeleton3D:
	var s := karakter.find_children("*", "Skeleton3D", true, false)
	return s[0] if s.size() > 0 else null


static func anim_player(karakter: Node) -> AnimationPlayer:
	var a := karakter.find_children("*", "AnimationPlayer", true, false)
	return a[0] if a.size() > 0 else null



static func pasang(karakter: Node, part_scene: PackedScene) -> Array[MeshInstance3D]:
	var sk := skeleton(karakter)
	var hasil: Array[MeshInstance3D] = []
	if sk == null or part_scene == null:
		return hasil
	var part := part_scene.instantiate()
	for m in part.find_children("*", "MeshInstance3D", true, false):
		var lama := sk.get_node_or_null(NodePath(m.name))
		if lama:
			lama.free()
		m.get_parent().remove_child(m)
		m.owner = null
		sk.add_child(m)
		m.skeleton = m.get_path_to(sk)
		hasil.append(m)
	part.free()
	return hasil



static func pasang_bagian(karakter: Node, part_scene: PackedScene, nama_mesh: String) -> MeshInstance3D:
	var sk := skeleton(karakter)
	if sk == null or part_scene == null:
		return null
	var part := part_scene.instantiate()
	var hasil: MeshInstance3D = null
	for m in part.find_children("*", "MeshInstance3D", true, false):
		if m.name != nama_mesh:
			continue
		var lama := sk.get_node_or_null(NodePath(m.name))
		if lama:
			lama.free()
		m.get_parent().remove_child(m)
		m.owner = null
		sk.add_child(m)
		m.skeleton = m.get_path_to(sk)
		hasil = m
		break
	part.free()
	return hasil




static func pakai_pakaian(karakter: Node, gender: String, pakaian: Dictionary, segar := false) -> void:
	var dir := "res://sigma_karakter/" + gender.to_lower() + "/outfits/" + gender + "_Outfit_"
	for b in ["Head", "Hair", "Top", "Bottom", "Shoe", "Accessory"]:
		var o := str(pakaian.get(b, "Base"))
		if o == "":
			o = "Base"
		if segar and o == "Base":
			continue
		var m: MeshInstance3D = null
		if ResourceLoader.exists(dir + o + ".glb"):
			m = pasang_bagian(karakter, load(dir + o + ".glb"), b)
		if m == null:
			if b == "Accessory":
				lepas(karakter, "Accessory")
			elif o != "Base" or not segar:
				pasang_bagian(karakter, load(dir + "Base.glb"), b)
	_kulit(karakter, gender, str(pakaian.get("Top", "Base")))
	gaya_ff(karakter, bool(karakter.get_meta("ff_musuh", false)))




const ATASAN_LAMA := ["Base", "Tshirt", "Lemon", "Musicmale"]
const WARNA_KULIT := {"Male": Color(0.7, 0.46, 0.4), "Female": Color(0.76, 0.52, 0.46)}
static var _cache_kulit := {}



static func _warna_kulit(sk: Node, gender: String) -> Color:
	var cadangan: Color = WARNA_KULIT.get(gender, Color(0.74, 0.5, 0.43))
	var kepala := sk.get_node_or_null("Head") as MeshInstance3D
	if kepala == null or kepala.mesh == null:
		return cadangan
	var m := kepala.get_active_material(0) as BaseMaterial3D
	if m == null or m.albedo_texture == null:
		return cadangan
	var t := m.albedo_texture
	var kunci := t.resource_path if t.resource_path != "" else str(t.get_instance_id())
	if _cache_kulit.has(kunci):
		return _cache_kulit[kunci]
	var img := t.get_image()
	if img == null:
		return cadangan
	if img.is_compressed():
		img.decompress()
	img.clear_mipmaps()
	img.resize(64, 64, Image.INTERPOLATE_BILINEAR)
	var r := []
	var g := []
	var b := []
	for y in 64:
		for x in 64:
			var c := img.get_pixel(x, y)
			if c.r > c.g and c.g > c.b and c.r > 0.47 and c.r - c.b > 0.1 and c.r - c.b < 0.43:
				r.append(c.r); g.append(c.g); b.append(c.b)
	var hasil := cadangan
	if r.size() > 40:
		r.sort(); g.sort(); b.sort()
		var i := r.size() / 2
		hasil = Color(r[i], g[i], b[i])
	_cache_kulit[kunci] = hasil
	return hasil

static func _kulit(karakter: Node, gender: String, atasan: String) -> void:
	var sk := skeleton(karakter)
	if sk == null:
		return
	var lama := sk.get_node_or_null("Kulit")
	if atasan in ATASAN_LAMA or atasan == "":
		if lama:
			lama.free()
		return
	if lama:
		return
	var p := "res://sigma_karakter/" + gender.to_lower() + "/outfits/" + gender + "_Outfit_" + "Tshirt.glb"
	if not ResourceLoader.exists(p):
		return
	var part := (load(p) as PackedScene).instantiate()
	for m in part.find_children("*", "MeshInstance3D", true, false):
		if m.name != "Top":
			continue
		m.get_parent().remove_child(m)
		m.owner = null
		m.name = "Kulit"
		var mat := ShaderMaterial.new()
		mat.shader = load("res://sigma_karakter/scripts/kulit.gdshader")
		mat.set_shader_parameter("warna", _warna_kulit(sk, gender))
		m.material_override = mat
		_semua_kulit.append(weakref(mat))
		_isi_matahari(mat)
		sk.add_child(m)
		m.skeleton = m.get_path_to(sk)
		break
	part.free()


static func daftar_outfit(gender: String) -> PackedStringArray:
	var out := PackedStringArray()
	var awal := gender + "_Outfit_"
	for f in DirAccess.get_files_at("res://sigma_karakter/" + gender.to_lower() + "/outfits/"):
		f = f.trim_suffix(".import").trim_suffix(".remap")
		if f.begins_with(awal) and f.ends_with(".glb"):
			var k := f.trim_prefix(awal).get_basename()
			if not out.has(k):
				out.append(k)
	return out


static func lepas(karakter: Node, nama: String) -> void:
	var sk := skeleton(karakter)
	if sk and sk.has_node(NodePath(nama)):
		sk.get_node(NodePath(nama)).queue_free()



static func muat_animasi(karakter: Node, lib_scene: PackedScene, nama_lib: String) -> AnimationLibrary:
	var ap := anim_player(karakter)
	if ap == null or lib_scene == null:
		return null
	var src := lib_scene.instantiate()
	var src_ap := anim_player(src)
	var lib: AnimationLibrary = src_ap.get_animation_library("") if src_ap else null
	src.free()
	if lib == null:
		return null
	_perbaiki_lib(lib, lib_scene.resource_path)
	if ap.has_animation_library(""):
		_perbaiki_lib(ap.get_animation_library(""), lib_scene.resource_path)
	if ap.has_animation_library(nama_lib):
		ap.remove_animation_library(nama_lib)
	ap.add_animation_library(nama_lib, lib)
	return lib




static func _perbaiki_lib(lib: AnimationLibrary, path_glb: String) -> void:
	if lib.has_meta("diperbaiki"):
		return
	lib.set_meta("diperbaiki", true)
	var dir := path_glb.get_base_dir() + "/perbaikan/"
	var d := DirAccess.open(dir)
	if d == null:
		return
	for f in d.get_files():
		f = f.trim_suffix(".remap")
		if not f.ends_with(".tres"):
			continue
		var nama := f.get_basename()
		if lib.has_animation(nama):
			var a := load(dir + f) as Animation
			if a:
				lib.add_animation(nama, a)


static func set_loop(karakter: Node, nama_anim: String, aktif := true) -> void:
	var ap := anim_player(karakter)
	if ap and ap.has_animation(nama_anim):
		ap.get_animation(nama_anim).loop_mode = Animation.LOOP_LINEAR if aktif else Animation.LOOP_NONE









const SLOT_TANGAN := "bone_Right_Weapon"
const SLOT_PUNGGUNG := "bone_Right_Spine_Weapon"
const SLOT_PUNGGUNG_2 := "bone_Left_Spine_Weapon"



static func pegang(karakter: Node, senjata_scene: PackedScene, slot := SLOT_TANGAN) -> Node3D:
	var sk := skeleton(karakter)
	if sk == null:
		return null
	var nama_slot := "Slot_" + slot
	var ba: BoneAttachment3D = sk.get_node_or_null(NodePath(nama_slot))
	if ba == null:
		ba = BoneAttachment3D.new()
		ba.name = nama_slot
		ba.bone_name = slot
		sk.add_child(ba)
	for c in ba.get_children():
		c.queue_free()
	if senjata_scene == null:
		return null
	var w: Node3D = senjata_scene.instantiate()
	ba.add_child(w)
	return w


static func lepas_senjata(karakter: Node, slot := SLOT_TANGAN) -> void:
	pegang(karakter, null, slot)




static func ujung_laras(senjata: Node) -> Node3D:
	if senjata == null:
		return null
	var s: Node3D = senjata.find_child("MuzzleFlashSocket", true, false)
	if s:
		return s
	var mi: MeshInstance3D = senjata.find_child("*", true, false) as MeshInstance3D
	if mi == null:
		for c in senjata.find_children("*", "MeshInstance3D", true, false):
			mi = c
			break
	if mi == null or mi.mesh == null:
		return null
	var b := mi.get_aabb()
	s = Node3D.new()
	s.name = "MuzzleFlashSocket"
	s.position = Vector3(b.end.x + 0.01, b.get_center().y + b.size.y * 0.2, b.get_center().z)
	s.rotation_degrees = Vector3(0, 90, 0)
	mi.add_child(s)
	return s


static func idle_untuk(jenis: String, nama_senjata := "") -> String:
	match jenis:
		"primary":
			return "Shotgun_Idle" if nama_senjata in ["M1014", "SPAS12", "MAG7", "M1887"] else "Rifle_Idle"
		"secondary":
			return "Handgun_Idle"
		_:
			return "Fist_Idle"






const FF_GARIS_MUSUH := Color(1.0, 0.0, 0.22, 0.68)
static var _cache_ff := {}
static var _garis: ShaderMaterial

static func _bahan_garis() -> ShaderMaterial:
	if _garis == null:
		var sh := Shader.new()
		sh.code = "shader_type spatial;\nrender_mode unshaded, cull_front, depth_draw_opaque, blend_mix;\nuniform vec4 warna : source_color = vec4(1.0, 0.0, 0.22, 0.68);\nuniform float tebal = 0.007;\nvoid vertex() { VERTEX += NORMAL * tebal; }\nvoid fragment() { ALBEDO = warna.rgb; ALPHA = warna.a; }\n"






		_garis = ShaderMaterial.new()
		_garis.shader = sh
		_garis.set_shader_parameter("warna", FF_GARIS_MUSUH)
	return _garis





const AMBIENT_BAJU := Vector4(0.784, 0.784, 0.784, 0.851)
const AMBIENT_RAMBUT := Vector4(0.784, 0.784, 0.784, 0.5)
static var _shader_avatar := {}
static var _arah_matahari := Vector3(0.4, 0.7, 0.6)


const CAHAYA_AVATAR := Color(0.78 * 0.65, 0.729 * 0.65, 0.667 * 0.65)
static var _warna_matahari := CAHAYA_AVATAR



static func atur_matahari(arah: Vector3, _warna := Color.WHITE) -> void:
	if arah.length() < 0.01:
		return
	_arah_matahari = arah.normalized()
	_warna_matahari = CAHAYA_AVATAR
	for m in _cache_ff.values():
		_isi_matahari(m)
	var hidup := []
	for w in _semua_kulit:
		var m = (w as WeakRef).get_ref()
		if m:
			_isi_matahari(m)
			hidup.append(w)
	_semua_kulit = hidup

static func _isi_matahari(m: Material) -> void:
	if m is ShaderMaterial:
		(m as ShaderMaterial).set_shader_parameter("arah_matahari", _arah_matahari)
		(m as ShaderMaterial).set_shader_parameter("warna_matahari", Vector3(_warna_matahari.r, _warna_matahari.g, _warna_matahari.b))


static func _shader_varian(alfa: int) -> Shader:
	if _shader_avatar.has(alfa):
		return _shader_avatar[alfa]
	var dasar: Shader = load("res://sigma_karakter/scripts/avatar_gamma.gdshader")
	var sh := dasar
	if alfa > 0:
		sh = Shader.new()
		sh.code = dasar.code.replace("// @ALFA", "ALPHA = t.a;\n\tALPHA_SCISSOR_THRESHOLD = ambang_alpha;" if alfa == 1 else "ALPHA = t.a;")
	_shader_avatar[alfa] = sh
	return sh

static var _semua_kulit := []

static func _di_senjata(n: Node, sk: Node) -> bool:
	var p := n.get_parent()
	while p and p != sk:
		if p is BoneAttachment3D:
			return true
		p = p.get_parent()
	return false

static func gaya_ff(karakter: Node, musuh := false) -> void:
	karakter.set_meta("ff_musuh", musuh)
	var sk := skeleton(karakter)
	if sk == null:
		return
	for m in sk.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if mi.mesh == null or _di_senjata(mi, sk):
			continue
		if mi.material_override != null:

			_isi_matahari(mi.material_override)
			continue
		var rambut := str(mi.name).contains("Hair")
		for i in mi.mesh.get_surface_count():
			var asal: Material = mi.get_surface_override_material(i)
			if asal == null:
				asal = mi.mesh.surface_get_material(i)
			if asal and asal.has_meta("ff_asal"):
				asal = asal.get_meta("ff_asal")
			if not asal is BaseMaterial3D or (asal as BaseMaterial3D).albedo_texture == null:
				continue
			var kunci := "%d_%s_%s" % [asal.get_instance_id(), musuh, rambut]
			if not _cache_ff.has(kunci):
				var a := asal as BaseMaterial3D
				var alfa := 0
				if a.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR:
					alfa = 1
				elif a.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
					alfa = 2
				var b := ShaderMaterial.new()
				b.shader = _shader_varian(alfa)
				if a.albedo_texture:
					b.set_shader_parameter("tekstur", a.albedo_texture)
				b.set_shader_parameter("warna", a.albedo_color)
				b.set_shader_parameter("ambient_karakter", AMBIENT_RAMBUT if rambut else AMBIENT_BAJU)
				b.set_shader_parameter("ambang_alpha", a.alpha_scissor_threshold)
				_isi_matahari(b)
				if musuh:
					b.next_pass = _bahan_garis()
				b.set_meta("ff_asal", a)
				_cache_ff[kunci] = b
			mi.set_surface_override_material(i, _cache_ff[kunci])






static var _shader_hantu: Shader
const WARNA_HANTU := Color(0.0, 1.0, 0.99)

static func _buat_shader_hantu() -> Shader:
	if _shader_hantu:
		return _shader_hantu
	_shader_hantu = Shader.new()
	_shader_hantu.code = "\nshader_type spatial;\nrender_mode unshaded, blend_add, cull_back, depth_draw_never, shadows_disabled;\nuniform vec3 tint : source_color = vec3(0.0, 1.0, 0.99);\nuniform float terang = 1.0;          // 0..1 muncul\nuniform float larut = 0.0;           // 0 = utuh, 1 = hilang (dari atas ke bawah)\nuniform float y_bawah = 0.0;\nuniform float y_atas = 1.8;\nvarying vec3 wp;\nvarying vec3 wn;\nfloat acak(vec3 p) { return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453); }\nvoid vertex() {\n\twp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;\n\twn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);\n}\nvoid fragment() {\n\tfloat h = clamp((wp.y - y_bawah) / max(y_atas - y_bawah, 0.01), 0.0, 1.0);\n\t// serpihan kotak: tiap sel 7 cm punya ambang acak sendiri -> larut terpotong-potong (bukan garis rata)\n\tfloat sel = acak(floor(wp * 14.0));\n\tfloat batas = 1.0 - larut * 1.35 + sel * 0.35;\n\tif (h > batas) { discard; }\n\tfloat tepi = 1.0 - smoothstep(0.0, 0.08, batas - h);\n\t// pola titik kotak bergulir ke atas (lapisan 1 asli)\n\tvec2 g = vec2(wp.x + wp.z, wp.y - TIME * 0.35) * 22.0;\n\tvec2 f = abs(fract(g) - 0.5);\n\tfloat titik = step(max(f.x, f.y), 0.3);\n\tfloat fres = 0.2 + pow(1.0 - abs(dot(normalize(wn), normalize(-VIEW * mat3(INV_VIEW_MATRIX)))), 0.5) * 0.8;\n\tvec3 c = tint * (0.35 + 0.65 * titik) * fres * 1.4 + vec3(0.7, 1.0, 1.0) * tepi * 1.5;\n\tALBEDO = c * terang;\n}\n"






























	return _shader_hantu



static func efek_hantu(model: Node3D, tunggu := 0.55, lama := 1.1) -> void:
	if model == null or not model.is_inside_tree():
		return
	var tree := model.get_tree()
	var mat := ShaderMaterial.new()
	mat.shader = _buat_shader_hantu()
	mat.set_shader_parameter("terang", 0.0)
	model.set_meta("hantu", mat)
	tree.create_timer(tunggu).timeout.connect(func():
		if not is_instance_valid(model) or model.get_meta("hantu", null) != mat:
			return
		var aabb := AABB()
		var ada := false
		for mi in model.find_children("*", "MeshInstance3D", true, false):
			var m := mi as MeshInstance3D
			if not m.visible:
				continue
			if not m.has_meta("mo_asli"):
				m.set_meta("mo_asli", m.material_override)
			m.material_override = mat
			var b: AABB = m.global_transform * m.get_aabb()
			aabb = b if not ada else aabb.merge(b)
			ada = true
		var y0 := model.global_position.y
		mat.set_shader_parameter("y_bawah", y0)
		mat.set_shader_parameter("y_atas", y0 + 1.0 * 1.8 if not ada else maxf(aabb.end.y, y0 + 0.3))
		var tw := model.create_tween()
		tw.tween_method(func(v: float): mat.set_shader_parameter("terang", v), 0.0, 1.0, 0.15)
		tw.tween_interval(0.25)
		tw.tween_callback(func():
			if is_instance_valid(model):
				PrajuritTPS.efek_mati(model.get_parent(), model.global_position + Vector3(0, 0.5, 0)))
		tw.tween_method(func(v: float): mat.set_shader_parameter("larut", v), 0.0, 1.0, lama)
		tw.tween_callback(func():
			if is_instance_valid(model) and model.get_meta("hantu", null) == mat:
				model.visible = false))


static func pulihkan_hantu(model: Node3D) -> void:
	if model == null:
		return
	if model.has_meta("hantu"):
		model.remove_meta("hantu")
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		if mi.has_meta("mo_asli"):
			mi.material_override = mi.get_meta("mo_asli")
			mi.remove_meta("mo_asli")
	model.visible = true
