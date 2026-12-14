extends Control
class_name PraTanding




const WAKTU: = 15
const BIRU: = Color(0.25, 0.78, 0.98)
const MERAH: = Color(0.98, 0.33, 0.38)
const LEVEL_TALENT: = [2, 4, 7]

var lanjut: Callable
var _sisa: = float(WAKTU)
var _lbl_waktu: Label
var _bar: ColorRect
var _siap: = false
var _slot_teman: = []
var _tersembunyi: = []

static func buka(lobi, peta: String, teman: Array, musuh: Array, selesai: Callable) -> PraTanding:
	var p: = PraTanding.new()
	p.lanjut = selesai
	p.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for c in lobi.ui.get_children():
		if c is CanvasItem and c.visible:
			c.visible = false
			p._tersembunyi.append(c)
	lobi.ui.add_child(p)
	p._bangun(peta, teman, musuh)
	return p

func _bangun(peta: String, teman: Array, musuh: Array) -> void :
	var gelap: = ColorRect.new()
	gelap.color = Color(0.05, 0.08, 0.2, 0.55)
	gelap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(gelap)
	var j: = VBoxContainer.new()
	j.position = Vector2(20, 10)
	j.add_theme_constant_override("separation", -6)
	j.add_child(UISigma.label("FIGHT OUT", 22, Color.WHITE, 3))
	j.add_child(UISigma.label(peta.to_upper(), 13, Color(0.8, 0.9, 1.0), 2))
	add_child(j)

	var bg: = ColorRect.new()
	bg.color = Color(1, 1, 1, 0.25)
	bg.anchor_left = 0.5
	bg.anchor_right = 0.5
	bg.offset_left = -220
	bg.offset_right = 220
	bg.offset_top = 22
	bg.offset_bottom = 26
	add_child(bg)
	_bar = ColorRect.new()
	_bar.color = Color.WHITE
	_bar.size = Vector2(440, 4)
	bg.add_child(_bar)
	_lbl_waktu = UISigma.label(str(WAKTU), 20, Color.WHITE, 3)
	_lbl_waktu.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_waktu.anchor_left = 0.5
	_lbl_waktu.anchor_right = 0.5
	_lbl_waktu.offset_left = -40
	_lbl_waktu.offset_right = 40
	_lbl_waktu.offset_top = 8
	add_child(_lbl_waktu)
	_kolom(teman, true)
	_kolom(musuh, false)

	var ts: = Panel.new()
	var g: = StyleBoxFlat.new()
	g.bg_color = Color(0.1, 0.12, 0.2, 0.85)
	ts.add_theme_stylebox_override("panel", g)
	ts.anchor_left = 0.5
	ts.anchor_right = 0.5
	ts.anchor_top = 0.5
	ts.anchor_bottom = 0.5
	ts.offset_left = 110
	ts.offset_right = 330
	ts.offset_top = -120
	ts.offset_bottom = -30
	add_child(ts)
	var tl: = UISigma.label("Talent Set 1", 14, Color.WHITE, 2)
	tl.position = Vector2(10, 4)
	ts.add_child(tl)
	for i in 3:
		var s: = Panel.new()
		var gs: = StyleBoxFlat.new()
		gs.bg_color = Color(0.25, 0.28, 0.4)
		s.add_theme_stylebox_override("panel", gs)
		s.position = Vector2(14 + i * 68, 28)
		s.size = Vector2(56, 56)
		ts.add_child(s)
		var k: = UISigma.gambar("SG_UI_Icon_Lock", Vector2(26, 26))
		k.position = Vector2(15, 6)
		k.size = Vector2(26, 26)
		s.add_child(k)
		var lv: = UISigma.label("Lv.%d" % LEVEL_TALENT[i], 12, Color.WHITE, 2)
		lv.position = Vector2(14, 34)
		s.add_child(lv)

	var b: = UISigma.tombol("SIAP", "SG_UI_Btn_02_Big", Vector2(200, 50), 20)
	b.anchor_left = 0.5
	b.anchor_right = 0.5
	b.anchor_top = 1.0
	b.anchor_bottom = 1.0
	b.offset_left = -100
	b.offset_right = 100
	b.offset_top = -70
	b.offset_bottom = -20
	b.pressed.connect( func():
		_siap = true
		b.disabled = true
		b.text = "MENUNGGU..."
		if not _slot_teman.is_empty():
			_slot_teman[0].modulate = Color(0.6, 1.0, 0.7))
	add_child(b)


func _kolom(nama: Array, kiri: bool) -> void :
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	v.anchor_top = 0.5
	v.anchor_bottom = 0.5
	if kiri:
		v.offset_left = 20
	else:
		v.anchor_left = 1.0
		v.anchor_right = 1.0
		v.offset_left = -220
	v.offset_top = -170
	add_child(v)
	for i in nama.size():
		var r: = Panel.new()
		var g: = StyleBoxFlat.new()
		g.bg_color = Color(0.08, 0.1, 0.18, 0.8)
		g.border_width_left = 4 if kiri else 0
		g.border_width_right = 0 if kiri else 4
		g.border_color = BIRU if kiri else MERAH
		r.add_theme_stylebox_override("panel", g)
		r.custom_minimum_size = Vector2(200, 64)
		var no: = UISigma.label(str(i + 1), 16, Color.WHITE, 2)
		var kotak_no: = ColorRect.new()
		kotak_no.color = BIRU if kiri else MERAH
		kotak_no.size = Vector2(22, 22)
		kotak_no.position = Vector2(8 if kiri else 170, 38)
		no.position = Vector2(6, 0)
		kotak_no.add_child(no)
		r.add_child(kotak_no)
		var n: = UISigma.label(str(nama[i]), 15, Color.WHITE, 2)
		n.position = Vector2(36 if kiri else 12, 36)
		r.add_child(n)
		var st: = UISigma.label("Memilih..." if kiri and i > 0 else ("" if kiri else "???"), 11, Color(0.7, 0.75, 0.9), 0)
		st.position = Vector2(36 if kiri else 12, 10)
		r.add_child(st)
		v.add_child(r)
		if kiri:
			_slot_teman.append(r)
			if i > 0:
				get_tree().create_timer(randf_range(2.0, 7.0)).timeout.connect( func():
					if is_instance_valid(st):
						st.text = "Siap"
						r.modulate = Color(0.6, 1.0, 0.7))

func _process(delta: float) -> void :
	_sisa -= delta * (4.0 if _siap else 1.0)
	_lbl_waktu.text = str(maxi(0, ceili(_sisa)))
	_bar.size.x = 440.0 * clampf(_sisa / WAKTU, 0.0, 1.0)
	if _sisa <= 0.0:
		set_process(false)
		if lanjut.is_valid():
			lanjut.call()
