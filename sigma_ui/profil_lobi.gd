extends Control
class_name ProfilLobi
## Halaman PROFIL = prefab asli UIProfile (+ UIProfileFightDataItem, UIProfileCredit, UIHistoryCSRecordItem),
## posisi dicocokkan dengan video acuan. Koordinat memakai satuan NGUI (layar 750 tinggi, y ke atas).
## Menu kiri seperti versi Indonesia di video: GALERI / RINGKASAN / RIWAYAT (FIGHT OUT, TDM) / SKOR RESPEK.

const GAYA_TEMPUR := ["Sharpshooter", "Wrestler", "Dominator", "Ninja", "Guerrilla", "Best Pal", "Peacemaker", "Uncrowned"]
const GAYA_SOSIAL := ["Trendsetter", "Socialite", "Newbie", "Veteran", "Just for Fun", "Play to Win", "Chatterbox", "Silent G.O.A.T."]
const NAMA_RANK := ["Bronze I", "Bronze II", "Bronze III", "Silver I", "Silver II", "Silver III",
	"Gold I", "Gold II", "Gold III", "Gold IV", "Platinum I", "Platinum II", "Platinum III", "Platinum IV",
	"Diamond I", "Diamond II", "Diamond III", "Diamond IV", "Heroic", "Grandmaster"]
const AKTIF := [["SG_UI_Active_Morning", "Pagi"], ["SG_UI_Active_Noon", "Siang"], ["SG_UI_Active_Night", "Malam"], ["SG_UI_Active_Unlimited", "Fleksibel"]]
const ONLINE := [["SG_UI_Online_Workday", "Hari kerja"], ["SG_UI_Online_Playday", "Akhir pekan"], ["SG_UI_Online_Unlimited", "Fleksibel"]]
const TAB := ["GALERI", "RINGKASAN", "RIWAYAT", "SKOR RESPEK"]
const SUB := ["FIGHT OUT", "TDM"]
const SUB_MODE := ["fo", "tdm"]
const NAVY := Color(0.07, 0.09, 0.2, 0.92)
const TEKS_GELAP := Color(0.241, 0.241, 0.3)
const TEKS_PUDAR := Color(0.659, 0.663, 0.71)
const HIJAU_ANGKA := Color(0.259, 0.863, 0.524)

var lobi
var _tab := 0
var _sub := 0
var _buka := -1
var _kiri: Control
var _tengah: Control
var _kanan: Control
var _menu: Control
var _isi: Control
var _isi_kanan: Control
var _latar: CanvasLayer
var _layar_penuh: Control

static func buka(l) -> ProfilLobi:
	var p := ProfilLobi.new()
	p.lobi = l
	l.ui.add_child(p)
	return p

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var d := SesiSigma.d
	if str(d.get("uid", "")) == "":
		d.uid = str(randi_range(10000000, 99999999))
		SesiSigma.simpan()
	for c in lobi.ui.get_children():
		if c != self:
			c.set_meta("lobi_vis", c.visible)
			c.visible = false
	# latar ruang profil (dinding biru "SIGMA" + podium) di belakang model 3D
	_latar = CanvasLayer.new()
	_latar.layer = -2
	add_child(_latar)
	_latar.add_child(UISigma.latar(UISigma.dir() + "bg/SG_Profile_BG.jpg"))
	lobi.panggung.set_latar("profil")
	lobi.panggung.geser_layar = -0.13
	_kiri = NguiSigma.akar(self, 0.0, "Kiri")
	_tengah = NguiSigma.akar(self, 0.5, "Tengah")
	_kanan = NguiSigma.akar(self, 1.0, "Kanan")
	_menu = NguiSigma.wadah(_kiri, "Menu")
	_isi = NguiSigma.wadah(_tengah, "Isi")
	_isi_kanan = NguiSigma.wadah(_kanan, "IsiKanan")
	_buat_atas()
	_tampil_tab(0)
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.15)

func tutup() -> void:
	for c in lobi.ui.get_children():
		if c != self and c.has_meta("lobi_vis"):
			c.visible = c.get_meta("lobi_vis")
	var p = lobi.panggung
	p.set_latar("lobi")
	p.geser_layar = 0.0
	if p.model:
		p.model.visible = true
	lobi.segarkan()
	queue_free()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_inside_tree():
		if is_instance_valid(_layar_penuh):
			_tutup_layar_penuh.call_deferred()
		else:
			tutup.call_deferred()



## Menu kiri (video: 200x68, jarak 76; aktif = SG_UI_Btn_Tap01, lain = SG_UI_Common_Tab_Normal gelap).
func _susun_menu() -> void:
	NguiSigma.kosongkan(_menu)
	var y := 227.0
	for i in TAB.size():
		var aktif := i == _tab
		NguiSigma.sp(_menu, "SG_UI_Btn_Tap01" if aktif else "SG_UI_White", 112, y, 200, 68, Color.WHITE if aktif else NAVY)
		if aktif:
			NguiSigma.sp(_menu, "SG_UI_White", 208, y, 8, 68, Color(0.85, 0.95, 0.3))
		NguiSigma.teks(_menu, TAB[i], 30, y, 160, 25 if TAB[i].length() < 12 else 22, Color(0.1, 0.14, 0.28) if aktif else Color.WHITE, 3, 0 if aktif else 2, true)
		if i == 1 or i == 2:
			var pn := NguiSigma.ikon(_menu, "SG_Icon_Arrow_New02", 190, y, 20, 13, Color(0.1, 0.14, 0.28) if aktif else Color.WHITE)
			pn.pivot_offset = pn.size * 0.5
			pn.rotation = PI if _buka == i else 0.0
		if i == 3 and _bisa_ambil_mingguan():
			NguiSigma.ikon(_menu, "SG_icon_Tips", 207, y + 30, 14, 14)
		var t := i
		NguiSigma.sentuh(_menu, 112, y, 200, 70, func(): _klik_tab(t))
		y -= 76.0
		if _buka == i:
			for j in SUB.size():
				var on := _tab == i and _sub == j
				if on:
					NguiSigma.gradien(_menu, 118, y + 12, 188, 34, Color(0.22, 0.62, 0.72), Color(0.2, 0.42, 0.62), Vector2(1, 0))
				else:
					NguiSigma.sp(_menu, "SG_UI_White", 118, y + 12, 188, 34, Color(0.1, 0.13, 0.27, 0.92))
				NguiSigma.teks(_menu, SUB[j], 34, y + 12, 170, 15, Color.WHITE, 3, 2)
				var jj := j
				NguiSigma.sentuh(_menu, 118, y + 12, 188, 36, func():
					_sub = jj
					_tampil_tab(t))
				y -= 40.0
			y -= 6.0

func _klik_tab(i: int) -> void:
	if i == 1 or i == 2:
		if _buka == i and _tab == i:
			_buka = -1
		else:
			_buka = i
			if _tab != i:
				_sub = 0
	else:
		_buka = -1
	_tampil_tab(i)

func _tampil_tab(i: int) -> void:
	_tab = i
	_susun_menu()
	NguiSigma.kosongkan(_isi)
	NguiSigma.kosongkan(_isi_kanan)
	var p = lobi.panggung
	if p.model:
		p.model.visible = i == 0
	match i:
		0: _galeri()
		1: _pratinjau()
		2: _riwayat()
		3: _kehormatan()
		4: _redeem()

func _medali_fo() -> String:
	var n := medali_besar(int(SesiSigma.d.level), true)
	return n if UISigma.ada(n) else "SG_Icon_CSRank_Medal_1_1"


static func medali_besar(level: int, fo: bool) -> String:
	var urut := []
	for t in [[1, 3], [2, 3], [3, 4], [4, 4], [5, 4]]:
		for i in t[1]:
			urut.append("%d_%d" % [t[0], i + 1])
	urut.append("6")
	var i := clampi((level - 1) / 2, 0, NAMA_RANK.size() - 1)
	if i >= urut.size():
		return "SG_Icon_Rank_Medal_Grandmaster_1_" + ("CS" if fo else "BR")
	return ("SG_Icon_CSRank_Medal_" if fo else "SG_Icon_Rank_Medal_") + urut[i]

func _medali(level: int, fo: bool, ukuran: Vector2) -> Control:
	var n := medali_besar(level, fo)
	return UISigma.gambar(n if UISigma.ada(n) else lobi.medali(level), ukuran)

func _jangkar(c: Control, ax: float, ay: float, gx: float, gy: float) -> Control:
	if c.get_parent() == null:
		add_child(c)
	c.anchor_left = ax
	c.anchor_right = ax
	c.anchor_top = ay
	c.anchor_bottom = ay
	c.offset_left = gx
	c.offset_right = gx
	c.offset_top = gy
	c.offset_bottom = gy
	c.grow_horizontal = Control.GROW_DIRECTION_BEGIN if ax > 0.9 else (Control.GROW_DIRECTION_BOTH if ax > 0.1 else Control.GROW_DIRECTION_END)
	c.grow_vertical = Control.GROW_DIRECTION_BEGIN if ay > 0.9 else (Control.GROW_DIRECTION_BOTH if ay > 0.1 else Control.GROW_DIRECTION_END)
	return c

func _gaya(b: Button, sprite: String, warna: Color) -> void:
	var g := UISigma.kotak(sprite, warna, Vector4(16, 4, 12, 4))
	for st in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(st, g)

func _di(induk: Control, c: Control, pos: Vector2, ukuran := Vector2.ZERO) -> Control:
	induk.add_child(c)
	c.position = pos
	if ukuran != Vector2.ZERO:
		c.size = ukuran
	return c

func _kotak(warna: Color, ukuran: Vector2, sprite := "SG_UI_White3") -> Panel:
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", UISigma.kotak(sprite, warna, Vector4.ZERO))
	p.custom_minimum_size = ukuran
	p.size = ukuran
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p




func _buat_atas() -> void:
	var d := SesiSigma.d

	var a := Control.new()
	a.custom_minimum_size = Vector2(300, 40)
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	a.scale = Vector2(1.3, 1.3)
	a.set_meta("bar_atas", true)
	_jangkar(a, 0, 0, 0, 0)
	_di(a, _kotak(Color(0.02, 0.03, 0.1, 0.6), Vector2(250, 34)), Vector2(150, 3))
	_di(a, UISigma.gambar(SesiSigma.banner(), Vector2(160, 40)), Vector2(0, 0), Vector2(160, 40))
	var av := _di(a, UISigma.gambar(SesiSigma.avatar(), Vector2(38, 38)), Vector2(2, 1), Vector2(38, 38))
	_di(a, UISigma.label(d.nama, 13), Vector2(44, 0))
	UISigma.pasang_v(av, 15)
	_di(a, UISigma.label("Lv. %d" % int(d.level), 12), Vector2(116, 20))

	_di(a, _kotak(Color(0.02, 0.03, 0.1, 0.6), Vector2(110, 34)), Vector2(400, 3))
	var px := 170.0
	for it in [["SG_UI_Icon_Gold", int(d.emas), Vector2(22, 22)], ["SG_Icon_token", int(d.get("token", 0)), Vector2(26, 20)],
			["SG_UI_Icon_bigdiamond", int(d.get("berlian", 0)), Vector2(24, 21)]]:
		_di(a, UISigma.gambar(it[0], it[2]), Vector2(px, 9), it[2])
		_di(a, UISigma.label(str(it[1]), 15), Vector2(px + 28, 8))
		px += 112.0 if it[0] == "SG_UI_Icon_Gold" else 78.0

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	h.add_child(UISigma.label("PROFIL", 26))
	var x := UISigma.tombol_gambar("SG_UI_Common_Window_Close_Icon", Vector2(34, 30))
	x.modulate = Color(1, 0.3, 0.3)
	x.pressed.connect(tutup)
	h.add_child(x)
	h.set_meta("bar_atas", true)
	_jangkar(h, 1, 0, -16, 6)






func _pilih_gaya(judul: String, kunci: String, pilihan: Array) -> void:
	var d := SesiSigma.d
	var j := UISigma.jendela(judul + " (maks. 2)", Vector2(520, 300))
	lobi.ui.add_child(j.akar)
	var g := GridContainer.new()
	g.columns = 3
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 10)
	j.isi.add_child(g)
	var tag: Array = (d.get(kunci, []) as Array).filter(func(t): return pilihan.has(t))
	var tombol := []
	var gambar_ulang := func():
		for k in tombol.size():
			var on: bool = tag.has(pilihan[k])
			_gaya(tombol[k], "SG_UI_Frame_Options_2", UISigma.BIRU if on else Color(0.2, 0.25, 0.45))
	for p in pilihan:
		var b := Button.new()
		b.text = p
		b.custom_minimum_size = Vector2(150, 46)
		b.add_theme_font_size_override("font_size", 17)
		tombol.append(b)
		g.add_child(b)
		b.pressed.connect(func():
			if tag.has(p):
				tag.erase(p)
			elif tag.size() < 2:
				tag.append(p)
			gambar_ulang.call())
	gambar_ulang.call()
	var ok := UISigma.tombol("SIMPAN", "SG_UI_Btn_02_Big", Vector2(172, 52))
	ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ok.pressed.connect(func():
		d[kunci] = tag
		SesiSigma.simpan()
		UISigma.tutup_jendela(j.akar)
		_tampil_tab(0))
	j.isi.add_child(ok)

func _ubah_tanda_tangan() -> void:
	var d := SesiSigma.d
	var j := UISigma.jendela("Tanda Tangan", Vector2(520, 260))
	lobi.ui.add_child(j.akar)
	var inp := LineEdit.new()
	inp.text = str(d.get("tanda_tangan", "Sigmax! Bertempur dengan gaya!"))
	inp.max_length = 40
	inp.custom_minimum_size = Vector2(0, 50)
	j.isi.add_child(inp)
	var ok := UISigma.tombol("SIMPAN", "SG_UI_Btn_02_Big", Vector2(172, 52))
	ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ok.pressed.connect(func():
		d.tanda_tangan = inp.text.strip_edges()
		SesiSigma.simpan()
		UISigma.tutup_jendela(j.akar)
		_tampil_tab(0))
	j.isi.add_child(ok)


func _stat(mode: String) -> Dictionary:
	var d := SesiSigma.d
	var sm = d.get("stat_mode", {})
	if sm is Dictionary and sm.has(mode):
		return sm[mode]
	if mode == "pvp" and not (sm is Dictionary and not sm.is_empty()):

		return {"main": int(d.total_main), "menang": 0, "kill": int(d.total_kill), "tumbang": int(d.total_tumbang),
			"terbaik": int(d.kill_terbaik), "menit": int(d.get("total_menit", 0))}
	return {"main": 0, "menang": 0, "kill": 0, "tumbang": 0, "terbaik": 0, "menit": 0}




## GALERI: kartu PersonProfileInfo (522x666) di kanan + lencana kredit + tombol close-up.
const KX := -262.0
const KY := -17.0

func _k(nama: String, x: float, y: float, w: float, h: float, warna := Color.WHITE, piv := 4) -> Control:
	return NguiSigma.sp(_isi_kanan, nama, KX + x, KY + y, w, h, warna, piv)

func _ki(nama: String, x: float, y: float, w: float, h: float, warna := Color.WHITE) -> TextureRect:
	return NguiSigma.ikon(_isi_kanan, nama, KX + x, KY + y, w, h, warna)

func _kt(isi: String, x: float, y: float, w: float, h: float, warna := Color.WHITE, piv := 4, garis := 0) -> Label:
	return NguiSigma.teks(_isi_kanan, isi, KX + x, KY + y, w, h, warna, piv, garis)

func _ks(x: float, y: float, w: float, h: float, aksi: Callable) -> void:
	NguiSigma.sentuh(_isi_kanan, KX + x, KY + y, w, h, aksi)

const POTRET_IKON := {"ECHO": "EHCO", "INO": "INO", "HOTLINE": "HOTLINE", "PHANTA": "TUTU", "FURY": "TANYA", "REK": "SMASH", "ZERO": "ZERO", "KAIO": "KYLE"}

func _galeri() -> void:
	var d := SesiSigma.d
	# lencana skor kehormatan di samping menu (CreditIcon) -> buka SKOR KEHORMATAN
	NguiSigma.ikon(_menu, "SG_UI_CreditScore_Badges", 279, 222, 66, 64)
	NguiSigma.ikon(_menu, "SG_FF_Mode_Star_1", 279, 228, 22, 20)
	NguiSigma.sentuh(_menu, 279, 222, 80, 76, func(): _klik_tab(3))
	# tombol close-up (PersonBtnCloseup) di bawah model
	NguiSigma.sp(_isi, "SG_UI_Common_Window_Content_bg", 105, -300, 64, 64)
	NguiSigma.ikon(_isi, "SG_UI_Icon_Rotaion", 104, -298, 48, 48, Color(0.29, 0.333, 0.451))
	NguiSigma.sentuh(_isi, 105, -300, 76, 76, _buka_layar_penuh)
	# bingkai kartu
	_k("SG_UI_Frame_bg", 0, 0, 522, 666)
	_k(SesiSigma.banner(), 0, 274, 504, 104)
	_k("SG_UI_Common_Window_Content_bg", 2, -102, 510, 454)
	_k("SG_UI_Common_Window_Content_Texture", 250, -331, 104, 178, Color.WHITE, 5)
	_k("SG_UI_Profile_Board", -1, 225, 505, 202)
	# kepala: avatar, nama, bahasa, ikon gaya main, suka, level, UID
	_k("SG_UI_White", -183, 228, 100, 100)
	var foto := _ki(SesiSigma.avatar(), -183, 228, 92, 92)
	UISigma.pasang_v(foto, 22)
	_ks(-183, 228, 104, 104, func():
		tutup()
		lobi.buka_halaman(VaultSigma.new()))
	_kt(str(d.nama) if str(d.nama) != "" else "Pemain", -104, 248, 200, 25, Color.WHITE, 3, 2)
	_ki("SG_UI_icon_Revise", 102, 244, 24, 26, Color(0.85, 0.9, 1.0))
	_ks(102, 244, 44, 44, _ubah_tanda_tangan)
	_ki("SG_UI_Icon_fonts_ID", -104 + 36, 217, 72, 22)
	var x := -90.0
	var on: Array = ONLINE[posmod(int(d.get("online", ONLINE.size() - 1)), ONLINE.size())]
	var ak: Array = AKTIF[posmod(int(d.get("aktif", 1)), AKTIF.size())]
	for ik in [on[0], ak[0], "SG_UI_Mode_CS"]:
		_ki(ik, x, 186, 28, 28)
		x += 32.0
	_ki("UI_icon_like", 162, 184, 22, 21)
	_kt(str(int(d.get("suka", 0))), 176, 182, 60, 17, Color(0.259, 1.0, 0.59), 3)
	_ki("SG_UI_Icon_Profile_Setting", 235, 306, 40, 40)
	_ks(235, 306, 60, 60, func(): InfoPemain.buka(lobi.ui, func():
		if is_inside_tree():
			_segarkan_atas()
			_tampil_tab(_tab)))
	_kt("Lv. %d" % int(d.level), -235, 146, 120, 16, Color.WHITE, 3, 2)
	_kt("UID:" + str(d.uid), 201, 145, 200, 15, Color.WHITE, 5, 2)
	_ki("SG_UI_Icon_Copy", 219, 146, 24, 24)
	_ks(219, 146, 44, 40, func():
		DisplayServer.clipboard_set(str(d.uid))
		UISigma.toast(lobi.ui, "UID disalin"))
	# FO BERPERINGKAT
	NguiSigma.gradien(_isi_kanan, KX + 2, KY + 90, 500, 40, Color(0.22, 0.86, 0.68), Color(0.36, 0.8, 0.98), Vector2(1, 0))
	_kt("FO-RANK", 2, 90, 400, 21, Color.WHITE, 4, 2)
	_k("SG_UI_White", 2, 24, 500, 88, Color(0.86, 0.865, 0.89))
	_kt("S1", -164, 26, 80, 26, TEKS_GELAP, 4)
	_ki(_medali_fo(), -44, 36, 54, 50)
	for sb in 3:
		_ki("SG_UI_Rank_CS_star2", -60 + 16 * sb, 2, 16, 16)
	_k("SG_UI_White", 2, 24, 2, 70, Color(0.72, 0.73, 0.77))
	_kt("EMBLEM\nHERO", 72, 25, 130, 19, TEKS_GELAP, 4)
	_ki("SG_HeroicMark_CS_0", 198, 30, 72, 54)
	# Hero Saya (MyHeroInfo)
	_k("SG_UI_White", 2, -60, 500, 58, Color(0.78, 0.79, 0.84))
	_kt("Hero Saya", -232, -60, 130, 20, TEKS_GELAP, 3)
	# hero FO: yang terakhir dipakai, lalu yang punya EXP, lalu hero awal (pemain baru tetap punya 3 hero)
	var punya := []
	var exp_h: Dictionary = d.get("hero_exp", {}) if d.get("hero_exp", {}) is Dictionary else {}
	for h in [str(d.get("hero_fo", ""))] + exp_h.keys():
		if POTRET_IKON.has(str(h)) and not punya.has(str(h)):
			punya.append(str(h))
	for h in KarakterSigma.DATA:
		if punya.size() >= 3:
			break
		if not punya.has(str(h[0])):
			punya.append(str(h[0]))
	x = -74.0
	for h in punya.slice(0, 3):
		var nm := "SG_Icon_Character_Item_" + str(POTRET_IKON[h])
		_k("SG_UI_Lobby_Advertisement_Frame", x, -60, 50, 50)
		_ki(nm, x, -60, 46, 46)
		x += 60.0
	_kt("•••", 215, -58, 50, 20, Color.WHITE, 4, 0)
	_ks(200, -60, 90, 58, func():
		tutup()
		lobi.buka_halaman(KarakterSigma.new()))
	# gaya bertarung & sosial (PersonBiaoqianInfo)
	_baris_gaya("GAYA BERTARUNG", "gaya_tempur", GAYA_TEMPUR, -110)
	_baris_gaya("GAYA SOSIAL", "gaya_sosial", GAYA_SOSIAL, -180)
	# tanda tangan (PersonSignature 410x70)
	_k("SG_UI_Common_Window_Content_bg", -6, -271, 410, 64, Color(0.78, 0.79, 0.82))
	var tt := _kt(str(d.get("tanda_tangan", "Sigmax! Bertempur dengan gaya!")), -205, -255, 390, 19, TEKS_GELAP, 3)
	tt.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_ks(-6, -271, 410, 64, _ubah_tanda_tangan)
	_ki("SG_UI_Icon_Share_Small", 229, -296, 40, 40, TEKS_GELAP)
	_ks(229, -296, 56, 56, _bagikan)

func _baris_gaya(judul: String, kunci: String, pilihan: Array, y: float) -> void:
	var d := SesiSigma.d
	_kt(judul, -232, y, 300, 21, TEKS_GELAP, 3)
	var tag: Array = (d.get(kunci, []) as Array).filter(func(t): return pilihan.has(t))
	if tag.is_empty():
		_kt("Tag %s belum diatur" % judul.to_lower(), 2, y - 31, 330, 17, TEKS_PUDAR, 4)
		_k("SG_UI_White", -170, y - 31, 22, 2, TEKS_PUDAR)
		_k("SG_UI_White", 174, y - 31, 22, 2, TEKS_PUDAR)
	else:
		for i in tag.size():
			_k("SG_UI_Profile_Tag_S_01" if UISigma.ada("SG_UI_Profile_Tag_S_01") else "SG_UI_White", -108 + 216 * i, y - 31, 200, 32,
				Color.WHITE if UISigma.ada("SG_UI_Profile_Tag_S_01") else Color(0.25, 0.72, 0.95))
			_kt(str(tag[i]), -108 + 216 * i, y - 31, 190, 15, Color(0.173, 0.165, 0.165), 4)
	_ks(2, y - 16, 500, 66, func(): _pilih_gaya(judul, kunci, pilihan))

func _bagikan() -> void:
	var img := get_viewport().get_texture().get_image()
	var nama := "Sigma_Profil_%d.png" % Time.get_unix_time_from_system()
	var dir := OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
	DisplayServer.clipboard_set("Ayo main Sigma Flash bareng aku! Nama: %s | UID: %s - by Limited Studio" % [str(SesiSigma.d.nama), str(SesiSigma.d.uid)])
	if dir != "" and img.save_png(dir.path_join(nama)) == OK:
		UISigma.toast(lobi.ui, "Gambar profil disimpan di Galeri (%s) & teks ajakan disalin" % nama)
	elif img.save_png("user://" + nama) == OK:
		UISigma.toast(lobi.ui, "Tangkapan layar disimpan di data game")

## Close-up: semua UI disembunyikan, model bisa diputar (geser jari), X kiri atas untuk kembali.
func _buka_layar_penuh() -> void:
	for c in get_children():
		if c is CanvasItem and c != _latar:
			(c as CanvasItem).visible = false
	_layar_penuh = Control.new()
	_layar_penuh.set_anchors_preset(Control.PRESET_FULL_RECT)
	_layar_penuh.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_layar_penuh)
	_layar_penuh.gui_input.connect(func(e: InputEvent):
		if e is InputEventScreenDrag or (e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT):
			lobi.panggung.putar(e.relative.x))
	var kiri := NguiSigma.akar(_layar_penuh, 0.0, "X")
	NguiSigma.ikon(kiri, "SG_UI_Common_Window_Close_Icon", 40, 345, 34, 32, Color(1, 0.3, 0.3))
	NguiSigma.sentuh(kiri, 40, 345, 80, 70, _tutup_layar_penuh)
	lobi.panggung.geser_layar = 0.0

func _tutup_layar_penuh() -> void:
	if is_instance_valid(_layar_penuh):
		_layar_penuh.queue_free()
	for c in get_children():
		if c is CanvasItem and c != _layar_penuh:
			(c as CanvasItem).visible = true
	lobi.panggung.geser_layar = -0.13



## PRATINJAU (UIProfileFightDataItem): panel putih 340x570 + radar 5 sisi + data dasar, daftar statistik di kanan.
func _pratinjau() -> void:
	var st := _stat(SUB_MODE[_sub])
	var main := maxi(1, int(st.main))
	var kx := -233.0
	NguiSigma.sp(_isi, "SG_UI_Common_Window_Content_bg", kx, 0, 342, 570)
	NguiSigma.sp(_isi, "SG_UI_Profile_Title_bg", kx, 262, 340, 58)
	NguiSigma.teks(_isi, SUB[_sub], kx, 264, 300, 18, Color.WHITE, 4, 2)
	# radar: PENYEMBUH / AGRESIF / KERJA SAMA / PENEKAN / PEMIMPIN (urutan label video)
	var kd := float(st.kill) / maxf(1.0, float(st.tumbang))
	var nilai := [
		clampf(float(st.get("assist", 0)) / main / 4.0, 0, 1),
		clampf(float(st.kill) / main / 4.0, 0, 1),
		clampf(float(st.menang) / main, 0, 1),
		clampf(kd / 3.0, 0, 1),
		clampf(float(st.get("dmg", 0)) / main / 1500.0, 0, 1),
	]
	_radar(Vector2(kx, 120), nilai, ["PENYEMBUH", "AGRESIF", "KERJA SAMA", "PENEKAN", "PEMIMPIN"])
	# BasicDataPanel (SG_UI_Frame_Content_01 328x174)
	NguiSigma.sp(_isi, "SG_UI_Frame_Content_01", kx + 2, -110, 328, 174)
	var data := [["SG_UI_Profile_Icon_Game", "Main", str(int(st.main))], ["SG_UI_Icon_winrating", "Menang", str(int(st.menang))],
		["SG_UI_Profile_Icon_Kills", "Eliminasi", str(int(st.kill))]]
	for i in data.size():
		var y := -60.0 - 50.0 * i
		NguiSigma.ikon(_isi, data[i][0], kx - 118, y, 32, 32)
		NguiSigma.teks(_isi, data[i][1], kx - 92, y, 150, 20, Color.WHITE, 3, 2)
		NguiSigma.teks(_isi, data[i][2], kx + 132, y, 120, 22, HIJAU_ANGKA, 5)
	# daftar statistik kanan (baris transparan seperti video)
	var rata_dmg := int(st.get("dmg", 0)) / main
	var baris := [["Pertandingan", str(int(st.main))], ["Rasio menang", "%d%%" % roundi(100.0 * float(st.menang) / main)],
		["K/D", "%.2f" % kd], ["Assist", str(int(st.get("assist", 0)))], ["Rata-rata damage per pertandingan", str(rata_dmg)],
		["Eliminasi terbanyak", str(int(st.terbaik))]]
	for i in baris.size():
		var y := 262.0 - 62.0 * i
		NguiSigma.sp(_isi, "SG_UI_White", 246, y, 596, 44, Color(1, 1, 1, 0.32))
		NguiSigma.teks(_isi, baris[i][0], -36, y, 420, 17, TEKS_GELAP, 3)
		NguiSigma.teks(_isi, baris[i][1], 532, y, 140, 18, TEKS_GELAP, 5)
	# bawah: pilihan karier + BAGIKAN
	NguiSigma.sp(_isi, "SG_UI_White", -280, -342, 250, 34, Color(0.78, 0.8, 0.86, 0.9))
	NguiSigma.teks(_isi, "KARIER " + ("FO" if _sub == 0 else "BR"), -392, -342, 200, 15, TEKS_GELAP, 3)
	NguiSigma.sp(_isi, "SG_UI_White", -168, -342, 30, 30, Color(0.25, 0.6, 0.95))
	var pn := NguiSigma.ikon(_isi, "SG_Icon_Arrow_New02", -168, -342, 16, 11)
	pn.pivot_offset = pn.size * 0.5
	NguiSigma.sentuh(_isi, -280, -342, 250, 40, func():
		_sub = 1 - _sub
		_tampil_tab(1))
	NguiSigma.sp(_isi, "SG_UI_Btn_02_Mid_Normal", 546, -318, 176, 44)
	NguiSigma.teks(_isi, "BAGIKAN", 546, -318, 150, 16, Color(0.196, 0.325, 0.18), 4)
	NguiSigma.sentuh(_isi, 546, -318, 180, 48, _bagikan)

func _radar(pusat: Vector2, nilai: Array, nama: Array) -> void:
	var web := NguiSigma.ikon(_isi, "SG_UI_Profile_Web", pusat.x, pusat.y, 146, 138)
	var c := Vector2(73, 72)
	var r := 70.0
	var titik := PackedVector2Array()
	var pos_label := [Vector2(0, 92), Vector2(122, 22), Vector2(100, -90), Vector2(-100, -90), Vector2(-122, 22)]
	for i in 5:
		var sud := -PI / 2 + i * TAU / 5
		titik.append(c + Vector2(cos(sud), sin(sud)) * r * maxf(0.06, float(nilai[i])))
		NguiSigma.teks(_isi, nama[i], pusat.x + pos_label[i].x, pusat.y + pos_label[i].y, 120, 14, TEKS_GELAP, 4)
		NguiSigma.sp(_isi, "SG_UI_White", pusat.x + pos_label[i].x, pusat.y + pos_label[i].y - 14, 24, 4, Color(0.265, 0.882, 0.779))
	web.draw.connect(func():
		web.draw_colored_polygon(titik, Color(0.265, 0.882, 0.779, 0.7))
		var garis := titik.duplicate()
		garis.append(titik[0])
		web.draw_polyline(garis, Color(0.18, 0.7, 0.62), 2.0, true))



## RIWAYAT (HistoryNode): judul tabel 1046x44 + panel 1050x556, baris UIHistoryCSRecordItem.
## RIWAYAT seperti video: kepala navy HASIL / K/D/A / DMG / TALENT / WAKTU / MODE/MAP, tiap pertandingan 2 baris:
## pita WIN/LOSE, potret hero (+MVP), K/D/A, DMG, "x mnt lalu", pil mode oranye + peta, tombol panah;
## baris bawah: 4 hero tim + skor biru VS skor merah + 4 hero lawan.
var _geser_riw := 0.0
var _isi_riw: Control

func _riwayat() -> void:
	var d := SesiSigma.d
	var mode: String = SUB_MODE[_sub]
	var riw: Array = (d.get("riwayat", []) as Array).filter(func(r): return r.get("mode", "") == mode)
	var cx := 80.0
	NguiSigma.sp(_isi, "SG_UI_White", cx, 269, 983, 40, Color(0.17, 0.22, 0.36, 0.95))
	var judul := [["HASIL", -355], ["K/D/A", -172], ["DMG", -48], ["TALENT", 92], ["WAKTU", 286], ["MODE/MAP", 440]]
	for j in judul:
		NguiSigma.teks(_isi, j[0], j[1], 269, 150, 17, Color(0.812, 0.824, 0.855), 4, 2)
	if riw.is_empty():
		NguiSigma.ikon(_isi, "SG_UI_Icon_None_01", cx, 36, 108, 44, Color(1, 1, 1, 0.2))
		NguiSigma.ikon(_isi, "SG_UI_Icon_None_02", cx - 9, -32, 118, 40, Color(1, 1, 1, 0.2))
		NguiSigma.teks(_isi, "TIDAK ADA HASIL PERTANDINGAN", cx, 0, 500, 19, Color(0.674, 0.679, 0.764), 4)
		return
	var klip := Control.new()
	klip.clip_contents = true
	klip.mouse_filter = Control.MOUSE_FILTER_STOP
	klip.size = Vector2(1000, 600)
	klip.position = NguiSigma.pos(1, cx, 246, 1000, 600)
	_isi.add_child(klip)
	_isi_riw = Control.new()
	_isi_riw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_isi_riw.position = Vector2(500 - cx, 0)
	klip.add_child(_isi_riw)
	_geser_riw = 0.0
	var maks := maxf(0.0, riw.size() * 162.0 - 590.0)
	var tekan := [false]
	klip.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
			tekan[0] = e.pressed
		elif e is InputEventMouseMotion and tekan[0]:
			_geser_riw = clampf(_geser_riw - e.relative.y / NguiSigma.K, 0.0, maks)
			_isi_riw.position.y = -_geser_riw)
	for i in riw.size():
		_baris_riwayat(riw[i], -8.0 - 162.0 * i)

func _waktu_lalu(r: Dictionary) -> String:
	if not r.has("unix"):
		return str(r.get("tgl", ""))
	var dt := int(Time.get_unix_time_from_system()) - int(r.unix)
	if dt < 3600:
		return "%d mnt lalu" % maxi(1, dt / 60)
	if dt < 86400:
		return "%d jam lalu" % (dt / 3600)
	return "%d hari lalu" % (dt / 86400)

func _baris_riwayat(r: Dictionary, atas: float) -> void:
	var b := _isi_riw
	var menang: bool = r.get("menang", false)
	var cx := 80.0
	NguiSigma.sp(b, "SG_UI_White3", cx, atas - 39, 983, 78, Color(0.86, 0.87, 0.91))
	NguiSigma.sp(b, "SG_UI_White3", cx, atas - 110, 983, 66, Color(0.8, 0.81, 0.86))
	NguiSigma.ikon(b, "SG_UI_battle_win" if menang else "SG_UI_battle_lose", -369, atas - 34, 84, 84)
	var hero := str(r.get("hero", "SG_Icon_Character_Item_EHCO"))
	NguiSigma.ikon(b, hero if UISigma.ada(hero) else "SG_Icon_Character_Item_EHCO", -282, atas - 40, 64, 64)
	if r.get("mvp", false):
		NguiSigma.ikon(b, "UI_HudMatch_Icon_MVP", -296, atas - 14, 40, 24)
	NguiSigma.teks(b, "%d/%d/%d" % [int(r.get("kill", 0)), int(r.get("tumbang", 0)), int(r.get("assist", 0))], -172, atas - 40, 140, 17, TEKS_GELAP, 4, 0)
	NguiSigma.teks(b, str(r.get("dmg", "-")), -48, atas - 40, 120, 17, TEKS_GELAP, 4, 0)
	NguiSigma.teks(b, _waktu_lalu(r), 286, atas - 40, 200, 17, TEKS_GELAP, 4, 0)
	NguiSigma.sp(b, "SG_UI_White", 440, atas - 26, 132, 24, Color(0.93, 0.5, 0.15))
	NguiSigma.teks(b, {"fo": "KASUAL-FIGHT", "tdm": "KASUAL-TDM"}.get(str(r.get("mode", "")), "KASUAL-TUTO"), 440, atas - 26, 128, 14, Color.WHITE, 4, 2)
	NguiSigma.teks(b, str(r.get("peta", "")).to_upper(), 440, atas - 54, 180, 14, TEKS_GELAP, 4, 0)
	NguiSigma.sp(b, "SG_UI_White3", 535, atas - 40, 44, 44, Color(0.42, 0.45, 0.55))
	NguiSigma.ikon(b, "SG_Icon_Arrow_New", 535, atas - 40, 20, 20)
	var y := atas - 110
	var tim: Array = r.get("tim", [])
	var lawan: Array = r.get("lawan", [])
	for j in mini(4, tim.size()):
		var x := -187.0 + 46.0 * j
		if j == int(r.get("saya", -1)):
			NguiSigma.sp(b, "SG_UI_White3", x, y, 46, 46, Color(0.98, 0.78, 0.2))
		NguiSigma.ikon(b, tim[j], x, y, 42, 42)
	for j in mini(4, lawan.size()):
		NguiSigma.ikon(b, lawan[j], 172.0 + 47.0 * j, y, 42, 42)
	var sk: Array = r.get("skor", [0, 0])
	NguiSigma.sp(b, "SG_UI_Score_bg", 7, y, 58, 40, Color(0.263, 0.773, 0.941))
	NguiSigma.teks(b, str(sk[0]), 7, y, 40, 22, Color.WHITE, 4, 2)
	NguiSigma.teks(b, "VS", 62, y, 50, 20, Color(0.9, 0.92, 0.96), 4, 2)
	var mr := NguiSigma.sp(b, "SG_UI_Score_bg", 114, y, 58, 40, Color(1, 0.424, 0.424))
	if mr is TextureRect:
		(mr as TextureRect).flip_h = true
	NguiSigma.teks(b, str(sk[1]), 114, y, 40, 22, Color.WHITE, 4, 2)



## SKOR KEHORMATAN (UIProfileCredit): perisai 472x460, skor, pita peringkat, riwayat skor, hadiah mingguan.
func _kehormatan() -> void:
	var d := SesiSigma.d
	var skor := clampi(int(d.get("skor_kehormatan", 100)), 0, 100)
	NguiSigma.ikon(_isi, "SG_UI_CreditScore_Badges", 280, 120, 472, 460)
	NguiSigma.teks(_isi, str(skor), 280, 136, 300, 96, Color(0.72, 0.96, 1.0), 4, 4)
	NguiSigma.ikon(_isi, "SG_bFF_UI_CreditScore_Badges_Bar", 280, 30, 316, 96)
	var peringkat := "SEMPURNA" if skor >= 100 else ("SANGAT BAIK" if skor >= 90 else ("BAIK" if skor >= 70 else "BURUK"))
	NguiSigma.teks(_isi, peringkat, 280, 36, 270, 30, Color.WHITE, 4, 3)
	NguiSigma.teks(_isi, "Terus jadi teladan bagi pasukan!" if skor >= 90 else "Selesaikan pertandingan sampai akhir untuk menaikkan skor.",
		280, -113, 390, 16, Color(0.6, 0.85, 1.0), 4, 1)
	NguiSigma.sp(_isi, "SG_UI_Btn_02_Mid_Normal", 240, -166, 172, 56)
	NguiSigma.teks(_isi, "RIWAYAT SKOR", 240, -166, 150, 15, Color(0.196, 0.325, 0.18), 4)
	NguiSigma.sentuh(_isi, 240, -166, 176, 60, _riwayat_skor)
	NguiSigma.sp(_isi, "SG_UI_Btn_01_Small_Normal", 380, -166, 60, 60)
	NguiSigma.ikon(_isi, "UI_BG_TeamBattle_icon_file", 380, -164, 28, 36, TEKS_GELAP)
	NguiSigma.sentuh(_isi, 380, -166, 64, 64, _aturan_kehormatan)
	NguiSigma.sp(_isi, "SG_UI_White2", 150, -220, 4, 20, Color(1.0, 0.729, 0.0))
	NguiSigma.teks(_isi, "HADIAH MINGGUAN", 166, -220, 200, 16, Color(0.165, 0.263, 0.471), 3, 0)
	NguiSigma.ikon(_isi, "SG_UI_Qualifying_Details_icon04", 349, -219, 24, 24, Color(0.165, 0.263, 0.471))
	NguiSigma.sentuh(_isi, 349, -219, 40, 40, _aturan_kehormatan)
	NguiSigma.sp(_isi, "SG_UI_Lobby_Advertisement_Frame", 192, -292, 62, 62)
	NguiSigma.sp(_isi, "SG_UI_White", 192, -292, 58, 58, Color(0.3, 0.5, 0.85))
	NguiSigma.ikon(_isi, "SG_Icon_Signin_Gold", 192, -288, 50, 46)
	NguiSigma.teks(_isi, "x1000", 210, -312, 60, 12, Color.WHITE, 5, 2)
	if _bisa_ambil_mingguan():
		NguiSigma.ikon(_isi, "SG_icon_Tips", 220, -264, 16, 16)
		NguiSigma.sentuh(_isi, 192, -292, 70, 70, func():
			d.emas = int(d.emas) + 1000
			d.kehormatan_minggu = _minggu_ini()
			SesiSigma.simpan()
			UISigma.toast(lobi.ui, "Hadiah mingguan: +1000 Gold")
			_segarkan_atas()
			_tampil_tab(3))
	elif str(d.get("kehormatan_minggu", "")) == _minggu_ini():
		NguiSigma.sp(_isi, "SG_UI_White", 192, -292, 58, 58, Color(0, 0, 0, 0.45))
		NguiSigma.ikon(_isi, "SG_Icon_goods_Check", 192, -290, 40, 34)
	# hiasan kanan bawah (ImgDeco)
	var kn := NguiSigma.ikon(_isi_kanan, "SG_UI_Common_Window_Content_Texture", -216, -282, 207, 337, Color(1, 1, 1, 0.8))
	kn.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _minggu_ini() -> String:
	var t := int(Time.get_unix_time_from_system())
	return str((t + 3 * 86400) / (7 * 86400))

func _bisa_ambil_mingguan() -> bool:
	var d := SesiSigma.d
	return int(d.get("skor_kehormatan", 100)) >= 90 and str(d.get("kehormatan_minggu", "")) != _minggu_ini()

func _riwayat_skor() -> void:
	var j := UISigma.jendela("RIWAYAT SKOR", Vector2(560, 320))
	lobi.ui.add_child(j.akar)
	var riw: Array = (SesiSigma.d.get("riwayat", []) as Array).slice(0, 8)
	if riw.is_empty():
		j.isi.add_child(UISigma.label("Belum ada perubahan skor.", 16, TEKS_GELAP, 0))
	for r in riw:
		var pvp: bool = r.get("mode", "") != "pve"
		var ubah := 1 if r.get("menang", false) else (-1 if pvp else 0)
		j.isi.add_child(UISigma.label("%s   %s   %+d" % [str(r.get("tgl", "")), "Selesai" if r.get("menang", false) else "Kalah", ubah],
			15, Color(0.2, 0.6, 0.3) if ubah >= 0 else Color(0.85, 0.25, 0.25), 0))

func _aturan_kehormatan() -> void:
	var j := UISigma.jendela("SKOR RESPEK", Vector2(560, 300))
	lobi.ui.add_child(j.akar)
	var l := UISigma.label("Skor naik saat kamu menang dan menyelesaikan pertandingan sampai akhir, dan turun bila kalah atau sering keluar di tengah pertandingan.\n\nSkor 90 ke atas: ambil hadiah mingguan 1000 Gold.", 16, TEKS_GELAP, 0)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(500, 0)
	j.isi.add_child(l)



## KODE REDEEM (fitur proyek ini, tidak ada di game asli): panel sama dengan panel riwayat.
func _redeem() -> void:
	var d := SesiSigma.d
	NguiSigma.sp(_isi, "SG_UI_Common_Window_Content_bg", 86, 0, 700, 520, Color(0.88, 0.89, 0.92, 0.95))
	NguiSigma.sp(_isi, "SG_UI_White", 86, 236, 700, 48, Color(0.216, 0.278, 0.42))
	NguiSigma.teks(_isi, "KODE REDEEM", 86, 236, 400, 20, Color.WHITE, 4, 2)
	var inp := LineEdit.new()
	inp.placeholder_text = "Ketik kode di sini"
	inp.max_length = 20
	inp.alignment = HORIZONTAL_ALIGNMENT_CENTER
	inp.add_theme_font_size_override("font_size", 24)
	inp.add_theme_color_override("font_color", Color(0.12, 0.14, 0.22))
	inp.add_theme_color_override("font_placeholder_color", Color(0.55, 0.58, 0.65))
	inp.add_theme_stylebox_override("normal", UISigma.kotak("SG_UI_White3", Color.WHITE, Vector4(10, 6, 10, 6)))
	inp.add_theme_stylebox_override("focus", UISigma.kotak("SG_UI_White3", Color(0.9, 0.97, 1.0), Vector4(10, 6, 10, 6)))
	inp.position = NguiSigma.pos(4, 86, 150, 520, 60)
	inp.size = Vector2(520, 60)
	inp.text_changed.connect(func(t: String):
		var besar := t.to_upper()
		if besar != t:
			var c := inp.caret_column
			inp.text = besar
			inp.caret_column = c)
	_isi.add_child(inp)
	var hasil := NguiSigma.teks(_isi, "", 86, -10, 600, 18, TEKS_GELAP, 4, 0, true)
	NguiSigma.sp(_isi, "SG_UI_Btn_01_Mid_Normal", -20, 70, 172, 54)
	NguiSigma.teks(_isi, "TEMPEL", -20, 70, 150, 18, Color(0.114, 0.114, 0.114), 4)
	NguiSigma.sentuh(_isi, -20, 70, 176, 58, func(): inp.text = DisplayServer.clipboard_get().strip_edges().to_upper().left(20))
	NguiSigma.sp(_isi, "SG_UI_Btn_02_Mid_Normal", 192, 70, 172, 54)
	NguiSigma.teks(_isi, "TUKAR", 192, 70, 150, 18, Color(0.196, 0.325, 0.18), 4)
	NguiSigma.sentuh(_isi, 192, 70, 176, 58, func():
		var r := KodeRedeem.tukar(inp.text)
		var teks: String = r.pesan
		for h in r.hadiah:
			teks += "\n• " + str(h[1])
		hasil.text = teks
		hasil.add_theme_color_override("font_color", Color(0.15, 0.6, 0.3) if r.ok else Color(0.85, 0.25, 0.25))
		if r.ok:
			inp.text = ""
			UISigma.toast(lobi.ui, "Hadiah diterima!")
			_segarkan_atas())
	var dipakai: Array = d.get("kode_dipakai", [])
	NguiSigma.teks(_isi, "Sudah dipakai: %d kode" % dipakai.size() + ("  (" + ", ".join(PackedStringArray(dipakai.slice(-5))) + ")" if not dipakai.is_empty() else ""),
		86, -200, 640, 15, Color(0.45, 0.48, 0.56), 4, 0, true)

func _segarkan_atas() -> void:
	for c in get_children():
		if c.has_meta("bar_atas"):
			c.queue_free()
	_buat_atas()
