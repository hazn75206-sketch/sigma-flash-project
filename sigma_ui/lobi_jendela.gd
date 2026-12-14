extends RefCounted
class_name LobiJendela




static func nama_outfit(o: String, g := "") -> String:
	return str(_set_dari(o, g)[0])

static func ikon_outfit(o: String, g := "") -> String:
	return str(_set_dari(o, g)[1])

static func _set_dari(o: String, g: String) -> Array:
	if g == "":
		g = SesiSigma.d.gender if SesiSigma.SET_PAKAIAN[SesiSigma.d.gender].has(o) else ("Female" if SesiSigma.SET_PAKAIAN.Female.has(o) else "Male")
	return SesiSigma.set_pakaian(g, o)
const ALIAS_IKON := {"AK47": "ak", "UMP45": "ump", "USP45": "usp", "Pan": "changuo", "MP5_Max": "mp5"}
const MISI := [
	["main1", "Selesaikan 1 pertandingan", "total_main", 1, 200, 0],
	["kill10", "Kalahkan 10 musuh", "total_kill", 10, 300, 0],
	["level3", "Capai level 3", "level", 3, 400, 10],
	["main10", "Selesaikan 10 pertandingan", "total_main", 10, 800, 20],
	["kill50", "Kalahkan 50 musuh", "total_kill", 50, 1000, 30],
]

var lobi
var _ikon_senjata := {}

func _init(l) -> void:
	lobi = l
	for n in DataAtlas.SPR:
		if n.to_lower().begins_with("sg_icon_weapon_"):
			_ikon_senjata[n.substr(15).to_lower()] = n

func _buka(judul: String, ukuran := Vector2(620, 440)) -> Dictionary:
	var j := UISigma.jendela(judul, ukuran)
	lobi.ui.add_child(j.akar)
	return j


func _buka_samping(judul: String, ukuran := Vector2(560, 560)) -> Dictionary:
	var j := _buka(judul, ukuran)
	var gelap: ColorRect = j.akar.get_child(0)
	gelap.color.a = 0.25
	var k: Control = j.kotak
	k.anchor_left = 1.0
	k.anchor_right = 1.0
	k.anchor_top = 0.5
	k.anchor_bottom = 0.5
	k.offset_left = -ukuran.x - 24
	k.offset_right = -24
	k.offset_top = -ukuran.y * 0.5
	k.offset_bottom = ukuran.y * 0.5
	lobi.panggung.geser_layar = -0.22
	j.akar.tree_exiting.connect(func():
		if is_instance_valid(lobi):
			lobi.panggung.geser_layar = 0.0
			lobi.panggung.pose_lobi())
	return j

func _gulir(isi: Control) -> ScrollContainer:
	var s := ScrollContainer.new()
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	isi.add_child(s)
	return s

func _sel(lebar: float, tinggi: float, pilih: bool) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(lebar, tinggi)
	var g := UISigma.kotak("SG_UI_Frame_List_selected" if pilih else "SG_UI_Frame_List", Color.WHITE if pilih else Color(0.35, 0.45, 0.75), Vector4(6, 6, 6, 6))
	for st in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(st, g)
	UISigma.efek_tekan(b)
	return b

func _isi_sel(b: Button, ikon: String, teks: String, sub := "", warna_sub := UISigma.KUNING) -> void:
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 6
	v.offset_right = -6
	v.offset_top = 6
	v.offset_bottom = -4
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	if ikon != "":
		var g := UISigma.gambar(ikon, Vector2(0, b.custom_minimum_size.y * 0.5))
		g.size_flags_vertical = Control.SIZE_EXPAND_FILL
		v.add_child(g)
	var l := UISigma.label(teks, 15)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	v.add_child(l)
	if sub != "":
		var s := UISigma.label(sub, 14, warna_sub)
		s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(s)

func _segarkan_isi(j: Dictionary, bangun: Callable) -> void:
	for c in j.isi.get_children():
		c.queue_free()
	bangun.call(j.isi)

func ikon_senjata(nama: String) -> String:
	var k: String = ALIAS_IKON.get(nama, nama).to_lower()
	return _ikon_senjata.get(k, "")

static func daftar_senjata(jenis: String) -> PackedStringArray:
	var out := PackedStringArray()
	for f in DirAccess.get_files_at("res://sigma_senjata/held/" + jenis + "/"):
		f = f.trim_suffix(".import").trim_suffix(".remap")
		if f.ends_with(".glb") and not out.has(f.get_basename()):
			out.append(f.get_basename())
	return out

static func daftar_outfit(gender: String) -> PackedStringArray:
	var out := PackedStringArray(["Base"])
	for o in SesiSigma.SET_PAKAIAN[gender]:
		if o != "Base" and ResourceLoader.exists("res://sigma_karakter/%s/outfits/%s_Outfit_%s.glb" % [gender.to_lower(), gender, o]):
			out.append(o)
	return out



func karakter() -> void:
	var j := _buka_samping("Karakter")
	_segarkan_isi(j, func(isi): _isi_karakter(j, isi))

func _isi_karakter(j: Dictionary, isi: VBoxContainer) -> void:
	var d := SesiSigma.d
	isi.add_child(UISigma.label("JENIS KELAMIN", 16, UISigma.ABU))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	isi.add_child(h)
	for g in [["Male", "SG_UI_Icon_Man", "Pria"], ["Female", "SG_UI_Icon_Woman", "Wanita"]]:
		var b := _sel(120, 96, d.gender == g[0])
		_isi_sel(b, g[1], g[2])
		var kode: String = g[0]
		b.pressed.connect(func():
			d.gender = kode
			if not daftar_outfit(kode).has(d.outfit if d.outfit != "" else "Base"):
				d.outfit = ""
			SesiSigma.simpan()
			lobi.segarkan()
			_segarkan_isi(j, func(i): _isi_karakter(j, i)))
		h.add_child(b)
	isi.add_child(UISigma.label("PAKAIAN", 16, UISigma.ABU))
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	_gulir(isi).add_child(grid)
	for o in daftar_outfit(d.gender):
		var milik: bool = o == "Base" or d.milik.has(o)
		var dipakai: bool = (d.outfit if d.outfit != "" else "Base") == o
		var b := _sel(120, 126, dipakai)
		var ikon: String = ikon_outfit(o, d.gender)
		_isi_sel(b, ikon, nama_outfit(o, d.gender), "Dipakai" if dipakai else ("" if milik else "%d emas" % SesiSigma.HARGA_OUTFIT.get(o, 0)), UISigma.HIJAU if dipakai else UISigma.KUNING)
		if not milik:
			var kunci := UISigma.gambar("SG_UI_Icon_Lock", Vector2(26, 30))
			kunci.position = Vector2(88, 6)
			b.add_child(kunci)
		var kode: String = o
		b.pressed.connect(func():
			if not (kode == "Base" or d.milik.has(kode)):
				_beli(kode, func(): _segarkan_isi(j, func(i): _isi_karakter(j, i)))
				return
			d.outfit = "" if kode == "Base" else kode
			if d.pakaian is Dictionary:
				d.pakaian.erase(d.gender)
			SesiSigma.simpan()
			lobi.segarkan()
			_segarkan_isi(j, func(i): _isi_karakter(j, i)))
		grid.add_child(b)

func _beli(o: String, selesai := Callable()) -> void:
	var d := SesiSigma.d
	var harga: int = SesiSigma.HARGA_OUTFIT.get(o, 0)
	var j := _buka("Beli Pakaian", Vector2(480, 300))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	j.isi.add_child(h)
	h.add_child(UISigma.gambar(ikon_outfit(o), Vector2(110, 90)))
	var v := VBoxContainer.new()
	h.add_child(v)
	v.add_child(UISigma.label(nama_outfit(o), 24))
	var hh := HBoxContainer.new()
	hh.add_child(UISigma.gambar("SG_UI_Icon_Gold", Vector2(26, 26)))
	hh.add_child(UISigma.label(UISigma.angka(harga), 24, UISigma.KUNING))
	v.add_child(hh)
	v.add_child(UISigma.label("Emas kamu: " + UISigma.angka(int(d.emas)), 16, UISigma.ABU))
	var b := UISigma.tombol("BELI", "SG_UI_Btn_PurchaseG", Vector2(172, 54))
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.disabled = int(d.emas) < harga
	j.isi.add_child(b)
	b.pressed.connect(func():
		d.emas = int(d.emas) - harga
		d.milik.append(o)
		SesiSigma.simpan()
		lobi.segarkan()
		UISigma.tutup_jendela(j.akar)
		UISigma.toast(lobi.ui, "Berhasil membeli " + nama_outfit(o) + "!")
		if selesai.is_valid():
			selesai.call())



func senjata(tab := 0) -> void:
	UISigma.suara("SFX_UI_Page_Lobby_Weapon_Armory", -2.0)
	var j := _buka_samping("Senjata", Vector2(580, 580))
	_segarkan_isi(j, func(isi): _isi_senjata(j, isi, tab))

func _isi_senjata(j: Dictionary, isi: VBoxContainer, tab: int) -> void:
	var d := SesiSigma.d
	var kunci: String = ["senjata_utama", "senjata_kedua"][tab]
	lobi.panggung.pose_senjata(d[kunci])
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	isi.add_child(h)
	for i in 2:
		var b := Button.new()
		b.text = ["UTAMA", "KEDUA"][i]
		b.custom_minimum_size = Vector2(150, 48)
		var g := UISigma.kotak("SG_UI_Btn_Window_Tab", UISigma.BIRU if i == tab else Color(0.25, 0.3, 0.5), Vector4(10, 4, 10, 4))
		for st in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(st, g)
		var t := i
		b.pressed.connect(func(): _segarkan_isi(j, func(x): _isi_senjata(j, x, t)))
		h.add_child(b)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	_gulir(isi).add_child(grid)
	var daftar := []
	if tab == 0:
		for n in daftar_senjata("primary"):
			daftar.append("primary/" + n)
	else:
		for jenis in ["secondary", "melee"]:
			for n in daftar_senjata(jenis):
				daftar.append(jenis + "/" + n)
	for p in daftar:
		var nama: String = p.get_file()
		var b := _sel(168, 104, d[kunci] == p)
		_isi_sel(b, ikon_senjata(nama), nama)
		b.pressed.connect(func():
			d[kunci] = p
			SesiSigma.simpan()
			_segarkan_isi(j, func(x): _isi_senjata(j, x, tab)))
		grid.add_child(b)



func koleksi() -> void:
	var j := _buka("Koleksi", Vector2(760, 520))
	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	_gulir(j.isi).add_child(grid)
	var nama := _ikon_senjata.values()
	nama.sort()
	for n in nama:
		var b := _sel(136, 110, false)
		_isi_sel(b, n, n.substr(15))
		grid.add_child(b)



func misi() -> void:
	var j := _buka("Misi", Vector2(680, 500))
	_segarkan_isi(j, func(isi): _isi_misi(j, isi))

func _isi_misi(j: Dictionary, isi: VBoxContainer) -> void:
	var d := SesiSigma.d
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 8)
	_gulir(isi).add_child(v)
	for m in MISI:
		var nilai := int(d[m[2]])
		var selesai := nilai >= int(m[3])
		var diambil: bool = d.misi_ambil.has(m[0])
		var p := UISigma.panel("SG_UI_Frame_Content_02", Color(0.12, 0.16, 0.32), Vector4(14, 8, 10, 8))
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_child(p)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 12)
		p.add_child(h)
		h.add_child(UISigma.gambar("SG_UI_Lobby_icon_Mission", Vector2(34, 34)))
		var t := VBoxContainer.new()
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(t)
		t.add_child(UISigma.label(m[1], 19))
		var hb := HBoxContainer.new()
		t.add_child(hb)
		var bar := UISigma.bar(200, 8, UISigma.HIJAU if selesai else UISigma.BIRU)
		bar.max_value = m[3]
		bar.value = mini(nilai, m[3])
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hb.add_child(bar)
		hb.add_child(UISigma.label(" %d/%d" % [mini(nilai, m[3]), m[3]], 14, UISigma.ABU))
		var hadiah := HBoxContainer.new()
		h.add_child(hadiah)
		hadiah.add_child(UISigma.gambar("SG_UI_Icon_Gold", Vector2(22, 22)))
		hadiah.add_child(UISigma.label(str(m[4]), 16, UISigma.KUNING))
		if m[5] > 0:
			hadiah.add_child(UISigma.gambar("SG_UI_Icon_bigdiamond", Vector2(22, 22)))
			hadiah.add_child(UISigma.label(str(m[5]), 16, UISigma.KUNING))
		var b := UISigma.tombol("AMBIL" if not diambil else "SELESAI", "SG_UI_Btn_02_Mid", Vector2(118, 46), 18)
		b.disabled = not selesai or diambil
		var data: Array = m
		b.pressed.connect(func():
			d.misi_ambil.append(data[0])
			d.emas = int(d.emas) + int(data[4])
			d.berlian = int(d.berlian) + int(data[5])
			SesiSigma.simpan()
			lobi.segarkan()
			UISigma.toast(lobi.ui, "+%d emas" % data[4])
			_segarkan_isi(j, func(x): _isi_misi(j, x)))
		h.add_child(b)



func toko() -> void:
	UISigma.suara("SFX_UI_Page_Lobby_Store", -2.0)
	lobi.buka_halaman(TokoSigma.new())

func _isi_toko(j: Dictionary, isi: VBoxContainer) -> void:
	var d := SesiSigma.d
	var h := HBoxContainer.new()
	h.add_child(UISigma.gambar("SG_UI_Icon_Gold", Vector2(26, 26)))
	h.add_child(UISigma.label(UISigma.angka(int(d.emas)), 22, UISigma.KUNING))
	isi.add_child(h)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	_gulir(isi).add_child(grid)
	for o in SesiSigma.HARGA_OUTFIT:
		var gg := "Male" if SesiSigma.SET_PAKAIAN.Male.has(o) else "Female"
		if not ResourceLoader.exists("res://sigma_karakter/%s/outfits/%s_Outfit_%s.glb" % [gg.to_lower(), gg, o]):
			continue
		var milik: bool = d.milik.has(o)
		var v := VBoxContainer.new()
		grid.add_child(v)
		var b := _sel(150, 180, false)
		var dua: bool = SesiSigma.SET_PAKAIAN.Male.has(o) and SesiSigma.SET_PAKAIAN.Female.has(o)
		_isi_sel(b, ikon_outfit(o, gg), nama_outfit(o, gg), "Pria & Wanita" if dua else ("Pria" if gg == "Male" else "Wanita"), UISigma.ABU)
		v.add_child(b)
		var beli := UISigma.tombol("DIMILIKI" if milik else UISigma.angka(SesiSigma.HARGA_OUTFIT[o]), "SG_UI_Btn_02_Mid", Vector2(150, 46), 18)
		beli.icon = null if milik else UISigma.tex("SG_UI_Icon_Gold")
		beli.expand_icon = false
		beli.disabled = milik
		var kode: String = o
		beli.pressed.connect(func(): _beli(kode, func(): _segarkan_isi(j, func(x): _isi_toko(j, x))))
		if not milik:
			b.pressed.connect(func(): _beli(kode, func(): _segarkan_isi(j, func(x): _isi_toko(j, x))))
		v.add_child(beli)
	isi.add_child(UISigma.label("Pakaian yang dibeli bisa dipakai di menu Karakter.", 15, UISigma.ABU))



func harian() -> void:
	var d := SesiSigma.d
	var hari := Time.get_date_string_from_system()
	var j := _buka("Hadiah Harian", Vector2(520, 360))
	var p := UISigma.panel("SG_UI_Frame_Content_03", Color(0.12, 0.16, 0.32), Vector4(16, 12, 16, 12))
	j.isi.add_child(p)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 30)
	p.add_child(h)
	for it in [["SG_Icon_Signin_Gold", "200 Emas"], ["SG_Icon_Signin_Diamond", "5 Berlian"]]:
		var v := VBoxContainer.new()
		h.add_child(v)
		if UISigma.ada(it[0]):
			v.add_child(UISigma.gambar(it[0], Vector2(130, 76)))
		else:
			v.add_child(UISigma.gambar("SG_UI_Icon_Gold" if "Gold" in it[0] else "SG_UI_Icon_bigdiamond", Vector2(70, 70)))
		var l := UISigma.label(it[1], 20, UISigma.KUNING)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(l)
	var sudah: bool = d.harian_tgl == hari
	var b := UISigma.tombol("SUDAH DIAMBIL" if sudah else "AMBIL", "SG_UI_Btn_02_Big", Vector2(200, 52))
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.disabled = sudah
	j.isi.add_child(b)
	if sudah:
		j.isi.add_child(UISigma.label("Kembali lagi besok untuk hadiah berikutnya.", 15, UISigma.ABU))
	b.pressed.connect(func():
		d.harian_tgl = hari
		d.emas = int(d.emas) + 200
		d.berlian = int(d.berlian) + 5
		SesiSigma.simpan()
		lobi.segarkan()
		UISigma.tutup_jendela(j.akar)
		UISigma.toast(lobi.ui, "+200 emas, +5 berlian"))



func peringkat() -> void:
	if not SesiSigma.kunci_terbuka("papan"):
		UISigma.toast(lobi.ui, SesiSigma.PESAN_KUNCI)
		return
	var d := SesiSigma.d
	var j := _buka("Profil & Statistik", Vector2(560, 420))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 20)
	j.isi.add_child(h)
	var kiri := VBoxContainer.new()
	h.add_child(kiri)
	kiri.add_child(UISigma.gambar(lobi.medali(int(d.level)), Vector2(150, 124)))
	var nm := UISigma.label(d.nama, 24)
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kiri.add_child(nm)
	UISigma.pasang_v(nm)
	var lv := UISigma.label("Level %d" % int(d.level), 18, UISigma.KUNING)
	lv.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kiri.add_child(lv)
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 30)
	g.add_theme_constant_override("v_separation", 8)
	h.add_child(g)
	var kd := float(d.total_kill) / maxf(1.0, float(d.total_tumbang))
	for r in [["Pertandingan", d.total_main], ["Total kill", d.total_kill], ["Kill terbaik", d.kill_terbaik],
			["Tumbang", d.total_tumbang], ["K/D", "%.2f" % kd], ["EXP", "%d/%d" % [int(d.exp), SesiSigma.exp_level()]]]:
		g.add_child(UISigma.label(r[0], 19, UISigma.ABU))
		g.add_child(UISigma.label(str(r[1]), 21))



func pengaturan() -> void:
	PengaturanSigma.buka(lobi.ui)

func _pilihan(teks: Array, aktif: int, ubah: Callable) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	var tombol := []
	var gaya := func(b: Button, on: bool):
		var g := UISigma.kotak("SG_UI_Frame_Options_2", UISigma.BIRU if on else Color(0.2, 0.25, 0.45), Vector4(12, 6, 12, 6))
		for st in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(st, g)
	for i in teks.size():
		var b := Button.new()
		b.text = teks[i]
		b.custom_minimum_size = Vector2(104, 44)
		b.add_theme_font_size_override("font_size", 18)
		gaya.call(b, i == aktif)
		tombol.append(b)
		h.add_child(b)
		b.pressed.connect(func():
			for k in tombol.size():
				gaya.call(tombol[k], k == i)
			ubah.call(i))
	return h



func mode() -> void:
	PilihMode.buka(lobi, self)

func _mode_lama() -> void:
	var d := SesiSigma.d
	var j := _buka("Pilih Mode", Vector2(900, 380))
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 16)
	j.isi.add_child(h)
	for m in [["fo", "FIGHT OUT", "SG_UI_Lobby_icon_4p", "4v4 ronde, menang 4 ronde, beli senjata"], ["pvp", "LAWAN BOT", "SG_UI_Lobby_icon_4p", "PVP di kota Paradise"], ["duel", "SOLO DUEL", "SG_UI_Lobby_icon_2p", "1v1 / 2v2, menang 5 ronde"], ["pve", "LATIHAN", "SG_UI_Lobby_icon_1p", "Tembak target di arena"]]:
		var b := _sel(270, 200, d.mode == m[0])

		var seni: String = {"fo": "SG_UI_Bg_ModeMap_02", "pvp": "SG_UI_Bg_ModeMap_02", "duel": "SG_UI_Bg_ModeMap_01"}.get(m[0], "")
		if seni != "" and UISigma.ada(seni):
			var g := TextureRect.new()
			g.texture = UISigma.tex(seni)
			g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			g.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			g.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			g.offset_left = 4
			g.offset_top = 4
			g.offset_right = -4
			g.offset_bottom = -4
			g.mouse_filter = Control.MOUSE_FILTER_IGNORE
			g.modulate = Color(1, 1, 1) if d.mode == m[0] else Color(0.75, 0.78, 0.85)
			b.add_child(g)
			var bawah := ColorRect.new()
			bawah.color = Color(0.03, 0.05, 0.15, 0.7)
			bawah.anchor_left = 0
			bawah.anchor_right = 1
			bawah.anchor_top = 1
			bawah.anchor_bottom = 1
			bawah.offset_left = 4
			bawah.offset_right = -4
			bawah.offset_top = -62
			bawah.offset_bottom = -4
			bawah.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(bawah)
			_isi_sel(b, "", m[1], m[3], UISigma.ABU)
			var v: Control = b.get_child(b.get_child_count() - 1)
			v.alignment = BoxContainer.ALIGNMENT_END
		else:
			_isi_sel(b, m[2], m[1], m[3], UISigma.ABU)
		var kode: String = m[0]
		b.pressed.connect(func():
			d.mode = kode
			SesiSigma.simpan()
			lobi.segarkan()
			UISigma.tutup_jendela(j.akar))
		h.add_child(b)
	var bawah := HBoxContainer.new()
	bawah.alignment = BoxContainer.ALIGNMENT_CENTER
	bawah.add_theme_constant_override("separation", 16)
	j.isi.add_child(bawah)
	var atur := UISigma.tombol("ATUR PERTANDINGAN", "SG_UI_Btn_01_Big", Vector2(240, 52), 20)
	atur.pressed.connect(func():
		UISigma.tutup_jendela(j.akar)
		pertandingan())
	bawah.add_child(atur)
	var kustom := UISigma.tombol("RUANG KUSTOM", "SG_UI_Btn_02_Big", Vector2(220, 52), 20)
	kustom.pressed.connect(func():
		UISigma.tutup_jendela(j.akar)
		lobi.buka_halaman(RuangKustom.new()))
	bawah.add_child(kustom)



func pertandingan() -> void:
	var j := _buka("Atur Pertandingan", Vector2(640, 470))
	_segarkan_isi(j, func(isi): _isi_pertandingan(j, isi))

func _isi_pertandingan(j: Dictionary, isi: VBoxContainer) -> void:
	var d := SesiSigma.d
	if d.mode == "duel":
		_isi_duel(j, isi)
		return
	isi.add_child(UISigma.label("PETA: PARADISE", 16, UISigma.ABU))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	isi.add_child(h)
	for k in [["kota_a", "Horn Town", "Kota di ujung timur pulau"], ["kota_b", "Range", "Kawasan barat laut dekat Tomb"]]:
		var b := _sel(200, 96, d.kota == k[0])
		_isi_sel(b, "SG_UI_Icon_DayMap", k[1], k[2], UISigma.ABU)
		var kode: String = k[0]
		b.pressed.connect(func():
			d.kota = kode
			SesiSigma.simpan()
			lobi.segarkan()
			_segarkan_isi(j, func(x): _isi_pertandingan(j, x)))
		h.add_child(b)

	for s in [["BOT musuh aktif (50 peserta)", "jumlah_musuh", 3, 10], ["Teman satu regu", "jumlah_teman", 0, 3]]:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		isi.add_child(row)
		var l := UISigma.label(s[0], 20, UISigma.ABU)
		l.custom_minimum_size.x = 260
		row.add_child(l)
		var kunci: String = s[1]
		var nilai := UISigma.label(str(d[kunci]), 26, UISigma.KUNING)
		nilai.custom_minimum_size.x = 50
		nilai.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var kurang := UISigma.tombol_gambar("SG_UI_Icon_Decrease", Vector2(40, 40))
		var tambah := UISigma.tombol_gambar("SG_UI_Icon_Increase", Vector2(40, 40))
		var lo: int = s[2]
		var hi: int = s[3]
		kurang.pressed.connect(func():
			d[kunci] = clampi(int(d[kunci]) - 1, lo, hi)
			nilai.text = str(d[kunci])
			SesiSigma.simpan()
			lobi.segarkan())
		tambah.pressed.connect(func():
			d[kunci] = clampi(int(d[kunci]) + 1, lo, hi)
			nilai.text = str(d[kunci])
			SesiSigma.simpan()
			lobi.segarkan())
		row.add_child(kurang)
		row.add_child(nilai)
		row.add_child(tambah)
	isi.add_child(UISigma.label("Kesulitan BOT diatur di menu Pengaturan.", 15, UISigma.ABU))


func _isi_duel(j: Dictionary, isi: VBoxContainer) -> void:
	var d := SesiSigma.d
	var peta_kode := str(d.get("peta_duel", "bounce_park"))
	isi.add_child(UISigma.label("SOLO DUEL  -  PETA: " + ("LONE WOLF" if peta_kode == "lone_wolf" else "BOUNCE PARK"), 16, UISigma.ABU))
	var hp := HBoxContainer.new()
	hp.add_theme_constant_override("separation", 12)
	isi.add_child(hp)
	for k in [["bounce_park", "BOUNCE PARK", "Kota pelabuhan", "SG_UI_Icon_DayMap"], ["lone_wolf", "LONE WOLF", "Peta baru", ""]]:
		var b := _sel(200, 90, peta_kode == k[0])
		_isi_sel(b, k[3], k[1], k[2], UISigma.ABU)
		var kode: String = k[0]
		b.pressed.connect(func():
			d.peta_duel = kode
			SesiSigma.simpan()
			lobi.segarkan()
			_segarkan_isi(j, func(x): _isi_pertandingan(j, x)))
		hp.add_child(b)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	isi.add_child(h)
	for k in [["1v1", "1 VS 1", "Kamu sendiri lawan 1 BOT", "SG_UI_Lobby_icon_1p"], ["2v2", "2 VS 2", "Kamu + teman BOT lawan 2 BOT", "SG_UI_Lobby_icon_2p"]]:
		var b := _sel(250, 110, str(d.get("duel_format", "1v1")) == k[0])
		_isi_sel(b, k[3], k[1], k[2], UISigma.ABU)
		var kode: String = k[0]
		b.pressed.connect(func():
			d.duel_format = kode
			SesiSigma.simpan()
			lobi.segarkan()
			_segarkan_isi(j, func(x): _isi_pertandingan(j, x)))
		h.add_child(b)
	var baris: Array = ["Tim pertama yang menang 5 ronde jadi pemenang."]
	if peta_kode == "lone_wolf":
		baris.append_array(["Tiap ronde satu pemain memilih senjata; semua pemain memakai senjata yang sama.",
				"2v2: tiap pemain memilih 1 kali per siklus. 1v1: tiap pemain memilih 2 kali."])
	else:
		baris.append("Senjata dipilih bergantian tiap 2 ronde, semua pemain memakai senjata sama.")
	baris.append("Tiap ronde: HP 200, 2 Gloo Wall, 2 P3K. Waktu habis = HP terbanyak menang.")
	for t in baris:
		var l := UISigma.label("•  " + t, 16, UISigma.ABU)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		isi.add_child(l)
	isi.add_child(UISigma.label("Kesulitan BOT diatur di menu Pengaturan.", 15, UISigma.ABU))






static var _riwayat_chat := [["Sistem", "Selamat datang di chat Sigma! Teman BOT satu regu ikut membalas.", Color(1, 0.85, 0.3)]]
const BALASAN := ["Siap, gas!", "Ayo main bareng!", "Aku jaga belakang ya.", "Mendarat di Horn Town?", "VIVA hari ini!",
	"Jangan lupa ambil P3K.", "Siapa mau pakai Kyle?", "Oke, tunggu sebentar.", "Mantap!", "Zona aman di tengah, hati-hati."]

func chat() -> void:
	ChatSigma.buka(lobi)

func surat() -> void:
	lobi.buka_halaman(SuratSigma.new())



func hasil() -> void:
	var r: Dictionary = SesiSigma.d.hasil
	SesiSigma.d.hasil = {}
	if str(r.get("mode", "")) == "fo":
		HasilFO.buka(lobi, r)
		return
	UISigma.suara("SFX_UI_Coin_Get_Mid")
	var j := _buka("Menang!" if r.get("menang", false) else "Hasil Pertandingan", Vector2(500, 320))
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 40)
	j.isi.add_child(g)
	for it in [["Kill", str(r.get("kill", 0))], ["Emas", "+" + str(r.get("emas", 0))], ["EXP", "+" + str(r.get("exp", 0))]]:
		g.add_child(UISigma.label(it[0], 22, UISigma.ABU))
		g.add_child(UISigma.label(it[1], 26, UISigma.KUNING))
	if int(r.get("naik", 0)) > 0:
		var l := UISigma.label("NAIK LEVEL! Sekarang Level %d" % int(SesiSigma.d.level), 24, UISigma.HIJAU)
		UISigma.suara("SFX_UI_LevelUp_Popup")
		j.isi.add_child(l)

func tanya_keluar() -> void:
	if not lobi.get_tree().get_nodes_in_group("keluar_sigma").is_empty():
		return
	KeluarSigma.buka(lobi.ui, "Tips", "Keluar dari game?", func(): lobi.get_tree().quit())
