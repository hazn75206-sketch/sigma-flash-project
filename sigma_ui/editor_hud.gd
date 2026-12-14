extends Control
class_name EditorHudSigma





const NAMA: = {"JOY": "Joystick", "TEMBAK": "Tembak", "TEMBAK2": "Tembak Kiri", "LOMPAT": "Lompat", 
	"JONGKOK": "Jongkok", "TIARAP": "Tiarap", "TAS": "Tas", "GANTI": "Ganti Senjata", "LARI": "Lari Otomatis", 
	"MEDIS": "Kotak P3K", "BIDIK": "Bidik", "RELOAD": "Isi Peluru"}
const JARI: = {"JOY": 106.25, "TEMBAK": 62.0, "TEMBAK2": 44.0, "LOMPAT": 40.0, "JONGKOK": 40.0, "TIARAP": 40.0, 
	"TAS": 40.0, "GANTI": 40.0, "LARI": 42.0, "MEDIS": 40.0, "BIDIK": 38.0, "RELOAD": 34.0}

const PRESET: = {
	1: {
		"JOY": [0.17, 0.714, 1.077, 1.0], 
		"TEMBAK": [0.812, 0.69, 1.655, 1.0], 
		"TEMBAK2": [0.276, 0.446, 1.33, 1.0], 
		"LOMPAT": [0.947, 0.697, 1.253, 1.0], 
		"JONGKOK": [0.908, 0.895, 1.26, 1.0], 
		"TIARAP": [0.869, 0.901, 1.056, 0.0], 
		"TAS": [0.043, 0.448, 0.922, 1.0], 
		"GANTI": [0.614, 0.616, 0.888, 0.0], 
		"LARI": [0.169, 0.446, 1.151, 1.0], 
		"MEDIS": [0.695, 0.908, 1.019, 1.0], 
		"BIDIK": [0.945, 0.52, 1.689, 1.0], 
		"RELOAD": [0.772, 0.902, 1.21, 1.0], 
		"GLOO": [0.287, 0.91, 1.046, 1.0], 
		"SKILL": [0.647, 0.659, 1.426, 1.0], 
		"TOLONG": [0.581, 0.522, 0.878, 1.0], 
		"NAIK": [0.66, 0.471, 0.887, 1.0], 
		"BOOST": [0.168, 0.432, 0.96, 1.0], 
	}, 
	2: {
		"JOY": [0.2, 0.72, 1.077, 1.0], 
		"TEMBAK": [0.821, 0.712, 1.655, 1.0], 
		"TEMBAK2": [0.315, 0.436, 1.33, 1.0], 
		"LOMPAT": [0.954, 0.693, 1.253, 1.0], 
		"JONGKOK": [0.896, 0.905, 1.26, 1.0], 
		"TIARAP": [0.823, 0.925, 1.056, 0.0], 
		"TAS": [0.049, 0.489, 0.922, 1.0], 
		"GANTI": [0.682, 0.825, 0.888, 0.0], 
		"LARI": [0.201, 0.438, 1.151, 1.0], 
		"MEDIS": [0.695, 0.908, 1.019, 1.0], 
		"BIDIK": [0.947, 0.516, 1.689, 1.0], 
		"RELOAD": [0.776, 0.911, 1.201, 1.0], 
		"GLOO": [0.287, 0.91, 1.046, 1.0], 
		"SKILL": [0.675, 0.665, 1.426, 1.0], 
		"TOLONG": [0.569, 0.64, 0.878, 1.0], 
		"NAIK": [0.642, 0.47, 0.887, 1.0], 
		"BOOST": [0.168, 0.432, 0.96, 1.0], 
	}, 
	3: {
		"JOY": [0.206, 0.691, 1.077, 1.0], 
		"TEMBAK": [0.818, 0.681, 1.655, 1.0], 
		"TEMBAK2": [0.291, 0.423, 1.33, 1.0], 
		"LOMPAT": [0.953, 0.713, 1.253, 1.0], 
		"JONGKOK": [0.898, 0.904, 1.26, 1.0], 
		"TIARAP": [0.869, 0.901, 1.056, 0.0], 
		"TAS": [0.039, 0.893, 0.922, 1.0], 
		"GANTI": [0.614, 0.718, 0.888, 0.0], 
		"LARI": [0.136, 0.479, 1.151, 1.0], 
		"MEDIS": [0.695, 0.908, 1.019, 1.0], 
		"BIDIK": [0.946, 0.527, 1.689, 1.0], 
		"RELOAD": [0.779, 0.909, 1.21, 1.0], 
		"GLOO": [0.287, 0.91, 1.046, 1.0], 
		"SKILL": [0.671, 0.67, 1.426, 1.0], 
		"TOLONG": [0.561, 0.528, 0.878, 1.0], 
		"NAIK": [0.654, 0.476, 0.887, 1.0], 
		"BOOST": [0.168, 0.432, 0.96, 1.0], 
	}, 
}

const VERSI_LETAK: = 2

var _preset: = 1
var _letak: = {}
var _node: = {}
var _pilih: = ""
var _seret: = ""
var _seret_off: = Vector2.ZERO
var _tab: = []
var _panel_atur: PanelContainer
var _sl_ukuran: HSlider
var _sl_alpha: HSlider
var _lbl_pilih: Label
var _lapisan: Control
var _berubah: = false




static func gaya() -> Dictionary:
	return {
		"joy_bg": UISigma.tex("SG_UI_move_bg"), 
		"joy_knob": UISigma.tex("SG_UI_move_bt"), 
		"bg": UISigma.tex("SG_UI_fire_bg04"), 
		"ikon": {
			"TEMBAK": UISigma.tex("SG_UI_btn_fire"), 
			"TEMBAK2": UISigma.tex("SG_UI_btn_fire"), 
			"LOMPAT": UISigma.tex("SG_UI_icon_jump"), 
			"JONGKOK": UISigma.tex("SG_UI_icon_stand"), 
			"TIARAP": UISigma.tex("SG_UI_icon_down"), 
			"TAS": UISigma.tex("SG_UI_icon_backpack"), 
			"LARI": UISigma.tex("SG_UI_icon_speedup"), 
			"MEDIS": UISigma.tex("SG_UI_icon_FirstAidKit"), 
			"BIDIK": UISigma.tex("SG_UI_icon_aim"), 
			"RELOAD": UISigma.tex("SG_UI_ReAmmoBtn"), 
			"GANTI": UISigma.tex("SG_huanqiang"), 
			"EJECT": UISigma.tex("SG_UI_icon_Skyexits"), 
			"PARASUT": UISigma.tex("SG_UI_icon_Skyopen"), 
			"SKILL": UISigma.tex("SG_UI_Icon_Skill_Hud_SD"), 
			"TOLONG": UISigma.tex("SG_help"), 
			"NAIK": UISigma.tex("SG_drive"), 
			"PENUMPANG": UISigma.tex("SG_icon_car_2"), 
			"TURUN": UISigma.tex("SG_icon_quit"), 
			"KLAKSON": UISigma.tex("SG_ingame_icon_Check_number_speaker"), 
			"BOOST": UISigma.tex("SG_UI_icon_Mounts_Accelerate"), 
			"GLOO": UISigma.tex("SG_UI_icon_GlooShield"), 
			"LEMPAR": UISigma.tex("SG_UI_icon_Grenade"), 
			"PERCEPAT": UISigma.tex("SG_UI_icon_AutoSliding"), 
			"TERJUN": UISigma.tex("SG_UI_icon_SkydivingStance"), 
		}, 

		"lapis": _lapis_asli(), 
		"ikon_tangan": UISigma.tex("SG_UI_btn_fist"), 
		"ikon_bidik_aktif": UISigma.tex("SG_UI_icon_aim_close"), 
		"ikon_lari_aktif": UISigma.tex("SG_UI_icon_speedup_choose"), 
		"ikon_percepat_aktif": UISigma.tex("SG_UI_icon_AutoSliding_choose"), 
	}

static func _lapis_asli() -> Dictionary:
	var t: = func(n: String): return UISigma.tex(n)
	var putih: = Color.WHITE
	var ikon_gelap: = Color(0.319, 0.307, 0.368, 0.91)
	var bg4: = [t.call("SG_UI_fire_bg04"), 96, putih]
	return {
		"TEMBAK": {"luar": 160, "lapis": [[t.call("SG_UI_fire_bg03"), 160, putih], [t.call("SG_UI_fire_bg02"), 120, putih]], "ikon": [82, 82, ikon_gelap]}, 
		"TEMBAK2": {"luar": 88, "lapis": [[t.call("SG_UI_fire_bg02"), 88, putih]], "ikon": [60, 60, Color(0.318, 0.306, 0.369, 0.725)]}, 
		"LOMPAT": {"luar": 96, "lapis": [bg4], "ikon": [70, 70, putih]}, 
		"JONGKOK": {"luar": 96, "lapis": [[t.call("SG_UI_fire_bg04"), 96, Color(1, 1, 1, 0.875)]], "ikon": [70, 70, putih]}, 
		"TIARAP": {"luar": 96, "lapis": [bg4], "ikon": [70, 70, putih]}, 
		"BIDIK": {"luar": 96, "lapis": [[t.call("SG_UI_fire_bg05"), 96, putih]], "ikon": [64, 64, putih]}, 
		"TAS": {"luar": 74, "lapis": [[t.call("SG_UI_fire_bg05"), 74, putih]], "ikon": [38, 44, putih]}, 
		"MEDIS": {"luar": 74, "lapis": [[t.call("SG_UI_fire_bg05"), 74, putih]], "ikon": [48, 48, Color(1, 1, 1, 0.863)]}, 
		"LARI": {"luar": 88, "lapis": [[t.call("SG_UI_fire_bg05"), 88, putih]], "ikon": [70, 70, putih]}, 
		"RELOAD": {"luar": 74, "lapis": [[t.call("SG_UI_fire_bg05"), 74, putih]], "ikon": [58, 64, putih]}, 
		"GLOO": {"luar": 80, "lapis": [[t.call("SG_UI_fire_bg05"), 80, putih]], "ikon": [54, 54, putih]}, 
		"GANTI": {"luar": 74, "lapis": [[t.call("SG_UI_fire_bg05"), 74, putih]], "ikon": [50, 50, putih]}, 
		"SKILL": {"luar": 90, "lapis": [[t.call("SG_UI_fire_bg"), 74, Color(0.027, 0.031, 0.122, 0.35)], [t.call("SG_UI_fire_Skill_Bg"), 90, putih]], "ikon": [60, 60, putih]}, 
		"TOLONG": {"luar": 74, "lapis": [[t.call("SG_UI_fire_bg05"), 74, putih]], "ikon": [50, 50, putih]}, 
		"NAIK": {"luar": 74, "lapis": [[t.call("SG_UI_fire_bg05"), 74, putih]], "ikon": [50, 50, putih]}, 
	}


static func letak(preset: int) -> Dictionary:
	var out: = {}
	var dasar: Dictionary = PRESET.get(preset, PRESET[1])
	var simpan: Dictionary = SesiSigma.atur("hud_%d" % preset, {})
	if int(SesiSigma.atur("hud_versi", 1)) < VERSI_LETAK:
		simpan = {}
	for n in dasar:
		out[n] = (simpan[n] as Array).duplicate() if simpan.has(n) else (dasar[n] as Array).duplicate()
	return out

static func preset_aktif() -> int:
	return clampi(int(SesiSigma.atur("hud_preset", 1)), 1, 3)

static func buka(induk: Control) -> EditorHudSigma:
	var e: = EditorHudSigma.new()
	induk.add_child(e)
	return e



func _ready() -> void :
	TataLetak.pasang.call_deferred(self, "editor_hud")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UISigma.tema()
	mouse_filter = Control.MOUSE_FILTER_STOP

	add_child(UISigma.latar(UISigma.dir() + "bg/Lobby_ShowBG_Sky.png"))
	add_child(UISigma.latar(UISigma.dir() + "bg/Lobby_ShowBG_OutsideL2_A.png"))
	var gelap: = ColorRect.new()
	gelap.color = Color(0, 0, 0.05, 0.35)
	gelap.set_anchors_preset(Control.PRESET_FULL_RECT)
	gelap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(gelap)
	var ch: = UISigma.gambar("SG_icon_aim", Vector2(40, 40))
	ch.anchor_left = 0.5
	ch.anchor_right = 0.5
	ch.anchor_top = 0.5
	ch.anchor_bottom = 0.5
	ch.offset_left = -20
	ch.offset_top = -20
	ch.offset_right = 20
	ch.offset_bottom = 20
	add_child(ch)
	_lapisan = Control.new()
	_lapisan.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_lapisan.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_lapisan)
	_buat_panel_atas()
	_buat_panel_atur()
	_preset = preset_aktif()
	_muat_preset(_preset)
	get_viewport().size_changed.connect(_tata)

func _buat_panel_atas() -> void :
	var p: = PanelContainer.new()
	p.add_theme_stylebox_override("panel", UISigma.kotak("SG_UI_White3", Color(0.06, 0.08, 0.2, 0.92), Vector4(10, 8, 10, 8)))
	p.anchor_left = 0.5
	p.anchor_right = 0.5
	p.offset_left = -235
	p.offset_right = 235
	p.offset_top = 6
	add_child(p)
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	p.add_child(v)
	var h: = HBoxContainer.new()
	h.add_theme_constant_override("separation", 0)
	v.add_child(h)
	for i in 3:
		var b: = Button.new()
		b.text = "PRESET %d" % (i + 1)
		b.custom_minimum_size = Vector2(150, 40)
		b.add_theme_font_size_override("font_size", 20)
		b.add_theme_constant_override("outline_size", 0)
		var n: = i + 1
		b.pressed.connect( func(): _ganti_preset(n))
		h.add_child(b)
		_tab.append(b)
	var h2: = HBoxContainer.new()
	h2.add_theme_constant_override("separation", 12)
	h2.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(h2)
	for it in [["SG_UI_Ingame_Back", "Keluar", _keluar], ["SG_UI_Ingame_Return", "Reset", _reset], ["SG_UI_Ingame_Save", "Simpan", _simpan]]:
		var b: = Button.new()
		b.custom_minimum_size = Vector2(98, 34)
		b.tooltip_text = it[1]
		b.icon = UISigma.tex(it[0])
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var g: = UISigma.kotak("SG_UI_White3", Color(0.3, 0.7, 1.0), Vector4(6, 2, 6, 2))
		b.add_theme_stylebox_override("normal", g)
		b.add_theme_stylebox_override("hover", g)
		b.add_theme_stylebox_override("pressed", UISigma.kotak("SG_UI_White3", Color(0.2, 0.5, 0.85), Vector4(6, 2, 6, 2)))
		UISigma.efek_tekan(b)
		b.pressed.connect(it[2])
		h2.add_child(b)

func _buat_panel_atur() -> void :
	_panel_atur = PanelContainer.new()
	_panel_atur.add_theme_stylebox_override("panel", UISigma.kotak("SG_UI_White3", Color(0.06, 0.08, 0.2, 0.92), Vector4(16, 8, 16, 8)))
	_panel_atur.anchor_left = 0.5
	_panel_atur.anchor_right = 0.5
	_panel_atur.anchor_top = 1.0
	_panel_atur.anchor_bottom = 1.0
	_panel_atur.offset_left = -230
	_panel_atur.offset_right = 230
	_panel_atur.offset_top = -118
	_panel_atur.offset_bottom = -10
	add_child(_panel_atur)
	var v: = VBoxContainer.new()
	_panel_atur.add_child(v)
	_lbl_pilih = UISigma.label("Ketuk tombol untuk memilih, geser untuk memindah", 17, UISigma.KUNING)
	v.add_child(_lbl_pilih)
	_sl_ukuran = _baris_slider(v, "Ukuran", 50, 160)
	_sl_alpha = _baris_slider(v, "Transparansi", 20, 100)
	_sl_ukuran.value_changed.connect( func(x):
		if _pilih != "":
			_letak[_pilih][2] = x / 100.0
			_berubah = true
			_tata())
	_sl_alpha.value_changed.connect( func(x):
		if _pilih != "":
			_letak[_pilih][3] = x / 100.0
			_berubah = true
			_tata())

func _baris_slider(v: VBoxContainer, teks: String, lo: float, hi: float) -> HSlider:
	var h: = HBoxContainer.new()
	v.add_child(h)
	var l: = UISigma.label(teks, 16)
	l.custom_minimum_size.x = 110
	h.add_child(l)
	var s: = HSlider.new()
	s.min_value = lo
	s.max_value = hi
	s.step = 1
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.custom_minimum_size.y = 28
	h.add_child(s)
	var n: = UISigma.label("", 16)
	n.custom_minimum_size.x = 50
	h.add_child(n)
	s.value_changed.connect( func(x): n.text = "%d%%" % x)
	s.editable = false
	return s

func _muat_preset(n: int) -> void :
	_preset = n
	_letak = letak(n)
	for i in _tab.size():
		var b: Button = _tab[i]
		var on: = i + 1 == n
		var g: = UISigma.kotak("SG_UI_White3", Color(0.3, 0.75, 1.0) if on else Color(0.85, 0.87, 0.92), Vector4(8, 2, 8, 2))
		for st in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(st, g)
		for c in ["font_color", "font_hover_color", "font_pressed_color"]:
			b.add_theme_color_override(c, Color.WHITE if on else Color(0.25, 0.28, 0.4))
	for c in _lapisan.get_children():
		c.queue_free()
	_node.clear()
	var gy: = gaya()
	for nm in JARI:
		var r: float = JARI[nm]
		var c: = Control.new()
		c.size = Vector2(r, r) * 2.0
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if nm != "JOY" and gy.lapis.has(nm):
			var tl: Control = KontrolSentuh.buat_lapis(gy.lapis[nm], r, gy.ikon[nm])[0]
			c.add_child(tl)
		var bg: = TextureRect.new()
		bg.texture = gy.joy_bg if nm == "JOY" else (null if gy.lapis.has(nm) else gy.bg)
		bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		bg.size = c.size
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.add_child(bg)
		if nm != "JOY" and not gy.lapis.has(nm):
			var ik: = TextureRect.new()
			ik.texture = gy.ikon[nm]
			ik.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ik.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ik.position = Vector2(r, r) * 0.42
			ik.size = Vector2(r, r) * 1.16
			ik.mouse_filter = Control.MOUSE_FILTER_IGNORE
			c.add_child(ik)
		elif nm == "JOY":
			var kn: = TextureRect.new()
			kn.texture = gy.joy_knob
			kn.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			kn.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			kn.size = Vector2(76, 76)
			kn.position = c.size * 0.5 - kn.size * 0.5
			kn.mouse_filter = Control.MOUSE_FILTER_IGNORE
			c.add_child(kn)

		var sel: = ReferenceRect.new()
		sel.border_color = UISigma.KUNING
		sel.border_width = 3.0
		sel.editor_only = false
		sel.size = c.size
		sel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sel.visible = false
		sel.name = "Pilih"
		c.add_child(sel)
		var lb: = UISigma.label(NAMA[nm], 13, Color(1, 1, 1, 0.85), 3)
		lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lb.position = Vector2(0, c.size.y + 2)
		lb.size = Vector2(c.size.x, 18)
		c.add_child(lb)
		_lapisan.add_child(c)
		_node[nm] = c
	_pilih_tombol("")
	_tata()

func _skala_layar() -> float:
	var s: = size
	return clampf(minf(s.x, s.y) / 720.0, 0.75, 1.6)

func _tata() -> void :
	var s: = size
	if s.x < 10:
		return
	var k: = _skala_layar()
	for nm in _node:
		var c: Control = _node[nm]
		var l: Array = _letak[nm]
		var sk: = k * float(l[2])
		c.scale = Vector2(sk, sk)
		c.modulate.a = maxf(float(l[3]), 0.35)
		c.position = Vector2(float(l[0]) * s.x, float(l[1]) * s.y) - c.size * 0.5 * sk

func _pilih_tombol(nm: String) -> void :
	_pilih = nm
	for n in _node:
		_node[n].get_node("Pilih").visible = n == nm
	_sl_ukuran.editable = nm != ""
	_sl_alpha.editable = nm != ""
	if nm == "":
		_lbl_pilih.text = "Ketuk tombol untuk memilih, geser untuk memindah"
		return
	_lbl_pilih.text = NAMA[nm]
	_sl_ukuran.set_value_no_signal(float(_letak[nm][2]) * 100.0)
	_sl_alpha.set_value_no_signal(float(_letak[nm][3]) * 100.0)
	_sl_ukuran.value_changed.emit(_sl_ukuran.value)
	_sl_alpha.value_changed.emit(_sl_alpha.value)

func _tombol_di(p: Vector2) -> String:
	var hasil: = ""
	var jarak: = INF
	for nm in _node:
		var c: Control = _node[nm]
		var pusat: = c.position + c.size * 0.5 * c.scale.x
		var r: = c.size.x * 0.5 * c.scale.x
		var d: = p.distance_to(pusat)
		if d <= r * 1.1 and d < jarak:
			jarak = d
			hasil = nm
	return hasil

func _gui_input(e: InputEvent) -> void :
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			var nm: = _tombol_di(e.position)
			if nm != "":
				_seret = nm
				var c: Control = _node[nm]
				_seret_off = c.position + c.size * 0.5 * c.scale.x - e.position
			_pilih_tombol(nm)
		else:
			_seret = ""
	elif e is InputEventMouseMotion and _seret != "":
		var p: Vector2 = e.position + _seret_off
		p.x = clampf(p.x, 20.0, size.x - 20.0)
		p.y = clampf(p.y, 20.0, size.y - 20.0)
		_letak[_seret][0] = snappedf(p.x / size.x, 0.001)
		_letak[_seret][1] = snappedf(p.y / size.y, 0.001)
		_berubah = true
		_tata()



func _ganti_preset(n: int) -> void :
	if n == _preset:
		return
	_muat_preset(n)
	SesiSigma.atur_set("hud_preset", n)
	SesiSigma.simpan()
	UISigma.toast(self, "PRESET %d dipakai di pertandingan" % n)

func _simpan() -> void :
	SesiSigma.atur_set("hud_%d" % _preset, _letak.duplicate(true))
	SesiSigma.atur_set("hud_versi", VERSI_LETAK)
	SesiSigma.atur_set("hud_preset", _preset)
	SesiSigma.simpan()
	_berubah = false
	UISigma.toast(self, "HUD PRESET %d tersimpan" % _preset)

func _reset() -> void :
	_letak = {}
	var dasar: Dictionary = PRESET.get(_preset, PRESET[1])
	for n in dasar:
		_letak[n] = (dasar[n] as Array).duplicate()
	_berubah = true
	_pilih_tombol("")
	_tata()
	UISigma.toast(self, "Tata letak kembali bawaan (tekan Simpan)")

func _keluar() -> void :
	if not _berubah:
		queue_free()
		return
	var j: = UISigma.jendela("Keluar", Vector2(480, 240))
	add_child(j.akar)
	j.isi.add_child(UISigma.label("Perubahan belum disimpan. Simpan dulu?", 18))
	var h: = HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 16)
	j.isi.add_child(h)
	var tidak: = UISigma.tombol("BUANG", "SG_UI_Btn_01_Big", Vector2(172, 52))
	tidak.pressed.connect(queue_free)
	h.add_child(tidak)
	var ya: = UISigma.tombol("SIMPAN", "SG_UI_Btn_02_Big", Vector2(172, 52))
	ya.pressed.connect( func():
		_simpan()
		queue_free())
	h.add_child(ya)

func _notification(what: int) -> void :
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_inside_tree():
		_keluar.call_deferred()
