extends Control
class_name PengaturanSigma





const TAB := ["DASAR", "SENSITIVITAS", "KONTROL", "AMBIL OTOMATIS", "TAMPILAN", "SUARA", "NOTIFIKASI"]
const NAVY := Color(0.07, 0.08, 0.19)
const PANEL := Color(0.86, 0.88, 0.93, 0.95)
const BARIS := Color(0.63, 0.67, 0.79)
const SEG_MATI := Color(0.11, 0.13, 0.27)
const SEG_NYALA := Color(0.36, 0.7, 1.0)
const TEKS := Color(0.13, 0.15, 0.26)

var _tab := 0
var _tombol_tab := []
var _gulir: ScrollContainer
var _isi: VBoxContainer
var _bawah: HBoxContainer
var _panah: TextureRect

static func buka(induk: Control) -> PengaturanSigma:
	var p := PengaturanSigma.new()
	induk.add_child(p)
	return p

func _ready() -> void:
	TataLetak.pasang.call_deferred(self, "pengaturan")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UISigma.tema()
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := UISigma.latar(UISigma.dir() + "bg/SG_UI_Bg_CommonBG.png")
	add_child(bg)

	var kiri := ColorRect.new()
	kiri.color = NAVY
	kiri.anchor_bottom = 1.0
	kiri.offset_right = 176
	add_child(kiri)
	var jd := UISigma.label("PENGATURAN", 26)
	jd.position = Vector2(14, 10)
	kiri.add_child(jd)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	v.position = Vector2(0, 62)
	kiri.add_child(v)
	for i in TAB.size():
		var b := Button.new()
		b.text = "  " + TAB[i]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(176, 62)
		b.add_theme_font_size_override("font_size", 19)
		var t := i
		b.pressed.connect(func(): tampil(t))
		v.add_child(b)
		_tombol_tab.append(b)
	var reg := HBoxContainer.new()
	reg.anchor_top = 1.0
	reg.anchor_bottom = 1.0
	reg.offset_top = -44
	reg.offset_left = 14
	reg.add_child(UISigma.gambar("SG_UI_Icon_Site_new", Vector2(26, 26)))
	reg.add_child(UISigma.label(" " + str(SesiSigma.d.get("negara", "Indonesia")), 16))
	kiri.add_child(reg)

	var x := Button.new()
	x.custom_minimum_size = Vector2(78, 44)
	var gx := UISigma.kotak("SG_UI_Decorate_05", Color(0.05, 0.06, 0.14, 0.95), Vector4.ZERO)
	for st in ["normal", "hover", "pressed", "focus"]:
		x.add_theme_stylebox_override(st, gx)
	x.icon = UISigma.tex("SG_UI_Common_Window_Close_Icon")
	x.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	x.add_theme_color_override("icon_normal_color", Color(1, 0.3, 0.3))
	x.add_theme_color_override("icon_hover_color", Color(1, 0.4, 0.4))
	x.add_theme_color_override("icon_pressed_color", Color(0.8, 0.2, 0.2))
	x.anchor_left = 1.0
	x.anchor_right = 1.0
	x.offset_left = -82
	x.offset_right = -4
	x.offset_top = 2
	x.offset_bottom = 46
	x.pressed.connect(tutup)
	add_child(x)

	# kartu isi terang setinggi layar seperti menu asli
	var kartu := Panel.new()
	kartu.add_theme_stylebox_override("panel", _kotak(Color(0.835, 0.84, 0.86)))
	kartu.anchor_right = 1.0
	kartu.anchor_bottom = 1.0
	kartu.offset_left = 186
	kartu.offset_right = -20
	kartu.offset_top = 46
	kartu.offset_bottom = -60
	kartu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(kartu)
	_gulir = ScrollContainer.new()
	_gulir.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_gulir.anchor_right = 1.0
	_gulir.anchor_bottom = 1.0
	_gulir.offset_left = 194
	_gulir.offset_right = -30
	_gulir.offset_top = 52
	_gulir.offset_bottom = -64
	add_child(_gulir)
	_isi = VBoxContainer.new()
	_isi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_isi.add_theme_constant_override("separation", 10)
	_gulir.add_child(_isi)
	_panah = UISigma.gambar("SG_Icon_Arrow_New02", Vector2(24, 16))
	_panah.anchor_left = 0.5
	_panah.anchor_right = 0.5
	_panah.anchor_top = 1.0
	_panah.anchor_bottom = 1.0
	_panah.offset_left = 80
	_panah.offset_top = -58
	_panah.offset_right = 104
	_panah.offset_bottom = -42
	add_child(_panah)
	_bawah = HBoxContainer.new()
	_bawah.add_theme_constant_override("separation", 14)
	_bawah.alignment = BoxContainer.ALIGNMENT_END
	_bawah.anchor_left = 0.0
	_bawah.anchor_right = 1.0
	_bawah.anchor_top = 1.0
	_bawah.anchor_bottom = 1.0
	_bawah.offset_left = 200
	_bawah.offset_right = -34
	_bawah.offset_top = -54
	_bawah.offset_bottom = -12
	add_child(_bawah)
	tampil(0)
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.15)

func tutup() -> void:
	SesiSigma.simpan()
	HudArenaSigma.terapkan_grafis(get_viewport())
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.12)
	tw.tween_callback(queue_free)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_inside_tree():
		tutup.call_deferred()

func _process(_d: float) -> void:
	var sb := _gulir.get_v_scroll_bar()
	_panah.visible = sb.max_value - sb.page > 4.0 and sb.value < sb.max_value - sb.page - 4.0



static func _simpan(k: String, v) -> void:
	SesiSigma.atur_set(k, v)

static func _ambil(k: String, bawaan = null):
	return SesiSigma.atur(k, bawaan)

func _kotak(warna: Color) -> StyleBoxTexture:
	return UISigma.kotak("SG_UI_White3", warna, Vector4(10, 6, 10, 6))


func _seksi(judul: String, ket := "", kanan: Control = null) -> VBoxContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _kotak(PANEL))
	_isi.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	p.add_child(v)
	var h := HBoxContainer.new()
	v.add_child(h)
	if judul != "":
		h.add_child(UISigma.label(judul, 17, TEKS, 0))
	if ket != "":
		var k := UISigma.label("  " + ket, 12, Color(0.35, 0.1, 0.12), 0)
		k.size_flags_vertical = Control.SIZE_SHRINK_END
		h.add_child(k)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(sp)
	if kanan:
		h.add_child(kanan)
	return v


func _baris(sek: VBoxContainer, teks: String, kontrol: Control = null, bantuan := "") -> HBoxContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _kotak(BARIS))
	p.custom_minimum_size.y = 38
	sek.add_child(p)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	p.add_child(h)
	var l := UISigma.label(teks, 16, TEKS, 0)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h.add_child(l)
	if bantuan != "":
		var q := UISigma.tombol_gambar("SG_UI_Qualifying_Details_icon04", Vector2(24, 24))
		q.modulate = Color(0.15, 0.17, 0.3)
		q.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		q.pressed.connect(func(): UISigma.toast(self, bantuan, 2.5))
		h.add_child(q)
	if kontrol:
		kontrol.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(kontrol)
	return h


func _segmen(kunci: String, opsi: Array, bawaan := 0, lebar := 86.0, ubah := Callable(), mati := []) -> Control:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UISigma.kotak("SG_UI_White3", SEG_MATI, Vector4(2, 2, 2, 2)))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 0)
	p.add_child(h)
	var tombol := []
	var pilih := int(_ambil(kunci, bawaan))
	var gambar := func(idx: int):
		for i in tombol.size():
			var b: Button = tombol[i]
			var on := i == idx
			var g := UISigma.kotak("SG_UI_White3", SEG_NYALA if on else Color(0, 0, 0, 0), Vector4(6, 2, 6, 2))
			for st in ["normal", "hover", "pressed", "focus", "disabled"]:
				b.add_theme_stylebox_override(st, g)
			b.add_theme_color_override("font_color", TEKS if on else Color.WHITE)
			b.add_theme_color_override("font_hover_color", TEKS if on else Color.WHITE)
			b.add_theme_color_override("font_pressed_color", TEKS if on else Color.WHITE)
			b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.35))
			b.add_theme_constant_override("outline_size", 0)
	for i in opsi.size():
		var b := Button.new()
		b.text = opsi[i]
		b.custom_minimum_size = Vector2(lebar, 30)
		b.add_theme_font_size_override("font_size", 14)
		b.disabled = mati.has(i)
		tombol.append(b)
		h.add_child(b)
		b.pressed.connect(func():
			_simpan(kunci, i)
			gambar.call(i)
			if ubah.is_valid():
				ubah.call(i))
	gambar.call(pilih)
	return p


func _geser(kunci: String, bawaan := 50, ubah := Callable()) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	var nilai := int(_ambil(kunci, bawaan))
	var l := UISigma.label(str(nilai), 16, TEKS, 0)
	l.custom_minimum_size.x = 32
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	h.add_child(l)
	var s := HSlider.new()
	s.min_value = 0
	s.max_value = 100
	s.step = 1
	s.value = nilai
	s.custom_minimum_size = Vector2(330, 30)
	s.add_theme_stylebox_override("slider", UISigma.kotak("SG_UI_White3", Color(0.22, 0.25, 0.38), Vector4(0, 4, 0, 4)))
	var isi := UISigma.kotak("SG_UI_White3", Color(0.4, 0.85, 0.45), Vector4(0, 4, 0, 4))
	s.add_theme_stylebox_override("grabber_area", isi)
	s.add_theme_stylebox_override("grabber_area_highlight", isi)
	var gr := UISigma.tex("SG_ui_room_AlphaSlider")
	var gi := ImageTexture.create_from_image(_kecilkan(gr, Vector2i(20, 24)))
	s.add_theme_icon_override("grabber", gi)
	s.add_theme_icon_override("grabber_highlight", gi)
	s.value_changed.connect(func(v):
		l.text = str(int(v))
		_simpan(kunci, int(v))
		if ubah.is_valid():
			ubah.call(int(v)))
	h.add_child(s)
	return h

static func _kecilkan(t: Texture2D, uk: Vector2i) -> Image:
	var img := t.get_image()
	img.resize(uk.x, uk.y, Image.INTERPOLATE_BILINEAR)
	return img

func _tombol(teks: String, aksi: Callable, lebar := 120.0) -> Button:
	var b := Button.new()
	b.text = teks
	b.custom_minimum_size = Vector2(lebar, 32)
	b.add_theme_font_size_override("font_size", 13)
	b.add_theme_stylebox_override("normal", UISigma.kotak("SG_UI_White3", Color(0.45, 0.8, 1.0), Vector4(8, 2, 8, 2)))
	b.add_theme_stylebox_override("hover", UISigma.kotak("SG_UI_White3", Color(0.55, 0.85, 1.0), Vector4(8, 2, 8, 2)))
	b.add_theme_stylebox_override("pressed", UISigma.kotak("SG_UI_White3", Color(0.3, 0.6, 0.9), Vector4(8, 2, 8, 2)))
	for k in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(k, Color(0.08, 0.15, 0.3))
	b.add_theme_constant_override("outline_size", 0)
	UISigma.efek_tekan(b)
	b.pressed.connect(aksi)
	return b

func _tautan(teks: String, aksi: Callable) -> Button:
	var b := Button.new()
	b.text = teks
	b.flat = true
	b.add_theme_font_size_override("font_size", 13)
	b.add_theme_color_override("font_color", Color(0.85, 0.9, 1.0))
	b.add_theme_constant_override("outline_size", 0)
	b.pressed.connect(aksi)
	return b



func tampil(i: int) -> void:
	_tab = i
	for k in _tombol_tab.size():
		var b: Button = _tombol_tab[k]
		var on := k == i
		var g: StyleBox
		if on:
			g = UISigma.kotak("SG_UI_White3", Color(0.3, 0.8, 0.85), Vector4(10, 2, 6, 2))
		else:
			g = StyleBoxEmpty.new()
		for st in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(st, g)
		for c in ["font_color", "font_hover_color", "font_pressed_color"]:
			b.add_theme_color_override(c, Color(0.05, 0.1, 0.25) if on else Color.WHITE)
		b.add_theme_constant_override("outline_size", 0 if on else 3)
	for c in _isi.get_children():
		c.queue_free()
	for c in _bawah.get_children():
		c.queue_free()
	_gulir.scroll_vertical = 0
	match i:
		0: _basic()
		1: _sensitivity()
		2: _controls()
		3: _auto_pickup()
		4: _display()
		5: _sound()
		6: _notification_tab()

func _basic() -> void:
	var d := SesiSigma.d
	var s := _seksi("AKUN")
	var akun := HBoxContainer.new()
	akun.add_child(UISigma.gambar("SG_ui_icon_guest", Vector2(22, 26), TEKS))
	akun.add_child(UISigma.label("  " + str(d.nama) + "   (Tamu)", 16, TEKS, 0))
	var h := _baris(s, "Status:", akun)
	h.get_child(0).size_flags_horizontal = Control.SIZE_FILL
	var ubah := _tombol("GANTI NAMA", _ganti_nama)
	h.add_child(Control.new())
	h.get_child(h.get_child_count() - 1).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(ubah)
	var s2 := _seksi("BAHASA")
	_baris(s2, "Bahasa", _segmen("bahasa", ["Indonesia", "English"], 0, 110,
		func(_i): UISigma.toast(self, "Bahasa Inggris belum tersedia")))
	var s3 := _seksi("")
	var sync := HBoxContainer.new()
	sync.add_theme_constant_override("separation", 14)
	sync.add_child(_tombol("UNGGAH", _cadangkan))
	sync.add_child(_tombol("UNDUH", _pulihkan))
	_baris(s3, "Sinkronisasi Pengaturan", sync, "UNGGAH menyimpan cadangan data & pengaturan di HP, UNDUH memulihkannya.")
	var s4 := _seksi("")
	_baris(s4, "Browser", _tombol("BERSIHKAN CACHE", func(): UISigma.toast(self, "Cache dibersihkan")))
	_baris(s4, "Laporkan masalah jaringan", _tombol("KIRIM LAPORAN", func(): UISigma.toast(self, "Laporan jaringan terkirim ke Limited Studio")), "Kirim laporan bila koneksi ke server bermasalah.")
	_baris(s4, "Daftar Blokir Chat", _tombol("DAFTAR BLOKIR", func(): UISigma.toast(self, "Daftar blokir kosong")))
	_baris(s4, "Data pemain", _tombol("HAPUS DATA", _reset))
	_bawah.add_child(_tautan("Ketentuan Layanan", func(): UISigma.toast(self, "Sigma: Frontline: Fire Control oleh Limited Studio")))
	_bawah.add_child(_tautan("Kebijakan Privasi", func(): UISigma.toast(self, "Fitur chat dinonaktifkan sementara")))
	_bawah.add_child(_tombol("LAYANAN PELANGGAN", func(): UISigma.toast(self, "Kirim masukan lewat Surat > UMPAN BALIK"), 170))
	_bawah.add_child(_tombol("KELUAR AKUN", func():
		SesiSigma.simpan()
		SesiSigma.ke_scene(get_tree(), SesiSigma.menu()), 120))

func _sensitivity() -> void:
	var s := _seksi("SENSITIVITAS")
	for it in [["Umum", "sens_umum", 65], ["Red Dot", "sens_reddot", 85], ["Scope 2x", "sens_2x", 75],
			["Scope 4x", "sens_4x", 65], ["Scope Sniper", "sens_sniper", 50], ["Lihat Bebas", "sens_bebas", 50]]:
		_baris(s, it[0], _geser(it[1], it[2]))
	_bawah.add_child(_tombol("RESET", func():
		for k in ["sens_umum", "sens_reddot", "sens_2x", "sens_4x", "sens_sniper", "sens_bebas"]:
			SesiSigma.atur_hapus(k)
		tampil(1), 120))

func _controls() -> void:

	var s := _seksi("KONTROL")
	_baris(s, "Tombol Tembak Kiri", _segmen("tembak_kiri", ["Selalu", "Saat Scope"], 0, 100),
		"Tombol tembak kiri: selalu tampil, atau hanya saat membidik (scope).")
	_baris(s, "Auto Switch Gloo", _segmen("auto_gloo", ["Mati", "Nyala"], 0),
		"Mati: preview gloo tetap terbuka setelah dinding dipasang. Nyala: preview otomatis ditutup.")
	_baris(s, "Tahan Tembak untuk Scope", _segmen("tahan_bidik", ["Mati", "Nyala"], 1),
		"Tahan tombol tembak sebentar untuk langsung membidik.")
	_baris(s, "Bantuan Bidik", _segmen("aa_mode", ["Nyala", "Tanpa Scope", "Mati"], 0, 104),
		"Nyala: bantuan bidik selalu. Tanpa Scope: hanya saat tidak membidik. Mati: tanpa bantuan.")
	_baris(s, "Isi Ulang Cepat", _segmen("reload_cepat", ["Mati", "Nyala"], 1),
		"Ketuk panel senjata (kanan atas) untuk isi ulang.")
	_baris(s, "Giroskop Lobi", _segmen("gyro_lobi", ["Mati", "Nyala"], 1, 86), "Miringkan HP di lobi untuk menggeser latar (paralaks).")
	var s2 := _seksi("HUD")
	_baris(s2, "Notifikasi Eliminasi", _segmen("notif_kill", ["Mati", "Nyala"], 1),
		"Kill feed di layar.")
	_baris(s2, "Info Rekan Tim", _segmen("info_tim", ["Mati", "Nyala"], 1),
		"Daftar teman satu tim (HP) di sebelah kanan minimap.")
	var s3 := _seksi("TAMBAHAN REMAKE", "tidak ada di menu asli")
	_baris(s3, "Drag Headshot", _segmen("drag_headshot", ["Mati", "Nyala"], 1),
		"Tahan TEMBAK lalu geser ke atas di badan musuh: bidikan menempel di kepala.")
	_bawah.add_child(_tombol("ATUR HUD", func(): EditorHudSigma.buka(self), 140))

func _auto_pickup() -> void:
	var s := _seksi("AMBIL OTOMATIS", "", _segmen("pickup_mode", ["Mode Klasik", "Mode Tim"], 0, 96))
	for it in [["SENJATA", "ap_senjata", 1], ["ARMOR DAN TAS", "ap_armor", 1], ["KOTAK P3K", "ap_medis", 1],
			["AMUNISI", "ap_amunisi", 1], ["AKSESORI", "ap_aksesori", 1], ["GRANAT", "ap_granat", 1],
			["PERLENGKAPAN KHUSUS", "ap_khusus", 0], ["ITEM EVENT", "ap_event", 1]]:
		_baris(s, it[0], _segmen(it[1], ["Mati", "Nyala"], it[2]))
	_baris(s, "KECEPATAN AMBIL OTOMATIS", _segmen("ap_cepat", ["Standar", "Cepat"], 0))



func _display() -> void:
	var grafis := func(_i): HudArenaSigma.terapkan_grafis(get_viewport())
	var s := _seksi("TAMPILAN", "Grafis HD dan filter dapat menguras performa.")
	_baris(s, "Grafis", _segmen("grafis", ["Halus", "Standar", "Ultra", "Maks"], 2, 82, grafis))
	_baris(s, "Resolusi Tinggi", _segmen("resolusi_tinggi", ["Normal", "Tinggi"], 0, 86, func(_i):
		grafis.call(0)
		tampil(4)))

	var hires := int(_ambil("resolusi_tinggi", 0)) == 1
	var f := HBoxContainer.new()
	f.add_theme_constant_override("separation", 24)
	var kartu := []
	var gambar := func(idx: int):
		for k in kartu.size():
			var b: Button = kartu[k]
			var g := UISigma.kotak("SG_UI_White3", UISigma.KUNING if k == idx else Color(0.3, 0.33, 0.45), Vector4(3, 3, 3, 3))
			for st in ["normal", "hover", "pressed", "focus", "disabled"]:
				b.add_theme_stylebox_override(st, g)
	var nama_f := ["Classic", "Vivid", "Ocean"]
	for i in 3:
		var v := VBoxContainer.new()
		var b := Button.new()
		b.custom_minimum_size = Vector2(76, 58)
		b.disabled = not hires and i > 0
		var t := TextureRect.new()
		t.texture = load("res://sigma_tps/lut/pratinjau_%s.png" % nama_f[i].to_lower())
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		t.offset_left = 3
		t.offset_top = 3
		t.offset_right = -3
		t.offset_bottom = -3
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if b.disabled:
			t.modulate = Color(1, 1, 1, 0.35)
		b.add_child(t)
		var idx := i
		b.pressed.connect(func():
			_simpan("filter", idx)
			gambar.call(idx)
			grafis.call(0))
		kartu.append(b)
		v.add_child(b)
		var l := UISigma.label(nama_f[i], 14, TEKS, 0)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
		f.add_child(v)
	gambar.call(int(_ambil("filter", 0)) if hires else 0)
	var hf := _baris(s, "Filter", f, "Filter hanya tersedia pada resolusi tinggi. Menyalakan filter dapat menurunkan performa.")
	hf.custom_minimum_size.y = 90
	_baris(s, "Bayangan", _segmen("bayangan", ["Mati", "Nyala"], 1, 86, grafis), "Menyalakan bayangan dapat menyebabkan lag")
	var s2 := _seksi("")
	_baris(s2, "FPS Tinggi", _segmen("fps_tinggi", ["Normal", "Tinggi"], 1, 86,
		func(i): Engine.max_fps = 60 if i == 1 else 30), "(Performa tinggi akan menambah pemakaian baterai)")
	_baris(s2, "Kecerahan", _segmen("kecerahan", ["Klasik", "Terang"], 0, 86, grafis),
		"Kecerahan tinggi dapat menambah beban perangkat")
	var s3 := _seksi("MINIMAP")
	_baris(s3, "Minimap", _segmen("minimap_putar", ["Berputar", "Utara di Atas"], 1, 96))
	_baris(s3, "Skala Otomatis", _segmen("minimap_auto", ["Mati", "Nyala"], 0), "Minimap memperkecil skala saat bergerak cepat (kendaraan).")
	var s4 := _seksi("")
	_baris(s4, "Layar Berponi", _segmen("notch", ["Mati", "Nyala"], 0),
		"Jika game tidak tampil layar penuh di perangkatmu, coba nyalakan opsi ini.")
	_baris(s4, "Tanda Langkah Kaki", _segmen("alert_langkah", ["Mati", "Nyala"], 0), "Tanda arah langkah kaki musuh di dekatmu.")
	_baris(s4, "Tanda Suara Tembakan", _segmen("alert_tembak", ["Mati", "Nyala"], 0), "Tanda arah suara tembakan musuh.")
	var s5 := _seksi("TAMBAHAN REMAKE", "tidak ada di menu asli")
	_baris(s5, "Tampilkan FPS", _segmen("lihat_fps", ["Mati", "Nyala"], 1))

func _sound() -> void:
	var s := _seksi("SUARA")
	for it in [["Musik", "vol_musik", 0], ["Efek Suara", "vol_efek", 50],
			["Notifikasi Eliminasi Beruntun", "vol_streak", 100], ["Suara", "vol_suara", 50]]:
		_baris(s, it[0], _geser(it[1], it[2], func(_v): terapkan_suara()))
	_baris(s, "SUARA KARAKTER", _segmen("suara_karakter", ["Mati", "Nyala"], 1))


func _vibration() -> void:
	var s := _seksi("MAIN SWITCH", "Enable vibrations for more customizable options")
	_baris(s, "Phone Vibration", _segmen("getar", ["Mati", "Nyala"], 0, 86, func(i):
		if i == 1:
			Input.vibrate_handheld(80)
		tampil(6)))
	if int(_ambil("getar", 0)) != 1:
		return
	var s2 := _seksi("WEAPON VIBRATION")
	_baris(s2, "Gun shots", _segmen("getar_tembak", ["Mati", "Nyala"], 0))
	var s3 := _seksi("PLAYER INTERACTION VIBRATION")
	_baris(s3, "Taking damage", _segmen("getar_luka", ["Mati", "Nyala"], 1))

func _notification_tab() -> void:
	var s := _seksi("NOTIFIKASI")
	_baris(s, "Pengingat hadiah harian", _segmen("notif_harian", ["Mati", "Nyala"], 1))
	_baris(s, "Misi selesai", _segmen("notif_misi", ["Mati", "Nyala"], 1))
	_baris(s, "Info event", _segmen("notif_event", ["Mati", "Nyala"], 0))



static func terapkan_suara() -> void:
	AudioServer.set_bus_volume_db(0, 0.0)
	AudioServer.set_bus_mute(0, false)
	if UISigma._S:
		UISigma._S.atur_volume(float(SesiSigma.atur("vol_musik", 0)) / 100.0, float(SesiSigma.atur("vol_efek", 50)) / 100.0,
			float(SesiSigma.atur("vol_streak", 100)) / 100.0)

func _ganti_nama() -> void:
	var j := UISigma.jendela("Ganti Nama", Vector2(520, 250))
	add_child(j.akar)
	var inp := LineEdit.new()
	inp.text = SesiSigma.d.nama
	inp.max_length = 14
	inp.custom_minimum_size = Vector2(0, 50)
	j.isi.add_child(inp)
	var ok := UISigma.tombol("SIMPAN", "SG_UI_Btn_02_Big", Vector2(172, 52))
	ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ok.pressed.connect(func():
		if inp.text.strip_edges() != "":
			SesiSigma.d.nama = inp.text.strip_edges()
			SesiSigma.simpan()
		UISigma.tutup_jendela(j.akar)
		tampil(0))
	j.isi.add_child(ok)

func _cadangkan() -> void:
	SesiSigma.simpan()
	var e := DirAccess.copy_absolute(ProjectSettings.globalize_path(SesiSigma.FILE), ProjectSettings.globalize_path("user://sigma_cadangan.cfg"))
	UISigma.toast(self, "Cadangan tersimpan" if e == OK else "Gagal menyimpan cadangan")

func _pulihkan() -> void:
	if not FileAccess.file_exists("user://sigma_cadangan.cfg"):
		UISigma.toast(self, "Belum ada cadangan. Tekan UNGGAH dulu.")
		return
	DirAccess.copy_absolute(ProjectSettings.globalize_path("user://sigma_cadangan.cfg"), ProjectSettings.globalize_path(SesiSigma.FILE))
	SesiSigma.muat_ulang()
	UISigma.toast(self, "Cadangan dipulihkan")
	SesiSigma.ke_scene(get_tree(), SesiSigma.lobi())

func _reset() -> void:
	var j := UISigma.jendela("Reset Data?", Vector2(480, 250))
	add_child(j.akar)
	j.isi.add_child(UISigma.label("Semua emas, pakaian, statistik dan pengaturan akan hilang.", 16, UISigma.ABU))
	var ya := UISigma.tombol("YA, RESET", "SG_UI_Btn_02_Big", Vector2(172, 52))
	ya.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ya.pressed.connect(func():
		SesiSigma.reset()
		SesiSigma.ke_scene(get_tree(), SesiSigma.menu()))
	j.isi.add_child(ya)
