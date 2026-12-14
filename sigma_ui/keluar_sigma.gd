extends Control
class_name KeluarSigma

const FONT: = preload("res://sigma_ui/font/GFF-Latin-Bold.ttf")
const BIRU := Color(0.30, 0.67, 0.92)
const ABU := Color(0.92, 0.92, 0.93)
const TEKS := Color(0.09, 0.15, 0.34)
const HIJAU := Color(0.55, 0.88, 0.32)
const OVERLAY := Color(0.0, 0.0, 0.03, 0.38)

var _banner := Rect2()
var _judul: Label
var _isi: Label
var _batal: Button
var _keluar: Button
var _t_buka := 0
var _tutup_mulai := false

var judul_teks := "Tips"
var pesan_teks := "Keluar dari game?"
var teks_batal := "BATAL"
var teks_keluar := "KELUAR"
var aksi_keluar := Callable()

static func buka(induk: Node, judul: String, pesan: String, aksi: Callable, teks_ya := "KELUAR") -> KeluarSigma:
	var k := KeluarSigma.new()
	k.judul_teks = judul
	k.pesan_teks = pesan
	k.teks_keluar = teks_ya
	k.aksi_keluar = aksi
	induk.add_child(k)
	return k

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	name = "KeluarSigma"
	add_to_group("keluar_sigma")
	_t_buka = Time.get_ticks_msec()
	UISigma.suara("SFX_UI_Click_Lobby_Popup", -2.0)

	_judul = UISigma.label(judul_teks, 38, TEKS, 0)
	_judul.add_theme_font_override("font", FONT)
	add_child(_judul)

	_isi = UISigma.label(pesan_teks, 24, TEKS, 0)
	_isi.add_theme_font_override("font", FONT)
	_isi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_isi)

	_batal = UISigma.tombol(teks_batal, "SG_UI_Btn_01_Big", Vector2(156, 52), 22)
	_batal.add_theme_font_override("font", FONT)
	_batal.pressed.connect(_tutup)
	add_child(_batal)

	_keluar = UISigma.tombol(teks_keluar, "SG_UI_Btn_02_Big", Vector2(156, 52), 22)
	_keluar.add_theme_font_override("font", FONT)
	_keluar.pressed.connect(_konfirmasi)
	add_child(_keluar)

	resized.connect(_susun)
	_susun()
	modulate.a = 0.0
	var tw: = create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.12)

func _susun() -> void:
	if size.x <= 1.0 or size.y <= 1.0:
		return
	var bw: float = size.x
	var bh: float = minf(size.y * 0.42, 300.0)
	var x0: float = 0.0
	var y0: float = (size.y - bh) * 0.5
	_banner = Rect2(x0, y0, bw, bh)

	var tx: float = x0 + bw * 0.42
	var tw: float = bw - (tx - x0) - bw * 0.16
	_judul.position = Vector2(tx, y0 + bh * 0.11)
	_judul.size = Vector2(tw, 52.0)
	_isi.position = Vector2(tx, y0 + bh * 0.33)
	_isi.size = Vector2(tw, 72.0)

	var bb: float = 156.0
	var gap: float = bw * 0.019
	var kanan: float = x0 + bw - bw * 0.128
	var by: float = y0 + bh - 52.0 - 26.0
	_keluar.position = Vector2(kanan - bb, by)
	_keluar.size = Vector2(bb, 52.0)
	_batal.position = Vector2(kanan - bb * 2.0 - gap, by)
	_batal.size = Vector2(bb, 52.0)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), OVERLAY)
	if _banner.size.x <= 1.0:
		return
	var x0: = _banner.position.x
	var y0: = _banner.position.y
	var w: = _banner.size.x
	var h: = _banner.size.y

	draw_rect(_banner, ABU)
	var p: = PackedVector2Array([
		Vector2(x0, y0),
		Vector2(x0 + w * 0.34, y0),
		Vector2(x0 + w * 0.55, y0 + h),
		Vector2(x0, y0 + h),
	])
	draw_colored_polygon(p, BIRU)

	var kiri: = Vector2(x0 + w * 0.08, y0 + h * 0.70)
	_lingkaran(kiri, 24.0, Color(1, 1, 1, 0.20), false)
	_lingkaran(kiri, 44.0, Color(1, 1, 1, 0.14), false)
	_lingkaran(kiri, 64.0, Color(1, 1, 1, 0.09), false)
	_titik_lingkaran(kiri, 84.0, 18, Color(1, 1, 1, 0.22))
	_titik_lingkaran(kiri, 104.0, 22, Color(1, 1, 1, 0.13))

	var kanan: = Vector2(x0 + w - 4.0, y0 + h * 0.45)
	_lingkaran(kanan, 28.0, Color(0.55, 0.82, 0.97, 0.35), true)
	_lingkaran(kanan, 48.0, Color(0.55, 0.82, 0.97, 0.28), true)
	_lingkaran(kanan, 68.0, Color(0.55, 0.82, 0.97, 0.20), true)
	_titik_lingkaran(kanan, 88.0, 16, Color(0.55, 0.82, 0.97, 0.35))
	_titik_lingkaran(kanan, 108.0, 20, Color(0.55, 0.82, 0.97, 0.22))

	draw_rect(Rect2(Vector2(_judul.position.x, _judul.position.y + 46.0), Vector2(40, 4)), HIJAU)
	draw_rect(_banner, Color(0.10, 0.16, 0.30, 0.45), false, 2.0)

func _lingkaran(c: Vector2, r: float, w: Color, setengah: bool) -> void:
	if setengah:
		draw_arc(c, r, PI * 0.5, PI * 1.5, 64, w, 2.0, true)
	else:
		draw_arc(c, r, 0.0, TAU, 64, w, 2.0, true)

func _titik_lingkaran(c: Vector2, r: float, n: int, w: Color) -> void:
	var dalam: = _banner.grow( -2.0)
	for i in n:
		var a: = TAU * float(i) / float(n)
		var p: = c + Vector2(cos(a), sin(a)) * r
		if dalam.has_point(p):
			draw_circle(p, 2.4, w)

func _gui_input(e: InputEvent) -> void:
	if _tutup_mulai:
		return
	var lepas: = false
	if e is InputEventMouseButton:
		lepas = not (e as InputEventMouseButton).pressed
	elif e is InputEventScreenTouch:
		lepas = not (e as InputEventScreenTouch).pressed
	if lepas and Time.get_ticks_msec() - _t_buka > 400:
		if not _banner.has_point(get_local_mouse_position()):
			_tutup()

func _konfirmasi() -> void:
	if _tutup_mulai:
		return
	var aksi := aksi_keluar
	_tutup()
	if aksi.is_valid():
		aksi.call()

func _tutup() -> void:
	if _tutup_mulai:
		return
	_tutup_mulai = true
	var tw: = create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.12)
	tw.tween_callback(queue_free)
