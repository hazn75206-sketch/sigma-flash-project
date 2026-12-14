extends CanvasLayer
class_name KontrolSentuh










signal lompat
signal jongkok
signal tiarap
signal reload
signal ganti_senjata
signal bidik

signal aksi(nama: String)


var arah := Vector2.ZERO

var tembak := false

@export var sensitivitas := 0.006

@export var sensitivitas_tembak := 1.0

var sedang_bidik := false

var lari_otomatis := false

var lama_tembak := 0.0

var tangan_kosong := false
var tanpa_scope := false
var mode := "darat"

const JOY_R := 85.0


const LETAK_BAWAAN := {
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
	"LEMPAR": [0.405, 0.91, 0.95, 1.0],
	"SKILL": [0.647, 0.659, 1.426, 1.0],
	"TOLONG": [0.581, 0.522, 0.878, 1.0],
	"NAIK": [0.66, 0.471, 0.887, 1.0],
	"BOOST": [0.168, 0.432, 0.71, 1.0],
	"EJECT": [0.655, 0.43, 1.0, 1.0],
	"PARASUT": [0.84, 0.62, 1.0, 1.0],
	"PENUMPANG": [0.62, 0.32, 0.9, 1.0],
	"TURUN": [0.66, 0.471, 0.93, 1.0],
	"KLAKSON": [0.91, 0.513, 0.587, 1.0],
	"PERCEPAT": [0.198, 0.455, 1.1, 1.0],
	"TERJUN": [0.725, 0.665, 1.1, 1.0],

	"PINDAH": [0.0375, 0.432, 1.14, 1.0],

	"KIRI": [0.085, 0.76, 1.0, 1.0],
	"KANAN": [0.215, 0.76, 1.0, 1.0],
	"GAS": [0.885, 0.655, 1.0, 0.71],
	"MUNDUR": [0.885, 0.87, 1.0, 0.71],
}
const KHUSUS := {"pesawat": ["EJECT"], "terjun": ["PERCEPAT", "TERJUN"], "terjun_bebas": ["PARASUT"], "parasut": [],
	"kendaraan": ["TURUN", "KLAKSON", "BOOST", "PINDAH", "KIRI", "KANAN", "GAS", "MUNDUR"], "penumpang": ["TURUN", "PINDAH"]}
const TOMBOL_KENDARAAN := ["NAIK", "PENUMPANG", "TURUN", "KLAKSON", "BOOST", "PINDAH", "KIRI", "KANAN", "GAS", "MUNDUR"]

const TOMBOL_SETIR := ["KIRI", "KANAN", "GAS", "MUNDUR"]
var _tahan := {}
const JARI := {"TEMBAK": 62.0, "TEMBAK2": 44.0, "LOMPAT": 40.0, "JONGKOK": 40.0, "TIARAP": 40.0, "TAS": 40.0,
	"GANTI": 40.0, "LARI": 42.0, "MEDIS": 40.0, "BIDIK": 38.0, "RELOAD": 34.0, "EJECT": 40.0, "PARASUT": 46.0, "SKILL": 42.0, "TOLONG": 44.0,
	"NAIK": 44.0, "PENUMPANG": 38.0, "TURUN": 42.0, "KLAKSON": 36.0, "BOOST": 50.0, "GLOO": 40.0, "LEMPAR": 38.0, "PERCEPAT": 40.0, "TERJUN": 40.0, "PINDAH": 40.0,
	"KIRI": 40.0, "KANAN": 40.0, "GAS": 40.0, "MUNDUR": 40.0}

const LABEL := {"PERCEPAT": "PERCEPAT", "TERJUN": "TERJUN", "PARASUT": "PARASUT", "EJECT": "LOMPAT", "TURUN": "TURUN", "NAIK": "NAIK"}

var _root: Control
var _joy_bg: Control
var _joy_knob: Control
var _joy_id := -1
var _joy_pusat := Vector2.ZERO
var _look_id := -1
var _look_last := Vector2.ZERO
var _fire_ids := {}
var _fire_tombol := {}
var _dasar := {}
var _putar := Vector2.ZERO
var _tombol := {}
var _ikon := {}
var _gaya := {}
var _letak := {}
var _mode_kiri := 0

func _ready() -> void:
	layer = 10
	if Engine.has_meta("sigma_hud"):
		var m: Dictionary = Engine.get_meta("sigma_hud")
		_gaya = m.get("gaya", {})
		_letak = m.get("letak", {})
		_mode_kiri = int(m.get("tembak_kiri", 0))
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	if _gaya.has("joy_bg"):
		_joy_bg = _gambar(_gaya.joy_bg, JOY_R * 1.25)
		_joy_knob = _gambar(_gaya.joy_knob, 38.0)
	else:
		_joy_bg = _bulat(JOY_R, Color(1, 1, 1, 0.1), Color(1, 1, 1, 0.35))
		_joy_knob = _bulat(36, Color(1, 1, 1, 0.4), Color(1, 1, 1, 0.0))
	for n in JARI:
		_buat_tombol(n)
	get_viewport().size_changed.connect(_atur_posisi)
	_atur_posisi()


func ambil_putar() -> Vector2:
	var p := _putar
	_putar = Vector2.ZERO
	return p

## Tata letak Fight Out (diukur dari video gameplay asli 16:9): joystick kecil kiri bawah, LARI di atasnya,
## tas & medis menempel tepi kiri, SKILL tengah-kanan, TEMBAK besar, LOMPAT & JONGKOK menempel tepi kanan.
const LETAK_FO := {
	"JOY": [0.137, 0.75, 0.85, 1.0],
	"LARI": [0.141, 0.594, 1.5, 1.0],
	"TAS": [0.014, 0.403, 1.0, 1.0],
	"MEDIS": [0.018, 0.542, 1.0, 1.0],
	"SKILL": [0.641, 0.736, 1.15, 1.0],
	"TEMBAK": [0.805, 0.771, 1.6, 1.0],
	"LOMPAT": [0.977, 0.653, 1.15, 1.0],
	"JONGKOK": [0.972, 0.847, 1.15, 1.0],
	"BIDIK": [0.93, 0.47, 1.3, 1.0],
	"TOLONG": [0.58, 0.52, 0.88, 1.0],
}
const SEMBUNYI_FO := ["TEMBAK2", "TIARAP", "GANTI", "RELOAD", "GLOO", "LEMPAR", "NAIK", "PENUMPANG"]
var fo := false

func pakai_fo() -> void:
	fo = true
	_atur_posisi()

func _letak_dari(n: String) -> Array:
	if fo and LETAK_FO.has(n):
		return LETAK_FO[n]
	return _letak.get(n, LETAK_BAWAAN[n])


func _boleh(n: String) -> bool:
	if fo and n in SEMBUNYI_FO:
		return false
	if fo and n == "BIDIK" and tanpa_scope:
		return false
	if KHUSUS.has(mode):
		return n in KHUSUS[mode]
	return not n in ["EJECT", "PARASUT", "PERCEPAT", "TERJUN", "TURUN", "KLAKSON", "BOOST", "PINDAH", "KIRI", "KANAN", "GAS", "MUNDUR"]


var skill_sisa := -1.0
var boleh_tolong := false
var boleh_naik := false
var boleh_penumpang := false
var percepat_aktif := false
var mode_gloo := false
var boost_cd := 0.0
var jumlah_gloo := 0
var jumlah_lempar := 0
var _lbl_gloo: Label
var _lbl_lempar: Label
var _lbl_cd: Label


func atur_ikon(n: String, t: Texture2D) -> void:
	if _ikon.has(n) and t:
		_ikon[n].texture = t

func atur_mode(m: String) -> void:
	mode = m
	_tahan.clear()
	if m != "darat":
		arah = Vector2.ZERO
	if m == "pesawat":
		arah = Vector2.ZERO
		_joy_id = -1
	if m != "darat":
		boleh_naik = false
		boleh_penumpang = false
	if m != "darat" and m != "penumpang":
		tembak = false
		_fire_ids.clear()
		_fire_tombol.clear()
		lari_otomatis = false
	_atur_posisi()

func _bulat(r: float, isi: Color, garis: Color) -> Panel:
	var p := Panel.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.size = Vector2(r, r) * 2.0
	var sb := StyleBoxFlat.new()
	sb.bg_color = isi
	sb.set_corner_radius_all(int(r))
	sb.border_color = garis
	sb.set_border_width_all(3 if garis.a > 0.0 else 0)
	p.add_theme_stylebox_override("panel", sb)
	_root.add_child(p)
	return p

func _gambar(t: Texture2D, r: float) -> TextureRect:
	var g := TextureRect.new()
	g.texture = t
	g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	g.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	g.size = Vector2(r, r) * 2.0
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(g)
	return g




static func buat_lapis(spec: Dictionary, r: float, ikon: Texture2D) -> Array:
	var c := Control.new()
	c.size = Vector2(r, r) * 2.0
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var k := 2.0 * r / float(spec.get("luar", 96.0))
	for l in spec.get("lapis", []):
		if l[0] == null:
			continue
		var t := TextureRect.new()
		t.texture = l[0]
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_SCALE
		t.size = Vector2(float(l[1]), float(l[1])) * k
		t.position = c.size * 0.5 - t.size * 0.5
		t.modulate = l[2] if l.size() > 2 else Color.WHITE
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.add_child(t)
	var si: Array = spec.get("ikon", [60, 60, Color.WHITE])
	var i := TextureRect.new()
	i.texture = ikon
	i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	i.size = Vector2(float(si[0]), float(si[1])) * k
	i.position = c.size * 0.5 - i.size * 0.5
	i.modulate = si[2] if si.size() > 2 else Color.WHITE
	i.mouse_filter = Control.MOUSE_FILTER_IGNORE
	i.pivot_offset = i.size * 0.5
	i.rotation = deg_to_rad(float(spec.get("putar", 0.0)))
	i.flip_h = bool(spec.get("cermin", false))
	c.add_child(i)
	return [c, i]

func _buat_tombol(nama: String) -> void:
	var r: float = JARI[nama]
	var p: Control
	var ik: Dictionary = _gaya.get("ikon", {})
	var lp: Dictionary = _gaya.get("lapis", {})
	if lp.has(nama) and ik.has(nama):
		var hasil := buat_lapis(lp[nama], r, ik[nama])
		p = hasil[0]
		_root.add_child(p)
		_ikon[nama] = hasil[1]
		if LABEL.has(nama):
			var le2 := Label.new()
			le2.text = LABEL[nama]
			le2.add_theme_font_size_override("font_size", 16)
			le2.add_theme_constant_override("outline_size", 6)
			le2.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.6))
			le2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			le2.position = Vector2(0, r * 1.95)
			le2.size = Vector2(r * 2.0, 20)
			le2.mouse_filter = Control.MOUSE_FILTER_IGNORE
			p.add_child(le2)
	elif _gaya.has("bg") and ik.has(nama):
		p = _gambar(_gaya.bg, r)
		var i := TextureRect.new()
		i.texture = ik[nama]
		i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		i.mouse_filter = Control.MOUSE_FILTER_IGNORE
		i.position = Vector2(r, r) * 0.42
		i.size = Vector2(r, r) * 1.16
		p.add_child(i)
		_ikon[nama] = i
		if LABEL.has(nama):
			var le := Label.new()
			le.text = LABEL[nama]
			le.add_theme_font_size_override("font_size", 16)
			le.add_theme_constant_override("outline_size", 6)
			le.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.6))
			le.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			le.position = Vector2(0, r * 1.95)
			le.size = Vector2(r * 2.0, 20)
			le.mouse_filter = Control.MOUSE_FILTER_IGNORE
			p.add_child(le)
	else:
		p = _bulat(r, Color(0.95, 0.3, 0.25, 0.55) if nama.begins_with("TEMBAK") else Color(1, 1, 1, 0.22), Color(1, 1, 1, 0.5))
		var l := Label.new()
		l.text = "TEMBAK" if nama == "TEMBAK2" else nama
		l.add_theme_font_size_override("font_size", 13 if r < 45 else 16)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.set_anchors_preset(Control.PRESET_FULL_RECT)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_child(l)
	_tombol[nama] = p
	if nama.begins_with("TEMBAK"):

		var d := _bulat(r, Color(0.12, 0.13, 0.16, 0.45), Color(1, 1, 1, 0.12))
		d.visible = false
		_root.move_child(d, p.get_index())
		_dasar[nama] = d

func _atur_posisi() -> void:
	var s := get_viewport().get_visible_rect().size
	var k := clampf(minf(s.x, s.y) / 720.0, 0.75, 1.6)
	for n in _tombol:
		var p: Control = _tombol[n]
		var l := _letak_dari(n)
		var sk := k * float(l[2])
		p.scale = Vector2(sk, sk)
		p.modulate.a = float(l[3])
		p.visible = float(l[3]) > 0.05 and _boleh(n)
		p.position = Vector2(float(l[0]) * s.x, float(l[1]) * s.y) - p.size * 0.5 * sk
		if _dasar.has(n):
			_dasar[n].scale = p.scale
			_dasar[n].position = p.position
			_dasar[n].modulate.a = p.modulate.a
			if not n in _fire_tombol.values():
				_dasar[n].visible = false
	var lj := _letak_dari("JOY")
	var kj := k * float(lj[2])
	_joy_bg.scale = Vector2(kj, kj)
	_joy_knob.scale = Vector2(kj, kj)
	_joy_bg.modulate.a = float(lj[3])
	_joy_knob.modulate.a = float(lj[3])
	_joy_bg.visible = mode != "pesawat" and mode != "penumpang" and mode != "kendaraan"
	_joy_knob.visible = mode != "pesawat" and mode != "penumpang" and mode != "kendaraan"
	if _joy_id == -1:
		_tampil_joy(Vector2(float(lj[0]) * s.x, float(lj[1]) * s.y), Vector2.ZERO)

	TataLetak.pasang(_root, "kontrol_sentuh", true)

func _process(delta: float) -> void:
	lama_tembak = lama_tembak + delta if tembak else 0.0
	if lari_otomatis and _joy_id == -1:
		arah = Vector2(0, -1)

	if _tombol.has("TEMBAK2"):
		_tombol["TEMBAK2"].visible = (_mode_kiri == 0 or sedang_bidik or tangan_kosong) and float(_letak_dari("TEMBAK2")[3]) > 0.05 and _boleh("TEMBAK2")
	if _gaya.has("ikon_tangan"):
		for n in ["TEMBAK", "TEMBAK2"]:
			if _ikon.has(n):
				_ikon[n].texture = (_gaya.ikon.get("GLOO", _gaya.ikon_tangan) if mode_gloo else (_gaya.ikon_tangan if tangan_kosong else _gaya.ikon[n]))
	if _ikon.has("LARI") and _gaya.has("ikon_lari_aktif"):
		_ikon["LARI"].texture = _gaya.ikon_lari_aktif if lari_otomatis else _gaya.ikon.LARI
	if _tombol.has("SKILL"):
		var tb: Control = _tombol["SKILL"]
		tb.visible = skill_sisa >= 0.0 and float(_letak_dari("SKILL")[3]) > 0.05 and _boleh("SKILL")
		if tb.visible:
			if _lbl_cd == null:
				_lbl_cd = Label.new()
				_lbl_cd.add_theme_font_size_override("font_size", 26)
				_lbl_cd.add_theme_constant_override("outline_size", 8)
				_lbl_cd.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
				_lbl_cd.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				_lbl_cd.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				_lbl_cd.set_anchors_preset(Control.PRESET_FULL_RECT)
				_lbl_cd.mouse_filter = Control.MOUSE_FILTER_IGNORE
				tb.add_child(_lbl_cd)
			_lbl_cd.text = str(ceili(skill_sisa)) if skill_sisa > 0.0 else ""
			_warnai(tb, Color(0.45, 0.45, 0.5) if skill_sisa > 0.0 else Color.WHITE)
	if _tombol.has("TOLONG"):
		_tombol["TOLONG"].visible = boleh_tolong and _boleh("TOLONG")
	if _ikon.has("PERCEPAT") and _gaya.has("ikon_percepat_aktif"):
		_ikon["PERCEPAT"].texture = _gaya.ikon_percepat_aktif if percepat_aktif else _gaya.ikon.PERCEPAT
	if _tombol.has("BOOST"):
		_warnai(_tombol["BOOST"], Color(0.45, 0.45, 0.5) if boost_cd > 0.0 else Color.WHITE)
	if _tombol.has("GLOO"):
		var tg: Control = _tombol["GLOO"]
		_warnai(tg, Color(1.0, 0.8, 0.3) if mode_gloo else Color.WHITE)
		tg.visible = (jumlah_gloo > 0 or mode_gloo) and float(_letak_dari("GLOO")[3]) > 0.05 and _boleh("GLOO")
		if tg.visible:
			if _lbl_gloo == null:
				_lbl_gloo = Label.new()
				_lbl_gloo.add_theme_font_size_override("font_size", 18)
				_lbl_gloo.add_theme_constant_override("outline_size", 6)
				_lbl_gloo.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
				_lbl_gloo.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
				_lbl_gloo.position = Vector2(0, tg.size.y * 0.62)
				_lbl_gloo.size = Vector2(tg.size.x * 0.95, 22)
				_lbl_gloo.mouse_filter = Control.MOUSE_FILTER_IGNORE
				tg.add_child(_lbl_gloo)
			_lbl_gloo.text = "∞" if jumlah_gloo >= 99 else str(jumlah_gloo)
	if _tombol.has("LEMPAR"):
		var tl: Control = _tombol["LEMPAR"]
		tl.visible = jumlah_lempar > 0 and float(_letak_dari("LEMPAR")[3]) > 0.05 and _boleh("LEMPAR")
		if tl.visible:
			if _lbl_lempar == null:
				_lbl_lempar = Label.new()
				_lbl_lempar.add_theme_font_size_override("font_size", 18)
				_lbl_lempar.add_theme_constant_override("outline_size", 6)
				_lbl_lempar.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
				_lbl_lempar.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
				_lbl_lempar.position = Vector2(0, tl.size.y * 0.62)
				_lbl_lempar.size = Vector2(tl.size.x * 0.95, 22)
				_lbl_lempar.mouse_filter = Control.MOUSE_FILTER_IGNORE
				tl.add_child(_lbl_lempar)
			_lbl_lempar.text = str(jumlah_lempar)
	if _tombol.has("NAIK"):
		_tombol["NAIK"].visible = boleh_naik and _boleh("NAIK")
		_tombol["PENUMPANG"].visible = boleh_penumpang and _boleh("PENUMPANG")
	if _tombol.has("BIDIK"):

		_tombol["BIDIK"].visible = not tangan_kosong and not tanpa_scope and float(_letak_dari("BIDIK")[3]) > 0.05 and _boleh("BIDIK")
	if _ikon.has("BIDIK") and _gaya.has("ikon_bidik_aktif"):
		_ikon["BIDIK"].texture = _gaya.ikon_bidik_aktif if sedang_bidik else _gaya.ikon.BIDIK

func _tampil_joy(pusat: Vector2, geser: Vector2) -> void:
	var k := _joy_bg.scale.x
	_joy_bg.position = pusat - _joy_bg.size * 0.5 * k
	_joy_knob.position = pusat + geser - _joy_knob.size * 0.5 * k

func _tombol_di(p: Vector2) -> String:
	for n in _tombol:
		var c: Control = _tombol[n]
		if not c.visible:
			continue
		var r := c.size.x * 0.5 * c.scale.x
		if p.distance_to(c.position + Vector2(r, r)) <= r * 1.15:
			return n
	return ""


func aktifkan(nyala: bool) -> void:
	if visible == nyala:
		return
	visible = nyala
	if not nyala:
		arah = Vector2.ZERO
		tembak = false
		_fire_ids.clear()
		_fire_tombol.clear()
		for n in _dasar:
			_lepas_tombol(n)
		_joy_id = -1
		_look_id = -1
		lari_otomatis = false
		_atur_posisi()

func _input(e: InputEvent) -> void:
	if not visible:
		return
	if e is InputEventScreenTouch:
		_sentuh(e.index, e.position, e.pressed)
	elif e is InputEventScreenDrag:
		_geser(e.index, e.position)

func _sentuh(id: int, p: Vector2, tekan: bool) -> void:
	var s := get_viewport().get_visible_rect().size
	if tekan:
		var t := _tombol_di(p)
		if t.begins_with("TEMBAK"):
			_fire_ids[id] = p
			_fire_tombol[id] = t
			tembak = true
			_geser_tombol(t, p)
		elif t in TOMBOL_SETIR:
			_tahan[id] = t
			_setir()
		elif t != "":
			match t:
				"LOMPAT": lompat.emit()
				"JONGKOK": jongkok.emit()
				"RELOAD": reload.emit()
				"GANTI": ganti_senjata.emit()
				"BIDIK": bidik.emit()
				"LARI":
					lari_otomatis = not lari_otomatis
					if not lari_otomatis:
						arah = Vector2.ZERO
					aksi.emit(t)
				"TIARAP": tiarap.emit()
				_: aksi.emit(t)
		elif p.x < s.x * 0.45 and _joy_id == -1 and mode != "pesawat" and mode != "kendaraan":
			lari_otomatis = false
			_joy_id = id
			_joy_pusat = p
			_tampil_joy(p, Vector2.ZERO)
		elif _look_id == -1:
			_look_id = id
			_look_last = p
	else:
		if _tahan.has(id):
			_tahan.erase(id)
			_setir()
		elif id == _joy_id:
			_joy_id = -1
			arah = Vector2.ZERO
			_atur_posisi()
		elif id == _look_id:
			_look_id = -1
		elif _fire_ids.has(id):
			_fire_ids.erase(id)
			var n: String = _fire_tombol.get(id, "")
			_fire_tombol.erase(id)
			tembak = not _fire_ids.is_empty()
			if n != "" and not n in _fire_tombol.values():
				_lepas_tombol(n)


func _setir() -> void:
	var v := Vector2.ZERO
	for n in _tahan.values():
		match n:
			"KIRI": v.x -= 1.0
			"KANAN": v.x += 1.0
			"GAS": v.y -= 1.0
			"MUNDUR": v.y += 1.0
	arah = v.clamp(Vector2(-1, -1), Vector2(1, 1))
	for n in TOMBOL_SETIR:
		if _tombol.has(n):
			_warnai(_tombol[n], Color(1.3, 1.3, 1.3) if n in _tahan.values() else Color.WHITE)

func _geser(id: int, p: Vector2) -> void:
	if _tahan.has(id):
		var t := _tombol_di(p)
		if t in TOMBOL_SETIR and t != _tahan[id]:
			_tahan[id] = t
			_setir()
		return
	if id == _joy_id:
		var k := _joy_bg.scale.x
		var d := (p - _joy_pusat).limit_length(JOY_R * k)
		arah = d / (JOY_R * k)
		_tampil_joy(_joy_pusat, d)
	elif id == _look_id:
		_putar += (p - _look_last) * sensitivitas
		_look_last = p
	elif _fire_ids.has(id):

		var d: Vector2 = p - _fire_ids[id]
		_putar += d * sensitivitas * sensitivitas_tembak
		_fire_ids[id] = p
		_geser_tombol(_fire_tombol.get(id, ""), p)



func _warnai(c: Control, w: Color) -> void:
	c.self_modulate = w
	for ch in c.get_children():
		if ch is TextureRect:
			(ch as TextureRect).self_modulate = w

func _geser_tombol(n: String, jari: Vector2) -> void:
	if not _tombol.has(n) or not _dasar.has(n):
		return
	var p: Control = _tombol[n]
	var d: Control = _dasar[n]
	var r := p.size.x * 0.5 * p.scale.x
	var pusat := d.position + Vector2(r, r)
	p.position = pusat + (jari - pusat).limit_length(r * 0.55) - Vector2(r, r)
	_warnai(p, Color(1.25, 1.25, 1.25))
	d.visible = p.visible

func _lepas_tombol(n: String) -> void:
	if not _tombol.has(n) or not _dasar.has(n):
		return
	var p: Control = _tombol[n]
	var t := p.create_tween()
	t.tween_property(p, "position", (_dasar[n] as Control).position, 0.08)
	_warnai(p, Color.WHITE)
	_dasar[n].visible = false
