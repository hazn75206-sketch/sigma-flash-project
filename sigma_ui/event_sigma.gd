extends HalamanSigma
class_name EventSigma







const TAB := [["SPECIAL LOGIN\nBONUS", "login"], ["CHECK-IN\nREWARDS", "cekin"], ["TANTANGAN\nLEVEL UP", "level"],
	["FO RANKED", "ranked"], ["POJOK NEWBIE", "newbie"], ["SIAP TARUNG?", "tarung"],
	["TOP UP\nBULANAN", "topup_b"], ["TOP UP\nBONUS", "topup_m"]]

const KATEGORI := [["EVENT", "SG_UI_Icon_Events"], ["BERITA", "SG_UI_Icon_Mail_new"]]

const BERITA := [
	["2.2", "TOP-UP EVENT BARU", "22/11/2026", "Poster bonus top up, kartu pratinjau hadiah, daftar hadiah bisa digulir."],
	["2.1", "BANNER SURVEI", "22/11/2026", "Banner survei bisa digeser & berganti otomatis."],
	["2.0", "LOBI LEBIH MIRIP", "22/11/2026", "Pencahayaan karakter, jarak UI, dan latar panggung disamakan."],
	["1.9", "LOGIN & TOP-UP", "21/11/2026", "Halaman login gaya baru dan halaman TOP-UP."],
	["1.8", "BR: TERJUN BERSAMA", "20/11/2026", "BOT ikut terjun dari pesawat, nama tempat di langit."],
	["1.7", "SKIN GLOO WALL", "19/11/2026", "Skin Gloo Wall Halloween mini & animasi medkit."],
]
const SUB_BERITA := [["CATATAN\nUPDATE", "catatan"], ["PENGUMUMAN", "umum"]]
const KUNING_EV := Color(1.0, 0.8, 0.15)
const GELAP_EV := Color(0.13, 0.13, 0.15, 0.92)
const TEKS_EV := Color(0.173, 0.165, 0.165)
const BIRU_HARI := Color(0.133, 0.49, 0.737)
const HARI_EVENT := 14


const LOGIN := [
	["token", "", 50, "SG_UI_Priview_Icon_Coin", "Sigmax Token"],
	["hero", "Kyle", 1, "SG_Icon_Character_Item_KYLE", "KYLE"],
	["emote", "joget", 1, "SG_Icon_Emote_FunkyChicken", "Joget Pesta"],
	["token", "", 100, "SG_UI_Priview_Icon_Coin", "Sigmax Token"],
	["avatar", "SG_Icon_Avatar_003", 1, "SG_Icon_Avatar_003", "Hunt"],
	["token", "", 150, "SG_UI_Priview_Icon_Coin", "Sigmax Token"],
	["skin", "MP5_GoldGun", 1, "SG_Icon_HUD_MP5", "MP5 Gold"],
]
const CEKIN := [
	["item", "kartu_room", 2, "SG_Icon_Roomcard0", "ROOM CARD (1 MATCH)"],
	["emas", "", 200, "SG_Icon_Signin_Gold", "EMAS"],
	["boost", "exp", 24, "SG_Icon_exp_up_card_50", "50% EXP CARD"],
	["item", "kartu_room", 1, "SG_Icon_Roomcard0", "ROOM CARD (1 MATCH)"],
	["boost", "emas", 24, "SG_Icon_gold_up_card_50", "50% GOLD CARD"],
	["item", "toa", 1, "SG_Icon_Speaker", "PENGERAS SUARA"],
	["token", "", 10, "SG_UI_Priview_Icon_Coin", "SIGMAX TOKEN"],
]

const LEVEL := [
	["lv5", "Capai level 5", "level", 5, ["emas", "", 500, "SG_UI_Icon_Gold", "Emas"]],
	["lv10", "Capai level 10", "level", 10, ["item", "kartu_hero", 5, "SG_Icon_talent_card", "Kartu Upgrade Hero"]],
	["lv15", "Capai level 15", "level", 15, ["avatar", "SG_Icon_Avatar_002", 1, "SG_Icon_Avatar_002", "Avatar Doge"]],
	["lv20", "Capai level 20", "level", 20, ["token", "", 150, "SG_UI_Priview_Icon_Coin", "Sigmax Token"]],
]
const TARUNG := [
	["t1", "Main 1 match", "total_main", 1, ["emas", "", 2000, "SG_Icon_Signin_Gold", "Emas"]],
	["t3", "Main 3 match", "total_main", 3, ["item", "kartu_hero", 5, "SG_Icon_talent_card", "Kartu Upgrade Hero"]],
	["k20", "Eliminasi 20 lawan", "total_kill", 20, ["item", "kartu_hero", 5, "SG_Icon_talent_card", "Kartu Upgrade Hero"]],
	["m120", "Bermain 120 menit", "total_menit", 120, ["token", "", 75, "SG_UI_Priview_Icon_Coin", "Sigmax Token"]],
	["h3", "Log in 3 hari", "login_hari", 3, ["avatar", "SG_Icon_Avatar_004", 1, "SG_Icon_Avatar_004", "Avatar Ninja"]],
]

var _tab := 0
var _kiri: Control
var _kanan: Control
var _isi: Control
var _tab_akar: Control
var _latar: TextureRect
var _kat := 0
var _bar_kat: Control

func _init() -> void:
	judul = "EVENTS"

func _ready() -> void:
	super._ready()
	_catat_login()
	_latar = TextureRect.new()
	_latar.name = "Latar"
	_latar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_latar.stretch_mode = TextureRect.STRETCH_SCALE
	_latar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_latar.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_latar)
	_isi = NguiSigma.akar(self, 0.5, "Isi")
	var lebar := get_viewport_rect().size.x / NguiSigma.K
	_isi.scale = Vector2.ONE * NguiSigma.K * minf(1.0, lebar / 1500.0)
	_kiri = NguiSigma.akar(self, 0.0, "Kiri")
	_kanan = NguiSigma.akar(self, 1.0, "Kanan")

	NguiSigma.sp(_kiri, "SG_UI_White", 0, 375, 3000, 56, Color(0.05, 0.05, 0.07, 0.92), 0)
	_bar_kat = NguiSigma.wadah(_kiri, "Kategori")
	NguiSigma.sp(_kanan, "SG_UI_White", -96, 375, 96, 56, Color(0.05, 0.05, 0.07, 0.95), 0)
	NguiSigma.ikon(_kanan, "SG_UI_Common_Window_Close_Icon", -48, 347, 40, 36, Color(0.9, 0.9, 0.9))
	NguiSigma.sentuh(_kanan, -48, 347, 96, 56, tutup)

	NguiSigma.sp(_kiri, "SG_UI_White2", 0, 319, 240, 760, Color(0, 0, 0, 0.45), 0)
	_tab_akar = NguiSigma.wadah(_kiri, "Tab")
	_gambar_kategori()
	_pilih_tab(0)

func tutup() -> void:
	lobi.panggung.geser_layar = 0.0
	lobi.panggung._latar_biru.modulate = Color.WHITE
	var d := SesiSigma.d
	lobi.panggung.tampil(d.gender, d.outfit, SesiSigma.pakaian())
	lobi.panggung.pose_lobi()
	super.tutup()



static func hari_ini() -> String:
	return Time.get_date_string_from_system()

static func _selisih_hari(a: String, b: String) -> int:
	var ta := Time.get_unix_time_from_datetime_string(a + "T00:00:00")
	var tb := Time.get_unix_time_from_datetime_string(b + "T00:00:00")
	return int(round((tb - ta) / 86400.0))

func _catat_login() -> void:
	var d := SesiSigma.d
	var h := hari_ini()
	if str(d.get("event_mulai", "")) == "" or _selisih_hari(str(d.event_mulai), h) >= HARI_EVENT:
		d.event_mulai = h
		d.event_login = []
		d.event_ambil = []
	if not d.event_login.has(h):
		d.event_login.append(h)
	SesiSigma.simpan()

func _tgl(hari_ke: int) -> String:
	var t := Time.get_unix_time_from_datetime_string(str(SesiSigma.d.event_mulai) + "T00:00:00") + hari_ke * 86400
	var s := Time.get_date_dict_from_unix_time(int(t))
	return "%02d/%02d/%04d" % [s.day, s.month, s.year]

func _sudah(kode: String) -> bool:
	return SesiSigma.d.event_ambil.has(kode)


func _nilai(stat: String) -> int:
	var d := SesiSigma.d
	if stat == "login_hari":
		return d.event_login.size()
	return int(d.get(stat, 0))


func _beri(r: Array) -> void:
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
		"boost":
			SesiSigma.tambah_boost(r[1], float(r[2]) * 3600.0)
		"item":
			if not (d.get("item") is Dictionary):
				d.item = {}
			d.item[r[1]] = int(d.item.get(r[1], 0)) + int(r[2])
	UISigma.suara("SFX_UI_Common_Enter")
	UISigma.toast(self, "Dapat: %s%s" % [r[4], (" x%d" % int(r[2])) if int(r[2]) > 1 and r[0] != "boost" else ""])

func _ambil(kode: String, r: Array) -> void:
	SesiSigma.d.event_ambil.append(kode)
	_beri(r)
	SesiSigma.simpan()
	lobi.segarkan()
	_pilih_tab(_tab)


func _bisa(kode_tab: String) -> bool:
	var d := SesiSigma.d
	match kode_tab:
		"login":
			for i in LOGIN.size():
				if i < d.event_login.size() and not _sudah("login%d" % i):
					return true
		"cekin":
			return _cekin_hari() >= 0 and not d.cekin_ambil.has(_cekin_hari())
		"level", "tarung":
			for t in (LEVEL if kode_tab == "level" else TARUNG):
				if _nilai(t[2]) >= int(t[3]) and not _sudah(t[0]):
					return true
	return false



func _gambar_kategori() -> void:
	NguiSigma.kosongkan(_bar_kat)
	for k in KATEGORI.size():
		var x := 12.0 + 230.0 * k
		var aktif := k == _kat
		if aktif:
			NguiSigma.sp(_bar_kat, "SG_UI_White", x, 347, 220, 48, KUNING_EV, 3)
		var warna := Color(0.1, 0.1, 0.12) if aktif else Color(0.92, 0.92, 0.95)
		NguiSigma.ikon(_bar_kat, KATEGORI[k][1], x + 30, 349, 30, 28, warna)
		NguiSigma.teks(_bar_kat, KATEGORI[k][0], x + 56, 347, 150, 22, warna, 3)
		var n := k
		NguiSigma.sentuh(_bar_kat, x, 347, 220, 52, func(): _ganti_kategori(n), 3)

func _ganti_kategori(k: int) -> void:
	if k == _kat:
		return
	_kat = k
	_gambar_kategori()
	_pilih_tab(0)


func _daftar() -> Array:
	return TAB if _kat == 0 else SUB_BERITA

func _pilih_tab(i: int) -> void:
	var daftar := _daftar()
	if _kat == 0 and TAB[i][1].begins_with("topup"):
		var tp := TopUpSigma.new()
		tp.tab_awal = 2
		tp._sub = 0 if TAB[i][1] == "topup_b" else 1
		lobi.buka_halaman(tp)
		return
	_tab = i
	NguiSigma.kosongkan(_tab_akar)
	for k in daftar.size():
		var y := 280.0 - 70.0 * k
		var aktif := k == _tab
		NguiSigma.sp(_tab_akar, "SG_UI_White", 14, y, 200, 60, KUNING_EV if aktif else GELAP_EV, 3)
		NguiSigma.teks(_tab_akar, daftar[k][0], 28, y, 180, 17, Color(0.1, 0.1, 0.12) if aktif else Color(0.9, 0.9, 0.92), 3, 0, true)
		if _kat == 0 and _bisa(daftar[k][1]):
			NguiSigma.sp(_tab_akar, "SG_UI_White", 210, y + 26, 8, 8, Color(1, 0.3, 0.2))
		var n := k
		NguiSigma.sentuh(_tab_akar, 14, y, 200, 62, func(): _pilih_tab(n), 3)
	if _kat == 1:
		NguiSigma.kosongkan(_isi)
		_latar.visible = true
		_set_latar(Color(0.12, 0.08, 0.2), Color(0.05, 0.04, 0.1))
		if lobi.panggung.model:
			lobi.panggung.model.visible = false
		_tampil_berita(daftar[_tab][1])
		return
	NguiSigma.kosongkan(_isi)
	lobi.panggung.geser_layar = 0.0
	lobi.panggung.set_latar("karakter")
	lobi.panggung._latar_biru.modulate = Color.WHITE
	lobi.panggung.sembunyi_objek()
	if lobi.panggung.model:
		lobi.panggung.model.visible = false
	match TAB[_tab][1]:
		"login": _tampil_login()
		"cekin": _tampil_cekin()
		"level": _tampil_tantangan(LEVEL, "TANTANGAN\nLEVEL UP", "Naikkan level untuk dapatkan hadiah", ["SG_Icon_talent_card", "SG_UI_Priview_Icon_Coin"], "SG_Icon_Avatar_002", Color.WHITE)
		"tarung": _tampil_tantangan(TARUNG, "SIAP TARUNG?", "Tunjukkan gayamu di pertandingan!", ["SG_UI_Priview_Icon_Coin", "SG_Icon_talent_card"], "SG_Icon_Avatar_004", Color(0.12, 0.2, 0.55))
		"ranked": _tampil_ranked()
		"newbie": _tampil_newbie()


static func warna_ikon(ikon: String) -> Color:
	if ikon == "SG_UI_Priview_Icon_Coin":
		return Color(0.72, 0.45, 1.0)
	if ikon.begins_with("SG_Icon_HUD_"):
		return Color(0.75, 0.55, 0.95)
	return Color.WHITE

func _set_latar(a: Color, b: Color) -> void:
	var gt := GradientTexture2D.new()
	gt.gradient = Gradient.new()
	gt.gradient.set_color(0, a)
	gt.gradient.set_color(1, b)
	gt.fill_to = Vector2(1, 1)
	_latar.texture = gt
	_latar.visible = true


func _hero_3d(gender: String, kode: String, geser: float, warna_latar: Color) -> void:
	_latar.visible = false
	lobi.panggung._latar_biru.modulate = warna_latar
	var pk := {}
	for b in SesiSigma.BAGIAN_BAJU:
		pk[b] = kode
	var ganti: Dictionary = SesiSigma.set_pakaian(gender, kode)[6]
	for b in ganti:
		pk[b] = ganti[b]
	lobi.panggung.tampil(gender, kode, pk)
	if lobi.panggung.model:
		lobi.panggung.model.visible = true
	lobi.panggung.pose_lobi()
	lobi.panggung.geser_layar = geser



func _tampil_login() -> void:
	_hero_3d("Male", "Kyle", -0.2, Color(0.55, 0.5, 1.0))
	var d := SesiSigma.d
	NguiSigma.sp(_isi, "SG_UI_days_title_bg", -30, 223, 774, 104, Color.WHITE, 3)
	NguiSigma.teks(_isi, "SPECIAL LOGIN BONUS", 70, 227, 640, 40, Color.WHITE, 3, 3)
	NguiSigma.teks(_isi, "Reset pada: " + _tgl(HARI_EVENT), 702, 160, 300, 22, Color.WHITE, 5, 2)
	var pos := [Vector2(46, 20), Vector2(215, 20), Vector2(384, 20), Vector2(46, -192), Vector2(215, -192), Vector2(384, -192), Vector2(590, -84)]
	for i in LOGIN.size():
		var r: Array = LOGIN[i]
		var p: Vector2 = pos[i]
		var besar := i == 6
		var uk := Vector2(230, 418) if besar else Vector2(160, 206)
		var sudah := _sudah("login%d" % i)
		var bisa: bool = i < d.event_login.size() and not sudah
		var bg := ("SG_UI_days_bg4" if bisa else "SG_UI_days_bg3") if besar else ("SG_UI_days_bg2" if bisa else "SG_UI_days_bg")
		NguiSigma.sp(_isi, bg, p.x, p.y, uk.x, uk.y)
		var atas := p.y + uk.y * 0.5
		var bawah := p.y - uk.y * 0.5
		NguiSigma.teks(_isi, str(i + 1), p.x - uk.x * 0.5 + 30, atas - 32, 50, 40, Color(0.173, 0.314, 0.545))
		if besar:
			NguiSigma.ikon(_isi, r[3], p.x, p.y + 20, 200, 120, warna_ikon(r[3]))
		else:
			NguiSigma.ikon(_isi, r[3], p.x, p.y + 12, 84, 84, warna_ikon(r[3]))
		if int(r[2]) > 1:
			NguiSigma.teks(_isi, "x%d" % int(r[2]), p.x + uk.x * 0.5 - 16, bawah + 64, 120, 20, BIRU_HARI, 5)
		NguiSigma.teks(_isi, r[4], p.x, bawah + 30, uk.x - 20, 22, Color.WHITE, 4, 2)
		if sudah:
			NguiSigma.sp(_isi, bg, p.x, p.y, uk.x, uk.y, Color(0, 0, 0, 0.6))
			NguiSigma.ikon(_isi, "SG_Icon_Inputer_Check_Shadow", p.x, p.y + 10, 70, 58)
		elif bisa:
			var kode := "login%d" % i
			NguiSigma.sentuh(_isi, p.x, p.y, uk.x, uk.y, func(): _ambil(kode, r))




func _cekin_hari() -> int:
	var d := SesiSigma.d
	var h := hari_ini()
	if str(d.get("cekin_mulai", "")) == "" or _selisih_hari(str(d.cekin_mulai), h) >= 7:
		d.cekin_mulai = h
		d.cekin_ambil = []
	return _selisih_hari(str(d.cekin_mulai), h)

func _tampil_cekin() -> void:
	_set_latar(Color(0.2, 0.26, 0.55), Color(0.3, 0.38, 0.72))
	var d := SesiSigma.d
	var hari := _cekin_hari()
	NguiSigma.sp(_isi, "SG_rank_switch_on", -450, 260, 450, 36, Color(0.22, 0.643, 0.835), 3)
	NguiSigma.teks(_isi, "DAILY REWARDS", -420, 265, 300, 34, Color.WHITE, 3, 2)
	var sisa := 86400 - int(Time.get_unix_time_from_system() + Time.get_time_zone_from_system().bias * 60) % 86400
	NguiSigma.teks(_isi, "%02d : %02d" % [sisa / 3600, (sisa / 60) % 60], -110, 262, 120, 24, Color.WHITE, 3, 2)
	var mulai := Time.get_unix_time_from_datetime_string(str(d.cekin_mulai) + "T00:00:00") + 7 * 86400
	var dt := Time.get_date_dict_from_unix_time(int(mulai))
	NguiSigma.teks(_isi, "RESET PADA: %02d/%02d/%04d" % [dt.day, dt.month, dt.year], 560, 265, 320, 22, Color(0.839, 0.859, 0.918), 5, 2)
	var pos := [Vector2(-240, 90), Vector2(0, 90), Vector2(240, 90), Vector2(480, 90), Vector2(-120, -190), Vector2(120, -190), Vector2(360, -190)]
	for i in CEKIN.size():
		var r: Array = CEKIN[i]
		var p: Vector2 = pos[i]
		NguiSigma.sp(_isi, "SG_UI_DailyRewards_bg", p.x, p.y, 182, 220)
		NguiSigma.teks(_isi, "DAY %d" % (i + 1), p.x, p.y + 96, 120, 20, Color(0.1, 0.1, 0.12))
		NguiSigma.ikon(_isi, r[3], p.x, p.y - 4, 120, 110, warna_ikon(r[3]))
		var jumlah := ("%dH" % int(r[2])) if r[0] == "boost" else ("X%d" % int(r[2]))
		NguiSigma.teks(_isi, jumlah, p.x + 73, p.y - 74, 60, 22, Color(0.05, 0.05, 0.1), 8)
		NguiSigma.teks(_isi, r[4], p.x, p.y - 128, 260, 22, Color.WHITE, 4, 2)
		var sudah: bool = d.cekin_ambil.has(i)
		if sudah:
			NguiSigma.sp(_isi, "SG_UI_Frame_Input", p.x, p.y + 5, 168, 210, Color(0, 0, 0, 0.502))
			NguiSigma.sp(_isi, "SG_UI_Frame_Input", p.x, p.y + 2, 146, 40, Color(0, 0, 0, 0.6))
			NguiSigma.teks(_isi, "DIAMBIL", p.x, p.y, 138, 26, Color(1, 0.729, 0))
		elif i < hari:

			NguiSigma.sp(_isi, "SG_UI_Frame_Input", p.x, p.y + 5, 168, 210, Color(0, 0, 0, 0.502))
			NguiSigma.sp(_isi, "SG_UI_Btn_02_Small_Normal", p.x, p.y, 146, 40)
			NguiSigma.teks(_isi, "SUSULAN", p.x, p.y, 130, 24, Color(0.059, 0.29, 0.133))
			var n := i
			NguiSigma.sentuh(_isi, p.x, p.y, 182, 220, func(): _cekin_susulan(n))
		elif i == hari:
			NguiSigma.sp(_isi, "SG_UI_Button_Checked_01", p.x - 1, p.y + 9 - 9, 190, 228)
			var n2 := i
			NguiSigma.sentuh(_isi, p.x, p.y, 182, 220, func():
				d.cekin_ambil.append(n2)
				_beri(r)
				SesiSigma.simpan()
				lobi.segarkan()
				_pilih_tab(_tab))

func _cekin_susulan(i: int) -> void:
	var d := SesiSigma.d
	if int(d.berlian) < 10:
		UISigma.toast(self, "Butuh 10 berlian untuk ambil susulan")
		return
	d.berlian = int(d.berlian) - 10
	d.cekin_ambil.append(i)
	_beri(CEKIN[i])
	SesiSigma.simpan()
	lobi.segarkan()
	_pilih_tab(_tab)



func _tampil_tantangan(daftar: Array, judul_ev: String, ket: String, ikon_kecil: Array, ikon_besar: String, warna_judul: Color) -> void:
	_set_latar(Color(0.4, 0.82, 0.95), Color(0.55, 0.92, 0.95))

	NguiSigma.gradien(_isi, -240, 85, 430, 428, Color(0.45, 0.85, 1.0), Color(0.3, 0.6, 0.98), Vector2(1, 1))
	NguiSigma.sp(_isi, "SG_UI_White", -240, -243, 434, 228, Color(0.93, 0.97, 0.99))
	NguiSigma.sp(_isi, "SG_UI_Lobby_Advertisement_Frame", -240, -356, 438, 657, Color.WHITE, 7)
	var tag := "%s - %s" % [_tgl(0).left(5), _tgl(HARI_EVENT - 1).left(5)]
	NguiSigma.sp(_isi, "SG_UI_White", -40, 272, 170, 38, Color.WHITE, 5)
	NguiSigma.teks(_isi, tag, -125, 272, 160, 22, Color(0.12, 0.15, 0.4))
	NguiSigma.teks(_isi, judul_ev, -430, 175, 400, 54, warna_judul, 3, 0 if warna_judul != Color.WHITE else 5, true)
	NguiSigma.sp(_isi, "SG_UI_QualitySlotBg_Mini03", -350, 60, 110, 110)
	NguiSigma.ikon(_isi, ikon_kecil[0], -350, 60, 90, 90, warna_ikon(ikon_kecil[0]))
	NguiSigma.sp(_isi, "SG_UI_QualitySlotBg_Mini04", -330, -60, 96, 96)
	NguiSigma.ikon(_isi, ikon_kecil[1], -330, -60, 76, 76, warna_ikon(ikon_kecil[1]))
	NguiSigma.sp(_isi, "SG_UI_White", -150, 10, 180, 180, Color.WHITE)
	NguiSigma.ikon(_isi, ikon_besar, -150, 10, 168, 168)

	for k in 2:
		var y := -154.0 - 87.0 * k
		NguiSigma.sp(_isi, "SG_rank_smallline", -442, y, 6, 22, Color(0.537, 0.553, 0.573))
		NguiSigma.teks(_isi, ["DETAIL EVENT", "WAKTU EVENT"][k], -430, y, 200, 20, Color(0.304, 0.312, 0.321), 3)
	NguiSigma.teks(_isi, ket, -430, -178, 390, 20, Color(0.01, 0.01, 0.01), 3)
	NguiSigma.teks(_isi, "%s 04:00:00 - %s 03:59:59" % [_tgl(0), _tgl(HARI_EVENT)], -430, -267, 400, 20, Color(0.01, 0.01, 0.01), 3)

	for i in daftar.size():
		var t: Array = daftar[i]
		var y := 202.0 - 100.0 * i
		var nilai := _nilai(t[2])
		var target := int(t[3])
		var sudah := _sudah(t[0])
		var bisa := nilai >= target and not sudah
		NguiSigma.sp(_isi, "SG_UI_Common_AvatarBg", 32, y, 640, 90, Color(0.97, 0.98, 1.0), 3)
		NguiSigma.teks(_isi, t[1], 52, y, 330, 26, Color.BLACK, 3)
		var r: Array = t[4]
		NguiSigma.sp(_isi, "SG_UI_QualitySlotBg_Mini04", 470, y, 70, 70)
		NguiSigma.ikon(_isi, r[3], 470, y, 58, 58, warna_ikon(r[3]))
		if int(r[2]) > 1:
			NguiSigma.teks(_isi, "x%d" % int(r[2]), 500, y - 24, 60, 14, Color.WHITE, 8, 2)
		NguiSigma.teks(_isi, "%d/%d" % [mini(nilai, target), target], 592, y + 24, 188, 18, Color.BLACK)
		var spr := "SG_UI_Btn_02_Small_Normal" if bisa else "SG_UI_Btn_0102_Small_Disable"
		if sudah:
			NguiSigma.ikon(_isi, "SG_Icon_Inputer_Check_Shadow", 592, y + 5, 22, 18, Color(0.467, 0.933, 0.4))
			NguiSigma.teks(_isi, "DIAMBIL", 592, y - 13, 142, 20, Color(0.132, 0.132, 0.132))
		else:
			NguiSigma.sp(_isi, spr, 592, y - 11, 118, 40)
			NguiSigma.teks(_isi, "AMBIL" if bisa else "BELUM", 592, y - 11, 100, 20, TEKS_EV if bisa else Color(0.55, 0.55, 0.58))
			if bisa:
				var kode: String = t[0]
				NguiSigma.sentuh(_isi, 592, y - 11, 130, 50, func(): _ambil(kode, r))



func _kartu_hadiah(x: float, y: float, w: float, h: float, ikon: String, tag: String, ikon_uk := Vector2(0, 0), warna_ikon := Color.WHITE) -> void:
	NguiSigma.sp(_isi, "SG_UI_White", x, y, w + 8, h + 8, Color(0.6, 1.0, 0.9, 0.9))
	NguiSigma.gradien(_isi, x, y, w, h, Color(0.97, 0.94, 1.0), Color(0.85, 0.82, 0.98), Vector2(0, 1))
	var uk := ikon_uk if ikon_uk != Vector2.ZERO else Vector2(w - 30, h - 40)
	NguiSigma.ikon(_isi, ikon, x, y - 8, uk.x, uk.y, warna_ikon)
	if tag != "":
		NguiSigma.sp(_isi, "SG_UI_White", x + w * 0.5, y + h * 0.5 - 2, 120, 24, Color(0.98, 0.45, 0.3), 2)
		NguiSigma.teks(_isi, tag, x + w * 0.5 - 60, y + h * 0.5 - 14, 116, 14, Color.WHITE, 4, 1)

func _go_to(aksi: Callable) -> void:
	NguiSigma.sp(_isi, "SG_UI_White", 560, -300, 170, 46, KUNING_EV)
	NguiSigma.teks(_isi, "GO!", 560, -300, 160, 26, Color(0.1, 0.1, 0.12), 4)
	NguiSigma.sentuh(_isi, 560, -300, 170, 46, aksi)

func _tampil_ranked() -> void:
	_set_latar(Color(0.75, 0.8, 0.98), Color(0.62, 0.7, 0.95))
	NguiSigma.teks(_isi, "RANKED", -200, 315, 900, 120, Color(1, 1, 1, 0.25), 4)
	NguiSigma.teks(_isi, "FO", -140, 205, 260, 104, Color.WHITE, 4, 6)
	NguiSigma.teks(_isi, "RANKED", 210, 205, 500, 104, Color(0.95, 0.45, 0.7), 4, 6)
	_kartu_hadiah(-210, 25, 170, 120, "SG_UI_Icon_boxred1", "BRONZE II")
	_kartu_hadiah(-210, -170, 170, 120, "SG_Icon_HUD_UZI", "SILVER I", Vector2(150, 60), Color(0.6, 0.95, 0.3))
	_kartu_hadiah(-20, 0, 170, 280, "SG_Icon_avatar_Athlete_F", "GOLD I")
	_kartu_hadiah(-20, -240, 170, 120, "SG_Icon_HUD_MP5", "GOLD III", Vector2(150, 60), Color(0.4, 0.75, 0.95))
	_kartu_hadiah(170, 95, 170, 120, "SG_Icon_Emote_Hello", "PLATINUM I")
	_kartu_hadiah(170, -150, 170, 280, "SG_Icon_avatar_Thief", "PLATINUM III")
	_kartu_hadiah(360, 25, 170, 120, "SG_Icon_HUD_M249", "DIAMOND II", Vector2(150, 60), Color(0.5, 0.9, 0.5))
	_kartu_hadiah(360, -170, 170, 120, "SG_Icon_Emote_FunkyChicken", "HEROIC")
	_go_to(func():
		tutup()
		UISigma.toast(lobi.ui, "Pilih mode di tombol MODE lalu MULAI"))

func _tampil_newbie() -> void:
	_hero_3d("Male", "Zero", -0.17, Color(0.95, 0.92, 0.85))
	NguiSigma.gradien(_isi, 300, 0, 900, 900, Color(0.98, 0.96, 0.92, 0.0), Color(0.98, 0.96, 0.92, 0.95), Vector2(1, 0))
	NguiSigma.teks(_isi, "POJOK", 290, 240, 400, 100, Color(0.5, 0.33, 0.9), 4, 6)
	NguiSigma.teks(_isi, "NEWBIE", 260, 130, 460, 100, Color(0.5, 0.33, 0.9), 4, 6)
	NguiSigma.sp(_isi, "SG_UI_White", -80, -175, 150, 34, Color(0.25, 0.75, 0.95))
	NguiSigma.teks(_isi, "HERO-ZERO", -80, -175, 140, 18, Color.WHITE, 4, 1)
	for it in [[120, -110, 140, 260, "SG_Icon_avatar_Tanya", "SETELAN TANYA"], [275, -110, 140, 260, "SG_Icon_avatar_Zero", "SETELAN ZERO"],
			[430, -20, 140, 130, "SG_Icon_Emote_Max", "EMOTE-MENANG"], [430, -190, 140, 130, "SG_Icon_Emote_Hello", "EMOTE-HALO"]]:
		_kartu_hadiah(it[0], it[1], it[2], it[3], it[4], "")
		var yb: float = it[1] - it[3] * 0.5 + 14
		NguiSigma.sp(_isi, "SG_UI_White", it[0], yb, it[2], 26, Color(0.25, 0.75, 0.95))
		NguiSigma.teks(_isi, it[5], it[0], yb, it[2] - 6, 14, Color.WHITE, 4, 1)
	NguiSigma.ikon(_isi, "SG_Icon_HUD_VSS", 620, 160, 230, 80, Color(0.8, 0.7, 0.55))
	NguiSigma.sp(_isi, "SG_UI_White", 600, 105, 170, 26, Color(0.25, 0.75, 0.95))
	NguiSigma.teks(_isi, "VSS-CHOCOLATE", 600, 105, 160, 16, Color.WHITE, 4, 1)
	_go_to(func(): pindah_ke(KarakterSigma.new()))



func _tampil_berita(jenis: String) -> void:
	if jenis == "umum":
		NguiSigma.sp(_isi, "SG_UI_White", 100, 60, 900, 420, Color(0.1, 0.09, 0.14, 0.9))
		NguiSigma.teks(_isi, "PENGUMUMAN", 100, 220, 860, 34, KUNING_EV, 4, 3)
		NguiSigma.teks(_isi, "Sigma: Frontline: Fire Control (remake Godot 4)\nMode offline untuk pemakaian pribadi.\nFitur yang bergembok akan dibuka di update berikutnya.", 100, 80, 840, 22, Color.WHITE, 4, 2, true)
		return
	for i in BERITA.size():
		var b: Array = BERITA[i]
		var x := -170.0 + (i % 2) * 520.0
		var y := 230.0 - (i / 2) * 170.0
		NguiSigma.sp(_isi, "SG_UI_White", x, y, 500, 150, Color(0.09, 0.09, 0.1, 0.92))
		NguiSigma.sp(_isi, "SG_UI_White", x + 248, y, 4, 120, KUNING_EV)
		NguiSigma.sp(_isi, "SG_UI_White", x - 160, y, 160, 120, Color(0.2, 0.16, 0.35))
		NguiSigma.ikon(_isi, "SG_UI_Icon_Events", x - 160, y, 70, 66, Color(1, 1, 1, 0.8))
		NguiSigma.teks(_isi, "Versi %s Catatan Update:" % b[0], x - 70, y + 40, 300, 18, Color.WHITE, 3, 2)
		NguiSigma.teks(_isi, b[1], x - 70, y + 14, 300, 18, Color.WHITE, 3, 2)
		NguiSigma.teks(_isi, b[2], x + 236, y - 50, 160, 16, Color(0.85, 0.85, 0.88), 5, 2)
		var isi: String = b[3]
		var judul_b: String = "Versi %s: %s" % [b[0], b[1]]
		NguiSigma.sentuh(_isi, x, y, 500, 150, func(): UISigma.toast(lobi.ui, judul_b + "\n" + isi, 4.0))
