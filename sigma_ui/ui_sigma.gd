extends RefCounted
class_name UISigma






static var _dir := ""
static var _shader_v: Shader
static var _mat_v: ShaderMaterial


static func dir() -> String:
	if _dir == "":
		var s: Script = UISigma
		_dir = s.resource_path.get_base_dir()
		if not _dir.ends_with("/"):
			_dir += "/"
	return _dir
const NAVY := Color(0.07, 0.09, 0.2, 0.86)
const NAVY_PEKAT := Color(0.06, 0.07, 0.16, 0.96)
const BIRU := Color(0.23, 0.78, 1.0)
const KUNING := Color(1.0, 0.85, 0.25)
const HIJAU := Color(0.55, 1.0, 0.35)
const ABU := Color(0.7, 0.74, 0.85)

static var _atlas := {}

static var _S: GDScript = load("res://sigma_suara/suara_sigma.gd") if ResourceLoader.exists("res://sigma_suara/suara_sigma.gd") else null

static func suara(n: String, vol := 0.0) -> void:
	if _S:
		_S.main(n, vol)

static func musik(n: String) -> void:
	if _S:
		_S.musik(n)


static func pasang_suara_klik(tree: SceneTree) -> void:
	if tree.has_meta("klik_sigma"):
		return
	tree.set_meta("klik_sigma", true)
	tree.node_added.connect(func(n: Node):
		if n is BaseButton:
			if _S and not n.has_meta("klik"):
				n.set_meta("klik", true)
				(n as BaseButton).pressed.connect(_klik.bind(n))

			var p := n.get_parent()
			while p:
				if p is ScrollContainer:
					(n as Control).mouse_filter = Control.MOUSE_FILTER_PASS
					break
				p = p.get_parent())

static func _klik(b: BaseButton) -> void:
	var p := b.get_parent()
	while p:
		if p is HudPertandinganSigma or p is CanvasLayer and p.layer >= 10:
			return
		p = p.get_parent()
	var tutup := b.name.begins_with("Tutup")
	suara("SFX_UI_Click_Common_Close" if tutup else ("SFX_UI_Click_Common_Tab" if b.toggle_mode else "SFX_UI_Click_Common_Default"), -3.0)
static var _cache := {}
static var _tema: Theme
static var _font: FontFile

const TAMBAHAN := "res://sigma_ui/tambahan/"
static func ada(nama: String) -> bool:
	return DataAtlas.SPR.has(nama) or ResourceLoader.exists(TAMBAHAN + nama + ".png") or ResourceLoader.exists(TAMBAHAN + nama + ".jpg") or ResourceLoader.exists(TAMBAHAN + nama + ".svg")

static func _tekstur(i: int) -> Texture2D:
	if not _atlas.has(i):
		_atlas[i] = load(dir() + "atlas/" + DataAtlas.TEX[i] + ".png")
	return _atlas[i]


static func tex(nama: String) -> Texture2D:
	if _cache.has(nama):
		return _cache[nama]
	var d: Array = DataAtlas.SPR.get(nama, [])
	if d.is_empty():

		for ek in [".png", ".jpg", ".svg"]:
			var f: String = TAMBAHAN + nama + ek
			if ResourceLoader.exists(f):
				_cache[nama] = load(f)
				return _cache[nama]
		push_warning("Sprite UI tidak ada: " + nama)
		return null
	var t := AtlasTexture.new()
	t.atlas = _tekstur(d[0])
	t.region = Rect2(d[1], d[2], d[3], d[4])
	t.filter_clip = true
	_cache[nama] = t
	return t

static func ukuran(nama: String) -> Vector2:
	if not DataAtlas.SPR.has(nama):
		var t: Texture2D = tex(nama) if ada(nama) else null
		return t.get_size() if t else Vector2.ZERO
	var d: Array = DataAtlas.SPR.get(nama, [0, 0, 0, 0, 0])
	return Vector2(d[3], d[4])


static func kotak(nama: String, warna := Color.WHITE, isi := Vector4(10, 6, 10, 6)) -> StyleBoxTexture:
	var d: Array = DataAtlas.SPR.get(nama, [])
	var s := StyleBoxTexture.new()
	if d.size() < 9:
		push_warning("Sprite UI tidak ada: " + nama + " (salin ulang folder sigma_ui)")
		s.modulate_color = Color(warna, 0.0)
		s.content_margin_left = isi.x
		s.content_margin_top = isi.y
		s.content_margin_right = isi.z
		s.content_margin_bottom = isi.w
		return s
	s.texture = _tekstur(d[0])
	s.region_rect = Rect2(d[1], d[2], d[3], d[4])
	s.texture_margin_left = d[5]
	s.texture_margin_right = d[6]
	s.texture_margin_top = d[7]
	s.texture_margin_bottom = d[8]
	s.modulate_color = warna
	s.content_margin_left = isi.x
	s.content_margin_top = isi.y
	s.content_margin_right = isi.z
	s.content_margin_bottom = isi.w
	return s

static func font() -> Font:
	if _font == null:
		_font = load(dir() + "font/roboto-condensed.bold-italic.ttf")
		var cad = load(dir() + "font/GFF-Latin-Bold.ttf")
		if _font and cad:
			_font.fallbacks = [cad]
	return _font if _font else ThemeDB.fallback_font


static func tema() -> Theme:
	if _tema:
		return _tema
	_tema = Theme.new()
	_tema.default_font = font()
	_tema.default_font_size = 20
	for t in ["Label", "Button", "LineEdit", "CheckBox"]:
		_tema.set_color("font_outline_color", t, Color(0.02, 0.03, 0.1, 0.85))
		_tema.set_constant("outline_size", t, 3)
	_tema.set_color("font_color", "Button", Color.WHITE)
	_tema.set_color("font_pressed_color", "Button", Color.WHITE)
	_tema.set_color("font_hover_color", "Button", Color.WHITE)
	_tema.set_color("font_focus_color", "Button", Color.WHITE)
	_tema.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	var inp := kotak("SG_UI_Frame_Input", Color(0.12, 0.15, 0.3), Vector4(12, 6, 12, 6))
	_tema.set_stylebox("normal", "LineEdit", inp)
	_tema.set_stylebox("focus", "LineEdit", kotak("SG_UI_Frame_Input", BIRU, Vector4(12, 6, 12, 6)))
	_tema.set_stylebox("slider", "HSlider", kotak("SG_UI_White3", Color(0.2, 0.25, 0.45), Vector4(0, 4, 0, 4)))
	_tema.set_stylebox("grabber_area", "HSlider", kotak("SG_UI_White3", BIRU, Vector4(0, 4, 0, 4)))
	_tema.set_stylebox("grabber_area_highlight", "HSlider", kotak("SG_UI_White3", BIRU, Vector4(0, 4, 0, 4)))
	_tema.set_icon("grabber", "HSlider", tex("SG_Slider_Bar"))
	_tema.set_icon("grabber_highlight", "HSlider", tex("SG_Slider_Bar"))
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.3, 0.4, 0.7, 0.6)
	_tema.set_stylebox("grabber", "VScrollBar", sb)
	_tema.set_stylebox("scroll", "VScrollBar", StyleBoxEmpty.new())
	return _tema



static func label(teks: String, ukuran_font := 20, warna := Color.WHITE, garis := 3) -> Label:
	var l := Label.new()
	l.text = teks
	l.add_theme_font_size_override("font_size", ukuran_font)
	l.add_theme_color_override("font_color", warna)
	l.add_theme_constant_override("outline_size", garis)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l




const LENCANA_V := "v_badge_exclusiv"

static func material_v() -> ShaderMaterial:
	if _mat_v == null:
		_shader_v = load("res://sigma_ui/shimmer_v.gdshader")
		if _shader_v == null:
			return null
		_mat_v = ShaderMaterial.new()
		_mat_v.shader = _shader_v
	return _mat_v

static func _lencana_v(t: float) -> TextureRect:
	var v := gambar(LENCANA_V if ada(LENCANA_V) else "SG_Icon_Celebrity", Vector2(t, t))
	v.name = "LencanaV"
	v.size = Vector2(t, t)
	var mv := material_v()
	if mv:
		var inst := mv.duplicate() as ShaderMaterial
		inst.set_shader_parameter("fase_awal", randf() * 3.5)
		v.material = inst
	return v

static func pasang_v(k: Control, tinggi := 0.0) -> void:
	var lama := k.get_node_or_null("LencanaV")
	if lama:
		lama.queue_free()
	if not SesiSigma.terverifikasi():
		return
	var fs := k.get_theme_font_size("font_size") if k.has_theme_font_size_override("font_size") else 16
	var t := tinggi if tinggi > 0.0 else (fs * 1.05 if k is Label else 16.0)
	var v := _lencana_v(t)
	k.add_child(v)
	if k is Label:
		var l := k as Label
		var atur := func():
			if not is_instance_valid(v) or not is_instance_valid(l):
				return
			var w := l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			if l.clip_text:
				w = minf(w, l.size.x)
			var x0 := 0.0
			if l.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER:
				x0 = (l.size.x - w) / 2.0
			elif l.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT:
				x0 = l.size.x - w
			v.position = Vector2(x0 + w + 3.0, (l.size.y - t) / 2.0)
		l.resized.connect(atur)
		atur.call_deferred()
	else:
		var atur := func():
			if not is_instance_valid(v) or not is_instance_valid(k):
				return
			v.position = Vector2(k.size.x - t - 1.0, 1.0)
		k.resized.connect(atur)
		atur.call_deferred()

static func gambar(nama: String, ukuran_min := Vector2.ZERO, warna := Color.WHITE) -> TextureRect:
	var r := TextureRect.new()
	r.texture = tex(nama)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.custom_minimum_size = ukuran_min if ukuran_min != Vector2.ZERO else ukuran(nama)
	r.modulate = warna
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

static func panel(nama: String, warna := NAVY, isi := Vector4(12, 8, 12, 8)) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", kotak(nama, warna, isi))
	return p


static func tombol(teks: String, awalan := "SG_UI_Btn_01_Big", ukuran_min := Vector2(172, 52), ukuran_font := 22) -> Button:
	var b := Button.new()
	b.text = teks
	b.custom_minimum_size = ukuran_min
	b.add_theme_font_size_override("font_size", ukuran_font)
	var n := awalan + "_Normal"
	var p := awalan + "_Press"
	if not ada(n):
		n = awalan
		p = awalan
	var nonaktif := awalan.replace("_01_", "_0102_").replace("_02_", "_0102_") + "_Disable"
	b.add_theme_stylebox_override("normal", kotak(n, Color.WHITE, Vector4(14, 4, 14, 8)))
	b.add_theme_stylebox_override("hover", kotak(n, Color(1.08, 1.08, 1.08), Vector4(14, 4, 14, 8)))
	b.add_theme_stylebox_override("pressed", kotak(p if ada(p) else n, Color(0.9, 0.9, 0.9), Vector4(14, 6, 14, 6)))
	b.add_theme_stylebox_override("disabled", kotak(nonaktif if ada(nonaktif) else n, Color(0.6, 0.6, 0.6), Vector4(14, 4, 14, 8)))
	efek_tekan(b)
	return b


static func tombol_ikon(ikon: String, teks: String, ukuran_min := Vector2(84, 76), latar := "SG_UI_Lobby_ModeBg", ukuran_ikon := 40.0) -> Button:
	var b := Button.new()
	b.custom_minimum_size = ukuran_min
	var gaya: StyleBox
	if latar != "":
		gaya = kotak(latar, NAVY)
	else:
		gaya = StyleBoxEmpty.new()
	b.add_theme_stylebox_override("normal", gaya)
	b.add_theme_stylebox_override("hover", gaya)
	b.add_theme_stylebox_override("pressed", kotak(latar, Color(0.15, 0.3, 0.55, 0.95)) if latar != "" else gaya)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 2)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var g := gambar(ikon, Vector2(ukuran_ikon, ukuran_ikon))
	v.add_child(g)
	if teks != "":
		var l := label(teks, 14)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
	efek_tekan(b)
	return b


static func tombol_gambar(nama: String, ukuran_min := Vector2.ZERO) -> TextureButton:
	var b := TextureButton.new()
	b.texture_normal = tex(nama)
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	b.custom_minimum_size = ukuran_min if ukuran_min != Vector2.ZERO else ukuran(nama)
	efek_tekan(b)
	return b

static func efek_tekan(b: BaseButton) -> void:
	b.button_down.connect(func():
		b.pivot_offset = b.size * 0.5
		b.create_tween().tween_property(b, "scale", Vector2(0.93, 0.93), 0.06))
	b.button_up.connect(func():
		b.create_tween().tween_property(b, "scale", Vector2.ONE, 0.1))


static func bar(lebar: float, tinggi: float, warna := BIRU) -> ProgressBar:
	var p := ProgressBar.new()
	p.custom_minimum_size = Vector2(lebar, tinggi)
	p.show_percentage = false
	p.add_theme_stylebox_override("background", kotak("SG_UI_White3", Color(0, 0, 0, 0.55), Vector4.ZERO))
	p.add_theme_stylebox_override("fill", kotak("SG_UI_White3", warna, Vector4.ZERO))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p


static func latar(path: String) -> TextureRect:
	var r := TextureRect.new()
	r.texture = load(path)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r



static func jendela(judul: String, ukuran_jendela := Vector2(620, 440)) -> Dictionary:

	var tree := Engine.get_main_loop() as SceneTree
	if tree:
		ukuran_jendela = ukuran_jendela.min(tree.root.get_visible_rect().size - Vector2(24, 24))
	var akar := Control.new()
	akar.set_anchors_preset(Control.PRESET_FULL_RECT)
	var gelap := ColorRect.new()
	gelap.color = Color(0, 0, 0.03, 0.6)
	gelap.set_anchors_preset(Control.PRESET_FULL_RECT)
	akar.add_child(gelap)
	var w := PanelContainer.new()
	w.add_theme_stylebox_override("panel", kotak("SG_UI_Common_Window_Big_bg", NAVY_PEKAT, Vector4(18, 10, 18, 18)))
	w.custom_minimum_size = ukuran_jendela
	w.set_anchors_preset(Control.PRESET_CENTER)
	w.position = -ukuran_jendela * 0.5
	w.size = ukuran_jendela
	akar.add_child(w)
	akar.ready.connect(func(): TataLetak.pasang.call_deferred(akar, "jendela_" + judul), CONNECT_ONE_SHOT)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	w.add_child(v)

	var head := PanelContainer.new()
	head.add_theme_stylebox_override("panel", kotak("SG_UI_Common_Window_Title_bg", Color(0.16, 0.42, 0.85), Vector4(16, 6, 8, 6)))
	v.add_child(head)
	var hb := HBoxContainer.new()
	head.add_child(hb)
	var l := label(judul.to_upper(), 24)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hb.add_child(l)
	var tutup := Button.new()
	tutup.name = "Tutup"
	tutup.custom_minimum_size = Vector2(40, 40)
	tutup.add_theme_stylebox_override("normal", kotak("SG_UI_Common_Window_Close_Icon_bg", Color(0.9, 0.25, 0.3), Vector4.ZERO))
	tutup.add_theme_stylebox_override("hover", kotak("SG_UI_Common_Window_Close_Icon_bg", Color(1, 0.35, 0.4), Vector4.ZERO))
	tutup.add_theme_stylebox_override("pressed", kotak("SG_UI_Common_Window_Close_Icon_bg", Color(0.7, 0.2, 0.25), Vector4.ZERO))
	tutup.icon = tex("SG_Icon_settle_Close")
	tutup.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	efek_tekan(tutup)
	hb.add_child(tutup)
	var isi := VBoxContainer.new()
	isi.size_flags_vertical = Control.SIZE_EXPAND_FILL
	isi.add_theme_constant_override("separation", 10)
	v.add_child(isi)
	tutup.pressed.connect(func(): tutup_jendela(akar))

	var t_buka := Time.get_ticks_msec()
	gelap.gui_input.connect(func(e: InputEvent):
		if (e is InputEventMouseButton or e is InputEventScreenTouch) and not e.pressed and Time.get_ticks_msec() - t_buka > 400:
			tutup_jendela(akar))

	w.pivot_offset = ukuran_jendela * 0.5
	w.scale = Vector2(0.85, 0.85)
	akar.modulate.a = 0.0
	var tw := akar.create_tween().set_parallel()
	tw.tween_property(akar, "modulate:a", 1.0, 0.12)
	tw.tween_property(w, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return {"akar": akar, "isi": isi, "tutup": tutup, "judul": l, "kotak": w}

static func tutup_jendela(akar: Control) -> void:
	if not is_instance_valid(akar) or akar.has_meta("menutup"):
		return
	akar.set_meta("menutup", true)
	var tw := akar.create_tween()
	tw.tween_property(akar, "modulate:a", 0.0, 0.1)
	tw.tween_callback(akar.queue_free)


static func toast(induk: Control, teks: String, detik := 1.6) -> void:
	var p := panel("SG_UI_Frame_Common_Tips", Color(0.05, 0.06, 0.14, 0.92), Vector4(22, 10, 22, 10))
	var l := label(teks, 20)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p.add_child(l)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	induk.add_child(p)
	p.set_anchors_preset(Control.PRESET_CENTER)
	await p.get_tree().process_frame
	if not is_instance_valid(p):
		return
	p.position = (induk.size - p.size) * Vector2(0.5, 0.3)
	var tw := p.create_tween()
	tw.tween_interval(detik)
	tw.tween_property(p, "modulate:a", 0.0, 0.3)
	tw.tween_callback(p.queue_free)


static func angka(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = "." + s.right(3) + out
		s = s.left(s.length() - 3)
	return ("-" if n < 0 else "") + s + out
