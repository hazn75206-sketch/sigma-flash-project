extends RefCounted
class_name NguiSigma




const K := 0.8

static func akar(induk: Control, ax: float, nama: String) -> Control:
	var c := Control.new()
	c.name = nama
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	induk.add_child(c)
	c.anchor_left = ax
	c.anchor_right = ax
	c.anchor_top = 0.5
	c.anchor_bottom = 0.5
	c.offset_left = 0
	c.offset_right = 0
	c.offset_top = 0
	c.offset_bottom = 0
	c.scale = Vector2(K, K)
	return c

static func wadah(induk: Control, nama: String) -> Control:
	var c := Control.new()
	c.name = nama
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	induk.add_child(c)
	return c

static func kosongkan(c: Node) -> void:
	for x in c.get_children():
		x.queue_free()


static func pos(piv: int, x: float, y: float, w: float, h: float) -> Vector2:
	var px: float = [0.0, 0.5, 1.0][piv % 3]
	var py: float = [0.0, 0.5, 1.0][piv / 3]
	return Vector2(x - w * px, -y - h * py)


static func sp(induk: Control, nama: String, x: float, y: float, w: float, h: float, warna := Color.WHITE, piv := 4) -> Control:
	var d: Array = DataAtlas.SPR.get(nama, [])
	var c: Control
	if d.size() >= 9 and (d[5] + d[6] + d[7] + d[8]) > 0:
		var n := NinePatchRect.new()
		n.texture = UISigma._tekstur(d[0])
		n.region_rect = Rect2(d[1], d[2], d[3], d[4])
		n.patch_margin_left = d[5]
		n.patch_margin_right = d[6]
		n.patch_margin_top = d[7]
		n.patch_margin_bottom = d[8]
		c = n
	else:
		var t := TextureRect.new()
		t.texture = UISigma.tex(nama)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_SCALE
		c = t
	c.name = nama.trim_prefix("SG_UI_").trim_prefix("SG_")
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.modulate = warna
	c.position = pos(piv, x, y, w, h)
	c.size = Vector2(w, h)
	induk.add_child(c)
	return c


static func ikon(induk: Control, nama: String, x: float, y: float, w: float, h: float, warna := Color.WHITE) -> TextureRect:
	var t := TextureRect.new()
	t.name = "Ikon"
	t.texture = UISigma.tex(nama)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.modulate = warna
	t.position = pos(4, x, y, w, h)
	t.size = Vector2(w, h)
	induk.add_child(t)
	return t

static func teks(induk: Control, isi: String, x: float, y: float, w: float, h: float, warna := Color.WHITE, piv := 4, garis := 0, wrap := false) -> Label:
	var l := UISigma.label(isi, int(h), warna, garis)
	l.horizontal_alignment = [HORIZONTAL_ALIGNMENT_LEFT, HORIZONTAL_ALIGNMENT_CENTER, HORIZONTAL_ALIGNMENT_RIGHT][piv % 3]
	l.vertical_alignment = [VERTICAL_ALIGNMENT_TOP, VERTICAL_ALIGNMENT_CENTER, VERTICAL_ALIGNMENT_BOTTOM][piv / 3]
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.position = pos(piv, x, y, w, h * 3)
		l.size = Vector2(w, h * 3)
	else:
		l.position = pos(piv, x, y, w, h + 8)
		l.size = Vector2(w, h + 8)
		l.clip_text = true
	induk.add_child(l)
	return l


static func gradien(induk: Control, x: float, y: float, w: float, h: float, a: Color, b: Color, arah := Vector2(1, 1), piv := 4) -> TextureRect:
	var gt := GradientTexture2D.new()
	gt.gradient = Gradient.new()
	gt.gradient.set_color(0, a)
	gt.gradient.set_color(1, b)
	gt.fill_from = Vector2.ZERO
	gt.fill_to = arah
	var t := TextureRect.new()
	t.name = "Gradien"
	t.texture = gt
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.position = pos(piv, x, y, w, h)
	t.size = Vector2(w, h)
	induk.add_child(t)
	return t


static func sentuh(induk: Control, x: float, y: float, w: float, h: float, aksi: Callable, piv := 4) -> Button:
	var b := Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	b.position = pos(piv, x, y, w, h)
	b.size = Vector2(w, h)
	b.pressed.connect(aksi)
	induk.add_child(b)
	return b
