extends HalamanSigma
class_name SuratSigma




const MAKS := 50
const TEKS_KERTAS := Color(0.16, 0.17, 0.3)

const PENGIRIM := "Limited Studio"
const SURAT := [
	{"id": "ls_sambut", "judul": "Selamat datang dari Limited Studio!", "jam": 15, "hadiah": 0,
		"isi": "Hai player,\n\nTerima kasih sudah memainkan Sigma: Frontline: Fire Control, game buatan Limited Studio.\n\nGame ini masih terus kami kembangkan. Mode yang sudah bisa dimainkan: FIGHT OUT 4v4, FO-RANK, TDM, dan latihan.\n\nFitur Chat GLOBAL sedang dalam perbaikan dan akan segera hadir.\n\nKalau menemukan bug atau punya saran, kirim lewat tab UMPAN BALIK di menu Surat ini.\n\nSelamat bertempur!\n- Tim Limited Studio"},
	{"id": "ls_hadiah", "judul": "Hadiah dari Limited Studio", "jam": 2, "hadiah": 500,
		"isi": "Hai player,\n\nSebagai ucapan terima kasih, Limited Studio memberikan hadiah kecil untuk memulai petualanganmu.\n\nPakai emasnya untuk membeli perlengkapan di Toko, lalu coba FIGHT OUT bersama teman-temanmu!\n\nAmbil hadiahmu dengan tombol AMBIL di bawah.\n\n- Tim Limited Studio"},
]

var _tab := 0
var _pilih := 0
var _daftar: VBoxContainer
var _jumlah: Label
var _kiri: Control
var _kertas: Control
var _isi_kertas: Control
var _tombol_tab := []
var _btn_hapus: Button
var _btn_hapus_semua: Button
var _btn_ambil_semua: Button

func _init() -> void:
	judul = "SURAT"

func _ready() -> void:
	super._ready()
	var d := SesiSigma.d
	if not d.has("surat_baca"):
		d["surat_baca"] = []
	if not d.has("surat_hapus"):
		d["surat_hapus"] = []

	var gelap := ColorRect.new()
	gelap.name = "Latar"
	gelap.color = Color(0.11, 0.12, 0.3, 0.93)
	gelap.set_anchors_preset(Control.PRESET_FULL_RECT)
	gelap.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(gelap)
	_buat_tab()
	_buat_judul()
	_buat_kiri()
	_buat_kertas()
	_buat_tombol()
	_pilih_tab(0)

func _surat() -> Array:
	return SURAT.filter(func(s): return not SesiSigma.d.surat_hapus.has(s.id))

func _diambil(s: Dictionary) -> bool:
	return int(s.hadiah) <= 0 or SesiSigma.d.misi_ambil.has(s.id)



func _buat_tab() -> void:
	var h := HBoxContainer.new()
	h.name = "Tab"
	h.add_theme_constant_override("separation", 0)
	for i in 2:
		var b := Button.new()
		b.name = ["TabSurat", "TabLaporan"][i]
		b.custom_minimum_size = Vector2(176, 36)
		var isi := HBoxContainer.new()
		isi.alignment = BoxContainer.ALIGNMENT_CENTER
		isi.add_theme_constant_override("separation", 14)
		isi.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		isi.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(isi)
		isi.add_child(UISigma.gambar("SG_UI_Icon_Mail_new" if i == 0 else "SG_UI_Mail_envelope_report", Vector2(30, 22)))
		var l := UISigma.label("SURAT" if i == 0 else "UMPAN BALIK\nLAPORAN", 16 if i == 0 else 12, Color.WHITE, 2)
		l.add_theme_constant_override("line_spacing", -3)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		isi.add_child(l)
		var t := i
		b.pressed.connect(func(): _pilih_tab(t))
		h.add_child(b)
		_tombol_tab.append(b)
	jangkar(h, 0, 0, 14, 17)

func _buat_judul() -> void:
	var h := HBoxContainer.new()
	h.name = "Judul"
	h.add_theme_constant_override("separation", 14)
	h.add_child(UISigma.label("SURAT", 20))
	var x := UISigma.tombol_gambar("SG_UI_Common_Window_Close_Icon", Vector2(30, 26))
	x.modulate = Color(1, 0.3, 0.3)
	x.pressed.connect(tutup)
	h.add_child(x)
	jangkar(h, 1, 0, -18, 20)

func _pilih_tab(i: int) -> void:
	_tab = i
	for k in _tombol_tab.size():
		var b: Button = _tombol_tab[k]
		var aktif := k == i
		gaya(b, "SG_UI_White3", Color(0.27, 0.82, 0.95) if aktif else Color(0.1, 0.12, 0.26, 0.95), Vector4.ZERO)
		var l: Label = b.get_child(0).get_child(1)
		l.add_theme_color_override("font_color", Color(0.05, 0.12, 0.3) if aktif else Color(0.75, 0.78, 0.9))
		l.add_theme_constant_override("outline_size", 0)
		(b.get_child(0).get_child(0) as CanvasItem).modulate = Color(0.05, 0.12, 0.3) if aktif else Color(0.75, 0.78, 0.9)
	_kiri.visible = i == 0
	_btn_hapus_semua.visible = i == 0
	_btn_ambil_semua.visible = i == 0
	_btn_hapus.visible = i == 0
	_segarkan()



func _buat_kiri() -> void:
	_kiri = kotak(Color(0.1, 0.12, 0.28, 0.96), Vector2(356, 475))
	_kiri.name = "Daftar"
	_kiri.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_kiri)
	_kiri.anchor_bottom = 1.0
	_kiri.offset_left = 14
	_kiri.offset_right = 370
	_kiri.offset_top = 70
	_kiri.offset_bottom = -47
	var gul := ScrollContainer.new()
	gul.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_kiri.add_child(gul)
	gul.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	gul.offset_bottom = -38
	_daftar = VBoxContainer.new()
	_daftar.add_theme_constant_override("separation", 6)
	_daftar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gul.add_child(_daftar)
	var kaki := kotak(Color(0.07, 0.08, 0.2, 1.0), Vector2(356, 38))
	kaki.name = "Kaki"
	_kiri.add_child(kaki)
	kaki.anchor_top = 1.0
	kaki.anchor_bottom = 1.0
	kaki.anchor_right = 1.0
	kaki.offset_top = -38
	kaki.offset_bottom = 0
	kaki.offset_left = 0
	kaki.offset_right = 0
	_jumlah = UISigma.label("Surat: 0/50", 15, Color(0.85, 0.88, 0.97), 2)
	_jumlah.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_jumlah.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_jumlah.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	kaki.add_child(_jumlah)

func _item(s: Dictionary, i: int) -> Button:
	var aktif := i == _pilih
	var b := Button.new()
	b.custom_minimum_size = Vector2(356, 90)
	gaya(b, "SG_UI_White3", Color(0.3, 0.83, 0.96) if aktif else Color(0.17, 0.21, 0.43), Vector4.ZERO)
	var baca: bool = SesiSigma.d.surat_baca.has(s.id)
	var ikon := UISigma.gambar("SG_UI_Mail_Have read" if baca else "SG_UI_Mail_unread", Vector2(34, 29),
			Color(0.08, 0.15, 0.35) if aktif else Color.WHITE)
	di(b, ikon, Vector2(26, 26), Vector2(34, 29))
	if not _diambil(s):
		di(b, UISigma.gambar("SG_UI_Mail_giftA", Vector2(17, 19)), Vector2(50, 48), Vector2(17, 19))
	var t := UISigma.label(s.judul, 19, Color.WHITE, 3)
	t.clip_text = true
	t.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	di(b, t, Vector2(74, 18), Vector2(270, 28))
	di(b, UISigma.gambar("SG_UI_Icon_Time", Vector2(15, 15), Color(0.08, 0.15, 0.35) if aktif else Color.WHITE), Vector2(74, 53), Vector2(15, 15))
	di(b, UISigma.label("%dh" % int(s.jam), 14, Color(0.08, 0.15, 0.35) if aktif else Color.WHITE, 0), Vector2(93, 50))
	di(b, UISigma.label(PENGIRIM, 14, Color(0.08, 0.15, 0.35) if aktif else Color(0.75, 0.8, 0.95), 0), Vector2(150, 50))
	if aktif:
		var garis := ColorRect.new()
		garis.color = UISigma.KUNING
		garis.mouse_filter = Control.MOUSE_FILTER_IGNORE
		di(b, garis, Vector2(352, 0), Vector2(4, 90))
	b.pressed.connect(func():
		_pilih = i
		_segarkan())
	return b



func _buat_kertas() -> void:
	_kertas = Control.new()
	_kertas.name = "Kertas"
	_kertas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_kertas)
	_kertas.anchor_left = 0.0
	_kertas.anchor_right = 1.0
	_kertas.anchor_bottom = 1.0
	_kertas.offset_left = 372
	_kertas.offset_right = -20
	_kertas.offset_top = 70
	_kertas.offset_bottom = -49
	var bg := Panel.new()
	bg.name = "Kertas"
	bg.add_theme_stylebox_override("panel", UISigma.kotak("SG_UI_Mail_BG_02", Color.WHITE, Vector4.ZERO))
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.offset_left = 12
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kertas.add_child(bg)

	for i in 2:
		var cincin := UISigma.gambar("SG_UI_Mail_BG_01", Vector2(30, 124))
		cincin.name = "Cincin" + str(i + 1)
		cincin.stretch_mode = TextureRect.STRETCH_SCALE
		cincin.flip_v = i == 1
		cincin.anchor_top = 0.0 if i == 0 else 1.0
		cincin.anchor_bottom = cincin.anchor_top
		cincin.offset_left = 0
		cincin.offset_right = 30
		cincin.offset_top = 0.0 if i == 0 else -124.0
		cincin.offset_bottom = 124.0 if i == 0 else 0.0
		_kertas.add_child(cincin)
	_isi_kertas = MarginContainer.new()
	_isi_kertas.clip_contents = true
	_isi_kertas.name = "Isi"
	_isi_kertas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_isi_kertas.add_theme_constant_override("margin_left", 52)
	_isi_kertas.add_theme_constant_override("margin_right", 30)
	_isi_kertas.add_theme_constant_override("margin_top", 26)
	_isi_kertas.add_theme_constant_override("margin_bottom", 16)
	_kertas.add_child(_isi_kertas)

func _isi_surat(s: Dictionary) -> void:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	_isi_kertas.add_child(v)
	var kepala := HBoxContainer.new()
	v.add_child(kepala)
	var t := UISigma.label(s.judul, 26, TEKS_KERTAS, 0)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.clip_text = true
	t.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	t.custom_minimum_size.x = 100
	kepala.add_child(t)
	var dari := UISigma.label("Dari: " + PENGIRIM, 15, Color(0.35, 0.37, 0.5), 0)
	kepala.add_child(dari)
	var logo := UISigma.gambar("Logo_SigmaFlash", Vector2(112, 38))
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	kepala.add_child(logo)
	var garis := ColorRect.new()
	garis.color = Color(0.55, 0.57, 0.65, 0.6)
	garis.custom_minimum_size = Vector2(0, 2)
	v.add_child(garis)
	var gul := ScrollContainer.new()
	gul.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	gul.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(gul)
	var isi := UISigma.label(s.isi, 16, TEKS_KERTAS, 0)
	isi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	isi.custom_minimum_size.x = 100
	isi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gul.add_child(isi)
	if int(s.hadiah) > 0:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		h.alignment = BoxContainer.ALIGNMENT_END
		v.add_child(h)
		var kotak_h := kotak(Color(0.8, 0.82, 0.9), Vector2(64, 64))
		di(kotak_h, UISigma.gambar("SG_UI_Icon_Gold", Vector2(44, 44)), Vector2(10, 6), Vector2(44, 44))
		di(kotak_h, UISigma.label("x%d" % int(s.hadiah), 14, Color.WHITE, 3), Vector2(8, 42))
		h.add_child(kotak_h)
		var sudah := _diambil(s)
		var b := UISigma.tombol("DIAMBIL" if sudah else "AMBIL", "SG_UI_Btn_02_Big", Vector2(170, 52), 22)
		b.disabled = sudah
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.pressed.connect(func(): _ambil([s]))
		h.add_child(b)

func _isi_laporan() -> void:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	_isi_kertas.add_child(v)
	var kepala := HBoxContainer.new()
	v.add_child(kepala)
	var t := UISigma.label("Umpan Balik & Laporan", 26, TEKS_KERTAS, 0)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kepala.add_child(t)
	kepala.add_child(UISigma.gambar("SG_UI_Mail_Report", Vector2(31, 25)))
	var garis := ColorRect.new()
	garis.color = Color(0.55, 0.57, 0.65, 0.6)
	garis.custom_minimum_size = Vector2(0, 2)
	v.add_child(garis)
	v.add_child(UISigma.label("Tulis masukan, saran, atau laporan bug:", 19, TEKS_KERTAS, 0))
	var te := TextEdit.new()
	te.placeholder_text = "Contoh: animasi lompat aneh saat ..."
	te.size_flags_vertical = Control.SIZE_EXPAND_FILL
	te.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	te.add_theme_font_size_override("font_size", 18)
	te.add_theme_color_override("font_color", TEKS_KERTAS)
	te.add_theme_stylebox_override("normal", UISigma.kotak("SG_UI_White3", Color(0.97, 0.97, 1.0), Vector4(10, 8, 10, 8)))
	te.add_theme_stylebox_override("focus", UISigma.kotak("SG_UI_White3", Color(1, 1, 1), Vector4(10, 8, 10, 8)))
	v.add_child(te)
	var b := UISigma.tombol("KIRIM", "SG_UI_Btn_01_Big", Vector2(170, 52), 22)
	b.size_flags_horizontal = Control.SIZE_SHRINK_END
	b.pressed.connect(func():
		if te.text.strip_edges() == "":
			UISigma.toast(self, "Tulis dulu masukanmu")
			return
		var d := SesiSigma.d
		if not d.has("laporan"):
			d["laporan"] = []
		d.laporan.append(te.text.strip_edges())
		SesiSigma.simpan()
		te.text = ""
		UISigma.toast(self, "Terima kasih! Masukanmu tersimpan."))
	v.add_child(b)



func _buat_tombol() -> void:
	_btn_hapus_semua = UISigma.tombol("HAPUS SEMUA", "SG_UI_Btn_01_Big", Vector2(166, 38), 17)
	_btn_hapus_semua.name = "HapusSemua"
	jangkar(_btn_hapus_semua, 0, 1, 14, -2)
	_btn_hapus_semua.pressed.connect(_hapus_semua)
	_btn_ambil_semua = UISigma.tombol("AMBIL SEMUA", "SG_UI_Btn_02_Big", Vector2(167, 38), 17)
	_btn_ambil_semua.name = "AmbilSemua"
	jangkar(_btn_ambil_semua, 0, 1, 200, -2)
	_btn_ambil_semua.pressed.connect(func(): _ambil(_surat()))
	_btn_hapus = UISigma.tombol("HAPUS", "SG_UI_Btn_01_Big", Vector2(145, 38), 17)
	_btn_hapus.name = "Hapus"
	jangkar(_btn_hapus, 1, 1, -22, -2)
	_btn_hapus.pressed.connect(_hapus_satu)

func _ambil(daftar: Array) -> void:
	var d := SesiSigma.d
	var total := 0
	for s in daftar:
		if not _diambil(s):
			d.misi_ambil.append(s.id)
			total += int(s.hadiah)
		if not d.surat_baca.has(s.id):
			d.surat_baca.append(s.id)
	if total <= 0:
		UISigma.toast(self, "Tidak ada hadiah untuk diambil")
		return
	d.emas = int(d.emas) + total
	SesiSigma.simpan()
	UISigma.suara("SFX_UI_Common_Enter")
	UISigma.toast(self, "+%d emas" % total)
	_segarkan()

func _hapus_satu() -> void:
	var sur := _surat()
	if sur.is_empty():
		return
	var s: Dictionary = sur[clampi(_pilih, 0, sur.size() - 1)]
	if not _diambil(s):
		UISigma.toast(self, "Ambil dulu hadiahnya sebelum menghapus")
		return
	SesiSigma.d.surat_hapus.append(s.id)
	SesiSigma.simpan()
	_pilih = 0
	_segarkan()

func _hapus_semua() -> void:
	var n := 0
	for s in _surat():
		if _diambil(s) and SesiSigma.d.surat_baca.has(s.id):
			SesiSigma.d.surat_hapus.append(s.id)
			n += 1
	if n == 0:
		UISigma.toast(self, "Hanya surat yang sudah dibaca & diambil yang bisa dihapus")
		return
	SesiSigma.simpan()
	_pilih = 0
	_segarkan()



func _segarkan() -> void:
	for c in _daftar.get_children():
		c.queue_free()
	for c in _isi_kertas.get_children():
		c.queue_free()
	if _tab == 1:
		_isi_laporan()
		return
	var sur := _surat()
	_jumlah.text = "Surat: %d/%d" % [sur.size(), MAKS]
	if sur.is_empty():
		var kosong := UISigma.label("Tidak ada surat.", 22, TEKS_KERTAS, 0)
		kosong.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_isi_kertas.add_child(kosong)
		return
	_pilih = clampi(_pilih, 0, sur.size() - 1)
	var s: Dictionary = sur[_pilih]
	if not SesiSigma.d.surat_baca.has(s.id):
		SesiSigma.d.surat_baca.append(s.id)
		SesiSigma.simpan()
	for i in sur.size():
		_daftar.add_child(_item(sur[i], i))
	_isi_surat(s)

func _unhandled_input(_e: InputEvent) -> void:
	pass
