extends Control
class_name HalamanSigma




var lobi
var judul := ""
const NAVY := Color(0.07, 0.09, 0.22, 0.9)
const TEKS_GELAP := Color(0.18, 0.2, 0.3)

func _ready() -> void:
	TataLetak.pasang.call_deferred(self, "halaman_" + str(get_script().get_global_name()).trim_suffix("Sigma"))
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for c in lobi.ui.get_children():
		if c != self and not c is HalamanSigma:
			if not c.has_meta("lobi_vis"):
				c.set_meta("lobi_vis", c.visible)
			c.visible = false
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.15)


func tutup() -> void:
	for c in lobi.ui.get_children():
		if c != self and c.has_meta("lobi_vis"):
			c.visible = c.get_meta("lobi_vis")
			c.remove_meta("lobi_vis")
	lobi.panggung.geser_layar = 0.0
	lobi.panggung.set_latar("lobi")
	lobi.panggung.sembunyi_objek()
	lobi.segarkan()
	queue_free()


func pindah_ke(halaman: HalamanSigma) -> void:
	if SesiSigma.halaman_dikunci(halaman):
		UISigma.toast(lobi.ui, SesiSigma.PESAN_KUNCI)
		halaman.free()
		return
	halaman.lobi = lobi
	lobi.panggung.sembunyi_objek()
	lobi.panggung.geser_layar = 0.0
	lobi.ui.add_child(halaman)
	queue_free()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_inside_tree():
		tutup.call_deferred()

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and (e.button_mask & MOUSE_BUTTON_MASK_LEFT):
		lobi.panggung.putar(e.relative.x)



func jangkar(c: Control, ax: float, ay: float, gx: float, gy: float) -> Control:
	if c.get_parent() == null:
		add_child(c)
	c.anchor_left = ax
	c.anchor_right = ax
	c.anchor_top = ay
	c.anchor_bottom = ay
	c.offset_left = gx
	c.offset_right = gx
	c.offset_top = gy
	c.offset_bottom = gy
	c.grow_horizontal = Control.GROW_DIRECTION_BEGIN if ax > 0.9 else (Control.GROW_DIRECTION_BOTH if ax > 0.1 else Control.GROW_DIRECTION_END)
	c.grow_vertical = Control.GROW_DIRECTION_BEGIN if ay > 0.9 else (Control.GROW_DIRECTION_BOTH if ay > 0.1 else Control.GROW_DIRECTION_END)
	return c

func di(induk: Control, c: Control, pos: Vector2, ukuran := Vector2.ZERO) -> Control:
	induk.add_child(c)
	c.position = pos
	if ukuran != Vector2.ZERO:
		c.size = ukuran
	return c

func kotak(warna: Color, ukuran: Vector2, sprite := "SG_UI_White3") -> Panel:
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", UISigma.kotak(sprite, warna, Vector4.ZERO))
	p.custom_minimum_size = ukuran
	p.size = ukuran
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p

func gaya(b: Button, sprite: String, warna: Color, isi := Vector4(16, 4, 12, 4)) -> void:
	var g := UISigma.kotak(sprite, warna, isi)
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(st, g)


func buat_atas(ikon_pindah := "", aksi_pindah := Callable()) -> void:
	var d := SesiSigma.d
	var a := Control.new()
	a.custom_minimum_size = Vector2(300, 40)
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	a.scale = Vector2(1.3, 1.3)
	jangkar(a, 0, 0, 0, 0)
	di(a, kotak(Color(0.02, 0.03, 0.1, 0.6), Vector2(270, 34), "SG_UI_Decorate_05"), Vector2(150, 3))
	di(a, UISigma.gambar(SesiSigma.banner(), Vector2(160, 40)), Vector2(0, 0), Vector2(160, 40))
	di(a, UISigma.gambar(SesiSigma.avatar(), Vector2(38, 38)), Vector2(2, 1), Vector2(38, 38))
	UISigma.pasang_v(di(a, UISigma.label(d.nama, 13), Vector2(44, 0)) as Label)
	di(a, UISigma.label("Lv. %d" % int(d.level), 12), Vector2(116, 20))

	var px := 166.0
	for it in [["SG_UI_Icon_Gold", int(d.emas), Vector2(22, 22), 98.0], ["SG_Icon_token", int(d.get("token", 0)), Vector2(26, 20), 76.0],
			["SG_UI_Icon_bigdiamond", int(d.get("berlian", 0)), Vector2(24, 21), 70.0]]:
		di(a, UISigma.gambar(it[0], it[2]), Vector2(px, 9), it[2])
		di(a, UISigma.label(str(it[1]), 15), Vector2(px + 28, 9))
		px += it[3]
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	if ikon_pindah != "":
		var bp := Button.new()
		bp.custom_minimum_size = Vector2(70, 36)
		gaya(bp, "SG_UI_Decorate_05", Color(0.05, 0.06, 0.15, 0.9), Vector4.ZERO)
		var hb := HBoxContainer.new()
		hb.alignment = BoxContainer.ALIGNMENT_CENTER
		hb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bp.add_child(hb)
		hb.add_child(UISigma.gambar("SG_UI_Icon_Gopos_Arrow", Vector2(20, 20), UISigma.HIJAU))
		hb.add_child(UISigma.gambar(ikon_pindah, Vector2(28, 28)))
		UISigma.efek_tekan(bp)
		bp.pressed.connect(aksi_pindah)
		h.add_child(bp)
	h.add_child(UISigma.label(judul, 24))
	var x := UISigma.tombol_gambar("SG_UI_Common_Window_Close_Icon", Vector2(34, 30))
	x.modulate = Color(1, 0.3, 0.3)
	x.pressed.connect(tutup)
	h.add_child(x)
	jangkar(h, 1, 0, -16, 6)


func buat_tab(nama: Array, aksi: Callable, pos := Vector2(8, 84), lebar := 150.0) -> Array:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	var tombol := []
	for i in nama.size():
		var b := Button.new()
		b.text = "  " + nama[i]
		b.custom_minimum_size = Vector2(lebar, 50)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 20)
		var t := i
		b.pressed.connect(func(): aksi.call(t))
		UISigma.efek_tekan(b)
		v.add_child(b)
		tombol.append(b)
	jangkar(v, 0, 0, pos.x, pos.y)
	return tombol

func warnai_tab(tombol: Array, aktif: int) -> void:
	for k in tombol.size():
		var b: Button = tombol[k]
		gaya(b, "SG_UI_White3", Color(0.25, 0.82, 0.9) if k == aktif else NAVY)
		for c in ["font_color", "font_hover_color", "font_pressed_color"]:
			b.add_theme_color_override(c, Color(0.05, 0.12, 0.3) if k == aktif else Color.WHITE)
		b.add_theme_constant_override("outline_size", 0 if k == aktif else 3)


func kartu_info(ikon: String, nama: String, ket: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UISigma.kotak("SG_UI_White3", Color(0.93, 0.94, 0.97, 0.96), Vector4(0, 0, 0, 6)))
	p.custom_minimum_size = Vector2(190, 0)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	p.add_child(v)
	var kepala := PanelContainer.new()
	kepala.add_theme_stylebox_override("panel", UISigma.kotak("SG_UI_White3", Color(0.2, 0.55, 0.95), Vector4(6, 1, 6, 1)))
	v.add_child(kepala)
	var h := HBoxContainer.new()
	kepala.add_child(h)
	if ikon != "":
		h.add_child(UISigma.gambar(ikon, Vector2(16, 16)))
	h.add_child(UISigma.label(nama, 15, Color.WHITE, 2))
	var l := UISigma.label(ket, 13, TEKS_GELAP, 0)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(178, 0)
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", 7)
	m.add_theme_constant_override("margin_right", 5)
	m.add_child(l)
	v.add_child(m)
	return p
