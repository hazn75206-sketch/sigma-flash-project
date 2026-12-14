extends HBoxContainer
class_name InfoPemain







const TITLE: = [
	["SIGMA PIONEER", 0, "Akun Developer Resmi Sigma: Frontline: Fire Control", "verif"], 
	["TERMINATOR", 0, "Total 100 eliminasi di semua mode.", "kill:100"], 
	["DOMINATOR", 0, "Menang (Booyah) 5 kali di Battle Royale.", "menang_pvp:5"], 
	["CHAINKILLER", 1, "Kill terbaik 5 atau lebih dalam satu pertandingan.", "terbaik:5"], 
	["WRESTLER", 1, "Menang 5 kali di Fight Out.", "menang_duel:5"], 
	["FIRST BOOYAH", 1, "Booyah pertama di Battle Royale.", "menang_pvp:1"], 
	["VETERAN", 1, "Bermain 50 pertandingan.", "main:50"], 
	["SURVIVOR", 1, "Total waktu bermain 120 menit.", "menit:120"], 
	["DUELIST", 1, "Bermain 10 pertandingan Fight Out.", "main_duel:10"], 
	["ROOKIE", 1, "Selesaikan pertandingan pertama.", "main:1"], 
]
const WARNA_TIER: = [Color(0.95, 0.22, 0.25), Color(0.98, 0.72, 0.12)]
const MODE_SUKA: = [["SG_UI_Mode_Unlimited", "TIDAK ADA PREFERENSI"], ["SG_UI_Mode_BR", "BATTLE ROYALE"], ["SG_UI_Mode_CS", "FIGHT OUT"]]
const BIO_MODE: = ["duel", "pvp"]
const AKSEN: = Color(0.2, 0.75, 0.95)
const GELAP: = Color(0.05, 0.06, 0.13, 0.9)

var _tab: = 0
var _sub: = 0
var _buka: = -1
var _kiri: VBoxContainer
var _kanan: Control
var _filter_tier: = -1
var _title_pilih: = ""

static func buka(induk: Control, saat_tutup: = Callable()) -> void :
	var j: = UISigma.jendela("Info Pemain", Vector2(980, 560))
	induk.add_child(j.akar)
	var ip: = InfoPemain.new()
	ip.size_flags_vertical = Control.SIZE_EXPAND_FILL
	j.isi.add_child(ip)
	if saat_tutup.is_valid():
		j.akar.tree_exited.connect(saat_tutup)

func _ready() -> void :
	add_theme_constant_override("separation", 0)
	var kolom: = PanelContainer.new()
	kolom.add_theme_stylebox_override("panel", UISigma.kotak("SG_UI_White3", GELAP, Vector4(0, 6, 0, 6)))
	kolom.custom_minimum_size = Vector2(210, 0)
	add_child(kolom)
	_kiri = VBoxContainer.new()
	_kiri.add_theme_constant_override("separation", 4)
	kolom.add_child(_kiri)
	_kanan = Control.new()
	_kanan.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_kanan.clip_contents = true
	add_child(_kanan)
	var d: = SesiSigma.d
	_title_pilih = str(d.get("title", ""))
	_tampil(0)



static func stat(mode: String) -> Dictionary:
	var sm = SesiSigma.d.get("stat_mode", {})
	var st: Dictionary = sm.get(mode, {}) if sm is Dictionary else {}
	var r: = {}
	for k in ["main", "menang", "kill", "tumbang", "terbaik", "menit"]:
		r[k] = int(st.get(k, 0))
	return r

static func punya_title(syarat: String) -> bool:
	if syarat == "verif":
		return SesiSigma.terverifikasi()
	var p: = syarat.split(":")
	var k: = p[0]
	var batas: = int(p[1])
	var br: = stat("pvp")
	var fo: = stat("duel")
	match k:
		"menang_pvp": return br.menang >= batas
		"menang_duel": return fo.menang >= batas
		"main_duel": return fo.main >= batas
		"terbaik": return maxi(br.terbaik, fo.terbaik) >= batas
		_: return int(br.get(k, 0)) + int(fo.get(k, 0)) >= batas


static func data_bio(mode: String) -> Array:
	var s: = stat(mode)
	var main: = maxi(1, s.main)
	var kd: = float(s.kill) / maxf(1.0, float(s.tumbang) if mode == "duel" else float(maxi(1, s.main - s.menang)))
	return [
		["menang", "JUMLAH BOOYAH" if mode == "pvp" else "JUMLAH MENANG", str(s.menang)], 
		["main", "PERTANDINGAN", str(s.main)], 
		["kill", "ELIMINASI", str(s.kill)], 
		["terbaik", "KILL TERBAIK", str(s.terbaik)], 
		["kd", "K/D", "%.2f" % kd], 
		["rasio", "RASIO MENANG", "%.2f%%" % (100.0 * s.menang / main)], 
		["menit", "WAKTU BERMAIN", "%d mnt" % s.menit], 
	]



func _tampil(i: int) -> void :
	_tab = i
	for c in _kiri.get_children():
		_kiri.remove_child(c)
		c.queue_free()
	var nama: = ["DASAR", "TITLE GLORY", "TITLE", "BATTLE BIO"]
	var subs: = {1: ["MINGGU INI", "TERTINGGI"], 3: ["FO-RANKED", "BR-RANKED"]}
	for t in nama.size():
		_kiri.add_child(_tombol_tab(nama[t], t == _tab, subs.has(t), t))
		if subs.has(t) and _buka == t:
			for j in subs[t].size():
				_kiri.add_child(_tombol_sub(subs[t][j], t == _tab and j == _sub, t, j))
	for c in _kanan.get_children():
		c.queue_free()
	match i:
		0: _isi_dasar()
		1: _isi_glory()
		2: _isi_title()
		3: _isi_bio()

func _tombol_tab(teks: String, aktif: bool, ada_sub: bool, t: int) -> Button:
	var b: = Button.new()
	b.text = "  " + teks
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(210, 62)
	b.add_theme_font_size_override("font_size", 22)
	var g: = UISigma.kotak("SG_UI_White3", AKSEN if aktif else Color(0, 0, 0, 0), Vector4(8, 4, 8, 4))
	for st in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(st, g)
	b.add_theme_color_override("font_color", Color.WHITE if aktif else Color(0.85, 0.88, 0.95))
	if ada_sub:
		var panah: = UISigma.gambar("SG_Icon_Arrow_New02", Vector2(18, 12), UISigma.KUNING if not aktif else Color.WHITE)
		panah.pivot_offset = Vector2(9, 6)
		panah.rotation = PI if _buka == t else 0.0
		b.add_child(panah)
		panah.position = Vector2(176, 25)
		panah.size = Vector2(18, 12)
	b.pressed.connect( func():
		if ada_sub:
			if _buka == t and _tab == t:
				_buka = -1
			else:
				if _tab != t:
					_sub = 0
				_buka = t
		else:
			_buka = -1
		_tampil(t))
	UISigma.efek_tekan(b)
	return b

func _tombol_sub(teks: String, aktif: bool, t: int, j: int) -> Control:
	var b: = Button.new()
	b.text = "   " + teks
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(210, 50)
	b.add_theme_font_size_override("font_size", 18)
	var g: = UISigma.kotak("SG_UI_White3", Color(0.15, 0.35, 0.5, 0.9) if aktif else Color(0, 0, 0, 0), Vector4(8, 4, 8, 4))
	for st in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(st, g)
	var garis: = ColorRect.new()
	garis.color = AKSEN if aktif else Color(0.4, 0.45, 0.6, 0.6)
	garis.position = Vector2(4, 0)
	garis.size = Vector2(3 if aktif else 2, 50)
	garis.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(garis)
	b.pressed.connect( func():
		_sub = j
		_tampil(t))
	UISigma.efek_tekan(b)
	return b



func _di(c: Control, pos: Vector2, ukuran: = Vector2.ZERO) -> Control:
	_kanan.add_child(c)
	c.position = pos
	if ukuran != Vector2.ZERO:
		c.size = ukuran
	return c

func _kotak(warna: Color, ukuran: Vector2) -> Panel:
	var p: = Panel.new()
	p.add_theme_stylebox_override("panel", UISigma.kotak("SG_UI_White3", warna, Vector4.ZERO))
	p.size = ukuran
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p


func _kolom(y: float, judul: String, ikon: String, teks: String, tombol_ikon: String, aksi: Callable) -> void :
	_di(UISigma.label(judul, 19, Color(0.85, 0.88, 0.95), 2), Vector2(70, y + 9))
	var isi: = _kotak(Color(0.02, 0.03, 0.08, 0.85), Vector2(282, 46))
	_di(isi, Vector2(260, y))
	var x: = 12.0
	if ikon != "":
		var g: = UISigma.gambar(ikon, Vector2(26, 26))
		isi.add_child(g)
		g.position = Vector2(10, 10)
		g.size = Vector2(26, 26)
		x = 44.0
	var l: = UISigma.label(teks, 18, Color.WHITE, 2)
	l.clip_text = true
	isi.add_child(l)
	l.position = Vector2(x, 10)
	l.size = Vector2(282 - x - 8, 26)
	if teks == str(SesiSigma.d.nama):
		UISigma.pasang_v(l, 18)
	var b: = Button.new()
	var gb: = UISigma.kotak("SG_UI_White3", Color(0.88, 0.9, 0.95), Vector4.ZERO)
	for st in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(st, gb)
	_di(b, Vector2(546, y), Vector2(46, 46))
	var ik: = UISigma.gambar(tombol_ikon, Vector2(24, 24), Color(0.15, 0.17, 0.25))
	if tombol_ikon == "SG_Icon_Arrow_New02":
		ik.custom_minimum_size = Vector2(20, 14)
		ik.size = Vector2(20, 14)
		ik.position = Vector2(13, 16)
	else:
		ik.size = Vector2(24, 24)
		ik.position = Vector2(11, 11)
	b.add_child(ik)
	b.pressed.connect(aksi)
	UISigma.efek_tekan(b)

	var tk: = Button.new()
	tk.flat = true
	for st in ["normal", "hover", "pressed", "focus"]:
		tk.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	isi.add_child(tk)
	tk.position = Vector2.ZERO
	tk.size = isi.size
	tk.pressed.connect(aksi)


func _pilihan(y: float, daftar: Array, sekarang: int, simpan: Callable) -> void :
	var tutup: = Button.new()
	tutup.flat = true
	for st in ["normal", "hover", "pressed", "focus"]:
		tutup.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	_di(tutup, Vector2.ZERO, Vector2(2000, 2000))
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	var p: = PanelContainer.new()
	p.add_theme_stylebox_override("panel", UISigma.kotak("SG_UI_White3", Color(0.1, 0.12, 0.24, 0.98), Vector4(0, 0, 0, 0)))
	p.add_child(v)
	_di(p, Vector2(260, y + 48))
	tutup.pressed.connect( func():
		tutup.queue_free()
		p.queue_free())
	for i in daftar.size():
		var it: Array = daftar[i]
		var b: = Button.new()
		b.text = it[1]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(332, 44)
		b.add_theme_font_size_override("font_size", 17)
		var kiri: = 44.0 if it[0] != "" else 12.0
		var g: = UISigma.kotak("SG_UI_White3", AKSEN if i == sekarang else Color(0, 0, 0, 0), Vector4(kiri, 4, 10, 4))
		for st in ["normal", "focus"]:
			b.add_theme_stylebox_override(st, g)
		var gh: = UISigma.kotak("SG_UI_White3", Color(0.25, 0.3, 0.5), Vector4(kiri, 4, 10, 4))
		for st in ["hover", "pressed"]:
			b.add_theme_stylebox_override(st, gh)
		if it[0] != "":
			var ik: = UISigma.gambar(it[0], Vector2(24, 24))
			b.add_child(ik)
			ik.position = Vector2(10, 10)
			ik.size = Vector2(24, 24)
		b.pressed.connect( func():
			simpan.call(i)
			SesiSigma.simpan()
			_tampil(_tab))
		v.add_child(b)



func _isi_dasar() -> void :
	var d: = SesiSigma.d
	var y: = 24.0
	var langkah: = 62.0
	_kolom(y, "Nickname", "", str(d.nama) if str(d.nama) != "" else "Pemain", "SG_UI_icon_Revise", _ganti_nama)
	y += langkah
	var bhs: = str(d.get("bahasa", "Indonesia"))
	_kolom(y, "Bahasa", "", bhs, "SG_UI_Icon_Rotaion" if UISigma.ada("SG_UI_Icon_Rotaion") else "SG_Icon_Arrow_New02", func():
		d.bahasa = "English" if bhs == "Indonesia" else "Indonesia"
		SesiSigma.simpan()
		_tampil(0))
	y += langkah
	var jk: = clampi(int(d.get("jk", 0 if str(d.gender) == "Male" else 1)), 0, 1)
	var yjk: = y
	_kolom(y, "Jenis Kelamin", "", ["PRIA", "WANITA"][jk], "SG_Icon_Arrow_New02", func():
		_pilihan(yjk, [["", "PRIA"], ["", "WANITA"]], jk, func(i): d.jk = i))
	y += langkah
	var rk: = clampi(int(d.get("rank_tampil", 1)), 0, 1)
	var rank_list: = [["SG_UI_Mode_BR", "BR-RANKED"], ["SG_UI_Mode_CS", "FO-RANKED"]]
	var yrk: = y
	_kolom(y, "Rank", rank_list[rk][0], rank_list[rk][1], "SG_Icon_Arrow_New02", func():
		_pilihan(yrk, rank_list, rk, func(i): d.rank_tampil = i))
	y += langkah
	var hari: Array = ProfilLobi.ONLINE
	var ho: = posmod(int(d.get("online", hari.size() - 1)), hari.size())
	var yho: = y
	_kolom(y, "Hari Aktif", hari[ho][0], str(hari[ho][1]).to_upper(), "SG_Icon_Arrow_New02", func():
		_pilihan(yho, _besar(hari), ho, func(i): d.online = i))
	y += langkah
	var waktu: Array = ProfilLobi.AKTIF
	var wa: = posmod(int(d.get("aktif", waktu.size() - 1)), waktu.size())
	var ywa: = y
	_kolom(y, "Waktu Aktif", waktu[wa][0], str(waktu[wa][1]).to_upper(), "SG_Icon_Arrow_New02", func():
		_pilihan(ywa, _besar(waktu), wa, func(i): d.aktif = i))
	y += langkah
	var ms: = clampi(int(d.get("mode_suka", 0)), 0, MODE_SUKA.size() - 1)
	var yms: = y
	_kolom(y, "Mode", MODE_SUKA[ms][0], MODE_SUKA[ms][1], "SG_Icon_Arrow_New02", func():
		_pilihan(yms, MODE_SUKA, ms, func(i): d.mode_suka = i))

func _besar(daftar: Array) -> Array:
	return daftar.map( func(it): return [it[0], str(it[1]).to_upper()])

func _ganti_nama() -> void :
	var j: = UISigma.jendela("Ganti Nickname", Vector2(520, 250))
	get_tree().root.add_child(j.akar)
	var inp: = LineEdit.new()
	inp.text = SesiSigma.d.nama
	inp.max_length = 14
	inp.custom_minimum_size = Vector2(0, 50)
	j.isi.add_child(inp)
	var ok: = UISigma.tombol("SIMPAN", "SG_UI_Btn_02_Big", Vector2(172, 52))
	ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ok.pressed.connect( func():
		if inp.text.strip_edges() != "":
			SesiSigma.d.nama = inp.text.strip_edges()
			SesiSigma.simpan()
		UISigma.tutup_jendela(j.akar)
		if is_inside_tree():
			_tampil(0))
	j.isi.add_child(ok)



func _isi_glory() -> void :
	var w: = 740.0
	var ik: = UISigma.gambar("SG_UI_Profile_Icon_Tag" if UISigma.ada("SG_UI_Profile_Icon_Tag") else "SG_UI_Icon_Gift", Vector2(54, 54), Color(0.6, 0.55, 0.8, 0.5))
	_di(ik, Vector2(w / 2 - 27, 150), Vector2(54, 54))
	var l: = UISigma.label("BELUM ADA TITLE GLORY", 20, Color(0.6, 0.62, 0.72), 2)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_di(l, Vector2(0, 212), Vector2(w, 28))
	var s: = UISigma.label(["Minggu ini", "Tertinggi"][_sub] + " • title glory didapat dari papan peringkat", 14, Color(0.5, 0.52, 0.62), 0)
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_di(s, Vector2(0, 242), Vector2(w, 20))
	var b: = Button.new()
	b.text = "LEADERBOARD  »"
	b.flat = true
	b.add_theme_font_size_override("font_size", 20)
	b.add_theme_color_override("font_color", UISigma.KUNING)
	b.pressed.connect( func(): UISigma.toast(self, "Leaderboard butuh server (remake offline)"))
	_di(b, Vector2(w / 2 - 110, 270), Vector2(220, 40))




static func lencana_title(nama: String, tier: int, ukuran: = Vector2(250, 52), punya: = true) -> Control:
	var c: = Control.new()
	c.custom_minimum_size = ukuran
	c.size = ukuran
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var w: Color = WARNA_TIER[tier] if punya else Color(0.35, 0.37, 0.45)

	for kanan in [false, true]:
		var sayap: = Panel.new()
		var ss: = StyleBoxFlat.new()
		ss.bg_color = w.darkened(0.25)
		ss.skew = Vector2(0.6 if kanan else -0.6, 0)
		ss.border_color = w.lightened(0.4)
		ss.set_border_width_all(1)
		sayap.add_theme_stylebox_override("panel", ss)
		sayap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.add_child(sayap)
		sayap.size = Vector2(ukuran.x * 0.22, ukuran.y * 0.5)
		sayap.position = Vector2(ukuran.x * (0.76 if kanan else 0.02), ukuran.y * 0.25)
	var badan: = Panel.new()
	var sb: = StyleBoxFlat.new()
	sb.bg_color = w.darkened(0.1)
	sb.border_color = w.lightened(0.55)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(int(ukuran.y * 0.3))
	sb.shadow_color = Color(w, 0.45)
	sb.shadow_size = 6
	badan.add_theme_stylebox_override("panel", sb)
	badan.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(badan)
	badan.size = Vector2(ukuran.x * 0.76, ukuran.y * 0.7)
	badan.position = Vector2(ukuran.x * 0.12, ukuran.y * 0.15)
	var l: = UISigma.label(nama, int(ukuran.y * 0.36), Color.WHITE if punya else Color(0.7, 0.72, 0.78), 3)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_outline_color", w.darkened(0.6))
	c.add_child(l)
	l.position = badan.position
	l.size = badan.size
	return c

func _isi_title() -> void :
	var d: = SesiSigma.d

	var tier_nama: = ["SEMUA TIER", "MERAH", "EMAS"]
	var f: = Button.new()
	f.text = "  " + tier_nama[_filter_tier + 1] + "   ▾"
	f.alignment = HORIZONTAL_ALIGNMENT_LEFT
	f.add_theme_font_size_override("font_size", 17)
	var gf: = UISigma.kotak("SG_UI_White3", Color(0.02, 0.03, 0.08, 0.85), Vector4(8, 4, 8, 4))
	for st in ["normal", "hover", "pressed", "focus"]:
		f.add_theme_stylebox_override(st, gf)
	f.pressed.connect( func():
		_filter_tier = (_filter_tier + 2) % 3 - 1
		_tampil(2))
	_di(f, Vector2(20, 12), Vector2(250, 42))

	var urut: = TITLE.filter( func(t): return _filter_tier < 0 or t[1] == _filter_tier)
	urut.sort_custom( func(a, b): return int(punya_title(a[3])) > int(punya_title(b[3])))
	if _title_pilih == "" and not urut.is_empty():
		_title_pilih = urut[0][0]
	var s: = ScrollContainer.new()
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_di(s, Vector2(14, 62), Vector2(530, 400))
	var g: = GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 14)
	s.add_child(g)
	var dipakai: = str(d.get("title", ""))
	for t in urut:
		var ok: = punya_title(t[3])
		var sel: = Control.new()
		sel.custom_minimum_size = Vector2(256, 74)
		var lc: = lencana_title(t[0], t[1], Vector2(250, 52), ok)
		sel.add_child(lc)
		lc.position = Vector2(3, 2)
		if t[0] == _title_pilih:
			var bingkai: = Panel.new()
			var sb: = StyleBoxFlat.new()
			sb.bg_color = Color(0, 0, 0, 0)
			sb.border_color = UISigma.KUNING
			sb.set_border_width_all(2)
			bingkai.add_theme_stylebox_override("panel", sb)
			bingkai.mouse_filter = Control.MOUSE_FILTER_IGNORE
			sel.add_child(bingkai)
			bingkai.size = Vector2(256, 56)
		if t[0] == dipakai:
			var tp: = UISigma.label("— DIPAKAI —", 13, Color.WHITE, 2)
			tp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			sel.add_child(tp)
			tp.position = Vector2(0, 56)
			tp.size = Vector2(256, 18)
		var b: = Button.new()
		b.flat = true
		for st in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
		sel.add_child(b)
		b.size = Vector2(256, 56)
		var nm: String = t[0]
		b.pressed.connect( func():
			_title_pilih = nm
			_tampil(2))
		g.add_child(sel)

	var detail: Array = []
	for t in TITLE:
		if t[0] == _title_pilih:
			detail = t
	if detail.is_empty():
		return
	var ok2: = punya_title(detail[3])
	_di(_kotak(WARNA_TIER[detail[1]], Vector2(4, 22)), Vector2(552, 22))
	_di(UISigma.label(detail[0], 20, Color.WHITE, 2), Vector2(564, 18))
	var awal: = "" if detail[3] == "verif" else ("Didapatkan: " if ok2 else "Belum didapat. Syarat: ")
	var ket: = UISigma.label(awal + detail[2], 15, Color(0.65, 0.68, 0.78), 0)
	ket.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_di(ket, Vector2(564, 52), Vector2(164, 160))
	var info: = UISigma.label("Tampil di kartu Battle Bio & profil saat dipakai", 13, Color(0.6, 0.62, 0.72), 0)
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_di(info, Vector2(556, 300), Vector2(172, 60))
	if ok2:
		var pakai: bool = detail[0] == dipakai
		var tb: = UISigma.tombol("HILANGKAN" if pakai else "TAMPILKAN", "SG_UI_Btn_01_Big" if pakai else "SG_UI_Btn_02_Big", Vector2(160, 50), 19)
		tb.pressed.connect( func():
			d.title = "" if pakai else detail[0]
			SesiSigma.simpan()
			_tampil(2))
		_di(tb, Vector2(562, 370), Vector2(160, 50))



func _isi_bio() -> void :
	var d: = SesiSigma.d
	var mode: String = BIO_MODE[_sub]
	if not (d.get("bio") is Dictionary):
		d.bio = {}
	var pilih: Array = d.bio.get(mode, [])
	var data: = data_bio(mode)

	var kartu: = Panel.new()
	var sk: = StyleBoxFlat.new()
	sk.bg_color = Color(0.2, 0.15, 0.4)
	sk.border_color = AKSEN
	sk.set_border_width_all(3)
	sk.border_width_top = 5
	kartu.add_theme_stylebox_override("panel", sk)
	kartu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_di(kartu, Vector2(40, 40), Vector2(236, 392))
	var latar: = UISigma.gambar(SesiSigma.banner(), Vector2(230, 300), Color(1, 1, 1, 0.35))
	latar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	kartu.add_child(latar)
	latar.position = Vector2(3, 40)
	latar.size = Vector2(230, 240)
	var hero: = str(d.get("outfit", ""))
	var potret: = "SG_Icon_avatar_" + hero if hero in KarakterSigma.HERO and UISigma.ada("SG_Icon_avatar_" + hero) else SesiSigma.avatar()
	var gp: = UISigma.gambar(potret, Vector2(200, 210))
	kartu.add_child(gp)
	gp.position = Vector2(18, 52)
	gp.size = Vector2(200, 210)
	var nm: = UISigma.label(str(d.nama) if str(d.nama) != "" else "Pemain", 20, UISigma.KUNING, 3)
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kartu.add_child(nm)
	nm.position = Vector2(0, 10)
	nm.size = Vector2(236, 28)
	UISigma.pasang_v(nm, 18)

	var med: = ProfilLobi.medali_besar(int(d.level), mode == "duel")
	if UISigma.ada(med):
		var gm: = UISigma.gambar(med, Vector2(40, 38))
		kartu.add_child(gm)
		gm.position = Vector2(190, 44)
		gm.size = Vector2(40, 38)

	for i in 3:
		var y: = 290.0 + i * 32.0
		var kiri: = "--"
		var kanan: = "--"
		if i < pilih.size():
			for r in data:
				if r[0] == pilih[i]:
					kiri = r[1]
					kanan = r[2]
		var a: = UISigma.label(kiri, 14, Color(0.85, 0.88, 0.95), 2)
		kartu.add_child(a)
		a.position = Vector2(12, y)
		var bb: = UISigma.label(kanan, 14, UISigma.KUNING, 2)
		bb.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		kartu.add_child(bb)
		bb.position = Vector2(120, y)
		bb.size = Vector2(104, 20)
		var gr: = _kotak(Color(1, 1, 1, 0.2), Vector2(212, 1))
		kartu.add_child(gr)
		gr.position = Vector2(12, y + 24)

	var tt: = str(d.get("title", ""))
	for t in TITLE:
		if t[0] == tt and punya_title(t[3]):
			var lc: = lencana_title(t[0], t[1], Vector2(200, 40))
			_di(lc, Vector2(58, 14))

	var panel: = _kotak(Color(0.02, 0.03, 0.08, 0.6), Vector2(430, 440))
	_di(panel, Vector2(300, 14))
	_di(_kotak(AKSEN, Vector2(4, 22)), Vector2(312, 30))
	_di(UISigma.label("DATA CUSTOM (%d/3)  •  %s" % [pilih.size(), ["FO-RANKED", "BR-RANKED"][_sub]], 19, Color.WHITE, 2), Vector2(324, 26))
	for i in data.size():
		var r: Array = data[i]
		var y: = 66.0 + i * 50.0
		var baris: = _kotak(Color(0.12, 0.14, 0.24, 0.9), Vector2(358, 44))
		_di(baris, Vector2(312, y))
		var l1: = UISigma.label(r[1], 17, Color(0.85, 0.88, 0.95), 2)
		baris.add_child(l1)
		l1.position = Vector2(14, 10)
		var l2: = UISigma.label(r[2], 17, Color.WHITE, 2)
		l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		baris.add_child(l2)
		l2.position = Vector2(200, 10)
		l2.size = Vector2(146, 24)
		var cek: = Button.new()
		cek.toggle_mode = true
		cek.button_pressed = pilih.has(r[0])
		cek.text = "✓" if cek.button_pressed else ""
		cek.add_theme_font_size_override("font_size", 20)
		var gc: = StyleBoxFlat.new()
		gc.bg_color = AKSEN if cek.button_pressed else Color(0, 0, 0, 0.3)
		gc.border_color = Color(0.75, 0.8, 0.9)
		gc.set_border_width_all(2)
		gc.set_corner_radius_all(3)
		for st in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
			cek.add_theme_stylebox_override(st, gc)
		_di(cek, Vector2(684, y + 8), Vector2(28, 28))
		var kunci: String = r[0]
		cek.toggled.connect( func(on: bool):
			var p: Array = d.bio.get(mode, [])
			if on and not p.has(kunci):
				if p.size() >= 3:
					UISigma.toast(self, "Maksimal 3 data")
				else:
					p.append(kunci)
			elif not on:
				p.erase(kunci)
			d.bio[mode] = p
			SesiSigma.simpan()
			_tampil.call_deferred(3))
