extends Control
class_name LoginHarian
## Popup "HADIAH LOGIN HARIAN" saat masuk lobi (acuan: UIActivityOpenSignInPopup + video).
## Poster dibuat ulang: potret Kyle, 7 kartu hari dari EventSigma.LOGIN, tanggal event, GO -> halaman Event,
## centang "Tidak ada tips lagi hari ini" (disimpan per hari di d.login_popup).

const HIJAU_TEKS := Color(0.212, 1.0, 0.605)
const KOL := [-82.0, 54.0, 189.0, 325.0]
static var _sudah_sesi := false

var lobi
var _centang := false
var _kotak_centang: Control
var _isi: Control

## Dipanggil dari lobi: tampil sekali per sesi aplikasi, kecuali dicentang "tidak lagi hari ini".
static func coba_tampil(l) -> void:
	var d := SesiSigma.d
	if _sudah_sesi or str(d.get("login_popup", "")) == EventSigma.hari_ini():
		return
	_sudah_sesi = true
	var p := LoginHarian.new()
	p.lobi = l
	l.ui.add_child(p)

static func catat_login() -> void:
	var d := SesiSigma.d
	var h := EventSigma.hari_ini()
	if str(d.get("event_mulai", "")) == "" or EventSigma._selisih_hari(str(d.event_mulai), h) >= EventSigma.HARI_EVENT:
		d.event_mulai = h
		d.event_login = []
		d.event_ambil = []
	if not d.event_login.has(h):
		d.event_login.append(h)
	SesiSigma.simpan()

func _ready() -> void:
	name = "LoginHarian"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	catat_login()
	var mask := ColorRect.new()
	mask.color = Color(0, 0, 0, 0.64)
	mask.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mask.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(mask)
	_isi = NguiSigma.akar(self, 0.5, "Isi")
	var lebar := get_viewport_rect().size.x / NguiSigma.K
	_isi.scale = Vector2.ONE * NguiSigma.K * minf(1.0, lebar / 1400.0)
	_poster()
	_bawah()
	_konfeti()
	_isi.pivot_offset = Vector2.ZERO
	var s := _isi.scale
	_isi.scale = s * 0.85
	modulate.a = 0.0
	var tw := create_tween().set_parallel()
	tw.tween_property(self, "modulate:a", 1.0, 0.15)
	tw.tween_property(_isi, "scale", s, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	UISigma.suara("SFX_UI_Common_Enter")

func _panel(x: float, y: float, w: float, h: float, a: Color, b: Color, tepi := Color(0, 0, 0, 0), lebar_tepi := 0, sudut := 10, miring := 0.0) -> Control:
	var p := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = a
	sb.border_color = tepi
	sb.set_border_width_all(lebar_tepi)
	sb.set_corner_radius_all(sudut)
	sb.skew = Vector2(miring, 0)
	p.add_theme_stylebox_override("panel", sb)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.position = NguiSigma.pos(4, x, y, w, h)
	p.size = Vector2(w, h)
	_isi.add_child(p)
	if b != a:
		var g := NguiSigma.gradien(p, w * 0.5, -h * 0.5, w - lebar_tepi * 2 - 4, h - lebar_tepi * 2 - 4, a, b, Vector2(0.3, 1))
		g.position = Vector2(lebar_tepi + 2, lebar_tepi + 2)
		g.modulate.a = 0.85
	return p

func _poster() -> void:
	var d := SesiSigma.d
	# panel utama: biru-tosca berbingkai kuning, sedikit miring seperti poster asli
	_panel(66, 61, 732, 376, Color(0.28, 0.86, 0.86), Color(0.2, 0.55, 0.96), Color(0.98, 0.93, 0.35), 5, 14, -0.04)
	_panel(66, 61, 700, 344, Color(1, 1, 1, 0.08), Color(1, 1, 1, 0.08), Color(1, 1, 1, 0.35), 2, 10, -0.04)
	# judul pita merah muda
	_panel(70, 238, 500, 70, Color(0.98, 0.42, 0.66), Color(1.0, 0.72, 0.86), Color(1, 1, 1, 0.9), 3, 6, -0.12)
	NguiSigma.teks(_isi, "HADIAH LOGIN HARIAN", 70, 240, 480, 38, Color.WHITE, 4, 4)
	# potret Kyle di kiri
	NguiSigma.ikon(_isi, "SG_Portrait_Character_KYLE", -275, 70, 270, 404)
	# tanggal event
	var t0 := Time.get_unix_time_from_datetime_string(str(d.event_mulai) + "T00:00:00")
	var bln := ["", "Jan", "Feb", "Mar", "Apr", "Mei", "Jun", "Jul", "Agu", "Sep", "Okt", "Nov", "Des"]
	var a := Time.get_date_dict_from_unix_time(int(t0))
	var b := Time.get_date_dict_from_unix_time(int(t0) + (EventSigma.HARI_EVENT - 1) * 86400)
	_panel(-276, -94, 130, 32, Color(0.95, 0.3, 0.42), Color(0.95, 0.3, 0.42), Color(1, 0.9, 0.3), 2, 2, -0.15)
	NguiSigma.teks(_isi, "%d %s - %d %s" % [a.day, bln[a.month], b.day, bln[b.month]], -276, -94, 128, 15, Color.WHITE, 4, 1)
	# 7 kartu hari
	for i in EventSigma.LOGIN.size():
		var r: Array = EventSigma.LOGIN[i]
		var besar := i == 6
		var p := Vector2(KOL[i], 122) if i < 4 else (Vector2(KOL[i - 4] - 20, -27) if not besar else Vector2(243, -27))
		var w := 264.0 if besar else 128.0
		var h := 122.0
		var sudah: bool = d.event_ambil.has("login%d" % i)
		var bisa: bool = i < d.event_login.size() and not sudah
		if besar:
			_panel(p.x, p.y, w, h, Color(0.99, 0.45, 0.42), Color(1.0, 0.72, 0.52), Color(1, 0.95, 0.5), 3, 6, -0.04)
			NguiSigma.ikon(_isi, r[3], p.x, p.y + 8, 200, 80, EventSigma.warna_ikon(r[3]))
		else:
			_panel(p.x, p.y, w, h, Color(0.55, 0.95, 0.68), Color(0.36, 0.82, 0.8), Color.WHITE, 3, 6, -0.04)
			NguiSigma.ikon(_isi, r[3], p.x, p.y + 10, 70, 66, EventSigma.warna_ikon(r[3]))
			_panel(p.x, p.y - h * 0.5 + 15, w - 8, 24, Color(0.2, 0.52, 0.95), Color(0.2, 0.52, 0.95), Color(0, 0, 0, 0), 0, 4, -0.04)
		var nama: String = r[4].to_upper() + (" *%d" % int(r[2]) if int(r[2]) > 1 else "")
		NguiSigma.teks(_isi, nama, p.x, p.y - h * 0.5 + 15, w - 4, 10, Color.WHITE, 4, 2)
		_panel(p.x + w * 0.5 - 34, p.y + h * 0.5 - 12, 60, 20, Color(0.45, 0.95, 0.7) if besar else Color(1.0, 0.62, 0.88), Color(0.45, 0.95, 0.7) if besar else Color(1.0, 0.62, 0.88), Color(0, 0, 0, 0), 0, 2, -0.2)
		NguiSigma.teks(_isi, "DAY %d" % (i + 1), p.x + w * 0.5 - 34, p.y + h * 0.5 - 12, 60, 13, Color(0.35, 0.12, 0.45), 4)
		if sudah:
			_panel(p.x, p.y, w, h, Color(0, 0, 0, 0.5), Color(0, 0, 0, 0.5), Color(0, 0, 0, 0), 0, 6, -0.04)
			NguiSigma.ikon(_isi, "SG_Icon_Inputer_Check_Shadow", p.x, p.y + 6, 54, 46)
		elif bisa:
			var kilau := _panel(p.x, p.y, w + 6, h + 6, Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(1, 0.95, 0.3), 4, 8, -0.04)
			var tw := kilau.create_tween().set_loops()
			tw.tween_property(kilau, "modulate:a", 0.25, 0.6)
			tw.tween_property(kilau, "modulate:a", 1.0, 0.6)
	# tombol tutup
	NguiSigma.ikon(_isi, "SG_UI_Common_Window_Close_Icon", 556, 276, 40, 36, Color(1, 0.35, 0.35))
	NguiSigma.sentuh(_isi, 556, 276, 70, 64, tutup)

func _bawah() -> void:
	_panel(523, -95, 262, 66, Color(0.12, 0.1, 0.05, 0.85), Color(0.12, 0.1, 0.05, 0.85), Color(0.85, 0.7, 0.2), 2, 4)
	NguiSigma.teks(_isi, "Bergabunglah dalam pertempuran untuk memulai petualanganmu di Sigmax!", 523, -95, 248, 13, Color(1, 0.85, 0.3), 4, 0, true)
	NguiSigma.sp(_isi, "SG_UI_Btn_02_Mid_Normal", 397, -150, 205, 38)
	NguiSigma.teks(_isi, "GO", 397, -150, 180, 18, Color(0.06, 0.29, 0.13))
	NguiSigma.sentuh(_isi, 397, -150, 210, 44, _go)
	_kotak_centang = NguiSigma.wadah(_isi, "Centang")
	_gambar_centang()
	NguiSigma.teks(_isi, "Tidak ada tips lagi hari ini", 330, -224, 300, 15, HIJAU_TEKS, 3, 2)
	NguiSigma.sentuh(_isi, 300, -224, 320, 40, func():
		_centang = not _centang
		_gambar_centang(), 3)

func _gambar_centang() -> void:
	NguiSigma.kosongkan(_kotak_centang)
	NguiSigma.sp(_kotak_centang, "SG_UI_White", 307, -224, 26, 26, Color(0.25, 0.55, 0.95))
	if _centang:
		NguiSigma.ikon(_kotak_centang, "SG_Icon_goods_Check", 307, -222, 24, 20)

func _konfeti() -> void:
	var warna := [Color(1, 0.4, 0.6), Color(0.4, 0.9, 1), Color(1, 0.9, 0.3), Color(0.6, 1, 0.5)]
	for i in 18:
		var c := ColorRect.new()
		c.color = warna[i % 4]
		c.size = Vector2(6, 12)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.position = Vector2(randf_range(-560, 620), randf_range(-330, -250))
		c.rotation = randf() * TAU
		_isi.add_child(c)
		var tw := c.create_tween().set_loops()
		var t := randf_range(3.0, 6.0)
		tw.tween_property(c, "position:y", 360.0, t).from(randf_range(-380, -300))
		tw.parallel().tween_property(c, "rotation", c.rotation + TAU, t)

func _simpan_centang() -> void:
	if _centang:
		SesiSigma.d.login_popup = EventSigma.hari_ini()
		SesiSigma.simpan()

func tutup() -> void:
	_simpan_centang()
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.12)
	tw.tween_callback(queue_free)

func _go() -> void:
	_simpan_centang()
	queue_free()
	var ev := EventSigma.new()
	lobi.buka_halaman(ev)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_inside_tree():
		tutup.call_deferred()
