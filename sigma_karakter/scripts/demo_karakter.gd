extends Node3D



const ROOT: = "res://sigma_karakter/"
const SENJATA: = "res://sigma_senjata/"
const KATEGORI: = ["Locomotion", "CrouchCrawl", "Combat", "DeathHit", "VehicleParachute", "Social", "Other"]

var gender: = "Male"
var karakter: Node3D
var ui: = {}
var cam: Camera3D
var box: VBoxContainer

func _ready() -> void :
	_buat_dunia()
	_buat_ui()
	_ganti_gender(0)

func _buat_dunia() -> void :
	cam = Camera3D.new()
	cam.position = Vector3(0, 0.5, 2.0)
	cam.fov = 50
	add_child(cam)
	var sun: = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, 30, 0)
	add_child(sun)
	var we: = WorldEnvironment.new()
	var env: = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.18, 0.2, 0.24)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.6, 0.6, 0.6)
	we.environment = env
	add_child(we)

func _buat_ui() -> void :
	var layer: = CanvasLayer.new()
	add_child(layer)
	box = VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	layer.add_child(box)
	for nama in ["Gender", "Outfit", "Helm", "Rompi", "Tas", "Senjata", "Punggung", "Kategori", "Animasi"]:
		var ob: = OptionButton.new()
		ob.custom_minimum_size = Vector2(250, 38)
		ob.tooltip_text = nama
		box.add_child(ob)
		ui[nama] = ob
	ui.Gender.add_item("Male")
	ui.Gender.add_item("Female")
	ui.Gender.item_selected.connect(_ganti_gender)
	ui.Outfit.item_selected.connect( func(_i): _pasang_outfit())
	for n in ["Helm", "Rompi", "Tas"]:
		ui[n].item_selected.connect( func(_i): _pasang_equip())
	ui.Kategori.item_selected.connect( func(_i): _muat_kategori())
	ui.Animasi.item_selected.connect( func(_i): _putar())
	for k in KATEGORI:
		ui.Kategori.add_item(k)
	ui.Senjata.item_selected.connect( func(_i): _pasang_senjata())
	ui.Punggung.item_selected.connect( func(_i): _pasang_punggung())
	_isi_senjata()
	get_viewport().size_changed.connect(_atur_layout)
	_atur_layout.call_deferred()


func _atur_layout() -> void :
	var s: = get_viewport().get_visible_rect().size
	if s.y > s.x:
		box.position = Vector2(12, s.y - box.size.y - 12)
		cam.h_offset = 0.0
		cam.v_offset = -0.4
	else:
		box.position = Vector2(12, 12)
		cam.h_offset = -0.35
		cam.v_offset = 0.0

func _daftar(folder: String, awalan: String) -> PackedStringArray:
	var hasil: = PackedStringArray()
	var d: = DirAccess.open(ROOT + gender.to_lower() + "/" + folder)
	if d == null:
		return hasil
	for f in d.get_files():
		f = f.trim_suffix(".import").trim_suffix(".remap")
		if f.ends_with(".glb") and f.begins_with(awalan) and not hasil.has(f):
			hasil.append(f)
	hasil.sort()
	return hasil

func _isi(ob: OptionButton, items: PackedStringArray, kosong: = "") -> void :
	ob.clear()
	if kosong != "":
		ob.add_item(kosong)
	for it in items:
		ob.add_item(it.get_basename())

func _isi_senjata() -> void :
	ui.Senjata.add_item("(tangan kosong)")
	ui.Punggung.add_item("(punggung kosong)")
	for jenis in ["primary", "secondary", "melee", "throwable", "other"]:
		var d: = DirAccess.open(SENJATA + "held/" + jenis)
		if d == null:
			continue
		var fs: = Array(d.get_files()).map( func(f): return f.trim_suffix(".import").trim_suffix(".remap")).filter( func(f): return f.ends_with(".glb"))
		fs.sort()
		for f in fs:
			if not _ada(ui.Senjata, jenis + "/" + f.get_basename()):
				ui.Senjata.add_item(jenis + "/" + f.get_basename())
	var b: = DirAccess.open(SENJATA + "back")
	if b:
		var fs: = Array(b.get_files()).map( func(f): return f.trim_suffix(".import").trim_suffix(".remap")).filter( func(f): return f.ends_with(".glb"))
		fs.sort()
		for f in fs:
			if not _ada(ui.Punggung, f.get_basename()):
				ui.Punggung.add_item(f.get_basename())

func _ada(ob: OptionButton, teks: String) -> bool:
	for i in ob.item_count:
		if ob.get_item_text(i) == teks:
			return true
	return false

func _pasang_senjata() -> void :
	if ui.Senjata.selected <= 0:
		SigmaKarakter.lepas_senjata(karakter)
		return
	var item: String = ui.Senjata.get_item_text(ui.Senjata.selected)
	SigmaKarakter.pegang(karakter, load(SENJATA + "held/" + item + ".glb"))
	var idle: = SigmaKarakter.idle_untuk(item.get_slice("/", 0), item.get_slice("/", 1))
	if SigmaKarakter.anim_player(karakter).has_animation(idle):
		SigmaKarakter.set_loop(karakter, idle)
		SigmaKarakter.anim_player(karakter).play(idle)

func _pasang_punggung() -> void :
	if ui.Punggung.selected <= 0:
		SigmaKarakter.lepas_senjata(karakter, SigmaKarakter.SLOT_PUNGGUNG)
		return
	var f: String = ui.Punggung.get_item_text(ui.Punggung.selected) + ".glb"
	SigmaKarakter.pegang(karakter, load(SENJATA + "back/" + f), SigmaKarakter.SLOT_PUNGGUNG)

func _ganti_gender(i: int) -> void :
	gender = ui.Gender.get_item_text(i)
	if karakter:
		karakter.queue_free()
	karakter = load(ROOT + gender.to_lower() + "/" + gender + "_Character.glb").instantiate()
	add_child(karakter)
	_isi(ui.Outfit, _daftar("outfits", gender + "_Outfit_"))
	_isi(ui.Helm, _daftar("equipment", gender + "_Helmet"), "(tanpa helm)")
	_isi(ui.Rompi, _daftar("equipment", gender + "_Armor"), "(tanpa rompi)")
	var tas: = _daftar("equipment", gender + "_Backpack") + _daftar("equipment", gender + "_Parachute") + _daftar("equipment", gender + "_Legpack")
	_isi(ui.Tas, tas, "(tanpa tas)")
	ui.Kategori.select(0)
	_muat_kategori()
	if ui.has("Senjata") and ui.Senjata.item_count > 0:
		_pasang_senjata()
		_pasang_punggung()

func _pasang_outfit() -> void :
	var f: String = ui.Outfit.get_item_text(ui.Outfit.selected) + ".glb"
	SigmaKarakter.pasang(karakter, load(ROOT + gender.to_lower() + "/outfits/" + f))

func _pasang_equip() -> void :
	var sk: = SigmaKarakter.skeleton(karakter)
	for m in sk.get_children():
		if m is MeshInstance3D and not m.name in ["Head", "Hair", "Top", "Bottom", "Shoe"]:
			m.queue_free()
	for n in ["Helm", "Rompi", "Tas"]:
		var ob: OptionButton = ui[n]
		if ob.selected > 0:
			var f: String = ob.get_item_text(ob.selected) + ".glb"
			SigmaKarakter.pasang(karakter, load(ROOT + gender.to_lower() + "/equipment/" + f))

func _muat_kategori() -> void :
	var kat: String = ui.Kategori.get_item_text(ui.Kategori.selected)
	var path: = ROOT + gender.to_lower() + "/animations/" + gender + "_Anim_" + kat + ".glb"
	ui.Animasi.clear()
	if not ResourceLoader.exists(path):
		return
	var lib: = SigmaKarakter.muat_animasi(karakter, load(path), kat)
	for a in lib.get_animation_list():
		ui.Animasi.add_item(kat + "/" + a)
	if ui.Animasi.item_count > 0:
		ui.Animasi.select(0)
		_putar()

func _putar() -> void :
	var nama: String = ui.Animasi.get_item_text(ui.Animasi.selected)
	SigmaKarakter.set_loop(karakter, nama, true)
	SigmaKarakter.anim_player(karakter).play(nama)

func _process(delta: float) -> void :
	if karakter and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not box.get_global_rect().has_point(get_viewport().get_mouse_position()):
		karakter.rotate_y(Input.get_last_mouse_velocity().x * delta * 0.004)
