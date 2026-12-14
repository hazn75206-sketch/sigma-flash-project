extends HalamanSigma
class_name TopUpSigma






const PAKET: = [[100, "Rp 16.000"], [310, "Rp 49.000"], [520, "Rp 77.000"], 
	[1060, "Rp 156.000"], [2180, "Rp 319.000"], [5600, "Rp 739.000"]]

const MEMBER: = [["MINGGUAN LITE", "Rp 16.000", 60, 20, 7, 200, "SG_UI_Payment_BG01"], 
	["MINGGUAN", "Rp 33.000", 100, 50, 7, 450, "SG_UI_Payment_BG01"], 
	["BULANAN", "Rp 95.000", 500, 50, 30, 2000, "SG_UI_Payment_BG02"]]

const BULANAN: = [[200, "SG_UI_Icon_Gold", "3.000 Emas", "emas", 3000], [400, "SG_Icon_token", "100 Token", "token", 100], 
	[600, "SG_UI_Icon_Gold", "6.000 Emas", "emas", 6000], [800, "SG_Icon_token", "250 Token", "token", 250], 
	[1000, "SG_UI_Icon_Gold", "15.000 Emas", "emas", 15000]]
const BONUS: = [[50, "SG_Icon_token", "50 Token", "token", 50], [100, "SG_UI_Icon_Gold", "5.000 Emas", "emas", 5000], 
	[150, "SG_Icon_token", "150 Token", "token", 150]]
const KUNING: = Color(1.0, 0.8, 0.15)
const UNGU: = Color(0.2, 0.12, 0.42, 0.92)

var _tab: = 0
var _sub: = 0
var _buka: = false
var _kiri: VBoxContainer
var _isi: Control
var _pilih_member: = 0
var tab_awal: = 0

func _ready() -> void :
	judul = "TOP-UP"
	super ()
	var latar: = UISigma.gambar("SG_UI_PayBG_img", Vector2(1280, 720))
	latar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	latar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	latar.modulate = Color(0.55, 0.45, 0.85)
	add_child(latar)
	move_child(latar, 0)
	_data()
	buat_atas()
	var kolom: = Panel.new()
	var sk: = StyleBoxFlat.new()
	sk.bg_color = Color(0.04, 0.04, 0.1, 0.85)
	kolom.add_theme_stylebox_override("panel", sk)
	kolom.custom_minimum_size = Vector2(170, 0)
	kolom.anchor_bottom = 1.0
	kolom.offset_top = 64
	kolom.offset_right = 170
	add_child(kolom)
	var total: = UISigma.label("TOTAL TOP-UP", 13, Color(0.8, 0.82, 0.9), 2)
	di(kolom, total, Vector2(14, 14))
	var h: = HBoxContainer.new()
	h.add_child(UISigma.gambar("SG_UI_Icon_bigdiamond", Vector2(22, 20)))
	h.add_child(UISigma.label(str(int(SesiSigma.d.topup.total)), 20, Color.WHITE, 3))
	di(kolom, h, Vector2(14, 34))
	_kiri = VBoxContainer.new()
	_kiri.add_theme_constant_override("separation", 2)
	di(kolom, _kiri, Vector2(0, 78), Vector2(170, 300))
	_isi = Control.new()
	_isi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	jangkar(_isi, 0.5, 0, -455, 70)
	_buka = tab_awal == 2
	_tampil(tab_awal)


func _data() -> void :
	var d: = SesiSigma.d
	if not (d.get("topup") is Dictionary):
		d.topup = {}
	var t: Dictionary = d.topup
	for k in ["total", "bulan_total", "minggu_total"]:
		t[k] = int(t.get(k, 0))
	var bulan: = Time.get_date_string_from_system().left(7)
	if str(t.get("bulan", "")) != bulan:
		t.bulan = bulan
		t.bulan_total = 0
		t.klaim_bulan = []
	var minggu: = _awal_minggu()
	if str(t.get("minggu", "")) != minggu:
		t.minggu = minggu
		t.minggu_total = 0
		t.klaim_bonus = []
	if not (t.get("member") is Dictionary):
		t.member = {}

static func _awal_minggu() -> String:
	var u: = int(Time.get_unix_time_from_system())
	var hari: = int(Time.get_date_dict_from_system().weekday)
	return Time.get_date_string_from_unix_time(u - ((hari + 6) % 7) * 86400)



func _tampil(i: int) -> void :
	_tab = i
	for c in _kiri.get_children():
		c.queue_free()
	var nama: = ["TOP-UP", "MEMBERSHIP", "TOP-UP EVENT"]
	for t in nama.size():
		var aktif: = t == _tab
		var b: = Button.new()
		b.text = "  " + nama[t] + ("   ▾" if t == 2 else "")
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(170, 48)
		b.add_theme_font_size_override("font_size", 17)
		var g: = StyleBoxFlat.new()
		g.bg_color = KUNING if aktif else Color(0, 0, 0, 0)
		for st in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(st, g)
		b.add_theme_color_override("font_color", Color(0.1, 0.08, 0.2) if aktif else Color(0.88, 0.9, 0.96))
		b.pressed.connect( func():
			if t == 2:
				_buka = not (_buka and _tab == 2)
				if _tab != 2:
					_sub = 0
					_buka = true
			else:
				_buka = false
			_tampil(t))
		_kiri.add_child(b)
		if t == 2 and _buka:
			for j in 2:
				var s: = Button.new()
				s.text = "     " + ["TOP UP BULANAN", "TOP UP BONUS"][j]
				s.alignment = HORIZONTAL_ALIGNMENT_LEFT
				s.custom_minimum_size = Vector2(170, 38)
				s.add_theme_font_size_override("font_size", 13)
				var gs: = StyleBoxFlat.new()
				gs.bg_color = Color(0.5, 0.38, 0.05, 0.9) if (_tab == 2 and _sub == j) else Color(0, 0, 0, 0)
				gs.border_color = KUNING
				gs.border_width_left = 3
				for st in ["normal", "hover", "pressed", "focus"]:
					s.add_theme_stylebox_override(st, gs)
				s.pressed.connect( func():
					_sub = j
					_tampil(2))
				_kiri.add_child(s)
	for c in _isi.get_children():
		c.queue_free()
	match _tab:
		0: _isi_topup()
		1: _isi_member()
		2: _isi_event()



func _gbr(nama: String, pos: Vector2, uk: Vector2, induk: Control = null) -> TextureRect:
	var g: = UISigma.gambar(nama, uk)
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	di(induk if induk else _isi, g, pos, uk)
	return g


func _tombol_harga(teks: String, uk: Vector2, aksi: Callable, fs: = 17) -> Button:
	var b: = Button.new()
	b.flat = true
	b.custom_minimum_size = uk
	for st in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	var g: = UISigma.gambar("TOPUP_btn_topup", uk)
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.stretch_mode = TextureRect.STRETCH_SCALE
	b.add_child(g)
	g.size = uk
	var l: = UISigma.label(teks, fs, Color(0.25, 0.12, 0.02), 0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_constant_override("outline_size", 0)
	b.add_child(l)
	l.size = uk
	b.pressed.connect(aksi)
	UISigma.efek_tekan(b)
	return b

func _berlian(n: int, fs: = 16, warna: = Color.WHITE) -> HBoxContainer:
	var h: = HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(UISigma.gambar("SG_UI_Icon_bigdiamond", Vector2(fs + 2, fs)))
	h.add_child(UISigma.label(str(n), fs, warna, 3))
	return h


func _konfirmasi(judul_beli: String, harga: String, saat_ok: Callable) -> void :
	var j: = UISigma.jendela("Konfirmasi", Vector2(560, 290))
	lobi.ui.add_child(j.akar)
	var l: = UISigma.label("Beli %s\nseharga %s?" % [judul_beli, harga], 22, Color.WHITE, 2)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	j.isi.add_child(l)
	var c: = UISigma.label("Remake offline: simulasi, tidak ada pembayaran sungguhan.", 14, UISigma.ABU, 0)
	c.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	j.isi.add_child(c)
	var ok: = UISigma.tombol("BELI", "SG_UI_Btn_02_Big", Vector2(172, 52))
	ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ok.pressed.connect( func():
		UISigma.tutup_jendela(j.akar)
		saat_ok.call())
	j.isi.add_child(ok)

func _tambah_topup(n: int) -> void :
	var d: = SesiSigma.d
	d.berlian = int(d.berlian) + n
	d.topup.total = int(d.topup.total) + n
	d.topup.bulan_total = int(d.topup.bulan_total) + n
	d.topup.minggu_total = int(d.topup.minggu_total) + n
	SesiSigma.simpan()

func _segarkan() -> void :

	var baru: = TopUpSigma.new()
	baru._tab = _tab
	baru._sub = _sub
	baru._buka = _buka
	baru._pilih_member = _pilih_member
	pindah_ke(baru)



func _isi_topup() -> void :
	var p: = kotak(UNGU, Vector2(330, 470))
	di(_isi, p, Vector2(0, 40))
	_gbr("SG_UI_Payment_growth_bg02", Vector2(4, 140), Vector2(322, 218))
	var tl: = UISigma.label("BERLIAN", 30, KUNING, 5)
	di(_isi, tl, Vector2(22, 60))
	di(_isi, UISigma.label("Isi ulang berlian Sigma", 15, Color.WHITE, 3), Vector2(24, 100))
	for i in PAKET.size():
		var n: int = PAKET[i][0]
		var harga: String = PAKET[i][1]
		var x: = 350.0 + (i % 3) * 244.0
		var y: = 40.0 + (i / 3) * 240.0
		_gbr("SG_UI_Pay_Bg", Vector2(x, y), Vector2(232, 182))
		var jm: = _berlian(n, 18)
		di(_isi, jm, Vector2(x + 82, y + 18))
		_gbr("SG_Icon_diamond0%d" % (i + 1), Vector2(x + 60, y + 56), Vector2(112, 112))
		var b: = _tombol_harga(harga, Vector2(190, 52), func():
			_konfirmasi("%d Berlian" % n, harga, func():
				_tambah_topup(n)
				UISigma.toast(lobi.ui, "+%d Berlian" % n)
				_segarkan()))
		di(_isi, b, Vector2(x + 21, y + 170))



func _isi_member() -> void :
	var d: = SesiSigma.d
	var m: Array = MEMBER[_pilih_member]
	var aktif: Dictionary = d.topup.member
	var p: = kotak(UNGU, Vector2(640, 470))
	di(_isi, p, Vector2(0, 40))
	_gbr(m[6], Vector2(30, 60), Vector2(512 * 0.9, 338 * 0.9))
	di(_isi, UISigma.label("MEMBERSHIP " + m[0], 22, Color.WHITE, 4), Vector2(66, 108))
	var baris: = [["HADIAH INSTAN", m[2]], ["HADIAH HARIAN", m[3]]]
	for i in 2:
		di(_isi, UISigma.label(baris[i][0], 17, Color(0.15, 0.2, 0.4), 0), Vector2(70, 170 + i * 34))
		di(_isi, _berlian(baris[i][1], 17, Color(0.15, 0.2, 0.4)), Vector2(380, 168 + i * 34))
	di(_isi, UISigma.label("Efektif selama %d hari setelah pembelian" % m[4], 13, Color(0.35, 0.4, 0.55), 0), Vector2(70, 240))
	_gbr("SG_UI_Payment_growth_bg02", Vector2(470, 220), Vector2(160, 108))
	var nama_m: String = m[0]
	var hari: int = m[4]
	var instan: int = m[2]
	var b: = _tombol_harga(m[1], Vector2(200, 54), func():
		_konfirmasi("Membership " + nama_m, m[1], func():
			_tambah_topup(instan)
			d.topup.member = {"jenis": _pilih_member, "sampai": int(Time.get_unix_time_from_system()) + hari * 86400, "klaim": ""}
			SesiSigma.simpan()
			UISigma.toast(lobi.ui, "Membership %s aktif! +%d Berlian" % [nama_m, instan])
			_segarkan()), 19)
	di(_isi, b, Vector2(220, 380))

	var sisa: = int((int(aktif.get("sampai", 0)) - int(Time.get_unix_time_from_system())) / 86400.0 + 0.999)
	var hari_ini: = Time.get_date_string_from_system()
	var st: = UISigma.label("HADIAH HARIAN", 15, KUNING, 3)
	di(_isi, st, Vector2(20, 450))
	if sisa > 0:
		var mm: Array = MEMBER[int(aktif.get("jenis", 0))]
		di(_isi, UISigma.label("%s aktif • sisa %d hari" % [mm[0], sisa], 15, Color.WHITE, 3), Vector2(170, 450))
		if str(aktif.get("klaim", "")) != hari_ini:
			var kl: = UISigma.tombol("KLAIM +%d" % mm[3], "SG_UI_Btn_02_Big", Vector2(150, 40), 16)
			kl.pressed.connect( func():
				aktif.klaim = hari_ini
				d.berlian = int(d.berlian) + int(mm[3])
				SesiSigma.simpan()
				UISigma.toast(lobi.ui, "+%d Berlian (hadiah harian)" % int(mm[3]))
				_segarkan())
			di(_isi, kl, Vector2(470, 440))
		else:
			di(_isi, UISigma.label("Sudah diklaim hari ini", 14, UISigma.ABU, 0), Vector2(470, 452))
	else:
		di(_isi, UISigma.label("Dapatkan Membership Mingguan atau Bulanan untuk hadiah harian", 14, Color.WHITE, 2), Vector2(170, 451))

	for i in MEMBER.size():
		var it: Array = MEMBER[i]
		var y: = 40.0 + i * 120.0
		var kartu: = Button.new()
		kartu.custom_minimum_size = Vector2(400, 108)
		var gk: = StyleBoxFlat.new()
		gk.bg_color = Color(0.28, 0.16, 0.55, 0.95)
		gk.border_color = KUNING if i == _pilih_member else Color(0.5, 0.4, 0.85)
		gk.set_border_width_all(3 if i == _pilih_member else 1)
		for s2 in ["normal", "hover", "pressed", "focus"]:
			kartu.add_theme_stylebox_override(s2, gk)
		kartu.pressed.connect( func():
			_pilih_member = i
			_tampil(1))
		di(_isi, kartu, Vector2(660, y), Vector2(400, 108))
		_gbr(it[6], Vector2(16, 20), Vector2(100, 66), kartu)
		di(kartu, UISigma.label(it[0], 20, Color.WHITE, 3), Vector2(132, 24))
		di(kartu, UISigma.label(it[1], 15, Color(0.85, 0.82, 1.0), 2), Vector2(132, 58))
		var tot: = _berlian(it[5], 15)
		di(kartu, tot, Vector2(310, 8))





const POSTER: = {true: ["SG_UI_Payment_growth_bg02", Vector2(330, 250)], false: ["SG_Icon_diamond06", Vector2(250, 250)]}

func _isi_event() -> void :
	var d: = SesiSigma.d
	var bulanan: = _sub == 0
	var daftar: Array = BULANAN if bulanan else BONUS
	var total: int = int(d.topup.bulan_total if bulanan else d.topup.minggu_total)
	var kunci: = "klaim_bulan" if bulanan else "klaim_bonus"
	var sudah: Array = d.topup.get(kunci, [])
	var t: Dictionary = d.topup

	var cahaya: = _gbr("SG_UI_Light_01", Vector2(-20, 30), Vector2(400, 330))
	if cahaya:
		cahaya.modulate = Color(0.6, 0.4, 1.0, 0.55)
	var ps: Array = POSTER[bulanan]
	_gbr(ps[0], Vector2(180 - ps[1].x * 0.5, 40), ps[1])
	var judul: = HBoxContainer.new()
	judul.add_theme_constant_override("separation", 10)
	judul.add_child(UISigma.label("BONUS", 46, Color.WHITE, 7))
	judul.add_child(UISigma.label("TOP UP", 46, Color(0.35, 0.75, 1.0), 7))
	di(_isi, judul, Vector2(14, 282))
	di(_isi, UISigma.label("BULANAN" if bulanan else "MINGGUAN", 46, Color.WHITE, 7), Vector2(14, 330))
	di(_isi, UISigma.label("MILIKI SEMUANYA SETELAH TOP UP!", 14, Color.WHITE, 4), Vector2(18, 384))
	for i in mini(daftar.size(), 3):
		var it: Array = daftar[i]
		var k: = kotak(Color(0.96, 0.96, 1.0), Vector2(104, 92))
		di(_isi, k, Vector2(12 + i * 114, 414))
		di(k, UISigma.label("TOP UP", 10, Color(0.3, 0.3, 0.4), 0), Vector2(6, 3))
		di(k, _berlian(it[0], 15, Color(0.1, 0.1, 0.2)), Vector2(6, 16))
		_gbr(it[1], Vector2(36, 40), Vector2(34, 34), k)
		di(k, UISigma.label(str(it[4]), 14, Color(0.15, 0.45, 0.95), 0), Vector2(72, 66))

	var x0: = 390.0
	var lebar: = 640.0
	di(_isi, UISigma.label(_periode(t, bulanan), 13, Color(0.85, 0.85, 0.92), 0), Vector2(x0, 40))
	di(_isi, UISigma.label("Top Up Bulanan" if bulanan else "Top Up Bonus", 28, Color.WHITE, 4), Vector2(x0, 58))
	var tt: = HBoxContainer.new()
	var kt: = ColorRect.new()
	kt.color = KUNING
	kt.custom_minimum_size = Vector2(10, 10)
	kt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tt.add_child(kt)
	tt.add_child(UISigma.label(" TOTAL TOP-UP: ", 14, Color.WHITE, 2))
	tt.add_child(_berlian(total, 14))
	di(_isi, tt, Vector2(x0, 98))
	var maks: int = daftar[-1][0]
	var bx: = x0 + 30.0
	var bw: = lebar - 60.0
	var bar: = ProgressBar.new()
	bar.show_percentage = false
	bar.max_value = maks
	bar.value = mini(total, maks)
	var bg: = StyleBoxFlat.new()
	bg.bg_color = Color(0.85, 0.85, 0.92, 0.9)
	var isi: = StyleBoxFlat.new()
	isi.bg_color = KUNING
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", isi)
	di(_isi, bar, Vector2(bx, 150), Vector2(bw, 3))
	for it in daftar:
		var x: = bx + bw * float(it[0]) / maks
		var tanda: = ColorRect.new()
		tanda.color = KUNING if total >= int(it[0]) else Color(0.85, 0.85, 0.92)
		di(_isi, tanda, Vector2(x - 1.5, 142), Vector2(3, 12))
		var l: = UISigma.label(str(it[0]), 13, Color.WHITE, 2)
		di(_isi, l, Vector2(x - 16, 120))

	var gulir: = ScrollContainer.new()
	gulir.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	di(_isi, gulir, Vector2(x0, 168), Vector2(lebar, 350))
	var kol: = VBoxContainer.new()
	kol.add_theme_constant_override("separation", 8)
	kol.custom_minimum_size.x = lebar - 6
	gulir.add_child(kol)
	var garis: = ColorRect.new()
	garis.color = Color(0.75, 0.72, 0.9, 0.8)
	di(_isi, garis, Vector2(x0 + lebar - 3, 168), Vector2(2, 350))
	for i in daftar.size():
		var it: Array = daftar[i]
		var r: = kotak(Color(0.1, 0.07, 0.22, 0.85), Vector2(lebar - 12, 76))
		kol.add_child(r)
		var slot: = kotak(Color(0.22, 0.17, 0.4, 0.95), Vector2(60, 60))
		di(r, slot, Vector2(10, 8))
		_gbr(it[1], Vector2(10, 10), Vector2(40, 40), slot)
		di(r, UISigma.label(it[2], 17, Color.WHITE, 3), Vector2(84, 26))
		var batas: int = it[0]
		var syarat: = HBoxContainer.new()
		syarat.add_child(_berlian(mini(total, batas), 13, KUNING if total >= batas else Color.WHITE))
		syarat.add_child(UISigma.label("/" + str(batas), 13, Color.WHITE, 2))
		di(r, syarat, Vector2(lebar - 170, 8))
		var b: Button
		if sudah.has(batas):
			b = UISigma.tombol("DIKLAIM", "SG_UI_Btn_01_Big", Vector2(110, 34), 14)
			b.disabled = true
		elif total >= batas:
			b = UISigma.tombol("KLAIM", "SG_UI_Btn_02_Big", Vector2(110, 34), 14)
			b.pressed.connect( func():
				sudah.append(batas)
				t[kunci] = sudah
				d[it[3]] = int(d.get(it[3], 0)) + int(it[4])
				SesiSigma.simpan()
				UISigma.toast(lobi.ui, "+" + str(it[2]))
				_segarkan())
		else:
			b = UISigma.tombol("TOP UP", "SG_UI_Btn_01_Big", Vector2(110, 34), 14)
			b.pressed.connect( func():
				_buka = false
				_tampil(0))
		di(r, b, Vector2(lebar - 136, 34))


static func _periode(t: Dictionary, bulanan: bool) -> String:
	var awal: String = (str(t.bulan) + "-01") if bulanan else str(t.minggu)
	var u: = Time.get_unix_time_from_datetime_string(awal + "T00:00:00")
	var akhir: = u + 6 * 86400
	if bulanan:
		var b: = Time.get_datetime_dict_from_unix_time(u)
		var bln: int = b.month % 12 + 1
		var thn: int = b.year + (1 if b.month == 12 else 0)
		akhir = Time.get_unix_time_from_datetime_string("%04d-%02d-01T00:00:00" % [thn, bln]) - 86400
	return _tgl(u) + " - " + _tgl(akhir)

static func _tgl(u: int) -> String:
	var x: = Time.get_datetime_dict_from_unix_time(u)
	return "%02d/%02d/%04d" % [x.day, x.month, x.year]
