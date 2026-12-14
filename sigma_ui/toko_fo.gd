extends RefCounted
class_name TokoFO
## Jendela EQUIPMENT Fight Out = prefab asli UIHudInGameNewCSShop
## (UICSNewShopFirstItem 126x114, SecondItem 224x114, ThirdItem 224x158, ArmorItem 126x236,
##  kolom kanan EQUIPMENT / ITEM INFO + UIHudNewCSShopTeammateItem 300x116, tombol MINTA / BELI|JUAL).
## Koordinat satuan NGUI (layar 750 tinggi), harga & isi sama dengan video gameplay.

const BARANG := [
	{"nama": "Mini Uzi", "ikon": "SG_Icon_Weapon_Show_UZI", "path": "secondary/UZI", "harga": 500, "jenis": "kedua", "x": -588, "y": 188, "w": 126, "h": 114, "judul": "Pistol", "tipe": "Pistol"},
	{"nama": "Desert Eagle", "ikon": "SG_Icon_Weapon_Show_EAGLE", "path": "secondary/Eagle", "harga": 700, "jenis": "kedua", "x": -588, "y": 67, "w": 126, "h": 114, "judul": "", "tipe": "Pistol"},
	{"nama": "Energy Drink", "ikon": "SG_UI_item_EP_03", "path": "minum", "harga": 200, "jenis": "item", "x": -588, "y": -79, "w": 126, "h": 114, "judul": "ITEM", "maks": 2, "tipe": "Item"},
	{"nama": "Granat", "ikon": "SG_Icon_weapon_Grenade", "path": "granat", "harga": 400, "jenis": "item", "x": -589, "y": -202, "w": 126, "h": 114, "judul": "", "maks": 1, "tipe": "Item"},
	{"nama": "UMP", "ikon": "SG_Icon_Weapon_Show_UMP", "path": "primary/UMP45", "harga": 1400, "jenis": "utama", "x": -391, "y": 188, "w": 224, "h": 114, "judul": "SMG", "tipe": "SMG"},
	{"nama": "MP40", "ikon": "SG_Icon_Weapon_Show_MP40", "path": "primary/MP40", "harga": 1900, "jenis": "utama", "x": -392, "y": 65, "w": 224, "h": 114, "judul": "", "tipe": "SMG"},
	{"nama": "M1014", "ikon": "SG_Icon_Weapon_Show_M1014", "path": "primary/M1014", "harga": 1300, "jenis": "utama", "x": -391, "y": -78, "w": 224, "h": 114, "judul": "Shotgun", "tipe": "Shotgun"},
	{"nama": "M1887", "ikon": "SG_Icon_Weapon_Show_M1887", "path": "primary/M1887", "harga": 1900, "jenis": "utama", "x": -391, "y": -203, "w": 224, "h": 114, "judul": "", "tipe": "Shotgun"},
	{"nama": "M4A1", "ikon": "SG_Icon_Weapon_Show_M4A1", "path": "primary/M4A1", "harga": 1000, "jenis": "utama", "x": -160, "y": 166, "w": 224, "h": 158, "judul": "Rifle", "tipe": "Rifle"},
	{"nama": "AK47", "ikon": "SG_Icon_Weapon_Show_AK", "path": "primary/AK47", "harga": 1600, "jenis": "utama", "x": -160, "y": -4, "w": 224, "h": 158, "judul": "", "tipe": "Rifle"},
	{"nama": "GROZA-X", "ikon": "SG_Icon_Weapon_Show_GROZA", "path": "primary/Groza", "harga": 2200, "jenis": "utama", "x": -160, "y": -181, "w": 224, "h": 158, "judul": "", "tipe": "Rifle"},
	{"nama": "AC80", "ikon": "SG_Icon_Weapon_Show_MINI", "path": "primary/MINI", "harga": 1700, "jenis": "utama", "x": 71, "y": 166, "w": 224, "h": 158, "judul": "Marksman Rifle", "tipe": "Marksman Rifle"},
	{"nama": "AWM", "ikon": "SG_Icon_Weapon_Show_AWM", "path": "primary/AWM", "harga": 3800, "jenis": "utama", "x": 71, "y": -4, "w": 224, "h": 158, "judul": "Sniper", "tipe": "Sniper"},
	{"nama": "M249", "ikon": "SG_Icon_Weapon_Show_M249", "path": "primary/Machinegun", "harga": 2000, "jenis": "utama", "x": 70, "y": -181, "w": 224, "h": 158, "judul": "Machine Gun", "tipe": "Machine Gun"},
	{"nama": "Light Armor", "ikon": "SG_Icon_Equipment_321", "path": "1", "harga": 600, "jenis": "armor", "x": 267, "y": 127, "w": 126, "h": 236, "judul": "Armor", "tipe": "Armor"},
	{"nama": "Heavy Armor", "ikon": "SG_Icon_Equipment_322", "path": "2", "harga": 1000, "jenis": "armor", "x": 266, "y": -131, "w": 126, "h": 236, "judul": "", "tipe": "Armor"},
]
const ABU := Color(0.753, 0.749, 0.749)
const KUNING := Color(1.0, 0.82, 0.275)
const HIJAU := Color(0.204, 0.937, 0.643)
const TEKS_GELAP := Color(0.298, 0.298, 0.361)
const TEKS_TOMBOL := Color(0.196, 0.204, 0.22)

static var _lapis: CanvasLayer
static var _pilih := 0
static var _tab := 0
static var lbl_waktu: Label

static func terbuka() -> bool:
	return is_instance_valid(_lapis)

static func tutup() -> void:
	if is_instance_valid(_lapis):
		_lapis.queue_free()
	_lapis = null

static func buka(fo: FightOut) -> void:
	tutup()
	_lapis = CanvasLayer.new()
	_lapis.layer = 20
	fo.add_child(_lapis)
	var akar := Control.new()
	akar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	akar.mouse_filter = Control.MOUSE_FILTER_STOP
	_lapis.add_child(akar)
	var gelap := ColorRect.new()
	gelap.color = Color(0, 0, 0, 0.8)
	gelap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	gelap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	akar.add_child(gelap)
	var isi := NguiSigma.akar(akar, 0.5, "Isi")
	var segar := func(): pass
	segar = func():
		NguiSigma.kosongkan(isi)
		_gambar(fo, isi, segar)
	_gambar(fo, isi, segar)

static func _punya(fo: FightOut, k: Dictionary) -> bool:
	var b: Dictionary = fo.beli[fo.arena.pemain]
	match k.jenis:
		"armor": return str(b.armor) == k.path
		"utama": return b.utama == k.path
		"kedua": return b.kedua == k.path
	return false

static func _jumlah(fo: FightOut, k: Dictionary) -> int:
	var b: Dictionary = fo.beli[fo.arena.pemain]
	return int(b.get(k.path, 0))

static func _gambar(fo: FightOut, isi: Control, segar: Callable) -> void:
	var p = fo.arena.pemain
	var uang: int = int(fo.uang[p])
	# skor & waktu di atas jendela (midInfo, skala 0.7)
	var mid := NguiSigma.wadah(isi, "Mid")
	NguiSigma.sp(mid, "SG_UI_White", 0, 352, 126, 32, Color(0, 0, 0, 0.6))
	var t: String = fo._lbl_waktu.text if fo._lbl_waktu else "00:00"
	lbl_waktu = NguiSigma.teks(mid, t, 0, 358, 90, 20, Color.WHITE, 4, 2)
	NguiSigma.teks(mid, "Gol: %d" % FightOut.OBJEKTIF, 0, 343, 90, 12, Color.WHITE, 4, 2)
	for s in [-1, 1]:
		NguiSigma.sp(mid, "SG_UI_Score_bg", 76 * s, 350, 63, 39, Color(0.263, 0.773, 0.941) if s < 0 else Color(1, 0.424, 0.424))
		NguiSigma.teks(mid, str(fo.skor[0 if s < 0 else 1]), 76 * s, 350, 40, 24, Color.WHITE, 4, 2)
	# bingkai jendela
	NguiSigma.sp(isi, "SG_BG_Bag", -1.5, -22, 1353, 640)
	NguiSigma.sp(isi, "SG_BG_Bag_Line02", -2, 305, 1354, 44)
	NguiSigma.teks(isi, "EQUIPMENT", 0, 305, 300, 26, TEKS_GELAP, 4)
	NguiSigma.ikon(isi, "SG_UI_Common_Window_Close_Icon", 646, 305, 32, 32, Color(0.95, 0.3, 0.3))
	NguiSigma.sentuh(isi, 646, 305, 60, 50, tutup)
	# barang
	for i in BARANG.size():
		_kartu(fo, isi, i, uang, segar)
	# uang pemain
	NguiSigma.ikon(isi, "SG_UI_icon_shop_Exchange", -632, -295, 30, 30)
	NguiSigma.teks(isi, str(uang), -612, -295, 120, 24, KUNING, 3, 2)
	# tombol MINTA / BELI | JUAL
	var k: Dictionary = BARANG[_pilih]
	var punya := _punya(fo, k)
	NguiSigma.sp(isi, "SG_UI_Btn_01_Big_Normal", 59, -298, 178, 56)
	NguiSigma.teks(isi, "MINTA", 59, -298, 150, 24, TEKS_TOMBOL)
	NguiSigma.sentuh(isi, 59, -298, 178, 56, func(): UISigma.toast(isi, "Permintaan dikirim ke tim: %s" % k.nama))
	var jual: bool = punya and k.jenis != "item" and not (k.jenis == "kedua" and k.path == "secondary/UZI")
	var bisa: bool = jual or (not punya and uang >= int(k.harga) and (k.jenis != "item" or _jumlah(fo, k) < int(k.get("maks", 1))))
	NguiSigma.sp(isi, "SG_UI_Btn_01_Big_Normal" if jual else "SG_UI_Btn_02_Big_Normal", 245, -298, 178, 56, Color.WHITE if bisa else Color(0.5, 0.5, 0.5))
	NguiSigma.teks(isi, "JUAL" if jual else "BELI", 245, -298, 150, 24, TEKS_TOMBOL if bisa else Color(0.61, 0.61, 0.61))
	NguiSigma.sentuh(isi, 245, -298, 178, 56, func():
		if jual:
			_jual(fo, k)
		else:
			_beli(fo, k, isi)
		segar.call())
	# kolom kanan
	for j in 2:
		var on := _tab == j
		NguiSigma.sp(isi, "SG_UI_White", 423 + 150 * j, 257, 150, 24, Color(0.596, 0.612, 0.686) if on else Color(0.271, 0.286, 0.357))
		NguiSigma.teks(isi, ["EQUIPMENT", "ITEM INFO"][j], 423 + 150 * j, 256, 140, 16, Color(0.122, 0.212, 0.29) if on else Color(0.808, 0.839, 0.855))
		var jj := j
		NguiSigma.sentuh(isi, 423 + 150 * j, 257, 150, 30, func():
			_tab = jj
			segar.call())
	if _tab == 0:
		_kolom_tim(fo, isi)
	else:
		_info(k, isi)

static func _kartu(fo: FightOut, isi: Control, i: int, uang: int, segar: Callable) -> void:
	var k: Dictionary = BARANG[i]
	var x: float = k.x
	var y: float = k.y
	var w: float = k.w
	var h: float = k.h
	var punya := _punya(fo, k)
	if str(k.judul) != "":
		var ty := y + h * 0.5 + 11
		NguiSigma.sp(isi, "SG_BG_Bag_Line03", x, ty, w, 22)
		NguiSigma.teks(isi, k.judul, x, ty, w - 8, 15, Color.WHITE, 4, 2)
	NguiSigma.sp(isi, "SG_BG_Bag_03" if punya else "SG_BG_Bag_01", x, y, w, h)
	var tinggi_ikon := 60.0 if k.jenis != "armor" else 90.0
	var lebar_ikon := minf(w - 20, 200.0) if k.jenis in ["utama", "kedua"] else tinggi_ikon
	if k.jenis == "kedua":
		lebar_ikon = 96.0
	NguiSigma.ikon(isi, k.ikon, x, y + (15 if k.jenis == "armor" else (14 if h < 120 else 6)), lebar_ikon, tinggi_ikon)
	var kiri := x - w * 0.5 + 6
	var bawah := y - h * 0.5
	NguiSigma.teks(isi, k.nama, kiri, bawah + (36 if h < 120 else (43 if k.jenis != "armor" else 33)), w - 12, 14, ABU, 3, 2)
	if punya:
		NguiSigma.teks(isi, "Dimiliki", kiri, bawah + 14, w - 12, 15, Color.WHITE, 3, 2)
	else:
		NguiSigma.ikon(isi, "SG_UI_icon_shop_Exchange", kiri + 10, bawah + 15, 19, 19)
		NguiSigma.teks(isi, str(k.harga), kiri + 24, bawah + 15, 80, 15, KUNING if uang >= int(k.harga) else Color(0.85, 0.35, 0.35), 3, 2)
	if k.jenis == "item":
		var n := _jumlah(fo, k)
		NguiSigma.teks(isi, "%d/%d" % [n, int(k.maks)], x + w * 0.5 - 22, y + h * 0.5 - 14, 40, 14, HIJAU if n > 0 else Color.WHITE, 4, 2)
	if not punya and uang < int(k.harga):
		NguiSigma.sp(isi, "SG_BG_Bag_04", x, y, w, h, Color(1, 1, 1, 0.69))
	if i == _pilih:
		NguiSigma.sp(isi, "SG_UI_Button_Checked_01", x, y, w + 18, h + 20)
	NguiSigma.sentuh(isi, x, y, w, h, func():
		_pilih = i
		segar.call())

static func _beli(fo: FightOut, k: Dictionary, isi: Control) -> void:
	var p = fo.arena.pemain
	if not p.hidup:
		return
	if int(fo.uang[p]) < int(k.harga):
		UISigma.toast(isi, "Koin tidak cukup")
		return
	var bl: Dictionary = fo.beli[p]
	match k.jenis:
		"armor":
			bl.armor = int(k.path)
			p.hp_maks = 200 + [0, 50, 100][bl.armor]
			p.hp = mini(p.hp + [0, 50, 100][bl.armor], p.hp_maks)
		"utama":
			bl.utama = k.path
			p.ambil_senjata(k.path)
			fo._isi_cadangan(p, 0)
		"kedua":
			bl.kedua = k.path
			p.ambil_senjata(k.path)
			fo._isi_cadangan(p, 1)
		"item":
			if int(bl.get(k.path, 0)) >= int(k.maks):
				return
			bl[k.path] = int(bl.get(k.path, 0)) + 1
			if k.path == "minum" and p.get("medkit") != null:
				p.medkit += 1
			elif k.path == "granat":
				p.gloo += 1
	fo.uang[p] = int(fo.uang[p]) - int(k.harga)
	UISigma.toast(isi, "Berhasil dibeli!")

static func _jual(fo: FightOut, k: Dictionary) -> void:
	var p = fo.arena.pemain
	var bl: Dictionary = fo.beli[p]
	match k.jenis:
		"armor":
			bl.armor = 0
			p.hp_maks = 200
			p.hp = mini(p.hp, 200)
		"utama":
			bl.utama = ""
			p.senjata_utama = ""
			p._pasang_slot(1, false)
		"kedua":
			bl.kedua = "secondary/UZI"
			p.ambil_senjata("secondary/UZI")
			fo._isi_cadangan(p, 1)
	fo.uang[p] = int(fo.uang[p]) + int(k.harga)

## Kolom EQUIPMENT: UIHudNewCSShopTeammateItem 300x116 per anggota tim (x 498, y 176 - 126*i).
static func _kolom_tim(fo: FightOut, isi: Control) -> void:
	var i := 0
	for a in fo._semua():
		if fo._tim(a) != fo._tim(fo.arena.pemain) or i >= 4:
			continue
		var y := 176.0 - 126.0 * i
		NguiSigma.sp(isi, "SG_BG_Bag_01", 498, y, 300, 116)
		NguiSigma.sp(isi, "SG_UI_hreo_bg01", 391, y + 23, 52, 52)
		NguiSigma.ikon(isi, FightOut.potret(a), 391, y + 23, 44, 44)
		NguiSigma.teks(isi, str(a.nama_tampil), 427, y + 35, 160, 14, ABU, 3, 2)
		NguiSigma.ikon(isi, "SG_UI_icon_shop_Exchange", 436, y + 10, 18, 18)
		NguiSigma.teks(isi, str(fo.uang[a]), 449, y + 9, 90, 14, KUNING, 3, 2)
		NguiSigma.sp(isi, "SG_BG_Bag_Line03", 498, y - 32, 296, 48)
		var bl: Dictionary = fo.beli[a]
		if int(bl.armor) > 0:
			NguiSigma.ikon(isi, "SG_UI_Armor_P1", 388, y - 33, 24, 26)
		var kd := HudPertandinganSigma.ikon_senjata(str(bl.kedua).get_file())
		if kd != "":
			var g := NguiSigma.ikon(isi, kd, 478, y - 33, 40, 28, ABU)
			g.flip_h = true
		if str(bl.utama) != "":
			var ut := HudPertandinganSigma.ikon_senjata(str(bl.utama).get_file())
			if ut != "":
				var g2 := NguiSigma.ikon(isi, ut, 578, y - 33, 85, 30, ABU)
				g2.flip_h = true
		i += 1

## Kolom ITEM INFO (UIHudNewCSShopItemInformationView): nama, tipe, gambar, bar atribut.
static func _info(k: Dictionary, isi: Control) -> void:
	NguiSigma.sp(isi, "SG_BG_Bag_01", 498, -13, 300, 492)
	NguiSigma.teks(isi, k.nama, 388, 204, 200, 20, Color.WHITE, 3, 2)
	NguiSigma.teks(isi, k.tipe, 388, 175, 200, 14, Color(0.737, 0.737, 0.737), 3)
	NguiSigma.ikon(isi, k.ikon, 498, 117, 200 if k.jenis == "utama" else 88, 70)
	if k.jenis in ["utama", "kedua"]:
		var st := _atribut(str(k.path).get_file())
		var nama := ["Damage", "Fire Rate", "Jangkauan", "Akurasi", "Mobilitas", "Magasin"]
		for j in nama.size():
			var yy := 12.0 - 45.0 * j
			NguiSigma.sp(isi, "SG_rank_smallline", 498, yy, 220, 6, Color(0.169, 0.173, 0.22))
			var lebar: float = 220.0 * clampf(float(st[j]) / 100.0, 0.05, 1.0)
			NguiSigma.sp(isi, "SG_rank_smallline", 388 + lebar * 0.5, yy, lebar, 6, Color(0.843, 0.847, 0.867))
			NguiSigma.teks(isi, nama[j], 390, yy + 16, 140, 13, Color(0.737, 0.737, 0.737), 3)
			NguiSigma.teks(isi, str(int(st[j])), 608, yy + 16, 60, 13, Color(0.737, 0.737, 0.737), 5)

static func _atribut(n: String) -> Array:
	var d := {"UZI": [32, 92, 30, 45, 90, 25], "Eagle": [70, 35, 55, 70, 85, 7], "UMP45": [42, 75, 45, 55, 75, 30],
		"MP40": [45, 82, 42, 50, 78, 32], "M1014": [85, 40, 18, 30, 60, 6], "M1887": [95, 25, 15, 28, 58, 2],
		"M4A1": [52, 70, 70, 72, 62, 30], "AK47": [62, 62, 72, 58, 58, 30], "Groza": [58, 72, 70, 65, 55, 30],
		"MINI": [78, 40, 85, 82, 50, 15], "AWM": [100, 12, 100, 95, 35, 5], "Machinegun": [55, 80, 75, 45, 30, 100]}
	return d.get(n, [50, 50, 50, 50, 50, 30])
