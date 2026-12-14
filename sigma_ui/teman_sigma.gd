extends RefCounted
class_name TemanSigma




const DAFTAR: = [
	["RakaSniper", 8, true, "SG_Icon_Avatar_002"], ["NaylaGG", 14, true, "SG_Icon_Avatar_003"], 
	["Bimo_Pro", 7, true, "SG_Icon_Avatar_004"], ["Ucup77", 29, true, "SG_Icon_Avatar_001"], 
	["DewiTembak", 21, false, "SG_Icon_Avatar_003"], ["KopiHitam", 12, false, "SG_Icon_Avatar_002"], 
	["Jaka.ID", 5, false, "SG_Icon_Avatar_004"], ["SariBooyah", 33, false, "SG_Icon_Avatar_001"], 
]
const PETA: = ["Horn Town", "Range", "RiverTown"]
const MODE: = ["Kasual", "FO-RANK"]
const JEDA_UNDANG: = Vector2(45, 90)
const LAMA_UNDANG: = 10.0
const BLOKIR: = 300.0

const BIRU_BARIS: = Color(0.18, 0.55, 0.95)
const ABU_BARIS: = Color(0.32, 0.36, 0.5)

static var _blokir_sampai: = 0.0




static func panel(lobi) -> void :
	var ui: Control = lobi.ui
	if ui.has_node("PanelTeman"):
		_tutup_panel(ui.get_node("PanelTeman"))
		return
	var akar: = Control.new()
	akar.name = "PanelTeman"
	akar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.add_child(akar)
	var luar: = Button.new()
	luar.flat = true
	luar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	luar.pressed.connect( func(): _tutup_panel(akar))
	akar.add_child(luar)
	var p: = Panel.new()
	var gaya: = StyleBoxFlat.new()
	gaya.bg_color = Color(0.86, 0.89, 0.97, 0.96)
	gaya.corner_radius_top_left = 6
	gaya.corner_radius_bottom_left = 6
	p.add_theme_stylebox_override("panel", gaya)
	p.anchor_left = 1.0
	p.anchor_right = 1.0
	p.anchor_bottom = 1.0
	p.offset_left = -330
	p.offset_top = 70
	p.offset_bottom = -120
	akar.add_child(p)

	var tab: = HBoxContainer.new()
	tab.position = Vector2(10, 8)
	tab.add_theme_constant_override("separation", 4)
	p.add_child(tab)
	var isi: = VBoxContainer.new()
	isi.add_theme_constant_override("separation", 6)
	var gulir: = ScrollContainer.new()
	gulir.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	gulir.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	gulir.offset_left = 8
	gulir.offset_top = 82
	gulir.offset_right = -8
	gulir.offset_bottom = -8
	gulir.add_child(isi)
	p.add_child(gulir)
	var ket: = UISigma.label("", 12, Color(0.3, 0.33, 0.45), 0)
	ket.position = Vector2(14, 54)
	p.add_child(ket)
	var tampil: = func(i: int):
		for c in tab.get_children():
			c.modulate = Color.WHITE if c.get_index() == i else Color(1, 1, 1, 0.45)
		for c in isi.get_children():
			c.queue_free()
		var daftar: Array = DAFTAR if i == 0 else DAFTAR.slice(0, 4)
		ket.text = "Teman online %d / %d" % [DAFTAR.filter( func(t): return t[2]).size(), DAFTAR.size()] if i == 0 else "Pemain dari pertandingan terakhir"
		for t in daftar:
			isi.add_child(_baris(lobi, t))
	for k in [["SG_UI_Icon_Friend", 0], ["SG_UI_Icon_GameRoom", 1]]:
		var b: = Button.new()
		b.custom_minimum_size = Vector2(150, 38)
		var g: = StyleBoxFlat.new()
		g.bg_color = Color(0.22, 0.78, 0.55)
		for st in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(st, g)
		b.add_child(_ikon_tengah(k[0]))
		var n: int = k[1]
		b.pressed.connect( func(): tampil.call(n))
		tab.add_child(b)
	tampil.call(0)
	p.position.x += 340
	p.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).tween_property(p, "position:x", p.position.x - 340, 0.22)

static func _tutup_panel(akar: Control) -> void :
	var p: Control = akar.get_child(1)
	var tw: = p.create_tween().set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(p, "position:x", p.position.x + 340, 0.18)
	tw.tween_callback(akar.queue_free)

static func _ikon_tengah(nama: String) -> TextureRect:
	var g: = UISigma.gambar(nama, Vector2(26, 26))
	g.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	g.offset_left = -13
	g.offset_top = -13
	g.offset_right = 13
	g.offset_bottom = 13
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return g

static func _baris(lobi, t: Array) -> Control:
	var online: bool = t[2]
	var r: = Panel.new()
	r.custom_minimum_size = Vector2(300, 48)
	var g: = StyleBoxFlat.new()
	g.bg_color = BIRU_BARIS if online else ABU_BARIS
	r.add_theme_stylebox_override("panel", g)
	var av: = UISigma.gambar(t[3], Vector2(40, 40))
	av.position = Vector2(4, 4)
	av.size = Vector2(40, 40)
	if not online:
		av.modulate = Color(0.6, 0.6, 0.6)
	r.add_child(av)
	var n: = UISigma.label(t[0], 15, Color.WHITE, 2)
	n.position = Vector2(52, 3)
	r.add_child(n)
	var s: = UISigma.label("Online - di lobi" if online else "Offline", 12, Color(0.6, 1.0, 0.7) if online else Color(0.8, 0.8, 0.85), 0)
	s.position = Vector2(52, 25)
	r.add_child(s)
	var lv: = UISigma.label("Lv.%d" % t[1], 13, UISigma.KUNING, 2)
	lv.position = Vector2(196, 14)
	r.add_child(lv)
	var plus: = Button.new()
	plus.text = "+"
	plus.flat = true
	plus.add_theme_font_size_override("font_size", 30)
	plus.position = Vector2(250, 2)
	plus.size = Vector2(44, 44)
	plus.disabled = not online
	plus.pressed.connect( func():
		var d: = SesiSigma.d
		if int(d.jumlah_teman) >= 3:
			UISigma.toast(lobi.ui, "Regu sudah penuh (4 pemain)")
			return
		d.jumlah_teman = int(d.jumlah_teman) + 1
		SesiSigma.simpan()
		plus.disabled = true
		plus.text = "✓"
		UISigma.toast(lobi.ui, "%s bergabung ke regu (%d/4)" % [t[0], int(d.jumlah_teman) + 1]))
	r.add_child(plus)
	return r




static func mulai_undangan(lobi) -> void :
	var t: = Timer.new()
	t.one_shot = true
	lobi.add_child(t)
	var jadwal: = func(): t.start(randf_range(JEDA_UNDANG.x, JEDA_UNDANG.y))
	t.timeout.connect( func():
		if Time.get_ticks_msec() / 1000.0 >= _blokir_sampai and not lobi.ui.get_children().any( func(c): return c is HalamanSigma) and not lobi.ui.has_node("UndanganTim"):
			undangan(lobi)
		jadwal.call())
	jadwal.call()

static func undangan(lobi, dari: = []) -> void :
	var on: = DAFTAR.filter( func(x): return x[2])
	var t: Array = dari if not dari.is_empty() else on.pick_random()
	var p: = Panel.new()
	p.name = "UndanganTim"
	var g: = StyleBoxFlat.new()
	g.bg_color = Color(0.93, 0.95, 1.0)
	g.border_width_top = 30
	g.border_color = Color(0.2, 0.55, 0.95)
	p.add_theme_stylebox_override("panel", g)
	p.anchor_left = 1.0
	p.anchor_right = 1.0
	p.anchor_top = 1.0
	p.anchor_bottom = 1.0
	p.offset_left = -330
	p.offset_right = -20
	p.offset_top = -250
	p.offset_bottom = -132
	lobi.ui.add_child(p)
	var judul: = UISigma.label("TEAM INVITE", 15, Color.WHITE, 2)
	judul.position = Vector2(10, 4)
	p.add_child(judul)
	var tutup: = Button.new()
	tutup.text = "✕"
	tutup.flat = true
	tutup.add_theme_color_override("font_color", Color(1, 0.35, 0.35))
	tutup.position = Vector2(282, 0)
	tutup.size = Vector2(28, 28)
	p.add_child(tutup)
	var av: = UISigma.gambar(t[3], Vector2(30, 30))
	av.position = Vector2(10, 36)
	av.size = Vector2(30, 30)
	p.add_child(av)
	var n: = UISigma.label(t[0], 16, Color(0.1, 0.1, 0.2), 0)
	n.position = Vector2(46, 34)
	p.add_child(n)
	var mode: = "%s - %s - Skuad" % [MODE.pick_random(), PETA.pick_random()]
	var m: = UISigma.label(mode, 12, Color(0.3, 0.32, 0.45), 0)
	m.position = Vector2(46, 54)
	p.add_child(m)
	var tolak: = _tombol_warna("✕", Color(0.25, 0.65, 1.0))
	tolak.position = Vector2(60, 76)
	p.add_child(tolak)
	var terima: = _tombol_warna("✓", Color(0.3, 0.85, 0.4))
	terima.position = Vector2(170, 76)
	p.add_child(terima)
	var blok: = CheckBox.new()
	blok.text = "Blokir undangan selama 5 menit"
	blok.add_theme_font_size_override("font_size", 11)
	blok.add_theme_color_override("font_color", Color(0.3, 0.32, 0.45))
	blok.position = Vector2(6, 118)
	p.add_child(blok)
	var waktu: = ColorRect.new()
	waktu.color = Color(0.2, 0.55, 0.95)
	waktu.position = Vector2(0, 112)
	waktu.size = Vector2(310, 3)
	p.add_child(waktu)
	p.offset_bottom = -102
	var selesai: = func():
		if blok.button_pressed:
			_blokir_sampai = Time.get_ticks_msec() / 1000.0 + BLOKIR
		if is_instance_valid(p):
			p.queue_free()
	var tw: = waktu.create_tween()
	tw.tween_property(waktu, "size:x", 0.0, LAMA_UNDANG)
	tw.tween_callback(selesai)
	tutup.pressed.connect(selesai)
	tolak.pressed.connect(selesai)
	terima.pressed.connect( func():
		var d: = SesiSigma.d
		d.jumlah_teman = 3
		SesiSigma.simpan()
		UISigma.toast(lobi.ui, "Bergabung ke tim %s (%s)" % [t[0], mode], 2.5)
		selesai.call())
	UISigma.suara("SFX_UI_Common_Enter", -4.0)

static func _tombol_warna(teks: String, warna: Color) -> Button:
	var b: = Button.new()
	b.text = teks
	b.custom_minimum_size = Vector2(90, 30)
	b.size = Vector2(90, 30)
	b.add_theme_font_size_override("font_size", 18)
	var g: = StyleBoxFlat.new()
	g.bg_color = warna
	g.corner_radius_top_left = 3
	g.corner_radius_bottom_right = 3
	for st in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(st, g)
	UISigma.efek_tekan(b)
	return b
