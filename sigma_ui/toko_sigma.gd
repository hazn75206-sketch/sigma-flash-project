extends HalamanSigma
class_name TokoSigma







const K := 0.8
const TAB := ["NORMAL", "SENJATA", "LUCKY BOX", "HADIAH"]
const KATEGORI := ["FAVORIT", "BARU", "HERO", "FESYEN", "KOLEKSI", "ITEM"]
const TEKS_TAB_AKTIF := Color(0.212, 0.239, 0.251)
const TEKS_KAT_AKTIF := Color(0.176, 0.176, 0.322)
const TEKS_KAT := Color(0.835, 0.835, 0.867)
const BIRU_PILIH := Color(0.259, 0.659, 0.949)
const BIRU_TIDAK := Color(0.153, 0.255, 0.412, 0.8)
const UNGU_TOKEN := Color(0.75, 0.45, 1.0)

const HERO := [
	["Tanya", "Female", "SG_Icon_Character_Item_TANYA", "FURY"],
	["Kyle", "Male", "SG_Icon_Character_Item_KYLE", "KYLE"],
	["Zero", "Male", "SG_Icon_Character_Item_ZERO", "ZERO"],
	["Smash", "Male", "SG_Icon_Character_Item_SMASH", "REK"],
	["Hotline", "Male", "SG_Icon_Character_Item_HOTLINE", "HOTLINE"],
	["Tutu", "Female", "SG_Icon_Character_Item_TUTU", "PHANTA"],
	["Aegis", "Male", "SG_Icon_avatar_Aegis", "AEGIS"],
]
const HARGA_HERO := [299, 14950]
const HARGA_EMOTE := [399, 19950]
const HARGA_SKIN := [799, 39950]

const SKIN := [
	["M4A1_GoldGun", "M4A1", Color(0.95, 0.45, 0.62)],
	["MP5_GoldGun", "MP5", Color(0.38, 0.55, 0.95)],
	["AWM_GoldGun", "AWM", Color(0.25, 0.78, 0.72)],
	["SVD_GoldGun", "SVD", Color(0.95, 0.6, 0.25)],
	["M14_GoldGun", "M14", Color(0.62, 0.42, 0.95)],
	["M249_GoldGun", "M249", Color(0.95, 0.4, 0.4)],
	["GROZA_GoldGun", "GROZA", Color(0.3, 0.68, 0.95)],
	["VSS_GoldGun", "VSS", Color(0.45, 0.8, 0.45)],
	["M60_GoldGun", "M60", Color(0.95, 0.75, 0.3)],
]

## Skin senjata tab SENJATA (video acuan: M4A1 Candy Neon, M249 Snow Leopard, AC88 Solo Wolf, AK47 Ouch)
## [kode, senjata, sub, ikon, model (di sigma_senjata/), tekstur, warna kiri, warna kanan, harga]
const SKIN_TOKO := [
	["M4A1_Candy", "M4A1", "CANDY NEON", "SG_Icon_Weapon_Skin_M4A1_Candy", "held/primary/M4A1", "1P_PW_M4A1_Candy_D", Color(0.93, 0.33, 0.55), Color(1.0, 0.86, 0.78), [799, 0]],
	["M249_Husky", "M249", "SNOW LEOPARD", "SG_Icon_Weapon_Skin_M249_Husky", "", "1P_PW_M249_Husky_D", Color(0.25, 0.42, 0.9), Color(0.55, 0.76, 1.0), [799, 0]],
	["MINI_Wolf", "AC88", "SOLO WOLF", "SG_Icon_Weapon_Skin_MINI_Wolf", "held/primary/MINI", "1P_PW_MINI_Wolf_D", Color(0.42, 0.8, 0.7), Color(0.78, 0.96, 0.9), [799, 0]],
	["AK47_Bondi", "AK47", "OUCH", "SG_Icon_Weapon_Skin_AK47_Bondi", "held/primary/AK47", "1P_PW_AK47_Bondi_D", Color(0.88, 0.4, 0.25), Color(0.99, 0.74, 0.48), [399, 19950]],
]
## Isi Lucky Box senjata (video: M1887 Hot Dog, M4A1 Smiley Peach, USP Avenger, UMP Sweetheart, AK47 Power, MP40 Fairy Wand)
const LUCKY_SENJATA := [
	["M1887_Hamburger", "M1887 Hot Dog", "SG_Icon_Weapon_Skin_M1887_Hamburger", "held/primary/M1887", "1P_PW_M1887_Hamburger_D"],
	["M4A1_Peach", "M4A1 Smiley Peach", "SG_Icon_Weapon_Skin_M4A1_Peach", "held/primary/M4A1", "1P_PW_0104_M4A1_Peach_D"],
	["USP45_Purple", "USP Avenger", "SG_Icon_Weapon_Skin_USP45_Purple", "held/secondary/USP45", "1P_PW_USP45_Purple_D"],
	["UMP45_Heart", "UMP - Sweetheart", "SG_Icon_Weapon_Skin_UMP45_Heart", "held/primary/UMP45", "1P_PW_UMP45_Heart_D"],
	["AK47_Power", "AK47 Power", "SG_Icon_Weapon_Skin_AK47_Power", "held/primary/AK47", "1P_PW_AK47_Power_D"],
	["MP40_Crown", "MP40 - Fairy Wand", "SG_Icon_Weapon_Skin_MP40_Crown", "held/primary/MP40", "1P_PW_MP40_Crown_D"],
]
const KAT_HADIAH := ["SEMUA", "FESYEN", "ITEM", "KOLEKSI"]

const ITEM := [
	["kartu_hero", "SG_Icon_talent_card", "Kartu Upgrade Hero", "Dipakai untuk meng-upgrade hero dan membuka talentanya.", 20, 1000, 0],
	["kartu_nama", "SG_icon_rename_card", "Kartu Ganti Nama", "Ganti nama pemain sekali di halaman profil.", 30, 1500, 0],
	["emas_3h", "SG_Icon_gold_up_card_100", "Kartu Emas 100% (3h)", "Emas hasil pertandingan x2 selama 3 hari.", 20, 1000, 72],
	["emas_1h", "SG_Icon_gold_up_card_50", "Kartu Emas 100% (24j)", "Emas hasil pertandingan x2 selama 24 jam.", 10, 500, 24],
	["exp_3h", "SG_Icon_exp_up_card_100", "Kartu EXP 100% (3h)", "EXP hasil pertandingan x2 selama 3 hari.", 20, 1000, 72],
	["exp_1h", "SG_Icon_exp_up_card_50", "Kartu EXP 100% (24j)", "EXP hasil pertandingan x2 selama 24 jam.", 10, 500, 24],
	["toa", "SG_Icon_Speaker", "Pengeras Suara", "Kirim pesan ke semua pemain di chat dunia.", 10, 500, 0],
]

const HEKS := [["SG_UI_Icon_hat", "Hair"], ["SG_UI_Icon_mask", "Head"], ["SG_UI_Icon_headadditive", "Accessory"],
	["SG_UI_Icon_cloth", "Top"], ["SG_UI_Icon_Pants", "Bottom"], ["SG_UI_Icon_shoes", "Shoe"], ["SG_UI_Icon_Suit", ""]]

var _tab := 0
var _kat := 0
var _sub := 0
var _gender_filter := 0
var _pilih := -1
var _isi_daftar := []
var _lepas := {}
var _lbl_uang := {}
var _kanan: Control
var _kiri: Control
var _tab_akar: Control
var _kat_akar: Control
var _sub_akar: Control
var _isi: Control
var _kiri_isi: Control
var _info: Control
var _gambar_podium: TextureRect

func _init() -> void:
	judul = "TOKO"

func _ready() -> void:
	super._ready()
	lobi.panggung.set_latar("toko")
	lobi.panggung.geser_layar = 0.0
	_kanan = _akar(1.0, "Kanan")
	_kiri = _akar(0.0, "Kiri")
	_buat_atas()
	_tab_akar = _wadah(_kanan, "Tab")
	_kat_akar = _wadah(_kanan, "Kategori")
	_sub_akar = _wadah(_kanan, "Sub")
	_isi = _wadah(_kanan, "Isi")
	_kiri_isi = _wadah(_kiri, "IsiKiri")
	_buat_lompat()
	_info = Control.new()
	_info.name = "Info"
	_info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_info.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_info)
	_gambar_podium = TextureRect.new()
	_gambar_podium.name = "GambarPodium"
	_gambar_podium.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_gambar_podium.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_gambar_podium.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gambar_podium.visible = false
	add_child(_gambar_podium)
	move_child(_gambar_podium, 0)
	_pilih_tab(0)

func tutup() -> void:
	_kembalikan_karakter()
	super.tutup()

func _kembalikan_karakter() -> void:
	var d := SesiSigma.d
	lobi.panggung.sembunyi_objek()
	lobi.panggung.tampil(d.gender, d.outfit, SesiSigma.pakaian())
	lobi.panggung.pose_lobi()



func _akar(ax: float, nama: String) -> Control:
	var c := Control.new()
	c.name = nama
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
	c.anchor_left = ax
	c.anchor_right = ax
	c.anchor_top = 0.5
	c.anchor_bottom = 0.5
	c.offset_left = 0
	c.offset_right = 0
	c.offset_top = 0
	c.offset_bottom = 0
	c.scale = Vector2(K, K)
	return c

func _wadah(induk: Control, nama: String) -> Control:
	var c := Control.new()
	c.name = nama
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	induk.add_child(c)
	return c

func _kosongkan(c: Node) -> void:
	for x in c.get_children():
		x.queue_free()


static func _pos(piv: int, x: float, y: float, w: float, h: float) -> Vector2:
	var px: float = [0.0, 0.5, 1.0][piv % 3]
	var py: float = [0.0, 0.5, 1.0][piv / 3]
	return Vector2(x - w * px, -y - h * py)


func _sp(induk: Control, nama: String, x: float, y: float, w: float, h: float, warna := Color.WHITE, piv := 4) -> Control:
	var d: Array = DataAtlas.SPR.get(nama, [])
	var c: Control
	if d.size() >= 9 and (d[5] + d[6] + d[7] + d[8]) > 0:
		var n := NinePatchRect.new()
		n.texture = UISigma._tekstur(d[0])
		n.region_rect = Rect2(d[1], d[2], d[3], d[4])
		n.patch_margin_left = d[5]
		n.patch_margin_right = d[6]
		n.patch_margin_top = d[7]
		n.patch_margin_bottom = d[8]
		c = n
	else:
		var t := TextureRect.new()
		t.texture = UISigma.tex(nama)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_SCALE
		c = t
	c.name = nama.trim_prefix("SG_UI_").trim_prefix("SG_")
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.modulate = warna
	c.position = _pos(piv, x, y, w, h)
	c.size = Vector2(w, h)
	induk.add_child(c)
	return c


func _ikon(induk: Control, nama: String, x: float, y: float, w: float, h: float, warna := Color.WHITE) -> TextureRect:
	var t := TextureRect.new()
	t.name = "Ikon"
	t.texture = UISigma.tex(nama)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.modulate = warna
	t.position = _pos(4, x, y, w, h)
	t.size = Vector2(w, h)
	induk.add_child(t)
	return t

func _teks(induk: Control, teks: String, x: float, y: float, w: float, h: float, warna := Color.WHITE, piv := 4, garis := 0) -> Label:
	var l := UISigma.label(teks, int(h), warna, garis)
	l.horizontal_alignment = [HORIZONTAL_ALIGNMENT_LEFT, HORIZONTAL_ALIGNMENT_CENTER, HORIZONTAL_ALIGNMENT_RIGHT][piv % 3]
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.position = _pos(piv, x, y, w, h + 8)
	l.size = Vector2(w, h + 8)
	l.clip_text = true
	induk.add_child(l)
	return l


func _sentuh(induk: Control, x: float, y: float, w: float, h: float, aksi: Callable, piv := 4) -> Button:
	var b := Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	b.position = _pos(piv, x, y, w, h)
	b.size = Vector2(w, h)
	b.pressed.connect(aksi)
	induk.add_child(b)
	return b

func _bingkai_pilih(induk: Control, w: float, h: float) -> void:
	_sp(induk, "SG_UI_Button_Checked_01", w * 0.5, -h * 0.5, w + 8, h + 8)



func _buat_atas() -> void:
	var d := SesiSigma.d
	var a := Control.new()
	a.name = "Profil"
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	jangkar(a, 0, 0, 45, 4)
	var banner := UISigma.gambar(SesiSigma.banner(), Vector2(200, 43))
	banner.stretch_mode = TextureRect.STRETCH_SCALE
	di(a, banner, Vector2(0, 0), Vector2(200, 43))
	di(a, UISigma.gambar(SesiSigma.avatar(), Vector2(40, 40)), Vector2(2, 1), Vector2(40, 40))
	UISigma.pasang_v(di(a, UISigma.label(d.nama, 14), Vector2(48, 0)) as Label)
	di(a, UISigma.label("Lv. %d" % int(d.level), 12), Vector2(160, 22))
	var strip := kotak(Color(0.1, 0.11, 0.2, 0.92), Vector2(356, 43), "SG_UI_Decorate_05")
	strip.name = "Uang"
	di(a, strip, Vector2(200, 0))
	var x := 22.0
	for it in [["SG_UI_Icon_Gold", "emas", Color.WHITE], ["SG_UI_Priview_Icon_Coin", "token", UNGU_TOKEN], ["SG_UI_Icon_bigdiamond", "berlian", Color.WHITE]]:
		di(strip, UISigma.gambar(it[0], Vector2(26, 26), it[2]), Vector2(x, 8), Vector2(26, 26))
		var l := UISigma.label("0", 17)
		di(strip, l, Vector2(x + 32, 9))
		_lbl_uang[it[1]] = l
		x += 104
	var awan := UISigma.tombol_gambar("SG_UI_Download_Icon_02", Vector2(30, 30))
	awan.pressed.connect(func():
		SesiSigma.simpan()
		UISigma.toast(self, "Data tersimpan di perangkat"))
	di(a, awan, Vector2(570, 7), Vector2(30, 30))
	var h := HBoxContainer.new()
	h.name = "Judul"
	h.add_theme_constant_override("separation", 14)
	h.add_child(UISigma.label("TOKO", 22))
	var tx := UISigma.tombol_gambar("SG_UI_Common_Window_Close_Icon", Vector2(30, 26))
	tx.modulate = Color(1, 0.3, 0.3)
	tx.pressed.connect(tutup)
	h.add_child(tx)
	jangkar(h, 1, 0, -14, 10)
	_segarkan_uang()

func _segarkan_uang() -> void:
	var d := SesiSigma.d
	_lbl_uang.emas.text = UISigma.angka(int(d.emas))
	_lbl_uang.token.text = UISigma.angka(int(d.get("token", 0)))
	_lbl_uang.berlian.text = UISigma.angka(int(d.berlian))


func _buat_lompat() -> void:
	var j := _wadah(_kiri, "Lompat")

	j.position.x = minf(0.0, get_viewport_rect().size.x / K - 657.0 - 20.0 - 768.0)
	_sp(j, "SG_UI_Frame_Common_Tips", 708, -313, 120, 42, Color(1, 1, 1, 0.745))
	_sp(j, "SG_UI_White", 708, -313, 1, 20, Color(1, 1, 1, 0.5))
	_ikon(j, "SG_UI_Icon_Gopos_Character", 681, -314, 46, 46)
	_ikon(j, "SG_UI_Icon_Gopos_Vault", 738, -315, 46, 46)
	_sentuh(j, 681, -313, 64, 60, func(): pindah_ke(KarakterSigma.new()))
	_sentuh(j, 738, -313, 64, 60, func(): pindah_ke(VaultSigma.new()))



func _isi_tab() -> void:
	_kosongkan(_tab_akar)
	for i in TAB.size():
		var x := 159.0 + 132.0 * i - 750.0
		var t := _wadah(_tab_akar, "Tab" + str(i))
		if i == _tab:
			_sp(t, "SG_UI_Store_TabBG_HL", x - 2, 294, 140, 56)
			_teks(t, TAB[i], x - 1, 292, 122, 24, TEKS_TAB_AKTIF)
		else:
			_sp(t, "SG_UI_Store_TabBG", x - 2, 288, 208, 129)
			_teks(t, TAB[i], x - 1, 292, 120, 24, Color.WHITE, 4, 2)
		var n := i
		_sentuh(t, x, 300, 130, 58, func(): _pilih_tab(n))



func _isi_kategori() -> void:
	_kosongkan(_kat_akar)
	_sp(_kat_akar, "SG_UI_White", 2, -14, 157, 552, Color(0.114, 0.118, 0.227), 5)
	var nama: Array = KATEGORI if _tab == 0 else (KAT_HADIAH if _tab == 3 else ["SEMUA"])
	for i in nama.size():
		var y := 223.0 - 76.0 * i
		if i == _kat:
			_sp(_kat_akar, "SG_UI_Common_Tab_Selected_Big", -155, y, 157, 76, Color.WHITE, 3)
		_teks(_kat_akar, nama[i], -145, y, 130, 22, TEKS_KAT_AKTIF if i == _kat else TEKS_KAT, 3, 0 if i == _kat else 2)
		var n := i
		_sentuh(_kat_akar, -155, y, 157, 70, func(): _pilih_kat(n), 3)
	_sp(_kat_akar, "SG_Icon_Arrow_New02", -76, -290, 18, 12, Color.WHITE, 7)


func _isi_sub(ikon: Array) -> void:
	_kosongkan(_sub_akar)
	_isi.position.x = -54.0 if not ikon.is_empty() else 0.0
	if ikon.is_empty():
		return
	_sp(_sub_akar, "SG_UI_White", -182, -14, 54, 552, Color(0.212, 0.208, 0.286))
	for i in ikon.size():
		var y := 226.0 - 60.0 * i
		if i == _sub:
			_sp(_sub_akar, "SG_UI_White", -182, y, 54, 54, BIRU_PILIH)
		_ikon(_sub_akar, ikon[i], -182, y, 46, 46)
		var n := i
		_sentuh(_sub_akar, -182, y, 54, 54, func():
			_sub = n
			_pilih = -1
			_segarkan())




func _panel(atas := 262.0, bawah := -296.0) -> Control:
	_sp(_isi, "SG_UI_Common_Window_Content_bg", -601, 262, 445, 558, Color.WHITE, 0)
	_sp(_isi, "SG_UI_Common_Window_Content_Texture", -598, -139, 93, 150, Color.WHITE, 0)
	var gul := ScrollContainer.new()
	gul.name = "Gulir"
	gul.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	gul.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	gul.position = Vector2(-601, -atas)
	gul.size = Vector2(445, atas - bawah)
	_isi.add_child(gul)
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", 6)
	m.add_theme_constant_override("margin_top", 6)
	m.add_theme_constant_override("margin_bottom", 6)
	gul.add_child(m)
	return m

func _grid(m: Control, kolom := 3, jarak := Vector2(5, 10)) -> GridContainer:
	var g := GridContainer.new()
	g.columns = kolom
	g.add_theme_constant_override("h_separation", int(jarak.x))
	g.add_theme_constant_override("v_separation", int(jarak.y))
	m.add_child(g)
	return g


func _kartu(i: int, it: Dictionary, kualitas: int, populer := false) -> Control:
	var c := Control.new()
	c.name = "Kartu" + str(i)
	c.custom_minimum_size = Vector2(140, 175)
	var pusat := Vector2(70, -87.5)
	_sp(c, "SG_UI_QualitySlotBg_0%d" % kualitas, pusat.x, pusat.y, 140, 175)
	if it.jenis == "hero":
		_ikon(c, it.ikon, pusat.x, pusat.y + 14, 128, 128)
	elif it.jenis == "emote":
		_ikon(c, it.ikon, pusat.x, pusat.y + 14, 100, 100)
	else:
		_ikon(c, it.ikon, pusat.x, pusat.y + 14, 120, 120)
	var py := pusat.y - 66
	if populer:
		_teks(c, "POPULAR", pusat.x - 62, pusat.y + 76, 90, 14, Color(0.5, 0.95, 0.45), 3, 2)
	if not populer and it.jenis != "item" and _dimiliki(it):
		_teks(c, "DIMILIKI", pusat.x - 54, py, 106, 22, Color.WHITE, 3, 2)
	else:
		var x := pusat.x - 60
		if int(it.harga[0]) > 0:
			_ikon(c, "SG_UI_Priview_Icon_Coin", x + 9, py, 20, 20, UNGU_TOKEN)
			_teks(c, str(it.harga[0]), x + 20, py - 1, 36, 17, Color.WHITE, 3, 2)
			x += 52
		if int(it.harga[1]) > 0:
			_ikon(c, "SG_UI_Icon_bigcoin", x + 9, py, 20, 20)
			_teks(c, str(it.harga[1]), x + 20, py - 1, 52, 17, Color.WHITE, 3, 2)
	if it.jenis == "fesyen":
		_ikon(c, "SG_UI_Icon_Female" if it.gender == "Female" else "SG_UI_Icon_Male", pusat.x + 52, pusat.y + 70, 22, 22)
	if it.has("jam") and int(it.jam) > 0:
		_ikon(c, "SG_UI_Icon_Time", pusat.x + 20, pusat.y + 70, 16, 16)
		_teks(c, ("%dh" % (int(it.jam) / 24)) if int(it.jam) >= 48 else ("%dj" % int(it.jam)), pusat.x + 30, pusat.y + 70, 34, 16, Color.WHITE, 3, 2)
	if i == _pilih:
		_bingkai_pilih(c, 140, 175)
	_sentuh(c, pusat.x, pusat.y, 145, 180, func(): _pilih_barang(i))
	return c

func _kosong(teks: String) -> void:
	var w := _wadah(_isi, "TidakAda")
	var abu := Color(0.541, 0.545, 0.6, 0.357)
	_sp(w, "SG_UI_Icon_None_03", -366, 49, 108, 44, abu)
	_teks(w, teks, -379, 11, 337, 24, Color(0.54, 0.544, 0.6))
	_sp(w, "SG_UI_Icon_None_04", -379, -22, 108, 44, abu)




func _tombol_beli() -> void:
	var w := _wadah(_isi, "Tombol")
	var it: Dictionary = _isi_daftar[_pilih] if _pilih >= 0 and _pilih < _isi_daftar.size() else {}
	var milik: bool = not it.is_empty() and it.jenis != "item" and _dimiliki(it)
	_sp(w, "SG_UI_Btn_01_Big_Normal", -516, -320, 170, 52)
	_ikon(w, "SG_Icon_Chat_SendGift", -566, -318, 36, 36, Color(0.18, 0.247, 0.325))
	_teks(w, "BERIKAN", -500, -318, 110, 26, Color(0.18, 0.247, 0.325))
	_sentuh(w, -516, -320, 170, 60, func(): UISigma.toast(self, "Memberi hadiah butuh teman online (mode offline)"))
	var abu := Color(0.6, 0.6, 0.65) if it.is_empty() or milik else Color.WHITE
	var teks := "DIMILIKI" if milik else "DIBELI"
	var pakai := false
	if milik and it.jenis == "gloo":
		pakai = str(SesiSigma.d.get("gloo_skin", "Default")) != it.kode
		teks = "PAKAI" if pakai else "DIPAKAI"
		abu = Color.WHITE if pakai else abu
	_sp(w, "SG_UI_Store_Btn02", -161, -320, 260, 52, abu, 5)
	_ikon(w, "SG_UI_Store_Btn_Buy", -344, -317, 28, 26, Color(0.196, 0.325, 0.18))
	_teks(w, teks, -279, -318, 120, 26, Color(0.196, 0.325, 0.18))
	if not it.is_empty() and not milik:
		_sentuh(w, -291, -320, 260, 60, _beli)
	elif pakai:
		_sentuh(w, -291, -320, 260, 60, func():
			SesiSigma.d.gloo_skin = it.kode
			SesiSigma.simpan()
			UISigma.toast(self, it.nama + " dipakai")
			var p := _pilih
			_segarkan(false)
			_pilih = p)


func _tombol_undi() -> void:
	var w := _wadah(_isi, "Tombol")
	for k in 2:
		var x := -471.0 + 180.0 * k
		_sp(w, "SG_UI_Btn_Store_LuckDraw1" if k == 0 else "SG_UI_Btn_Store_LuckDraw2", x, -325, 180, 58)
		_teks(w, "UNDI 1" if k == 0 else "UNDI 10", x + 4, -315, 100, 24, Color.WHITE, 4, 2)
		var harga := str(20 if k == 0 else 200)
		_ikon(w, "SG_UI_Icon_bigdiamond", x - 66, -336, 30, 30)
		_teks(w, harga, x - 55, -338, 49, 20, Color.WHITE, 3, 2)
		_sp(w, "SG_UI_Frame_PriceLine", x, -337, 10, 16, Color(0.096, 0.301, 0.5) if k == 0 else Color(0.298, 0.506, 0.263))
		_ikon(w, "SG_UI_Priview_Icon_Coin", x + 15, -337, 25, 25, UNGU_TOKEN)
		_teks(w, harga, x + 28, -338, 49, 20, Color.WHITE, 3, 2)
		var n := 1 if k == 0 else 10
		_sentuh(w, x, -325, 180, 60, func(): _undi(n))



func _pilih_tab(i: int) -> void:
	_tab = i
	_kat = 0
	_sub = 0
	_pilih = -1
	_lepas.clear()
	_kembalikan_karakter()
	_isi_tab()
	_isi_kategori()
	_segarkan()

func _pilih_kat(i: int) -> void:
	_kat = i
	_sub = 0
	_pilih = -1
	_lepas.clear()
	_isi_kategori()
	_kembalikan_karakter()
	_segarkan()


func _segarkan(pratinjau := true) -> void:
	_segarkan_uang()
	_kosongkan(_isi)
	_kosongkan(_kiri_isi)
	if pratinjau:
		_kosongkan(_info)
		_gambar_podium.visible = false
	_isi_daftar.clear()
	_isi_sub([])
	match _tab:
		0:
			match KATEGORI[_kat]:
				"FAVORIT": _tampil_favorit()
				"BARU": _tampil_hero(HERO.slice(0, 4))
				"HERO":
					_isi_sub(["SG_UI_Icon_CharacterBoundle"])
					_tampil_hero(HERO.slice(0, 4))
				"FESYEN": _tampil_fesyen()
				"KOLEKSI": _tampil_koleksi()
				"ITEM": _tampil_item()
		1: _tampil_senjata()
		2: _tampil_lucky()
		3: _tampil_hadiah()
	if pratinjau and _pilih < 0 and not _isi_daftar.is_empty() and _tab != 2:
		_pilih_barang(0)



func _tampil_favorit() -> void:

	var w := _wadah(_isi, "Iklan")
	var tr := TextureRect.new()
	tr.name = "Gambar"
	tr.texture = load(UISigma.dir() + "bg/SG_Toko_Fav1.jpg")
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.position = _pos(4, -407, -15, 496, 552)
	tr.size = Vector2(496, 552)
	w.add_child(tr)
	_sp(w, "SG_UI_Lobby_Advertisement_Frame", -407, -15, 496, 552, Color(1, 1, 1, 0.91))
	for k in 3:
		_sp(w, "SG_UI_White", -430 + k * 24, -255, 18, 6, UISigma.KUNING if k == 0 else Color(1, 1, 1, 0.5))
	_sentuh(w, -407, -15, 496, 552, func(): _pilih_kat(3))

	_sp(_kiri_isi, "SG_UI_Store_TitleBG", 97, 249, 168, 46)
	_teks(_kiri_isi, "DIREKOMENDASI", 25, 251, 150, 22, Color.WHITE, 3, 2)
	for k in 4:
		var h: Array = HERO[k]
		var y := 166.0 - 108.0 * k
		_sp(_kiri_isi, "SG_UI_QualitySlotBg_Color04", 12, y, 10, 100, Color.WHITE, 3)
		_sp(_kiri_isi, "SG_UI_Store_ItemBG", 17, y, 155, 105, Color.WHITE, 3)
		_ikon(_kiri_isi, h[2], 92, y, 85, 85)
		var idx := k
		_sentuh(_kiri_isi, 12, y, 165, 105, func():
			_pilih_kat(2)
			_pilih_barang(idx), 3)

	_teks(_kiri_isi, "BELI SEKARANG", 467, -305, 140, 22, Color(1, 0.973, 0.3), 4, 2)
	_sp(_kiri_isi, "SG_rank_smallline", 467, -316, 140, 2, Color(1, 0.973, 0.298))
	_ikon(_kiri_isi, "SG_Icon_Arrow_New", 545, -305, 13, 13, Color(1, 0.973, 0.298))
	_ikon(_kiri_isi, "SG_Icon_Arrow_New", 551, -305, 13, 13, Color(1, 0.973, 0.298))
	_sentuh(_kiri_isi, 480, -305, 170, 36, func(): _pilih_kat(1))
	_coba_baju(HERO[0][1], HERO[0][0])

func _tampil_hero(daftar: Array) -> void:
	for h in daftar:
		_isi_daftar.append({"jenis": "hero", "kode": h[0], "gender": h[1], "nama": h[3], "ikon": h[2], "harga": HARGA_HERO})
	var g := _grid(_panel())
	for i in _isi_daftar.size():
		g.add_child(_kartu(i, _isi_daftar[i], 4))
	_tombol_beli()

func _tampil_fesyen() -> void:
	_isi_sub(["SG_UI_Icon_Suit", "SG_UI_Icon_hat", "SG_UI_Icon_mask", "SG_UI_Icon_cloth", "SG_UI_Icon_Pants", "SG_UI_Icon_shoes"])
	var bagian: String = ["", "Hair", "Head", "Top", "Bottom", "Shoe"][_sub]
	for gender in ["Female", "Male"]:
		if _gender_filter == 1 and gender != "Female" or _gender_filter == 2 and gender != "Male":
			continue
		for kode in SesiSigma.SET_PAKAIAN[gender]:
			if kode == "Base" or HERO.any(func(h): return h[0] == kode) or not SesiSigma.HARGA_OUTFIT.has(kode):
				continue
			var data: Array = SesiSigma.set_pakaian(gender, kode)
			var ikon: String = data[1]
			if bagian == "Top":
				ikon = data[2]
			elif bagian == "Bottom":
				ikon = data[3]
			elif bagian == "Shoe":
				ikon = data[4]
			if not UISigma.ada(ikon):
				ikon = data[1]
			if not UISigma.ada(ikon) or ikon.begins_with("SG_UI_Vault_Icon"):
				continue
			var mahal := int(SesiSigma.HARGA_OUTFIT[kode]) >= 2500
			_isi_daftar.append({"jenis": "fesyen", "kode": kode, "gender": gender, "nama": data[0], "ket": data[5], "ikon": ikon,
				"harga": [999 if mahal else 499, int(SesiSigma.HARGA_OUTFIT[kode]) * 10], "mahal": mahal})
	var g := _grid(_panel())
	for i in _isi_daftar.size():
		g.add_child(_kartu(i, _isi_daftar[i], 4 if _isi_daftar[i].mahal else 3))

	var gw := _wadah(_isi, "Gender")
	var isi_g := [["ALL", ""], ["", "SG_UI_Icon_Female"], ["", "SG_UI_Icon_Male"]]
	for i in isi_g.size():
		var y := 236.0 - 54.0 * i
		_sp(gw, "SG_UI_White", -685, y, 52, 52, BIRU_PILIH if i == _gender_filter else BIRU_TIDAK)
		if isi_g[i][0] != "":
			_teks(gw, "ALL", -685, y, 48, 22)
		else:
			_ikon(gw, isi_g[i][1], -685, y, 36, 36)
		var n := i
		_sentuh(gw, -685, y, 52, 52, func():
			_gender_filter = n
			_pilih = -1
			_segarkan())
	_tombol_beli()


func _isi_heksagon(it: Dictionary) -> void:
	_kosongkan(_kiri_isi)
	for k in HEKS.size():
		var x := 43.0 if k % 2 == 0 else 76.0
		var y := 272.0 - 55.0 * k
		var bag: String = HEKS[k][1]
		var pasang: bool = (bag in ["Top", "Bottom", "Shoe"] and not _lepas.has(bag)) or (bag == "" and _lepas.is_empty())
		_sp(_kiri_isi, "SG_UI_Store_Equip02" if pasang else "SG_UI_Store_Equip01", x, y, 64, 72)
		_ikon(_kiri_isi, HEKS[k][0], x, y, 46, 46, Color.WHITE if pasang else Color(0.545, 0.569, 0.6))
		if pasang and bag != "":
			_sp(_kiri_isi, "SG_UI_Store_Closed", x + 22, y + 20, 20, 20)
		_sentuh(_kiri_isi, x, y, 64, 60, func():
			if bag == "":
				_lepas.clear()
			elif bag in ["Top", "Bottom", "Shoe"]:
				if _lepas.has(bag):
					_lepas.erase(bag)
				else:
					_lepas[bag] = true
			_coba_baju(it.gender, it.kode)
			_isi_heksagon(it))

func _tampil_koleksi() -> void:
	_isi_sub(["SG_UI_Icon_Emote", "SG_UI_Priview_icon_box", "SG_UI_Priview_icon_callsign", "SG_UI_Priview_icon_face"])
	if _sub == 1:

		for k in GlooTPS.SKIN:
			var inf: Array = GlooTPS.INFO[k]
			_isi_daftar.append({"jenis": "gloo", "kode": k, "nama": inf[0], "ikon": inf[1], "mahal": k != "Default",
				"ket": "Skin gloo wall. Pasang dengan tombol GLOO di pertandingan.", "harga": [0, 0] if k == "Default" else [299, 14950]})
		var gg := _grid(_panel())
		for i in _isi_daftar.size():
			gg.add_child(_kartu(i, _isi_daftar[i], 4 if _isi_daftar[i].mahal else 3))
		_tombol_beli()
		return
	if _sub != 0:
		_sp(_isi, "SG_UI_Common_Window_Content_bg", -601, 262, 445, 558, Color.WHITE, 0)
		_kosong("Segera hadir")
		return
	for e in PanggungLobi.EMOTE:
		var mahal: bool = e[0] in ["tari", "joget"]
		_isi_daftar.append({"jenis": "emote", "kode": e[0], "nama": e[2], "ket": "Emote " + e[2] + ". Pakai dengan mengetuk karakter di lobi.",
			"ikon": e[1], "harga": [499, 0] if mahal else HARGA_EMOTE, "mahal": mahal})
	var g := _grid(_panel())
	for i in _isi_daftar.size():
		g.add_child(_kartu(i, _isi_daftar[i], 4 if _isi_daftar[i].mahal else 3))
	_tombol_beli()

func _tampil_item() -> void:
	for it in ITEM:
		_isi_daftar.append({"jenis": "item", "kode": it[0], "nama": it[2], "ket": it[3], "ikon": it[1], "harga": [it[4], it[5]], "jam": it[6]})
	var g := _grid(_panel())
	for i in _isi_daftar.size():
		g.add_child(_kartu(i, _isi_daftar[i], 2 if _isi_daftar[i].kode == "toa" else 4))
	_tombol_beli()


func _tampil_senjata() -> void:
	for sk in SKIN_TOKO:
		_isi_daftar.append({"jenis": "skin", "kode": sk[0], "nama": sk[1] + " " + str(sk[2]).capitalize(), "senjata": sk[1], "sub": sk[2],
			"ikon": sk[3], "model": sk[4], "tekstur": sk[5], "warna": sk[6], "warna2": sk[7], "harga": sk[8]})
	var m := _panel(215)
	# filter (video: SEMUA ^ | SEMUA)
	for i in 2:
		_sp(_isi, "SG_UI_White", -595 + i * 222, 239, 216, 36, Color(0.68, 0.69, 0.74) if i == 0 else Color(0.5, 0.51, 0.56), 3)
		_teks(_isi, "SEMUA", -585 + i * 222, 239, 150, 20, Color(0.35, 0.36, 0.42) if i == 0 else Color(0.38, 0.39, 0.45), 3)
		_sp(_isi, "SG_UI_White", -398 + i * 222, 239, 36, 36, Color(0.259, 0.659, 0.949))
		if i == 0:
			var pn := _ikon(_isi, "SG_Icon_Arrow_New02", -398, 239, 18, 12)
			pn.pivot_offset = pn.size * 0.5
			pn.rotation = PI
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	m.add_child(v)
	for i in _isi_daftar.size():
		v.add_child(_baris_skin(i, _isi_daftar[i]))
	_tombol_beli()

## Satu baris skin: kiri warna pekat miring + nama besar + label kecil, kanan gradien terang + gambar skin, harga kanan bawah.
func _baris_skin(i: int, it: Dictionary) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(432, 100)
	var w := 424.0
	var h := 92.0
	var ox := 4.0
	var oy := 4.0
	var gt := GradientTexture2D.new()
	gt.gradient = Gradient.new()
	gt.gradient.set_color(0, it.warna2)
	gt.gradient.set_color(1, it.warna2.lerp(it.warna, 0.35))
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(1, 1)
	var tr := TextureRect.new()
	tr.texture = gt
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.position = Vector2(ox, oy)
	tr.size = Vector2(w, h)
	c.add_child(tr)
	var kiri := Polygon2D.new()
	kiri.polygon = PackedVector2Array([Vector2(ox, oy), Vector2(ox + 205, oy), Vector2(ox + 150, oy + h), Vector2(ox, oy + h)])
	kiri.vertex_colors = PackedColorArray([it.warna.lightened(0.08), it.warna.lerp(it.warna2, 0.3), it.warna.lerp(it.warna2, 0.15), it.warna.darkened(0.05)])
	c.add_child(kiri)
	var kilat := Polygon2D.new()
	var kx := ox + 162.0
	kilat.polygon = PackedVector2Array([Vector2(kx + 22, oy + 18), Vector2(kx + 4, oy + 50), Vector2(kx + 16, oy + 50), Vector2(kx + 2, oy + 78), Vector2(kx + 30, oy + 42), Vector2(kx + 18, oy + 42)])
	kilat.color = Color(1, 1, 1, 0.75)
	c.add_child(kilat)
	_ikon(c, it.ikon, 300, -50, 236, 80)
	_teks(c, it.senjata, 20, -36, 200, 40, Color.WHITE, 3, 3)
	var lw := 22.0 + str(it.sub).length() * 7.5
	_sp(c, "SG_UI_White3", 18 + lw * 0.5, -66, lw, 18, it.warna.darkened(0.25))
	_teks(c, it.sub, 22, -66, lw, 12, Color(1, 1, 1, 0.92), 3)
	if i == _pilih:
		_sp(c, "SG_UI_Button_Checked_01", ox + w * 0.5, -oy - h * 0.5, w + 8, h + 8)
	# harga (kotak gelap kanan bawah)
	var milik := _dimiliki(it)
	var lebar_harga := 70.0 if milik or int(it.harga[1]) <= 0 else 166.0
	_sp(c, "SG_UI_White3", ox + w - 4 - lebar_harga * 0.5, -oy - h + 14, lebar_harga, 24, Color(0.15, 0.15, 0.2, 0.62))
	var px := ox + w - lebar_harga
	if milik:
		_teks(c, "DIMILIKI", px + 4, -oy - h + 14, 62, 13, Color.WHITE, 3, 2)
	else:
		_ikon(c, "SG_UI_Priview_Icon_Coin", px + 10, -oy - h + 14, 18, 18, UNGU_TOKEN)
		_teks(c, str(it.harga[0]), px + 22, -oy - h + 14, 44, 16, Color.WHITE, 3, 2)
		if int(it.harga[1]) > 0:
			_ikon(c, "SG_UI_Icon_bigcoin", px + 92, -oy - h + 14, 18, 18)
			_teks(c, UISigma.angka(int(it.harga[1])), px + 104, -oy - h + 14, 60, 16, Color.WHITE, 3, 2)
	_sentuh(c, ox + w * 0.5, -oy - h * 0.5, w, h + 6, func(): _pilih_barang(i))
	return c

## Ganti tekstur model senjata di podium dengan tekstur skin.
func _pasang_skin(tekstur: String) -> void:
	var o = lobi.panggung._objek
	var path := "res://sigma_senjata/skin/" + tekstur + ".png"
	if o == null or not is_instance_valid(o) or not ResourceLoader.exists(path):
		return
	var t: Texture2D = load(path)
	for mi in o.find_children("*", "MeshInstance3D", true, false):
		for k in mi.mesh.get_surface_count():
			var asal = mi.get_active_material(k)
			var b: StandardMaterial3D = asal.duplicate() if asal is StandardMaterial3D else StandardMaterial3D.new()
			b.albedo_texture = t
			b.albedo_color = Color.WHITE
			b.metallic = 0.0
			b.metallic_texture = null
			b.roughness = 0.75
			mi.set_surface_override_material(k, b)

## Tab HADIAH (video: grid barang bertanda POPULAR, kategori SEMUA/FESYEN/ITEM/KOLEKSI, satu tombol BERIKAN).
func _tampil_hadiah() -> void:
	var kat: String = KAT_HADIAH[_kat]
	if kat in ["SEMUA", "ITEM"]:
		for it in ITEM:
			if int(it[6]) > 0:
				_isi_daftar.append({"jenis": "item", "kode": it[0], "nama": it[2], "ket": it[3], "ikon": it[1], "harga": [it[4], it[5]], "jam": it[6], "kualitas": 4})
	if kat in ["SEMUA", "FESYEN"]:
		for g in ["Female", "Male"]:
			for kode in SesiSigma.SET_PAKAIAN[g]:
				if kode == "Base" or HERO.any(func(h): return h[0] == kode) or not SesiSigma.HARGA_OUTFIT.has(kode):
					continue
				var data: Array = SesiSigma.set_pakaian(g, kode)
				if not UISigma.ada(data[1]) or str(data[1]).begins_with("SG_UI_Vault_Icon"):
					continue
				var mahal := int(SesiSigma.HARGA_OUTFIT[kode]) >= 2500
				_isi_daftar.append({"jenis": "fesyen", "kode": kode, "gender": g, "nama": data[0], "ket": data[5], "ikon": data[1],
					"harga": [999 if mahal else 499, int(SesiSigma.HARGA_OUTFIT[kode]) * 10], "kualitas": 4 if mahal else 3})
	if kat in ["SEMUA", "KOLEKSI"]:
		for e in PanggungLobi.EMOTE:
			_isi_daftar.append({"jenis": "emote", "kode": e[0], "nama": e[2], "ket": "Emote " + e[2] + ".", "ikon": e[1], "harga": [49, 2450], "kualitas": 3})
	var g := _grid(_panel())
	for i in _isi_daftar.size():
		var k := _kartu(i, _isi_daftar[i], int(_isi_daftar[i].kualitas), true)
		g.add_child(k)
	var w := _wadah(_isi, "Tombol")
	_sp(w, "SG_UI_Store_Btn02", -379, -320, 430, 52)
	_ikon(w, "SG_Icon_Chat_SendGift", -440, -318, 32, 32, Color(0.196, 0.325, 0.18))
	_teks(w, "BERIKAN", -369, -318, 140, 26, Color(0.196, 0.325, 0.18))
	_sentuh(w, -379, -320, 430, 60, func(): UISigma.toast(self, "Memberi hadiah butuh teman online (mode offline)"))

func _tampil_lucky() -> void:
	_pilih = maxi(_pilih, 0)
	_sp(_isi, "SG_UI_Common_Window_Content_bg", -601, 262, 445, 558, Color.WHITE, 0)
	for k in 2:
		var cx := -381.0
		var cy := 118.0 - 268.0 * k
		var w := _wadah(_isi, "Box" + str(k))
		_sp(w, "SG_UI_White", cx, cy, 427, 265, Color(0, 0, 0, 0.431))
		var tr := TextureRect.new()
		tr.texture = load(UISigma.dir() + "bg/SG_Toko_Lucky%d.jpg" % (k + 1))
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_SCALE
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tr.position = _pos(4, cx, cy, 424, 262)
		tr.size = Vector2(424, 262)
		w.add_child(tr)
		_sp(w, "SG_UI_Lobby_Advertisement_Frame", cx, cy, 428, 266, Color(1, 1, 1, 0.91))
		_sp(w, "SG_UI_Bg_ResultLikeBg", cx + 214, cy - 132, 203, 29, Color(0, 0, 0, 0.298), 8)
		_ikon(w, "SG_UI_Icon_Diamond", cx + 36, cy - 118, 20, 18)
		_teks(w, "20", cx + 106, cy - 117, 56, 20, Color.WHITE, 5, 2)
		_teks(w, "/", cx + 114, cy - 118, 8, 18, Color.WHITE, 4, 2)
		_ikon(w, "SG_UI_Priview_Icon_Coin", cx + 132, cy - 117, 20, 20, UNGU_TOKEN)
		_teks(w, "20", cx + 202, cy - 117, 56, 20, Color.WHITE, 5, 2)
		if k == _pilih:
			_sp(w, "SG_UI_Button_Checked_01", cx, cy, 435, 273)
		var n := k
		_sentuh(w, cx, cy, 427, 265, func():
			_pilih = n
			_segarkan())

	lobi.panggung.sembunyi_objek()
	if lobi.panggung.model:
		lobi.panggung.model.visible = false
	_tampil_gambar_podium("SG_UI_Icon_boxred1" if _pilih == 0 else "SG_UI_Icon_boxopen1", Vector2(150, 142))
	_teks(_kiri_isi, "SECARA ACAK DAPAT", 20, 275, 220, 22, Color.WHITE, 3, 3)
	var hadiah := _hadiah_lucky(_pilih)
	for j in mini(4, hadiah.size()):
		var y := 205.0 - 108.0 * j
		_sp(_kiri_isi, "SG_UI_QualitySlotBg_Mini04" if UISigma.ada("SG_UI_QualitySlotBg_Mini04") else "SG_UI_QualitySlotBg_04", 70, y, 100, 100)
		_ikon(_kiri_isi, hadiah[j].ikon, 70, y, 86, 86)
		if hadiah[j].jenis == "skin":
			_sp(_kiri_isi, "SG_UI_White", 70, y + 40, 96, 18, Color(0.3, 0.2, 0.55, 0.85))
			_teks(_kiri_isi, "Permanen", 70, y + 40, 90, 12, Color.WHITE, 4, 2)
		var h: Dictionary = hadiah[j]
		_sentuh(_kiri_isi, 70, y, 100, 100, func():
			_kosongkan(_info)
			_gambar_podium.visible = false
			if h.jenis == "skin":
				_pratinjau_skin(h)
			else:
				_coba_baju(h.gender, h.kode)
			_kartu_info(h.nama, ""))
	_kosongkan(_info)
	_kartu_info(["Lucky Box - Fesyen", "Lucky Box - Senjata"][_pilih], "Setelah dibuka, kamu berkesempatan mendapat " + ("setelan pakaian langka" if _pilih == 0 else "skin senjata langka") + " atau emas.")
	_tombol_undi()



func _pilih_barang(i: int) -> void:
	if i < 0 or i >= _isi_daftar.size():
		return
	_pilih = i
	var it: Dictionary = _isi_daftar[i]
	_lepas.clear()
	_segarkan(false)
	_pilih = i
	_kosongkan(_info)
	_gambar_podium.visible = false
	match it.jenis:
		"hero":
			_coba_baju(it.gender, it.kode)
			var sk: Dictionary = SkillTPS.DATA.get(it.kode, {})
			var kar := KarakterSigma.KARAKTER.filter(func(k): return k[5] == it.kode)
			_kartu_info(it.nama, kar[0][4] if not kar.is_empty() else "")
			if not sk.is_empty():
				_kartu_skill(sk.ikon, sk.nama, sk.ket)
		"fesyen":
			_coba_baju(it.gender, it.kode)
			_kartu_info(it.nama, it.ket)
			_isi_heksagon(it)
		"emote":
			_kembalikan_karakter()
			lobi.panggung.emote(it.kode)
			_kartu_info(it.nama, it.ket)
		"item":
			lobi.panggung.sembunyi_objek()
			if lobi.panggung.model:
				lobi.panggung.model.visible = false
			_tampil_gambar_podium(it.ikon, Vector2(190, 140))
			var jml := int(SesiSigma.d.get("item", {}).get(it.kode, 0))
			_kartu_info(it.nama, it.ket + ("\nDimiliki: %d" % jml if jml > 0 else ""))
		"gloo":
			lobi.panggung.tampil_objek(GlooTPS.path_model(it.kode), 0.75, 0.3)
			GlooTPS.warnai(lobi.panggung._objek, it.kode)
			_kartu_info(it.nama, it.ket)
		"skin":
			_pratinjau_skin(it)
			_kartu_info(it.nama, "")

func _pratinjau_skin(it: Dictionary) -> void:
	if it.has("tekstur") and str(it.model) == "":
		# tidak ada model 3D dasar di data (mis. M249): tampilkan gambar skin di podium
		lobi.panggung.sembunyi_objek()
		if lobi.panggung.model:
			lobi.panggung.model.visible = false
		_tampil_gambar_podium(it.ikon, Vector2(300, 115))
	elif it.has("tekstur"):
		lobi.panggung.tampil_objek("res://sigma_senjata/" + str(it.model) + ".glb", 0.8, 0.45, true)
		_pasang_skin(it.tekstur)
	else:
		lobi.panggung.tampil_objek("res://sigma_senjata/pickup/" + str(it.kode) + ".glb", 0.75, 0.55, true)

func _coba_baju(gender: String, kode: String) -> void:
	lobi.panggung.sembunyi_objek()
	var pk := {}
	var asal := SesiSigma.pakaian(gender) if gender == SesiSigma.d.gender else {}
	for b in SesiSigma.BAGIAN_BAJU:
		pk[b] = kode
	var ganti: Dictionary = SesiSigma.set_pakaian(gender, kode)[6]
	for b in ganti:
		pk[b] = ganti[b]
	for b in _lepas:
		pk[b] = asal.get(b, "Base")
	lobi.panggung.tampil(gender, kode, pk)

func _tampil_gambar_podium(ikon: String, uk: Vector2) -> void:
	_gambar_podium.texture = UISigma.tex(ikon)
	_gambar_podium.visible = true
	var vp := get_viewport_rect().size
	var s := maxf(vp.x / 1024.0, vp.y / 512.0)
	var off := (vp - Vector2(1024, 512) * s) * 0.5
	var titik := off + PanggungLobi.TITIK_PODIUM_TOKO * s
	_gambar_podium.size = uk
	_gambar_podium.position = titik - Vector2(uk.x * 0.5, uk.y + 60)
	var tw := _gambar_podium.create_tween().set_loops()
	tw.tween_property(_gambar_podium, "position:y", _gambar_podium.position.y - 10, 1.2).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_gambar_podium, "position:y", _gambar_podium.position.y, 1.2).set_trans(Tween.TRANS_SINE)

func _kartu_info(nama: String, ket: String) -> void:
	var p := PanelContainer.new()
	p.name = "KartuInfo"
	p.add_theme_stylebox_override("panel", UISigma.kotak("SG_UI_White3", Color(0.93, 0.94, 0.97, 0.96), Vector4(0, 0, 0, 6)))
	p.custom_minimum_size = Vector2(194, 0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	p.add_child(v)
	var kepala := PanelContainer.new()
	kepala.add_theme_stylebox_override("panel", UISigma.kotak("SG_UI_White3", Color(0.45, 0.25, 0.8), Vector4(8, 1, 6, 1)))
	v.add_child(kepala)
	kepala.add_child(UISigma.label(nama, 15, Color.WHITE, 2))
	var l := UISigma.label(ket, 13, HalamanSigma.TEKS_GELAP, 0)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(180, 0)
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", 7)
	m.add_theme_constant_override("margin_right", 5)
	m.add_child(l)
	if ket != "":
		v.add_child(m)
	else:
		p.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_info.add_child(p)
	p.anchor_top = 1.0
	p.anchor_bottom = 1.0
	p.offset_left = 46
	p.offset_top = -148 if ket != "" else -78
	p.offset_bottom = -48
	p.grow_vertical = Control.GROW_DIRECTION_BEGIN

func _kartu_skill(ikon: String, nama: String, ket: String) -> void:
	var p := PanelContainer.new()
	p.name = "KartuSkill"
	p.add_theme_stylebox_override("panel", UISigma.kotak("SG_UI_White3", Color(0.2, 0.22, 0.33, 0.85), Vector4(8, 4, 8, 6)))
	p.custom_minimum_size = Vector2(170, 0)
	var v := VBoxContainer.new()
	p.add_child(v)
	var h := HBoxContainer.new()
	h.add_child(UISigma.label(nama.to_upper(), 14, Color.WHITE, 2))
	h.add_child(UISigma.gambar(ikon, Vector2(22, 22)))
	v.add_child(h)
	var l := UISigma.label(ket, 12, Color(0.85, 0.88, 0.95), 0)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(160, 0)
	v.add_child(l)
	_info.add_child(p)
	p.anchor_top = 1.0
	p.anchor_bottom = 1.0
	p.offset_left = 380
	p.offset_top = -200
	p.offset_bottom = -110
	p.grow_vertical = Control.GROW_DIRECTION_BEGIN



func _dimiliki(it: Dictionary) -> bool:
	var d := SesiSigma.d
	match it.jenis:
		"hero", "fesyen":
			return d.milik.has(it.kode)
		"emote":
			return d.get("emote_milik", []).has(it.kode)
		"skin":
			return d.get("skin_milik", []).has(it.kode)
		"gloo":
			return it.kode == "Default" or d.get("gloo_milik", []).has(it.kode)
	return false

func _beli() -> void:
	if _pilih < 0 or _pilih >= _isi_daftar.size():
		return
	var it: Dictionary = _isi_daftar[_pilih]
	if it.jenis != "item" and _dimiliki(it):
		return
	var d := SesiSigma.d
	var j := UISigma.jendela("Beli", Vector2(460, 270))
	add_child(j.akar)
	var l := UISigma.label("Beli " + str(it.nama) + "?", 22)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	j.isi.add_child(l)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 16)
	j.isi.add_child(h)
	for m in [["token", "SG_UI_Priview_Icon_Coin", int(it.harga[0])], ["emas", "SG_UI_Icon_Gold", int(it.harga[1])]]:
		if int(m[2]) <= 0:
			continue
		var b := UISigma.tombol(UISigma.angka(m[2]), "SG_UI_Btn_02_Big" if m[0] == "emas" else "SG_UI_Btn_01_Big", Vector2(170, 52), 20)
		b.icon = UISigma.tex(m[1])
		b.expand_icon = false
		b.disabled = int(d.get(m[0], 0)) < int(m[2])
		var kunci: String = m[0]
		var harga: int = m[2]
		b.pressed.connect(func():
			d[kunci] = int(d.get(kunci, 0)) - harga
			_berikan(it)
			SesiSigma.simpan()
			UISigma.tutup_jendela(j.akar)
			UISigma.suara("SFX_UI_Common_Enter")
			UISigma.toast(self, str(it.nama) + " berhasil dibeli!")
			var p := _pilih
			_segarkan(false)
			_pilih = p
			lobi.segarkan())
		h.add_child(b)
	j.isi.add_child(UISigma.label("Emas didapat dari pertandingan, token dari misi & BR.", 14, UISigma.ABU))

func _berikan(it: Dictionary) -> void:
	var d := SesiSigma.d
	match it.jenis:
		"hero", "fesyen":
			if not d.milik.has(it.kode):
				d.milik.append(it.kode)
		"emote":
			if not d.has("emote_milik"):
				d.emote_milik = []
			if not d.emote_milik.has(it.kode):
				d.emote_milik.append(it.kode)
		"skin":
			if not d.has("skin_milik"):
				d.skin_milik = []
			if not d.skin_milik.has(it.kode):
				d.skin_milik.append(it.kode)
		"gloo":
			if not d.has("gloo_milik"):
				d.gloo_milik = []
			if not d.gloo_milik.has(it.kode):
				d.gloo_milik.append(it.kode)
			d.gloo_skin = it.kode
		"item":
			if int(it.get("jam", 0)) > 0:
				SesiSigma.tambah_boost("emas" if str(it.kode).begins_with("emas") else "exp", float(it.jam) * 3600.0)
			else:
				if not (d.get("item") is Dictionary):
					d.item = {}
				d.item[it.kode] = int(d.item.get(it.kode, 0)) + 1



func _hadiah_lucky(k: int) -> Array:
	var out := []
	if k == 0:
		for g in ["Female", "Male"]:
			for kode in SesiSigma.SET_PAKAIAN[g]:
				if kode == "Base" or HERO.any(func(h): return h[0] == kode) or not SesiSigma.HARGA_OUTFIT.has(kode):
					continue
				var data: Array = SesiSigma.set_pakaian(g, kode)
				out.append({"jenis": "fesyen", "kode": kode, "gender": g, "nama": data[0], "ikon": data[1]})
	else:
		for s in LUCKY_SENJATA:
			out.append({"jenis": "skin", "kode": s[0], "nama": s[1], "ikon": s[2], "model": s[3], "tekstur": s[4]})
	return out

func _undi(n: int) -> void:
	var d := SesiSigma.d
	var biaya := 20 * n
	var pakai := ""
	if int(d.berlian) >= biaya:
		pakai = "berlian"
	elif int(d.get("token", 0)) >= biaya:
		pakai = "token"
	if pakai == "":
		UISigma.toast(self, "Berlian / token tidak cukup (butuh %d)" % biaya)
		return
	d[pakai] = int(d[pakai]) - biaya
	var calon := _hadiah_lucky(_pilih).filter(func(h): return not _dimiliki(h))
	var dapat := []
	for i in n:
		if not calon.is_empty() and randf() < 0.12:
			var h: Dictionary = calon.pick_random()
			calon.erase(h)
			_berikan(h)
			dapat.append([h.ikon, h.nama])
		else:
			var emas: int = [100, 150, 200, 300, 500].pick_random()
			d.emas = int(d.emas) + emas
			dapat.append(["SG_UI_Icon_Gold", "%d Emas" % emas])
	SesiSigma.simpan()
	UISigma.suara("SFX_UI_Common_Enter")
	_segarkan_uang()
	lobi.segarkan()
	var j := UISigma.jendela("Hadiah Lucky Box", Vector2(560, 330))
	add_child(j.akar)
	var g := GridContainer.new()
	g.columns = 5
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	j.isi.add_child(g)
	for x in dapat:
		var p := kotak(Color.WHITE, Vector2(92, 96), "SG_UI_QualitySlotBg_04")
		var gb := UISigma.gambar(x[0], Vector2(60, 60))
		gb.position = Vector2(16, 4)
		gb.size = Vector2(60, 60)
		p.add_child(gb)
		var l := UISigma.label(x[1], 12, Color.WHITE, 2)
		l.position = Vector2(4, 70)
		l.size = Vector2(86, 20)
		l.clip_text = true
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		p.add_child(l)
		g.add_child(p)
	var ok := UISigma.tombol("OK", "SG_UI_Btn_02_Big", Vector2(150, 48))
	ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ok.pressed.connect(func(): UISigma.tutup_jendela(j.akar))
	j.isi.add_child(ok)
