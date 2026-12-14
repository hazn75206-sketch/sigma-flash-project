extends Control
class_name SlideSurvei



const SLIDE: = [
	["SURVEI 1", "res://sigma_ui/bg/Banner_Hero.jpg", Rect2(40, 30, 600, 240)], 
	["SURVEI 2", "res://sigma_ui/bg/WeaponSkinLobbyBG.jpg", Rect2(212, 140, 600, 240)], 
]
const JEDA: = 4.0
const AMBANG_GESER: = 24.0

var _tombol: Button
var _rel: Control
var _titik: Array[ColorRect] = []
var _ke: = 0
var _t: = 0.0
var _tarik: = false
var _awal: = 0.0
var _geser: = 0.0

static func pasang(tombol: Button) -> SlideSurvei:
	var s: = SlideSurvei.new()
	s._tombol = tombol
	tombol.clip_contents = true
	for n in ["GambarMisi", "Label", "ColorRect", "ColorRect2"]:
		var c: = tombol.get_node_or_null(n)
		if c:
			c.visible = false
	tombol.add_child(s)
	tombol.move_child(s, 0)
	return s

func _ready() -> void :
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	offset_left = 3;offset_top = 3;offset_right = -3;offset_bottom = -3
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	_rel = Control.new()
	_rel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_rel)
	for i in SLIDE.size():
		_rel.add_child(_buat_slide(SLIDE[i]))
	var baris: = HBoxContainer.new()
	baris.mouse_filter = Control.MOUSE_FILTER_IGNORE
	baris.add_theme_constant_override("separation", 4)
	baris.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	baris.position = Vector2(-6, -7)
	baris.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	add_child(baris)
	for i in SLIDE.size():
		var d: = ColorRect.new()
		d.mouse_filter = Control.MOUSE_FILTER_IGNORE
		baris.add_child(d)
		_titik.append(d)
	_tombol.gui_input.connect(_input_tombol)
	resized.connect(_atur)
	_atur()

func _buat_slide(d: Array) -> Control:
	var s: = Control.new()
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var g: = TextureRect.new()
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	g.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists(d[1]):
		var a: = AtlasTexture.new()
		a.atlas = load(d[1])
		a.region = d[2]
		g.texture = a
	g.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	s.add_child(g)
	var l: = Label.new()
	l.text = d[0]
	l.add_theme_color_override("font_color", Color.WHITE)
	l.add_theme_color_override("font_outline_color", Color(0.35, 0.05, 0.4))
	l.add_theme_constant_override("outline_size", 5)
	l.add_theme_font_size_override("font_size", 20)
	if UISigma.font():
		l.add_theme_font_override("font", UISigma.font())
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	l.offset_right = -8
	l.offset_bottom = -6
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s.add_child(l)
	return s

func _atur() -> void :
	for i in _rel.get_child_count():
		var s: = _rel.get_child(i) as Control
		s.position = Vector2(size.x * i, 0)
		s.size = size
	_rel.size = Vector2(size.x * SLIDE.size(), size.y)
	_rel.position.x = - _ke * size.x
	_warnai_titik()

func _warnai_titik() -> void :
	for i in _titik.size():
		var aktif: = i == _ke
		_titik[i].custom_minimum_size = Vector2(16 if aktif else 10, 3)
		_titik[i].color = Color(1, 0.85, 0.25) if aktif else Color(1, 1, 1, 0.6)

func _process(delta: float) -> void :
	if _tarik:
		return
	_t += delta
	if _t >= JEDA:
		ke((_ke + 1) % SLIDE.size())


func ke(i: int) -> void :
	_t = 0.0
	_ke = clampi(i, 0, SLIDE.size() - 1)
	_warnai_titik()
	var tw: = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(_rel, "position:x", - _ke * size.x, 0.3)

func _input_tombol(e: InputEvent) -> void :
	var tekan: bool = e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT)
	if tekan:
		if e.pressed:
			_tarik = true
			_awal = e.position.x
			_geser = 0.0
		elif _tarik:
			_tarik = false
			if absf(_geser) > AMBANG_GESER:
				ke(_ke + (1 if _geser < 0 else -1))
				_tombol.set_deferred("disabled", false)
			else:
				ke(_ke)
	elif _tarik and (e is InputEventScreenDrag or e is InputEventMouseMotion):
		_geser = e.position.x - _awal
		_rel.position.x = - _ke * size.x + _geser
		if absf(_geser) > AMBANG_GESER and not _tombol.disabled:
			_tombol.disabled = true
