extends HalamanSigma
class_name PassSigma
## Halaman SIGMAX PASS (acuan: UIElitePassMainWindow + video).
## Baris BATTLE PASS gratis bisa diambil per level; baris PRESTIGE PASS terkunci ("?").
## EXP pass didapat dari EXP pertandingan (HudArenaSigma._keluar). 100 EXP / level, 50 level, musim 14 hari.

const MAKS := 50
const EXP_LV := 100
const HARI := 14
const KOL := 114.0                                ## lebar satu kolom hadiah
const GULIR := Rect2(154, 163, 546, 414)          ## DragScrollView prefab UIElitePassMainWindow (kiri-atas, y ke atas)
const Y_FP := 26.0                                ## pusat baris BATTLE PASS (FP_Bg)
const Y_EP := -158.0                              ## pusat baris PRESTIGE PASS
const Y_LV := 141.0                               ## baris LEVEL (Level_bg)
const GELAP := Color(0.161, 0.196, 0.275, 0.96)
const BIRU_LV := Color(0.318, 0.859, 0.98)
const HIJAU_LV := Color(0.184, 1.0, 0.416)
const ABU_FP := Color(0.788, 0.792, 0.82)
const BIRU_EP := Color(0.306, 0.643, 1.0)
const KUNING_GET := Color(0.98, 0.91, 0.106)
const TEKS_KARTU := Color(0.192, 0.247, 0.322)

## hadiah istimewa tiap 5 level, urut sesuai video SIGMAX PASS asli: [jenis, kode, jumlah, ikon, nama, deskripsi]
## Barang yang modelnya tidak ada di data (topeng Neon Smile, AK47 Croc) disimpan sebagai koleksi item.
const ISTIMEWA := {
	5: ["item", "topeng_neon_smile", 1, "SG_Icon_avatar_accessory_mask", "Neon Smile Topeng", "Warna-warna neon selalu punya tempat di arena."],
	10: ["banner", "SG_Icon_Callsign_Basebg_004", 1, "SG_Icon_Callsign_Basebg_004", "Desert View", "Anda dapat mengubah latar belakang informasi pribadi Anda."],
	15: ["hero", "Walker", 1, "SG_Icon_avatar_Walker", "Walker Setelan", "Penjelajah kota dengan kacamata ski."],
	20: ["emote", "tari", 1, "SG_Icon_Emote_Swans", "Swan Lake", "Putar sedikit..."],
	25: ["avatar", "SG_Icon_Avatar_003", 1, "SG_Icon_Avatar_003", "Hunt", "Avatar profil."],
	30: ["skin", "AWM_GoldGun", 1, "SG_Icon_HUD_AWM", "AWM Gold", "Skin senjata AWM."],
	35: ["hero", "MiniSkirt", 1, "SG_Icon_avatar_Miniskirt_F", "Mini Skirt Setelan", "Rok mini & sepatu bot merah muda."],
	40: ["kotak_baju", "", 1, "SG_Icon_Box_Clothes_Purple", "Kotak Pakaian", "Buka untuk mendapatkan satu setelan pakaian."],
	45: ["item", "skin_ak47_croc", 1, "SG_Icon_Weapon_Skin_AK47_Crocodile", "AK47 Croc", "Skin senjata AK47."],
	50: ["emote", "joget", 1, "SG_Icon_Emote_FunkyChicken", "Ayam Funky", "Patuk, patuk, patuk!"],
}
const MISI := [
	["m_main", "Main 5 pertandingan", "total_main", 5, 150],
	["m_kill", "Eliminasi 15 lawan", "total_kill", 15, 150],
	["m_menit", "Bermain 30 menit", "total_menit", 30, 100],
	["m_main2", "Main 15 pertandingan", "total_main", 15, 300],
]

var _tab := 0
var _kiri: Control
var _kanan: Control
var _isi: Control
var _klip: Control
var _strip: Control
var _tonggak: Control
var _geser := 0.0
var _tekan := Vector2.INF
var _seret := false
var _pilih := 5

func _init() -> void:
	judul = "SIGMAX PASS"



static func cek_musim() -> void:
	var d := SesiSigma.d
	var h := EventSigma.hari_ini()
	if str(d.get("pass_mulai", "")) == "" or EventSigma._selisih_hari(str(d.pass_mulai), h) >= HARI:
		d.pass_mulai = h
		d.pass_exp = 0
		d.pass_ambil = []
		d.pass_misi = []
		d.pass_dasar = {"total_main": int(d.total_main), "total_kill": int(d.total_kill), "total_menit": int(d.get("total_menit", 0))}

static func level() -> int:
	return mini(MAKS, 1 + int(SesiSigma.d.get("pass_exp", 0)) / EXP_LV)

static func tambah_exp(n: int) -> void:
	cek_musim()
	SesiSigma.d.pass_exp = mini(MAKS * EXP_LV, int(SesiSigma.d.get("pass_exp", 0)) + n)

static func hadiah(lv: int) -> Array:
	if ISTIMEWA.has(lv):
		return ISTIMEWA[lv]
	var dk := (lv - 1) / 10
	match (lv - 1) % 10:
		0, 5: return ["emas", "", 600 + 100 * dk, "SG_Icon_Signin_Gold", "Gold", "Mata uang untuk membeli barang di toko."]
		1: return ["item", "kartu_room", 2, "SG_Icon_Roomcard0", "Kartu Ruang", "Kartu untuk membuat ruang pertandingan kustom."]
		2, 7: return ["token", "", 40 + 5 * dk, "SG_UI_Priview_Icon_Coin", "Sigmax Token", "Token untuk ditukar di toko."]
		3: return ["boost", "exp", 24, "SG_Icon_exp_up_card_50", "Kartu EXP 50%", "EXP pertandingan +50% selama 24 jam."]
		6: return ["boost", "emas", 24, "SG_Icon_gold_up_card_50", "Kartu Gold 50%", "Gold pertandingan +50% selama 24 jam."]
	return ["item", "kartu_hero", 5, "SG_Icon_talent_card", "Kartu Talent", "Untuk menaikkan talent hero."]

static func bisa_ambil() -> bool:
	cek_musim()
	for lv in range(1, level() + 1):
		if not SesiSigma.d.pass_ambil.has(lv):
			return true
	return false

## Beri hadiah ke data pemain (format sama dengan EventSigma).
static func beri(r: Array) -> void:
	var d := SesiSigma.d
	match r[0]:
		"token", "emas", "berlian":
			d[r[0]] = int(d.get(r[0], 0)) + int(r[2])
		"hero":
			if not d.milik.has(r[1]):
				d.milik.append(r[1])
		"emote":
			if not d.emote_milik.has(r[1]):
				d.emote_milik.append(r[1])
		"skin":
			if not d.skin_milik.has(r[1]):
				d.skin_milik.append(r[1])
		"avatar":
			if not d.avatar_milik.has(r[1]):
				d.avatar_milik.append(r[1])
		"banner":
			d.banner = r[1]
		"kotak_baju":
			# setelan acak yang belum dimiliki (gender pemain)
			var calon := []
			for o in SesiSigma.SET_PAKAIAN.get(d.gender, {}):
				if o != "Base" and not d.milik.has(o):
					calon.append(o)
			if calon.is_empty():
				d.emas = int(d.emas) + 1000
			else:
				d.milik.append(calon.pick_random())
		"boost":
			SesiSigma.tambah_boost(r[1], float(r[2]) * 3600.0)
		"item":
			if not (d.get("item") is Dictionary):
				d.item = {}
			d.item[r[1]] = int(d.item.get(r[1], 0)) + int(r[2])

static func teks_jumlah(r: Array) -> String:
	if r[0] == "boost":
		return ""
	return ("x%d" % int(r[2])) if int(r[2]) > 1 else ""



func _ready() -> void:
	super._ready()
	cek_musim()
	SesiSigma.simpan()
	var p = lobi.panggung
	p.geser_layar = 0.0
	p.set_latar("lobi")
	for n in ["Lobby_ShowBG_Inside_A", "Lobby_ShowBG_InsideStand_A"]:
		if p._latar.has(n):
			p._latar[n].visible = false
	p.sembunyi_objek()
	if p.model:
		p.model.visible = false
	_kiri = NguiSigma.akar(self, 0.0, "Kiri")
	_kanan = NguiSigma.akar(self, 1.0, "Kanan")
	_pilih = 0   # 0 = belum memilih -> tampil gambar pass (seperti video)
	_gambar_tab()
	_isi = NguiSigma.wadah(_kiri, "Isi")
	_tampil()

func tutup() -> void:
	var p = lobi.panggung
	p.geser_layar = 0.0
	var d := SesiSigma.d
	p.tampil(d.gender, d.outfit, SesiSigma.pakaian())
	p.pose_lobi()
	super.tutup()

## Tombol tutup UIStandardTopTab (kanan atas).
func _gambar_tab() -> void:
	NguiSigma.sp(_kanan, "SG_UI_Decorate_05", -70, 345, 105, 54, Color(0.05, 0.06, 0.1, 0.9))
	NguiSigma.ikon(_kanan, "SG_UI_Common_Window_Close_Icon", -40, 345, 33, 32)
	NguiSigma.sentuh(_kanan, -40, 345, 80, 60, tutup)

func _ganti_tab(i: int) -> void:
	if i == _tab:
		return
	_tab = i
	_tampil()

func _tampil() -> void:
	NguiSigma.kosongkan(_isi)
	for c in _kanan.get_children():
		if c.has_meta("pratinjau"):
			c.queue_free()
	# UIStandardTopTabItem: aktif SG_UI_Btn_Tap01 + teks gelap, lain SG_UI_Common_Tab_Normal + teks putih
	var tab := NguiSigma.wadah(_isi, "Tab")
	# dua tab menempel seperti video: IMBALAN (ikon kado) | MISI (ikon bendera)
	for k in 2:
		var x := 165.0 + 244.0 * k
		var aktif := k == _tab
		if aktif:
			NguiSigma.sp(tab, "SG_UI_Btn_Tap01", x, 348, 244, 54)
		else:
			NguiSigma.sp(tab, "SG_UI_Common_Tab_Normal", x, 348, 244, 54)
		var warna := Color(0.173, 0.165, 0.165) if aktif else Color.WHITE
		NguiSigma.ikon(tab, ["SG_UI_Icon_DailyRewards", "SG_UI_Icon_Challenge"][k], x - 92, 348, 32, 32, warna)
		NguiSigma.teks(tab, ["IMBALAN", "MISI"][k], x + 10, 346, 184, 22, warna, 4, 0)
		var n := k
		NguiSigma.sentuh(tab, x, 348, 244, 56, func(): _ganti_tab(n))
		if (k == 0 and bisa_ambil()) or (k == 1 and _misi_siap()):
			NguiSigma.ikon(tab, "SG_icon_Tips", x + 114, 370, 16, 16)
	if _tab == 0:
		_kepala()
		_imbalan()
	else:
		_misi()

## BadgeCountContainer prefab: Black_bg 840x102, ikon tema, judul, LV, EXP + bar 352x10, sisa hari.
func _kepala() -> void:
	var lv := level()
	var exp_lv := int(SesiSigma.d.pass_exp) - (lv - 1) * EXP_LV
	NguiSigma.sp(_isi, "SG_UI_White", 7, 271, 840, 102, GELAP, 0)
	NguiSigma.ikon(_isi, "SG_UI_SP_ThemeIcon_01", 85, 228, 120, 110)
	NguiSigma.teks(_isi, "SIGMAX PASS", 160, 244, 400, 30, Color.WHITE, 3, 2)
	NguiSigma.teks(_isi, "LV.%d" % lv, 164, 210, 120, 22, BIRU_LV, 3)
	NguiSigma.teks(_isi, ("EXP %d/%d" % [exp_lv, EXP_LV]) if lv < MAKS else "EXP MAKS", 164, 182, 160, 15, Color(0.9, 0.91, 0.95), 3)
	NguiSigma.sp(_isi, "SG_UI_White", 308, 184, 352, 10, Color(0.278, 0.318, 0.388), 3)
	var f := clampf(float(exp_lv) / EXP_LV, 0.0, 1.0) if lv < MAKS else 1.0
	if f > 0.0:
		NguiSigma.sp(_isi, "SG_UI_White", 308, 184, 352 * f, 10, Color(0.353, 0.886, 0.616), 3)
	var sisa := HARI - EventSigma._selisih_hari(str(SesiSigma.d.pass_mulai), EventSigma.hari_ini())
	NguiSigma.ikon(_isi, "SG_UI_icon_timelimit", 570, 212, 20, 20)
	NguiSigma.teks(_isi, "%dhari" % sisa, 584, 212, 100, 17, Color.WHITE, 3, 1)



func _imbalan() -> void:
	var lv := level()
	var d := SesiSigma.d
	# Level_bg 841x44, BG 839x370, kolom FreePassIcon / ElitePassIcon (koordinat prefab)
	NguiSigma.sp(_isi, "SG_UI_White", 6, 119, 839, 370, Color(0.843, 0.847, 0.867), 0)
	NguiSigma.sp(_isi, "SG_UI_White", 154, -66, 546, 185, Color(0.13, 0.33, 0.62), 0)
	NguiSigma.sp(_isi, "SG_UI_White", 6, 163, 841, 44, Color(0.365, 0.376, 0.435), 0)
	NguiSigma.teks(_isi, "LEVEL", 88, 139, 89, 18, Color(0.608, 0.627, 0.729), 4)
	NguiSigma.sp(_isi, "SG_UI_White", 78, 27, 144, 182, Color(0.906, 0.91, 0.945))
	NguiSigma.ikon(_isi, "SG_UI_EPFP_fp", 78, 16, 128, 134)
	NguiSigma.sp(_isi, "SG_UI_White", 78, -158, 146, 186, Color(0.216, 0.639, 0.992))
	NguiSigma.sp(_isi, "SG_UI_EPFP_bg_01", 45, -110, 80, 90, Color(0.271, 0.859, 0.835))
	NguiSigma.ikon(_isi, "SG_UI_EPFP_ep", 84, -164, 128, 134)
	NguiSigma.ikon(_isi, "SG_UI_EP_locked_icon", 82, -133, 76, 85)

	# area gulir (dipotong) + strip kolom 1..50
	_klip = Control.new()
	_klip.name = "Gulir"
	_klip.clip_contents = true
	_klip.position = NguiSigma.pos(0, GULIR.position.x, GULIR.position.y, GULIR.size.x, GULIR.size.y)
	_klip.size = GULIR.size
	_klip.mouse_filter = Control.MOUSE_FILTER_STOP
	_klip.gui_input.connect(_input_gulir)
	_isi.add_child(_klip)
	_strip = NguiSigma.wadah(_klip, "Strip")
	for i in MAKS:
		_kolom(_strip, i + 1, 57.0 + KOL * i, lv, d.pass_ambil.has(i + 1))
	_geser = clampf((lv - 1) * KOL - KOL, 0.0, _maks_geser())
	_strip.position.x = -_geser

	_tonggak = NguiSigma.wadah(_isi, "Tonggak")
	_gambar_tonggak()

	var bisa := bisa_ambil()
	NguiSigma.sp(_isi, "SG_UI_Btn_02_Big_Normal" if bisa else "SG_UI_Btn_0102_Small_Disable", 156, -315, 245, 50)
	NguiSigma.teks(_isi, "AMBIL SEMUA", 156, -315, 196, 22, Color(0.196, 0.325, 0.18) if bisa else Color(0.55, 0.55, 0.58))
	if bisa:
		NguiSigma.sentuh(_isi, 156, -315, 246, 54, _ambil_semua)
	if _pilih > 0:
		_pratinjau(hadiah(_pilih), _pilih)
	else:
		_seni()

func _maks_geser() -> float:
	return KOL * MAKS - GULIR.size.x

## Satu kolom level (UIElitePassRewardItem): angka, kartu BATTLE PASS 110x160 dan kartu PRESTIGE terkunci.
func _kolom(induk: Control, n: int, x: float, lv: int, sudah: bool, tonggak := false) -> void:
	var r := hadiah(n)
	var terbuka := n <= lv
	var bisa := terbuka and not sudah
	var oy := 0.0 if tonggak else -GULIR.position.y   # strip memakai titik asal kiri-atas area gulir
	var cx := x
	var yf := Y_FP + oy
	var ye := Y_EP + oy
	var lebar := 136.0 if tonggak else 110.0
	if bisa:
		NguiSigma.sp(induk, "SG_UI_White", cx, Y_LV + oy, lebar + 2, 44, Color(0.2, 0.75, 0.4, 0.55))
		NguiSigma.sp(induk, "SG_UI_White", cx, yf, lebar + 6, 168, Color(0.3, 0.95, 0.5, 0.95))
	NguiSigma.teks(induk, str(n), cx, Y_LV + oy, 100, 18, HIJAU_LV if (tonggak or bisa) else Color(0.85, 0.86, 0.9), 4, 1)
	NguiSigma.sp(induk, "SG_UI_White", cx, yf, lebar, 160, ABU_FP if not tonggak else Color(0.94, 0.95, 0.96))
	var warna_ikon := EventSigma.warna_ikon(r[3])
	if r[0] == "banner":
		NguiSigma.ikon(induk, r[3], cx, yf + 12, lebar - 6, 40)
	else:
		NguiSigma.ikon(induk, r[3], cx, yf + 12, 86, 86, warna_ikon)
	var jml := teks_jumlah(r)
	if jml != "":
		NguiSigma.teks(induk, jml, cx + lebar * 0.5 - 6, yf - 36, 90, 15, TEKS_KARTU, 5)
	if r[0] == "boost":
		NguiSigma.sp(induk, "SG_UI_White", cx, yf + 72, 44, 16, Color(0.62, 0.63, 0.68))
		NguiSigma.teks(induk, "%dj" % int(r[2]), cx, yf + 72, 44, 11, Color.WHITE, 4, 0)
	var ungu: bool = r[0] in ["token"] or str(r[1]) in ["kartu_room", "kartu_hero"]
	var garis := Color(0.62, 0.35, 0.95) if ungu else Color(0.3, 0.75, 0.95)
	NguiSigma.sp(induk, "SG_UI_White", cx, yf - 77, lebar, 6, garis)
	if sudah:
		NguiSigma.sp(induk, "SG_UI_White", cx, yf, lebar, 160, Color(0, 0, 0, 0.45))
		NguiSigma.ikon(induk, "SG_Icon_goods_Check", cx, yf + 6, 46, 40)
	elif bisa:
		NguiSigma.sp(induk, "SG_UI_White2", cx, yf - 61, lebar, 26, KUNING_GET)
		NguiSigma.teks(induk, "AMBIL", cx, yf - 61, 100, 16, TEKS_KARTU, 4)
		NguiSigma.ikon(induk, "SG_icon_Tips", cx + lebar * 0.5 - 8, yf + 72, 16, 16)
	NguiSigma.sp(induk, "SG_UI_White", cx, ye, lebar, 170, BIRU_EP if not tonggak else Color(0.216, 0.64, 0.99))
	NguiSigma.ikon(induk, "SG_UI_EP_random_select", cx, ye, 80, 80)
	if n == _pilih and not tonggak:
		var bingkai := Panel.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0, 0, 0, 0)
		sb.border_color = Color(1.0, 0.85, 0.1)
		sb.set_border_width_all(4)
		bingkai.add_theme_stylebox_override("panel", sb)
		bingkai.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bingkai.position = NguiSigma.pos(4, cx, yf, lebar + 4, 164)
		bingkai.size = Vector2(lebar + 4, 164)
		induk.add_child(bingkai)

## NextReward prefab: Level_Bg 144x44 gelap + FP_Bg 144x184, x 773.
func _gambar_tonggak() -> void:
	NguiSigma.kosongkan(_tonggak)
	var akhir := int((_geser + GULIR.size.x - 1.0) / KOL) + 1
	var t := mini(MAKS, (akhir / 5 + 1) * 5)
	NguiSigma.sp(_tonggak, "SG_UI_White", 773, Y_LV, 144, 44, Color(0.165, 0.176, 0.243))
	NguiSigma.sp(_tonggak, "SG_UI_White", 773, Y_FP, 144, 184, Color(0.788, 0.792, 0.82))
	NguiSigma.sp(_tonggak, "SG_UI_White", 773, Y_EP, 144, 186, Color(0.216, 0.639, 0.992))
	_kolom(_tonggak, t, 773, level(), SesiSigma.d.pass_ambil.has(t), true)
	var nt := t
	NguiSigma.sentuh(_tonggak, 773, Y_FP, 144, 184, func(): _ketuk(nt, true))

func _input_gulir(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_tekan = e.position
			_seret = false
		else:
			if not _seret and _tekan != Vector2.INF:
				var lv := int((e.position.x + _geser) / KOL) + 1
				_ketuk(clampi(lv, 1, MAKS), e.position.y < GULIR.position.y - (Y_FP - 92.0))
			_tekan = Vector2.INF
		_klip.accept_event()
	elif e is InputEventMouseMotion and (e.button_mask & MOUSE_BUTTON_MASK_LEFT) and _tekan != Vector2.INF:
		if absf(e.position.x - _tekan.x) > 10.0:
			_seret = true
		if _seret:
			_geser = clampf(_geser - e.relative.x, 0.0, _maks_geser())
			_strip.position.x = -_geser
			_gambar_tonggak()
		_klip.accept_event()

func _ketuk(lv: int, atas: bool) -> void:
	if not atas:
		UISigma.toast(self, "PRESTIGE PASS belum tersedia")
		return
	var d := SesiSigma.d
	if lv <= level() and not d.pass_ambil.has(lv):
		_ambil([lv])
		return
	_pilih = lv
	_tampil_ulang()

func _ambil(daftar: Array) -> void:
	var d := SesiSigma.d
	var nama := []
	for lv in daftar:
		var r := hadiah(lv)
		beri(r)
		d.pass_ambil.append(lv)
		nama.append(r[4] + ((" " + teks_jumlah(r)) if teks_jumlah(r) != "" else ""))
	UISigma.suara("SFX_UI_Common_Enter")
	UISigma.toast(self, "Dapat: " + ", ".join(nama), 2.4)
	SesiSigma.simpan()
	lobi.segarkan()
	_tampil_ulang()

func _ambil_semua() -> void:
	var daftar := []
	for lv in range(1, level() + 1):
		if not SesiSigma.d.pass_ambil.has(lv):
			daftar.append(lv)
	if not daftar.is_empty():
		_ambil(daftar)

func _tampil_ulang() -> void:
	var g := _geser
	_tampil()
	if _strip:
		_geser = clampf(g, 0.0, _maks_geser())
		_strip.position.x = -_geser
		_gambar_tonggak()

## Pratinjau hadiah terpilih di sisi kanan: set baju tampil 3D, lainnya ikon besar.
## Gambar utama pass di kanan (CDNTexture PreviewBorder 660x666 di x 420) saat belum memilih hadiah.
func _seni() -> void:
	var p = lobi.panggung
	p.sembunyi_objek()   # (fungsi ini menampilkan model lagi, jadi sembunyikan sesudahnya)
	if p.model:
		p.model.visible = false
	var w := NguiSigma.wadah(_kanan, "Pratinjau")
	w.set_meta("pratinjau", true)
	var t := UISigma.latar(UISigma.dir() + "bg/SG_Pass_Art.png")
	t.set_anchors_preset(Control.PRESET_TOP_LEFT)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.size = Vector2(686, 740)
	t.position = NguiSigma.pos(4, -330, -20, 686, 740)
	w.add_child(t)

## Pratinjau kanan seperti video: setelan/emote tampil 3D, skin senjata model 3D, lainnya ikon besar;
## di bawahnya kotak nama ungu + deskripsi (tooltip item).
func _pratinjau(r: Array, lv: int) -> void:
	var p = lobi.panggung
	var w := NguiSigma.wadah(_kanan, "Pratinjau")
	w.set_meta("pratinjau", true)
	p.sembunyi_objek()
	var d := SesiSigma.d
	var pkk := "res://sigma_senjata/pickup/%s.glb" % str(r[1])
	if r[0] == "hero":
		var g := "Female" if SesiSigma.SET_PAKAIAN.Female.has(r[1]) and not SesiSigma.SET_PAKAIAN.Male.has(r[1]) else "Male"
		var pk := {}
		for b in SesiSigma.BAGIAN_BAJU:
			pk[b] = r[1]
		var ganti: Dictionary = SesiSigma.set_pakaian(g, r[1])[6]
		for b in ganti:
			pk[b] = ganti[b]
		p.tampil(g, r[1], pk)
		if p.model:
			p.model.visible = true
		p.pose_lobi()
		p.geser_layar = 0.3
	elif r[0] == "emote":
		p.tampil(d.gender, d.outfit, SesiSigma.pakaian())
		if p.model:
			p.model.visible = true
		p.geser_layar = 0.3
		p.emote(str(r[1]))
	elif r[0] == "skin" and ResourceLoader.exists(pkk):
		p.geser_layar = 0.3
		p.tampil_objek(pkk, 0.75, 0.55, true)
	else:
		if p.model:
			p.model.visible = false
		var besar := Vector2(420, 120) if r[0] == "banner" or str(r[1]).begins_with("skin_") else Vector2(260, 260)
		NguiSigma.ikon(w, r[3], -330, 40, besar.x, besar.y, EventSigma.warna_ikon(r[3]))
	# tooltip: pita nama ungu + kotak deskripsi
	NguiSigma.sp(w, "SG_UI_White", -560, -150, 230, 26, Color(0.55, 0.3, 0.85, 0.95), 3)
	NguiSigma.ikon(w, r[3], -545, -150, 22, 22, EventSigma.warna_ikon(r[3]))
	NguiSigma.teks(w, r[4], -528, -150, 200, 14, Color.WHITE, 3, 1)
	NguiSigma.sp(w, "SG_UI_White", -560, -164, 230, 54, Color(0.93, 0.94, 0.96, 0.95), 0)
	var ket: String = r[5] if r.size() > 5 else ""
	NguiSigma.teks(w, ket, -552, -174, 214, 12, Color(0.18, 0.2, 0.26), 0, 0, true)

func _misi_siap() -> bool:
	var d := SesiSigma.d
	for m in MISI:
		if _nilai_misi(m[2]) >= int(m[3]) and not (d.get("pass_misi", []) as Array).has(m[0]):
			return true
	return false

func _nilai_misi(stat: String) -> int:
	var d := SesiSigma.d
	var dasar: Dictionary = d.get("pass_dasar", {})
	return maxi(0, int(d.get(stat, 0)) - int(dasar.get(stat, 0)))

## Tab MISI = prefab UIElitePassChallenge (jangkar kanan): TopLevel LV/EXP 660x58, daftar UIElitePassChallengeItem
## 660x96 (SG_UI_Frame_List), deskripsi kiri, progres + AMBIL / GO / Diambil di kanan, AMBIL SEMUA di bawah.
func _misi() -> void:
	var p = lobi.panggung
	if p.model:
		p.model.visible = false
	var d := SesiSigma.d
	if not (d.get("pass_misi") is Array):
		d.pass_misi = []
	var w := NguiSigma.wadah(_kanan, "Misi")
	w.set_meta("pratinjau", true)
	var lv := level()
	var exp_lv := int(d.pass_exp) - (lv - 1) * EXP_LV
	NguiSigma.sp(w, "SG_UI_White", -350, 271, 660, 58, Color(0.094, 0.098, 0.188, 0.73))
	NguiSigma.ikon(w, "SG_UI_SP_ThemeIcon_01", -629, 285, 80, 80)
	NguiSigma.teks(w, "LV.%d" % lv, -560, 279, 110, 30, Color(0.318, 0.886, 1.0), 3, 0)
	NguiSigma.teks(w, "EXP %d/%d" % [exp_lv, EXP_LV], -280, 276, 220, 26, Color.WHITE, 3, 0)
	NguiSigma.sp(w, "SG_UI_White", -573, 255, 459, 12, Color(0.278, 0.318, 0.388), 3)
	var f := clampf(float(exp_lv) / EXP_LV, 0.0, 1.0)
	if f > 0.0:
		NguiSigma.sp(w, "SG_UI_White", -573, 255, 459 * f, 12, Color(0.353, 0.886, 0.616), 3)
	var ada_klaim := false
	for i in MISI.size():
		var m: Array = MISI[i]
		var y := 102.0 - 100.0 * i
		var nilai := _nilai_misi(m[2])
		var target := int(m[3])
		var sudah: bool = d.pass_misi.has(m[0])
		var bisa := nilai >= target and not sudah
		ada_klaim = ada_klaim or bisa
		NguiSigma.sp(w, "SG_UI_Frame_List", -350, y, 660, 96)
		NguiSigma.teks(w, m[1], -650, y, 262, 20, Color(0.161, 0.161, 0.2), 3, 0, true)
		NguiSigma.ikon(w, "SG_UI_EP_gift_icon", -255, y + 6, 46, 46)
		NguiSigma.teks(w, "EXP +%d" % int(m[4]), -255, y - 30, 120, 14, Color(0.161, 0.161, 0.2), 4, 0)
		var xk := -120.0
		if sudah:
			NguiSigma.ikon(w, "SG_UI_Icon_CheakIcon", xk, y + 13, 26, 22, Color(0.475, 0.937, 0.435))
			NguiSigma.teks(w, "Diambil", xk, y - 16, 100, 18, Color(0.161, 0.161, 0.2), 4, 0)
		elif bisa:
			NguiSigma.teks(w, "%d/%d" % [mini(nilai, target), target], xk, y + 25, 140, 18, Color(0.161, 0.161, 0.2), 4, 0)
			NguiSigma.sp(w, "SG_UI_Btn_02_Mid_Normal", xk, y - 12, 148, 46)
			NguiSigma.teks(w, "AMBIL", xk, y - 11, 130, 20, Color(0.114, 0.114, 0.114), 4, 0)
			var kode: String = m[0]
			var jml := int(m[4])
			NguiSigma.sentuh(w, xk, y - 12, 150, 50, func(): _klaim_misi([[kode, jml]]))
		else:
			NguiSigma.teks(w, "%d/%d" % [mini(nilai, target), target], xk, y + 25, 140, 18, Color(0.161, 0.161, 0.2), 4, 0)
			NguiSigma.sp(w, "SG_UI_Btn_01_Mid_Normal", xk, y - 12, 148, 46)
			NguiSigma.teks(w, "GO", xk, y - 11, 130, 20, Color(0.114, 0.114, 0.114), 4, 0)
			NguiSigma.sentuh(w, xk, y - 12, 150, 50, func():
				tutup()
				UISigma.toast(lobi.ui, "Pilih mode lalu tekan MULAI"))
	NguiSigma.sp(w, "SG_UI_Btn_02_Mid_Normal" if ada_klaim else "SG_UI_Btn_0102_Small_Disable", -105, -328, 170, 56)
	NguiSigma.teks(w, "AMBIL SEMUA", -105, -328, 150, 18, Color(0.196, 0.325, 0.18) if ada_klaim else Color(0.55, 0.55, 0.58), 4, 0)
	if ada_klaim:
		NguiSigma.sentuh(w, -105, -328, 176, 60, func():
			var daftar := []
			for m in MISI:
				if _nilai_misi(m[2]) >= int(m[3]) and not d.pass_misi.has(m[0]):
					daftar.append([m[0], int(m[4])])
			_klaim_misi(daftar))

func _klaim_misi(daftar: Array) -> void:
	var d := SesiSigma.d
	var total := 0
	for k in daftar:
		d.pass_misi.append(k[0])
		tambah_exp(int(k[1]))
		total += int(k[1])
	UISigma.suara("SFX_UI_Common_Enter")
	UISigma.toast(self, "+%d EXP SIGMAX PASS" % total)
	SesiSigma.simpan()
	_tampil()
