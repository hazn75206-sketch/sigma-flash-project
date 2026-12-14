extends Node3D
signal kill_pemain(korban: String, kepala: bool, beruntun: int, tangan: bool)
var _t_beruntun: = -99.0
var _beruntun: = 0






@export_enum("Male", "Female") var gender: = "Male"
@export var outfit: = ""
@export var pakaian: = {}

@export var senjata_utama: = ""
@export var senjata_kedua: = ""
const RAK: = ["primary/SCAR", "primary/AK47", "primary/M4A1", "primary/UMP45", "primary/MP40", 
	"primary/M1014", "primary/M1887", "primary/SVD", "primary/AWM", "secondary/USP45", "secondary/Eagle"]

const RAK_MELEE: = ["melee/Katana", "melee/Machete", "melee/Sickle", "melee/Pan", "melee/Baseballbat"]
var _silang: Control
@export var tampilkan_kontrol_sentuh: = true

@export var pakai_peta_asli: = true
var _peta: PetaLatihan
var peta_mini: = {}
var _pusat_zep: = Vector3.ZERO

var pemain: PemainTPS
var kontrol: KontrolSentuh
var _label_amunisi: Label
var _label_senjata: Label
var _label_skor: Label
var _label_fps: Label
var _hitmarker: Control
var _skor: = 0

func _ready() -> void :
	if PrajuritTPS._S:
		PrajuritTPS._S.musik("BGM_Ingame_Training")
	var asli: = pakai_peta_asli and ResourceLoader.exists(PetaLatihan.DIR + PetaLatihan.PETA + ".glb")
	if asli:
		for n in ["Dunia", "Target", "TargetRange", "Kendaraan"]:
			if has_node(n):
				get_node(n).free()
		_peta = PetaLatihan.new()
		add_child(_peta)
		peta_mini = {"tex": PetaLatihan.MINIMAP, "pusat": PetaLatihan.MINI_PUSAT, "lebar": PetaLatihan.MINI_LEBAR, "v0": 0.5, "zoom": 55.0}
	else:
		if not has_node("Dunia"):
			_buat_dunia()
		if not has_node("Target"):
			_buat_target()
		_pastikan_rak_melee()
		_pastikan_kendaraan()
		_pastikan_target_range()
	pemain = PemainTPS.new()
	pemain.gender = gender
	pemain.outfit = outfit
	pemain.pakaian = pakaian
	pemain.senjata_utama = senjata_utama
	pemain.senjata_kedua = senjata_kedua
	pemain.position = (_peta.spawn_pemain + Vector3(0, 0.15, 0)) if asli else Vector3(0, 0.1, 4)
	pemain.gloo_tak_terbatas = true
	add_child(pemain)
	_buat_hud()
	if tampilkan_kontrol_sentuh:
		kontrol = KontrolSentuh.new()
		add_child(kontrol)
		pemain.set_kontrol(kontrol)
	pemain.amunisi_berubah.connect(_on_amunisi)
	pemain.kena_target.connect(_on_kena)
	_on_amunisi(pemain.isi[pemain.slot], pemain.kapasitas[pemain.slot], pemain.nama_senjata())
	if asli:
		_isi_peta_asli()





func _lantai(p: Vector3, atas: = 0.6, bawah: = 6.0) -> Variant:
	var q: = PhysicsRayQueryParameters3D.create(p + Vector3.UP * atas, p - Vector3.UP * bawah)
	var h: = get_world_3d().direct_space_state.intersect_ray(q)
	return h.position if h else null

func _bebas(a: Vector3, b: Vector3) -> bool:
	var q: = PhysicsRayQueryParameters3D.create(a, b)
	if pemain:
		q.exclude = [pemain.get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func _jalur(asal: Vector3, arah: Vector3, maks: = 14.0) -> Array:
	var out: = []
	var y0: = asal.y
	var d: = 0.5
	var lalu: = asal
	while d <= maks:
		var c: = asal + arah * d
		var l = _lantai(Vector3(c.x, y0, c.z), 1.2, 1.2)
		if l == null or absf((l as Vector3).y - y0) > 0.35:
			break
		if not _bebas(lalu + Vector3.UP * 0.8, (l as Vector3) + Vector3.UP * 0.8):
			break
		out.append(l)
		lalu = l
		d += 0.5
	return out

func _isi_peta_asli() -> void :
	await get_tree().physics_frame
	await get_tree().physics_frame
	if not is_inside_tree():
		return
	var sp: = _peta.spawn_pemain
	var lsp = _lantai(sp)
	if lsp:
		sp = lsp
		pemain.global_position = sp + Vector3(0, 0.1, 0)
	var w: = Node3D.new()
	w.name = "Target"
	add_child(w)

	var semua: Array = RAK + RAK_MELEE
	var terbaik: = []
	var arah_rak: = Vector3.RIGHT
	for i in 16:
		var a: = Vector3(cos(i * TAU / 16.0), 0, sin(i * TAU / 16.0))
		var j: = _jalur(sp, a)
		if j.size() > terbaik.size():
			terbaik = j
			arah_rak = a
	var samping: = arah_rak.cross(Vector3.UP).normalized()
	var baris: = 0
	var kol: = 0
	for n in semua:
		var p: Vector3 = sp + arah_rak * (1.6 + kol * 1.05) + samping * (1.3 + baris * 1.2)
		var l = _lantai(p, 1.0, 1.5)
		if l == null or absf((l as Vector3).y - sp.y) > 0.4 or kol * 1.05 + 1.6 > terbaik.size() * 0.5:
			baris += 1
			kol = 0
			p = sp + arah_rak * 1.6 + samping * (1.3 + baris * 1.2)
			l = _lantai(p, 1.0, 1.5)
		var r: = LootTPS.new()
		r.isi = n
		r.rak = true
		r.name = "Rak_" + (n as String).get_file()
		r.position = (l if l != null else p)
		w.add_child(r)
		kol += 1


	var rb0: = _peta.titik_grup("RangeBotSpawnPoints")
	var pusat0: = Vector3.ZERO
	for v in rb0:
		pusat0 += v
	pusat0 = pusat0 / maxf(rb0.size(), 1)
	var lp = _lantai(pusat0)
	var y_lap: float = (lp as Vector3).y if lp != null else pusat0.y
	var ke0: = Vector3(pusat0.x - sp.x, 0, pusat0.z - sp.z).normalized()
	var sisi0: = ke0.cross(Vector3.UP).normalized()
	var bonek: = 0
	for r in [0.0, 3.5, 7.0, -3.5]:
		for c in [-6.0, -3.0, 0.0, 3.0, 6.0]:
			if bonek >= 12:
				break
			var p: Vector3 = pusat0 + ke0 * r + sisi0 * (c + (1.5 if int(r) % 2 != 0 else 0.0))
			var l = _lantai(Vector3(p.x, y_lap, p.z), 1.0, 1.5)
			if l == null or absf((l as Vector3).y - y_lap) > 0.4:
				continue
			if not _bebas((l as Vector3) + Vector3.UP * 1.2, sp + Vector3.UP * 1.4):
				continue
			var t: = TargetLatihan.new()
			t.gender = "Male" if bonek % 2 == 0 else "Female"
			t.outfit = ["", "Lemon", "Tshirt"][bonek % 3]
			t.bergerak = false
			t.position = l
			t.name = "Sasaran"
			w.add_child(t, true)
			t.look_at(Vector3(sp.x, t.global_position.y, sp.z), Vector3.UP, true)
			bonek += 1

	var pusat: = Vector3.ZERO
	var rb: = _peta.titik_grup("RangeBotSpawnPoints")
	for v in rb:
		pusat += v
	if rb.size():
		pusat /= rb.size()
		var ke: = Vector3(pusat.x - sp.x, 0, pusat.z - sp.z).normalized()
		var sisi: = ke.cross(Vector3.UP).normalized()
		var tr: = Node3D.new()
		tr.name = "TargetRange"
		add_child(tr)
		for k in 7:
			var jauh: = 4.0 + (k % 3) * 3.0
			var p: Vector3 = pusat + ke * jauh + sisi * ((k - 3) * 1.6)
			var l = _lantai(Vector3(p.x, pusat.y, p.z), 1.5, 2.0)
			if l == null or not _bebas((l as Vector3) + Vector3.UP * 1.0, pusat + Vector3.UP * 1.0):
				continue
			var st: = SasaranTembak.new()
			st.model = "A"
			st.bergerak = false
			st.lebar_rel = 1.5
			st.position = l
			st.name = "SasaranTembak"
			tr.add_child(st, true)
			st.look_at(Vector3(sp.x, st.global_position.y, sp.z), Vector3.UP, true)

	var kd: = Node3D.new()
	kd.name = "Kendaraan"
	add_child(kd)
	var dasar: Vector3 = _peta.titik_grup("GameZoneInfo")[0] if _peta.titik_grup("GameZoneInfo").size() else sp + Vector3(-15, 0, 0)
	var x: = 0
	for i in KendaraanTPS.JENIS.size():
		var l = null
		while x < 90 and l == null:
			var c: = dasar + Vector3(-6.0 - x * 0.5, 0, 4.0)
			var h = _lantai(Vector3(c.x, dasar.y + 20.0, c.z), 0.5, 40.0)
			x += 1

			if h != null and (h as Vector3).y < dasar.y - 4.0 and _bebas((h as Vector3) + Vector3.UP * 1.0, (h as Vector3) + Vector3(-4, 1.0, 0)):
				l = h
		if l == null:
			break
		x += 9
		var k: = KendaraanTPS.new()
		k.jenis = KendaraanTPS.JENIS[i]
		k.name = k.jenis
		kd.add_child(k)
		k.global_transform = Transform3D(Basis(Vector3.UP, PI * 0.5), (l as Vector3) + Vector3.UP * (1.0 if k.jenis == "MonsterTruck" else 0.6))

	var zm: Mesh = load("res://sigma_tps/latihan/asli/Zeppelin_02_LOD01.obj")
	if zm:
		_zeppelin = MeshInstance3D.new()
		(_zeppelin as MeshInstance3D).mesh = zm
		(_zeppelin as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_zeppelin.name = "Zeppelin"
		add_child(_zeppelin)
		_pusat_zep = Vector3(sp.x + 15.0, sp.y + 45.0, sp.z - 15.0)



func _tekstur_kotak(a: Color, b: Color, n: = 8) -> ImageTexture:
	var img: = Image.create(64, 64, false, Image.FORMAT_RGB8)
	for y in 64:
		for x in 64:
			img.set_pixel(x, y, a if ((x * n / 64) + (y * n / 64)) % 2 == 0 else b)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

func _mat(warna: Color, skala: = 1.0, tex: Texture2D = null) -> StandardMaterial3D:
	var m: = StandardMaterial3D.new()
	m.albedo_color = warna
	if tex:
		m.albedo_texture = tex
		m.uv1_triplanar = true
		m.uv1_scale = Vector3.ONE * skala
	m.roughness = 1.0
	m.metallic_specular = 0.2
	return m

var _wadah: Node3D

func _kotak(ukuran: Vector3, pos: Vector3, mat: Material, rot_y: = 0.0, nama: = "Kotak") -> StaticBody3D:
	var b: = StaticBody3D.new()
	b.name = nama
	var mi: = MeshInstance3D.new()
	mi.name = "Mesh"
	var bm: = BoxMesh.new()
	bm.size = ukuran
	mi.mesh = bm
	mi.material_override = mat
	b.add_child(mi)
	var c: = CollisionShape3D.new()
	c.name = "Collision"
	var s: = BoxShape3D.new()
	s.size = ukuran
	c.shape = s
	b.add_child(c)
	b.position = pos
	b.rotation.y = rot_y
	_wadah.add_child(b, true)
	return b

func _buat_dunia() -> void :
	_wadah = Node3D.new()
	_wadah.name = "Dunia"
	add_child(_wadah)
	var env: = Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky: = Sky.new()
	var sm: = ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.35, 0.55, 0.85)
	sm.sky_horizon_color = Color(0.75, 0.82, 0.9)
	sm.ground_horizon_color = Color(0.75, 0.82, 0.9)
	sky.sky_material = sm
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.65, 0.7)
	env.ambient_light_energy = 0.7
	var we: = WorldEnvironment.new()
	we.name = "Lingkungan"
	we.environment = env
	_wadah.add_child(we)
	var sun: = DirectionalLight3D.new()
	sun.name = "Matahari"
	sun.rotation_degrees = Vector3(-50, 35, 0)
	sun.shadow_enabled = true
	CahayaSigma.terapkan(env, sun, "kota")
	sun.directional_shadow_max_distance = 30.0
	_wadah.add_child(sun)


	var rumput: = _mat(Color(0.5, 0.55, 0.42), 0.3, load("res://sigma_peta/terrain/Terrain_Ground_01_D.png"))
	_kotak(Vector3(60, 0.2, 60), Vector3(0, -0.1, 0), rumput, 0.0, "Lantai")
	var peti: = _mat(Color(0.85, 0.8, 0.75), 1.6, load("res://sigma_tps/latihan/peti_kayu.png"))
	var beton: = _mat(Color(0.8, 0.8, 0.82), 0.6, load("res://sigma_tps/latihan/beton.png"))
	var bata: = _mat(Color(0.82, 0.82, 0.85), 0.5, load("res://sigma_tps/latihan/bata.png"))
	var aspal: = _mat(Color(0.55, 0.55, 0.58), 0.15, load("res://sigma_peta/tex/Seamless_asphalt_v1.png"))
	_kotak(Vector3(14, 0.04, 7), Vector3(-1.5, 0.02, 1.5), aspal, 0.0, "LantaiAspal")

	var acak: = [0.1, 0.35, 0.2, 0.45, 0.05]
	var pos_peti: = [Vector3(-2, 0.3, 0), Vector3(2.5, 0.3, -1), Vector3(-4, 0.3, -5), Vector3(4, 0.3, -6), Vector3(0, 0.3, -3.5)]
	for i in pos_peti.size():
		_kotak(Vector3(0.6, 0.6, 0.6), pos_peti[i], peti, acak[i], "Peti")
	_kotak(Vector3(0.6, 0.6, 0.6), Vector3(-2, 0.9, 0), peti, 0.3, "Peti")

	_kotak(Vector3(6, 1.2, 0.3), Vector3(-6, 0.6, -10), beton, 0.0, "Dinding")
	_kotak(Vector3(0.3, 1.2, 5), Vector3(7, 0.6, -3), beton, 0.0, "Dinding")
	var tanjakan: = _kotak(Vector3(1.5, 0.15, 3), Vector3(5, 0.35, 3), beton, 0.0, "Tanjakan")
	tanjakan.rotation.x = deg_to_rad(-14)
	_kotak(Vector3(2.5, 0.75, 2.5), Vector3(5, 0.375, 5.6), beton, 0.0, "Panggung")

	for i in 4:
		var a: = i * PI * 0.5
		_kotak(Vector3(40, 1.5, 0.3), Vector3(sin(a) * 20, 0.75, cos(a) * 20), bata, a, "Pagar")

func _buat_target() -> void :
	var daftar: = [
		[Vector3(-3, 0, -8), "Female", "", false], 
		[Vector3(0, 0, -10), "Male", "Lemon", false], 
		[Vector3(3, 0, -12), "Female", "Tshirt", true], 
		[Vector3(-1, 0, -16), "Male", "Tshirt", true], 
		[Vector3(5, 0.75, 5.6), "Female", "Lemon", false], 
	]
	var wadah: = Node3D.new()
	wadah.name = "Target"
	add_child(wadah)

	for i in RAK.size():
		var l: = LootTPS.new()
		l.name = "Rak_" + RAK[i].get_file()
		l.isi = RAK[i]
		l.rak = true
		l.position = Vector3(-4.7 + i * 1.05, 0.0, 1.6)
		wadah.add_child(l)
	for i in RAK_MELEE.size():
		var l: = LootTPS.new()
		l.isi = RAK_MELEE[i]
		l.rak = true
		l.name = "Rak_" + RAK_MELEE[i].get_file()
		l.position = Vector3(-2.6 + i * 1.05, 0.0, 2.9)
		wadah.add_child(l)
	for d in daftar:
		var t: = TargetLatihan.new()
		t.gender = d[1]
		t.outfit = d[2]
		t.bergerak = d[3]
		t.position = d[0]
		t.name = "Sasaran"
		wadah.add_child(t, true)



func _pastikan_kendaraan() -> void :
	if has_node("Kendaraan"):
		return
	var w: = Node3D.new()
	w.name = "Kendaraan"
	add_child(w)
	for i in KendaraanTPS.JENIS.size():
		var k: = KendaraanTPS.new()
		k.jenis = KendaraanTPS.JENIS[i]
		k.name = k.jenis
		w.add_child(k)
		k.global_transform = Transform3D(Basis(Vector3.UP, PI), Vector3(-11.0 + i * 3.7, 1.0 if k.jenis == "MonsterTruck" else 0.6, 12.0))



var _zeppelin: Node3D
var _t_zep: = 0.0
func _pastikan_target_range() -> void :
	if has_node("TargetRange"):
		_zeppelin = get_node_or_null("TargetRange/Zeppelin")
		return
	var w: = Node3D.new()
	w.name = "TargetRange"
	add_child(w)

	var beton: = StandardMaterial3D.new()
	beton.albedo_texture = load("res://sigma_tps/latihan/beton.png")
	beton.uv1_triplanar = true
	beton.uv1_scale = Vector3.ONE * 0.6
	beton.roughness = 1.0
	var lantai: = MeshInstance3D.new()
	var bm: = BoxMesh.new()
	bm.size = Vector3(11, 0.04, 20)
	lantai.mesh = bm
	lantai.material_override = beton
	lantai.position = Vector3(-12.5, 0.02, -9.5)
	w.add_child(lantai)
	var garis: = MeshInstance3D.new()
	var gm: = BoxMesh.new()
	gm.size = Vector3(11, 0.05, 0.15)
	garis.mesh = gm
	var kuning: = StandardMaterial3D.new()
	kuning.albedo_color = Color(1.0, 0.8, 0.1)
	garis.material_override = kuning
	garis.position = Vector3(-12.5, 0.03, 0.0)
	w.add_child(garis)

	var daftar: = [

		[-15.5, -8.0, "A", false], [-12.5, -8.0, "A", false], [-9.5, -8.0, "A", false], 
		[-12.5, -14.0, "A", true], [-15.5, -14.0, "A", false], 
		[-15.5, -18.5, "A", false], [-12.5, -18.5, "A", true], [-9.5, -18.5, "A", false], 
	]
	for d in daftar:
		var t: = SasaranTembak.new()
		t.model = d[2]
		t.bergerak = d[3]
		t.lebar_rel = 2.5
		t.position = Vector3(d[0], 0.04, d[1])
		t.name = "SasaranTembak"
		w.add_child(t, true)

	var zm: Mesh = load("res://sigma_tps/latihan/asli/Zeppelin_02_LOD01.obj")
	if zm:
		_zeppelin = Node3D.new()
		_zeppelin.name = "Zeppelin"
		var mi: = MeshInstance3D.new()
		mi.mesh = zm
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_zeppelin.add_child(mi)
		w.add_child(_zeppelin)

func _pastikan_rak_melee() -> void :
	var wadah: = get_node_or_null("Target")
	if wadah == null:
		return
	for i in RAK_MELEE.size():
		var n: String = "Rak_" + RAK_MELEE[i].get_file()
		if wadah.has_node(n):
			continue
		var l: = LootTPS.new()
		l.isi = RAK_MELEE[i]
		l.rak = true
		l.name = n
		l.position = Vector3(-2.6 + i * 1.05, 0.0, 2.9)
		wadah.add_child(l)

	var x: = -2.6 + RAK_MELEE.size() * 1.05
	for p in RAK:
		var n: String = "Rak_" + p.get_file()
		if wadah.has_node(n):
			continue
		var l: = LootTPS.new()
		l.isi = p
		l.rak = true
		l.name = n
		l.position = Vector3(x, 0.0, 2.9)
		wadah.add_child(l)
		x += 1.05



func _buat_hud() -> void :
	var hud: = CanvasLayer.new()
	hud.layer = 5
	add_child(hud)
	var root: = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(root)

	var ch: = Control.new()
	ch.set_anchors_preset(Control.PRESET_CENTER)
	ch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(ch)
	_silang = ch
	for r in [Rect2(-12, -1, 8, 2), Rect2(4, -1, 8, 2), Rect2(-1, -12, 2, 8), Rect2(-1, 4, 2, 8), Rect2(-1, -1, 2, 2)]:
		var c: = ColorRect.new()
		c.position = r.position
		c.size = r.size
		c.color = Color(1, 1, 1, 0.9)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ch.add_child(c)
	_hitmarker = Control.new()
	_hitmarker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ch.add_child(_hitmarker)
	for i in 4:
		var c: = ColorRect.new()
		c.size = Vector2(9, 2)
		c.pivot_offset = Vector2(0, 1)
		c.position = Vector2(0, -1)
		c.rotation = PI * 0.25 + i * PI * 0.5
		c.position += Vector2.from_angle(c.rotation) * 7.0
		c.color = Color(1, 0.2, 0.2)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_hitmarker.add_child(c)
	_hitmarker.visible = false

	_label_amunisi = _label(root, 30, Control.PRESET_CENTER_BOTTOM, Vector2(0, -24))
	_label_senjata = _label(root, 16, Control.PRESET_CENTER_BOTTOM, Vector2(0, -62))
	_label_skor = _label(root, 20, Control.PRESET_CENTER_TOP, Vector2(0, 14))
	_label_fps = _label(root, 12, Control.PRESET_TOP_LEFT, Vector2(10, 8))
	_label_skor.text = "Target jatuh: 0"

func _label(root: Control, ukuran: int, preset: int, geser: Vector2) -> Label:
	var l: = Label.new()
	l.add_theme_font_size_override("font_size", ukuran)
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(l)
	l.set_anchors_and_offsets_preset(preset, Control.PRESET_MODE_MINSIZE)
	l.grow_horizontal = Control.GROW_DIRECTION_BOTH
	l.position += geser
	return l

func _on_amunisi(isi: int, kapasitas: int, nama: String) -> void :
	_label_amunisi.text = "%d / %d" % [isi, kapasitas] if kapasitas > 0 else "—"
	_label_amunisi.modulate = Color(1, 0.4, 0.4) if kapasitas > 0 and isi <= kapasitas / 4 else Color.WHITE
	_label_senjata.text = nama

func _on_kena(mati: bool) -> void :
	_hitmarker.visible = true
	_hitmarker.modulate = Color(1, 0.2, 0.2) if mati else Color.WHITE
	get_tree().create_timer(0.12).timeout.connect( func(): _hitmarker.visible = false)
	if mati:
		_skor += 1
		var now: = Time.get_ticks_msec() / 1000.0
		_beruntun = _beruntun + 1 if now - _t_beruntun < 6.0 else 1
		_t_beruntun = now
		kill_pemain.emit("Target", false, _beruntun, not pemain._bersenjata())
		_label_skor.text = "Target jatuh: %d" % _skor
		if PrajuritTPS._S:
			PrajuritTPS._S.main("SFX_UI_KillEnemy", -2.0, "Streak")

func _process(_d: float) -> void :
	if _zeppelin:
		_t_zep += _d * TAU / 140.0
		var r: = 110.0 if _peta else 75.0
		_zeppelin.position = (_pusat_zep + Vector3(cos(_t_zep) * r, 0, sin(_t_zep) * r)) if _peta else Vector3(cos(_t_zep) * r, 38.0, sin(_t_zep) * r)
		_zeppelin.rotation.y = - _t_zep + PI
	if _silang and pemain and pemain.kamera:
		_silang.visible = not pemain.kamera.scope_aktif
	_label_fps.text = "FPS %d" % Engine.get_frames_per_second()
