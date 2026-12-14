extends HalamanSigma
class_name VaultSigma





const TANPA := {"Hair": ["Tshirt", "Lemon", "Musicmale"], "Top": ["Hotline", "Cyber", "Thief", "Walker", "Tanya", "Saturn", "MiniSkirt"],
	"Bottom": ["Hotline", "Tanya", "Saturn"], "Shoe": ["Hotline", "Tanya", "Saturn"]}
## Kategori FESYEN seperti Vault Free Fire / prefab asli UINewVault: set, rambut, atasan, bawahan, sepatu terpisah.
const BAGIAN := [["Set", "SG_UI_Vault_Icon_CharacterBoundle", "Set"], ["Hair", "SG_UI_Vault_Icon_Face", "Rambut"],
	["Top", "SG_UI_Vault_Icon_Jacket", "Atasan"], ["Bottom", "SG_UI_Vault_Icon_Bottoms", "Bawahan"], ["Shoe", "SG_UI_Vault_Icon_Shoe", "Sepatu"]]
const TAB := ["FESYEN", "EMOTE", "KOLEKSI", "PROFIL", "KENDARAAN"]
const KOLEKSI := [
	["SG_UI_Vault_Icon_Bag", "SG_Icon_equipment_Back_E_03", "Tas Standar", "Menyimpan barang rampasan saat bertanding. Kapasitas tergantung levelnya (maks. Lv. 3).", "tas"],
	["SG_UI_Vault_Icon_Deadbox", "SG_Deadloot", "Kotak Loot Standar", "Muncul saat lawan tereliminasi dan berisi barang rampasannya.", "model/KotakLoot.glb"],
	["SG_UI_Vault_Icon_Parachute", "SG_Icon_Avatar_Parachute_D", "Parasut Standar", "Dipakai saat terjun payung.", "model/Parasut.glb"],
	["SG_UI_Vault_Icon_Skateboard", "SG_Icon_Avatar_Surfboard_Default", "Papan Standar", "Dipakai saat terjun dan selama pertandingan.", "model/Papan.glb"],
]
const AVATAR := [
	["SG_Icon_Avatar_003", "Shark Rider", "Seganas hiu!"],
	["SG_Icon_Avatar_004", "Red Ninja", "Bayangan merah yang tak terlihat."],
	["SG_Icon_Avatar_002", "Dizzy Fox", "Pusing tapi tetap menang."],
	["SG_Icon_Avatar_001", "Ein", "Siap bertarung kapan saja."],
	["SG_Icon_Avatar_Normal", "Gamer", "Avatar standar pemain Sigma."],
]
const BANNER := [
	["SG_Icon_Callsign_Gold_003", "Callsign Emas 03", "Title callsign emas. Tampil di kartu profil dan gelembung chat."],
	["SG_Icon_Callsign_Gold_002", "Callsign Emas 02", "Title callsign emas. Tampil di kartu profil dan gelembung chat."],
	["SG_Icon_Callsign_Gold_001", "Callsign Emas 01", "Title callsign emas. Tampil di kartu profil dan gelembung chat."],
	["SG_Icon_Callsign_Purple_006", "Callsign Ungu 06", "Title callsign ungu. Tampil di kartu profil dan gelembung chat."],
	["SG_Icon_Callsign_Purple_005", "Callsign Ungu 05", "Title callsign ungu. Tampil di kartu profil dan gelembung chat."],
	["SG_Icon_Callsign_Purple_004", "Callsign Ungu 04", "Title callsign ungu. Tampil di kartu profil dan gelembung chat."],
	["SG_Icon_Callsign_Purple_003", "Callsign Ungu 03", "Title callsign ungu. Tampil di kartu profil dan gelembung chat."],
	["SG_Icon_Callsign_Purple_002", "Callsign Ungu 02", "Title callsign ungu. Tampil di kartu profil dan gelembung chat."],
	["SG_Icon_Callsign_Purple_001", "Callsign Ungu 01", "Title callsign ungu. Tampil di kartu profil dan gelembung chat."],
	["SG_Icon_Callsign_Blue_012", "Callsign Biru 12", "Title callsign biru. Tampil di kartu profil dan gelembung chat."],
	["SG_Icon_Callsign_Blue_011", "Callsign Biru 11", "Title callsign biru. Tampil di kartu profil dan gelembung chat."],
	["SG_Icon_Callsign_Blue_010", "Callsign Biru 10", "Title callsign biru. Tampil di kartu profil dan gelembung chat."],
	["SG_Icon_Callsign_Blue_009", "Callsign Biru 09", "Title callsign biru. Tampil di kartu profil dan gelembung chat."],
	["SG_Icon_Callsign_Blue_008", "Callsign Biru 08", "Title callsign biru. Tampil di kartu profil dan gelembung chat."],
	["SG_Icon_Callsign_Blue_007", "Callsign Biru 07", "Title callsign biru. Tampil di kartu profil dan gelembung chat."],
	["SG_Icon_Callsign_Blue_006", "Callsign Biru 06", "Title callsign biru. Tampil di kartu profil dan gelembung chat."],
	["SG_Icon_Callsign_Blue_005", "Callsign Biru 05", "Title callsign biru. Tampil di kartu profil dan gelembung chat."],
	["SG_Icon_Callsign_Blue_004", "Callsign Biru 04", "Title callsign biru. Tampil di kartu profil dan gelembung chat."],
	["SG_Icon_Callsign_Blue_003", "Callsign Biru 03", "Title callsign biru. Tampil di kartu profil dan gelembung chat."],
	["SG_Icon_Callsign_Blue_002", "Callsign Biru 02", "Title callsign biru. Tampil di kartu profil dan gelembung chat."],
	["SG_Icon_Callsign_Blue_001", "Callsign Biru 01", "Title callsign biru. Tampil di kartu profil dan gelembung chat."],
	["SG_Icon_Callsign_Basebg_008", "Force of Water", "Salah satu dari empat elemen alam semesta."],
	["SG_Icon_Callsign_Basebg_007", "Beast of the Galaxy", "Penguasa langit berbintang."],
	["SG_Icon_Callsign_Basebg_006", "Wisdom crystallization", "Kebijaksanaan yang membatu menjadi kristal."],
	["SG_Icon_Callsign_Basebg_005", "The doctor of the Plague", "Penyembuh di tengah wabah."],
	["SG_Icon_Callsign_Basebg_004", "Desert View", "Panas gurun di ujung mata."],
	["SG_Icon_Callsign_Basebg_003", "The Undisclosed", "Rahasia yang belum terungkap."],
	["SG_Icon_Callsign_Basebg_002", "Carnival is Here!", "Pesta warna-warni dimulai!"],
	["SG_Icon_Callsign_Basebg_001", "Purple Explosion", "Ledakan ungu penuh gaya."],
	["SG_Icon_Callsign_Basebg_Default", "Standar", "Banner standar."],
]
const KENDARAAN := [
	["Roadster", "SG_Icon_Car_Roadster", "SG_Icon_slot_Roadster_Default", "Mobil Sport Standar", "Mobil 2 kursi yang sangat cepat."],
	["Motobike", "SG_Icon_Car_Motobike", "SG_Icon_slot_Motobike_Default", "Motor Standar", "Lincah menembus jalan sempit."],
	["Jeep", "SG_Icon_slot_Jeep_Default", "SG_Icon_slot_Jeep_Default", "Jip Standar", "Tangguh di segala medan."],
	["SUV", "SG_Icon_slot_SUV_Default", "SG_Icon_slot_SUV_Default", "Pikap Standar", "Muat banyak, tetap cepat."],
	["Amphibian", "SG_Icon_slot_Amphibian_Default", "SG_Icon_slot_Amphibian_Default", "Amfibi Standar", "Bisa melaju di darat dan air."],
	["MonsterTruck", "SG_Icon_slot_MonsterTruck_Default", "SG_Icon_slot_MonsterTruck_Default", "Truk Monster Standar", "Roda raksasa, lindas semua rintangan."],
	["Tutu", "SG_Icon_Car_TUTU", "SG_Icon_slot_TuTu_Default", "Tutu Standar", "Kendaraan roda tiga yang ikonik."],
]

## ikon kategori kendaraan (SG_UI_Vault_Icon_*) bila ada
const IKON_KENDARAAN := {"Roadster": "SG_UI_Vault_Icon_Roadster", "Motobike": "SG_UI_Vault_Icon_Motorcycle", "SUV": "SG_UI_Vault_Icon_SUV", "MonsterTruck": "SG_UI_Vault_Icon_MonsterTruck"}
const TEKS_TAB := Color(0.173, 0.165, 0.165)
const NAVY_TAB := Color(0.098, 0.098, 0.192)

var _tab := 0
var _kat := 0
var _pilih := -1
var _kiri: Control
var _kanan: Control
var _menu: Control
var _kategori: Control
var _klip: Control
var _isi: Control
var _bawah: Control
var _info_akar: Control
var _lv := 3
var _geser := 0.0
var _tekan := Vector2.INF
var _aksi_tombol := Callable()

func _init() -> void:
	judul = "BRANKAS"

## Tata letak = prefab asli UINewVault (gaya Vault Free Fire):
## kolom tab utama kiri (UIStandardTabItemNewVault 146x60), panel koleksi SG_UI_Frame_Bg_Fashion 516x658 dengan
## kolom kategori SG_UI_Frame_Bg_FashionTab 83x570 (UINewVaultSecondTabItem 78x78), kartu barang 138x172
## (UINewVaultCommonItem), karakter di kanan, tombol PAKAI di kanan bawah.
func _ready() -> void:
	super._ready()
	lobi.panggung.set_latar("lobi")
	buat_atas("SG_UI_Icon_Gopos_Character", func(): pindah_ke(KarakterSigma.new()))
	_kiri = NguiSigma.akar(self, 0.0, "Kiri")
	_kanan = NguiSigma.akar(self, 1.0, "Kanan")
	NguiSigma.sp(_kiri, "SG_UI_White", 86, -16, 150, 570, Color(NAVY_TAB, 0.83))
	_menu = NguiSigma.wadah(_kiri, "Menu")
	NguiSigma.sp(_kiri, "SG_UI_Frame_Bg_Fashion", 423, -29, 516, 658)
	NguiSigma.sp(_kiri, "SG_UI_Frame_Bg_FashionTab", 210, -20, 83, 570)
	_kategori = NguiSigma.wadah(_kiri, "Kategori")
	_klip = Control.new()
	_klip.clip_contents = true
	_klip.mouse_filter = Control.MOUSE_FILTER_STOP
	_klip.size = Vector2(426, 640)
	_klip.position = NguiSigma.pos(4, 465, -29, 426, 640)
	_kiri.add_child(_klip)
	_klip.gui_input.connect(_seret)
	_isi = Control.new()
	_isi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_isi.position = Vector2(213, 0)
	_klip.add_child(_isi)
	_bawah = NguiSigma.wadah(_kanan, "Bawah")
	_info_akar = Control.new()
	_info_akar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	jangkar(_info_akar, 1, 1, -250, -135)
	_info_akar.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	lobi.panggung.geser_layar = 0.2
	tampil_tab(0)

func tutup() -> void:
	super.tutup()

func _gambar_menu() -> void:
	NguiSigma.kosongkan(_menu)
	for i in TAB.size():
		var y := 245.0 - 72.0 * i
		var on := i == _tab
		if on:
			NguiSigma.sp(_menu, "SG_UI_Common_Tab_Selected_Big", 84, y, 146, 76)
		else:
			NguiSigma.sp(_menu, "SG_UI_White", 84, y, 146, 66, NAVY_TAB)
		NguiSigma.teks(_menu, TAB[i], 84, y, 142, 19, TEKS_TAB if on else Color(0.82, 0.82, 0.82), 4, 0 if on else 2)
		var t := i
		NguiSigma.sentuh(_menu, 84, y, 146, 66, func():
			UISigma.suara("SFX_UI_Common_Tab")
			tampil_tab(t))

func tampil_tab(i: int) -> void:
	_tab = i
	_gambar_menu()
	tampil_kategori(0)

func _daftar_kategori() -> Array:
	match _tab:
		0: return BAGIAN.map(func(b): return [b[1], _jumlah_bagian(b[0])])
		1: return [["SG_UI_Vault_Icon_Emote", PanggungLobi.EMOTE.size()]]
		2: return KOLEKSI.map(func(k): return [k[0], 1])
		3: return [["SG_UI_Vault_icon_Face", AVATAR.size()], ["SG_UI_Vault_Icon_Callsign", BANNER.size()]]
	return KENDARAAN.map(func(k): return [IKON_KENDARAAN.get(k[0], k[1]), 1])

func _jumlah_bagian(b: String) -> int:
	return _isi_set().size() if b == "Set" else _isi_bagian(b).size()

func _gambar_kategori() -> void:
	NguiSigma.kosongkan(_kategori)
	var kat := _daftar_kategori()
	for j in kat.size():
		var y := 230.0 - 82.0 * j
		if j == _kat:
			NguiSigma.sp(_kategori, "SG_UI_Common_Tab2_Selected", 210, y, 65, 65)
		NguiSigma.ikon(_kategori, kat[j][0], 210, y, 46, 46, TEKS_TAB if j == _kat else Color.WHITE)
		NguiSigma.teks(_kategori, str(kat[j][1]), 232, y - 22, 30, 13, Color.WHITE, 5, 2)
		var jj := j
		NguiSigma.sentuh(_kategori, 210, y, 78, 78, func(): tampil_kategori(jj))

func tampil_kategori(k: int) -> void:
	_kat = k
	_pilih = -1
	_geser = 0.0
	_gambar_kategori()
	var lp: PanggungLobi = lobi.panggung
	lp.sembunyi_objek()
	match _tab:
		0: _isi_fashion()
		1: _isi_emote()
		2: _isi_koleksi()
		3: _isi_profil()
		4: _isi_kendaraan()

func _bersih() -> void:
	NguiSigma.kosongkan(_isi)
	_isi.position.y = -_geser
	for c in _info_akar.get_children():
		c.queue_free()
	NguiSigma.kosongkan(_bawah)

## Kartu barang 138x172 (UINewVaultCommonItem) di kolom ke-(i%3), baris i/3.
func _kartu(i: int, ikon: String, dipakai: bool, dipilih: bool, milik := true, aksi := Callable(), kualitas := 3, lebar_ikon := 112.0) -> void:
	var x := -138.0 + 138.0 * (i % 3)
	var y := -92.0 - 176.0 * (i / 3)
	NguiSigma.sp(_isi, "SG_UI_QualitySlotBg_0%d" % kualitas, x, y, 132, 168)
	NguiSigma.ikon(_isi, ikon, x, y + 8, lebar_ikon, 112)
	if not milik:
		NguiSigma.sp(_isi, "SG_UI_White", x, y, 132, 168, Color(0, 0, 0, 0.5))
		NguiSigma.ikon(_isi, "SG_UI_Icon_Lock", x - 54, y - 72, 20, 24)
	elif dipakai:
		NguiSigma.ikon(_isi, "SG_UI_Icon_Check", x + 52, y - 70, 24, 24)
	else:
		NguiSigma.teks(_isi, "DIMILIKI", x - 62, y - 72, 106, 13, Color(0.729, 0.729, 0.729), 3, 2)
	if dipilih:
		NguiSigma.sp(_isi, "SG_UI_Button_Checked_01", x, y, 146, 182)
	if aksi.is_valid():
		NguiSigma.sentuh(_isi, x, y, 136, 172, aksi)

func _tombol(teks: String, aksi: Callable, aktif := true) -> void:
	NguiSigma.kosongkan(_bawah)
	NguiSigma.sp(_bawah, "SG_UI_Btn_02_Big_Normal" if aktif else "SG_UI_Btn_01_Big_Normal", -150, -320, 178, 56, Color.WHITE if aktif else Color(0.6, 0.6, 0.6))
	NguiSigma.teks(_bawah, teks, -150, -320, 150, 22, TEKS_TAB)
	if aktif:
		NguiSigma.sentuh(_bawah, -150, -320, 182, 60, aksi)

func _seret(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		_tekan = e.position if e.pressed else Vector2.INF
	elif e is InputEventMouseMotion and _tekan != Vector2.INF and (e.button_mask & MOUSE_BUTTON_MASK_LEFT):
		var baris := ceili(_jumlah_isi() / 3.0)
		var maks := maxf(0.0, baris * 176.0 + 20.0 - 640.0)
		_geser = clampf(_geser - e.relative.y / NguiSigma.K, 0.0, maks)
		_isi.position.y = -_geser

func _jumlah_isi() -> int:
	var n := 0
	for c in _isi.get_children():
		if c is Button:
			n += 1
	return n

func _info(ikon: String, nama: String, ket: String) -> void:
	for c in _info_akar.get_children():
		c.queue_free()
	_info_akar.add_child(kartu_info(ikon, nama, ket))

func _isi_bagian(bagian: String) -> Array:
	var g: String = SesiSigma.d.gender
	var out := []
	for o in SesiSigma.SET_PAKAIAN[g]:
		if o in TANPA.get(bagian, []):
			continue
		if ResourceLoader.exists("res://sigma_karakter/%s/outfits/%s_Outfit_%s.glb" % [g.to_lower(), g, o]):
			out.append([g, o])
	return out

func _isi_set() -> Array:
	var g: String = SesiSigma.d.gender
	var out := []
	for o in SesiSigma.SET_PAKAIAN[g]:
		if ResourceLoader.exists("res://sigma_karakter/%s/outfits/%s_Outfit_%s.glb" % [g.to_lower(), g, o]):
			out.append([g, o])
	return out

func _data(g: String, o: String) -> Array:
	var t := SesiSigma.set_pakaian(g, o)
	return [t[2], t[3], t[4], t[0], t[5], "SG_Icon_avatar_basichair" if o == "Base" else t[1]]

func _milik(outfit: String) -> bool:
	return outfit == "Base" or SesiSigma.d.milik.has(outfit)

func _isi_fashion() -> void:
	_bersih()
	var d := SesiSigma.d
	var bagian: String = BAGIAN[_kat][0]
	var pk := SesiSigma.pakaian()
	var daftar := _isi_set() if bagian == "Set" else _isi_bagian(bagian)
	var dipakai_o: String = str(d.outfit if d.outfit != "" else "Base") if bagian == "Set" else str(pk.get(bagian, ""))
	var tampil := _pilih if _pilih >= 0 and _pilih < daftar.size() else maxi(0, daftar.map(func(x): return x[1]).find(dipakai_o))
	var pratinjau := pk.duplicate()
	for i in daftar.size():
		var o: String = daftar[i][1]
		var data: Array = _data(daftar[i][0], o)
		var ikon: String = str(SesiSigma.set_pakaian(daftar[i][0], o)[1]) if bagian == "Set" else str(data[{"Hair": 5, "Top": 0, "Bottom": 1, "Shoe": 2}[bagian]])
		var idx := i
		_kartu(i, ikon, o == dipakai_o, i == tampil, _milik(o), func():
			_pilih = idx
			_isi_fashion(), 4 if int(SesiSigma.HARGA_OUTFIT.get(o, 0)) >= 2500 else 3)
	if daftar.is_empty():
		return
	var o2: String = daftar[tampil][1]
	var data2: Array = _data(d.gender, o2)
	if bagian == "Set":
		lobi.panggung.tampil(d.gender, o2 if o2 != "Base" else "", {})
	else:
		pratinjau[bagian] = o2
		if bagian == "Hair":
			pratinjau["Head"] = o2
		lobi.panggung.tampil(d.gender, d.outfit, pratinjau)
	_info("", "%s (%s)" % [data2[3], BAGIAN[_kat][2]], data2[4])
	if not _milik(o2):
		_tombol("BELI", func(): lobi.jendela._beli(o2, func(): _isi_fashion()))
	elif o2 == dipakai_o:
		_tombol("DIPAKAI", Callable(), false)
	else:
		_tombol("PAKAI", func():
			if bagian == "Set":
				d.outfit = "" if o2 == "Base" else o2
				if d.get("pakaian") is Dictionary:
					d.pakaian.erase(d.gender)
			else:
				SesiSigma.pakai_bagian(d.gender, bagian, o2)
				if bagian == "Hair":
					SesiSigma.pakai_bagian(d.gender, "Head", o2)
			UISigma.suara("SFX_UI_Common_Enter")
			SesiSigma.simpan()
			_isi_fashion())

func _isi_emote() -> void:
	_bersih()
	var d := SesiSigma.d
	var milik: Array = d.get("emote_milik", [])
	var dipakai: String = str(d.get("emote_pakai", "halo"))
	var daftar: Array = PanggungLobi.EMOTE
	var tampil := _pilih if _pilih >= 0 else maxi(0, daftar.map(func(e): return e[0]).find(dipakai))
	for i in daftar.size():
		var e: Array = daftar[i]
		var idx := i
		_kartu(i, e[1], e[0] == dipakai, i == tampil, i == 0 or milik.has(e[0]), func():
			_pilih = idx
			_isi_emote(), 3, 100.0)
	var e2: Array = daftar[tampil]
	lobi.panggung.tampil(d.gender, d.outfit, SesiSigma.pakaian())
	lobi.panggung.emote(e2[0])
	_info("", e2[2], "Emote. Pakai dengan mengetuk karakter di lobi.")
	if not (tampil == 0 or milik.has(e2[0])):
		_tombol("BELI", func():
			tutup()
			lobi.jendela.toko())
	elif e2[0] == dipakai:
		_tombol("DIPAKAI", Callable(), false)
	else:
		_tombol("PAKAI", func():
			d.emote_pakai = e2[0]
			SesiSigma.simpan()
			_isi_emote())

func _isi_koleksi() -> void:
	_bersih()
	var k: Array = KOLEKSI[_kat]
	_kartu(0, k[1], true, true)
	_tombol("DIPAKAI", Callable(), false)
	var lp: PanggungLobi = lobi.panggung
	if k[4] == "tas":
		_lv = int(SesiSigma.d.get("tas_lv", 3))
		lp.tampil_objek(UISigma.dir() + "model/Bag_%d.glb" % _lv, 0.42, 0.3)

		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 0)
		h.position = Vector2(0, -32)
		for lv in [1, 2, 3]:
			var t := Button.new()
			t.text = "LV.%d" % lv
			t.custom_minimum_size = Vector2(52, 28)
			t.add_theme_font_size_override("font_size", 15)
			gaya(t, "SG_UI_White3", UISigma.HIJAU if lv == _lv else Color(0.12, 0.14, 0.28), Vector4(4, 0, 4, 0))
			t.add_theme_color_override("font_color", Color(0.05, 0.2, 0.05) if lv == _lv else Color.WHITE)
			t.add_theme_constant_override("outline_size", 0)
			var n: int = lv
			t.pressed.connect(func():
				SesiSigma.d.tas_lv = n
				SesiSigma.simpan()
				_isi_koleksi())
			h.add_child(t)
		_info("", k[2], k[3])
		_info_akar.add_child(h)
	else:
		lp.tampil_objek(UISigma.dir() + k[4], {"Papan": 0.5, "Parasut": 0.75}.get(k[4].get_file().get_basename(), 0.4), 0.3)
		_info("", k[2], k[3])



func _isi_profil() -> void:
	_bersih()
	var d := SesiSigma.d
	var data: Array = AVATAR if _kat == 0 else BANNER
	var kunci := "avatar" if _kat == 0 else "banner"
	var dipakai_nama: String = SesiSigma.avatar() if _kat == 0 else str(d.get("banner", "SG_Icon_Callsign_Basebg_Default"))
	var pilih := _pilih if _pilih >= 0 and _pilih < data.size() else data.map(func(x): return x[0]).find(dipakai_nama)
	for i in data.size():
		var it: Array = data[i]
		var idx := i
		_kartu(i, it[0], it[0] == dipakai_nama, i == pilih, true, func():
			_pilih = idx
			d[kunci] = it[0]
			SesiSigma.simpan()
			_isi_profil(), 3, 100.0 if _kat == 0 else 124.0)
	_tombol("DIPAKAI", Callable(), false)

	var kartu := Control.new()
	kartu.custom_minimum_size = Vector2(220, 60)
	kartu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kartu.scale = Vector2(1.2, 1.2)
	kartu.position = Vector2(-40, -150)
	di(kartu, UISigma.gambar(SesiSigma.banner(), Vector2(200, 44)), Vector2(0, 0), Vector2(200, 44))
	di(kartu, UISigma.gambar(SesiSigma.avatar(), Vector2(40, 40)), Vector2(2, 2), Vector2(40, 40))
	UISigma.pasang_v(di(kartu, UISigma.label(d.nama, 14), Vector2(48, 2)) as Label)
	di(kartu, UISigma.label("Lv. %d" % int(d.level), 12), Vector2(160, 24))
	var bar := UISigma.bar(196, 6, Color(0.3, 0.8, 1.0))
	bar.max_value = SesiSigma.exp_level()
	bar.value = int(d.exp)
	di(kartu, bar, Vector2(2, 46), Vector2(196, 6))
	var it2: Array = data[maxi(pilih, 0)]
	_info("", it2[1], it2[2])
	_info_akar.add_child(kartu)
	lobi.panggung.tampil_objek("", 0.1)



func _isi_kendaraan() -> void:
	_bersih()
	var k: Array = KENDARAAN[_kat]
	_kartu(0, k[2], true, true, true, Callable(), 3, 124.0)
	_tombol("DIPAKAI", Callable(), false)
	lobi.panggung.tampil_objek(UISigma.dir() + "model/%s.glb" % k[0], 0.72, 0.05)
	_info("", k[3], k[4])
	var zoom := UISigma.tombol_gambar("SG_UI_Icon_zoomin", Vector2(36, 36))
	zoom.position = Vector2(330, -60)
	zoom.pressed.connect(func(): lobi.panggung.putar(60.0))
	_info_akar.add_child(zoom)
