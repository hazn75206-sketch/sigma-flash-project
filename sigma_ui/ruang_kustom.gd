extends HalamanSigma
class_name RuangKustom





const PETA := [["kota_a", "HORN TOWN", "pvp", "SG_UI_Icon_room_map_28"], ["kota_b", "RANGE", "pvp", "SG_UI_Icon_room_map_35"],
	["river", "RIVERTOWN", "duel", "SG_UI_Icon_room_map_32"]]
const MODE := ["FIGHT OUT", "DUEL"]
const TIM := [["SOLO", 1], ["DUET", 2], ["SKUAD", 4]]
const PENONTON := [0, 10, 30]
const BIRU := Color(0.2, 0.58, 0.95)
const HIJAU := Color(0.35, 0.85, 0.45)
const PANEL := Color(0.9, 0.91, 0.95, 0.95)

var _isi: Control
var _ruang := {}
var _daftar: Array = []
var _pilih := -1

func _ready() -> void:
	judul = "KUSTOM"
	super()
	var latar := UISigma.gambar("SG_UI_Background_Mapmode", Vector2(1280, 720))
	latar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	latar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	latar.modulate = Color(0.55, 0.55, 0.85)
	add_child(latar)
	move_child(latar, 0)
	buat_atas()
	_isi = Control.new()
	_isi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	jangkar(_isi, 0.5, 0, -560, 70)
	_buat_daftar_bot()
	_tampil_daftar()

var _akar_ruang: Control

## Ruang kustom khusus: harus memasukkan kode dulu (sekali per sesi game).
const KODE_RUANG := "LIMITEDSTUDIO"
static var terbuka := false

static func minta_kode(l, h) -> void:
	var j := UISigma.jendela("Kode Ruang Kustom", Vector2(520, 270))
	l.ui.add_child(j.akar)
	j.isi.add_child(UISigma.label("Masukkan kode untuk membuka Ruang Kustom", 16, UISigma.ABU))
	var inp := LineEdit.new()
	inp.placeholder_text = "Kode"
	inp.secret = true
	inp.custom_minimum_size = Vector2(0, 50)
	j.isi.add_child(inp)
	var ok := UISigma.tombol("BUKA", "SG_UI_Btn_02_Big", Vector2(172, 52))
	ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ok.pressed.connect(func():
		if inp.text.strip_edges().to_upper().replace(" ", "") == KODE_RUANG:
			terbuka = true
			UISigma.tutup_jendela(j.akar)
			l.buka_halaman(h)
		else:
			inp.text = ""
			UISigma.toast(l.ui, "Kode salah"))
	j.isi.add_child(ok)
	j.akar.tree_exited.connect(func():
		if not terbuka and is_instance_valid(h) and not h.is_inside_tree():
			h.free())

func _kosong() -> void:
	for c in _isi.get_children():
		c.queue_free()
	if is_instance_valid(_akar_ruang):
		_akar_ruang.queue_free()

func _lbl(teks: String, uk := 15, w := TEKS_GELAP, g := 0) -> Label:
	return UISigma.label(teks, uk, w, g)

func _gambar_peta(p: Array, ukuran: Vector2) -> Control:
	var k := kotak(Color(0.15, 0.2, 0.4), ukuran)
	var g := UISigma.gambar(p[3], ukuran)
	g.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	g.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	k.add_child(g)
	var pita := ColorRect.new()
	pita.color = Color(0.05, 0.1, 0.3, 0.75)
	pita.mouse_filter = Control.MOUSE_FILTER_IGNORE
	di(k, pita, Vector2(0, ukuran.y - 20), Vector2(ukuran.x, 20))
	var n := _lbl(p[1], 12, Color.WHITE, 2)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	di(k, n, Vector2(0, ukuran.y - 21), Vector2(ukuran.x, 20))
	return k



func _buat_daftar_bot() -> void:
	_daftar.clear()
	var nama := TemanSigma.DAFTAR.map(func(t): return t[0])
	for i in 6:
		var p: Array = PETA[randi() % PETA.size()]
		var tim: Array = TIM[randi() % TIM.size()]
		var maks: int = tim[1] * 2
		_daftar.append({"nama": "Ruang " + str(nama.pick_random()), "id": randi_range(150000, 169999), "peta": p,
			"mode": 1 if p[2] == "duel" else 0, "tim": tim, "isi": randi_range(1, maks - 1), "maks": maks, "sandi": randf() < 0.3})

func _tampil_daftar() -> void:
	_kosong()
	_pilih = -1
	var tab := kotak(HIJAU, Vector2(150, 40))
	di(_isi, tab, Vector2(0, 10))
	di(tab, _lbl("KASUAL", 16, Color.WHITE, 2), Vector2(14, 8))
	var f_mode := OptionButton.new()
	for m in ["SEMUA MODE"] + MODE:
		f_mode.add_item(m)
	di(_isi, f_mode, Vector2(720, 10), Vector2(180, 34))
	var f_tim := OptionButton.new()
	for t in ["SEMUA TIPE TIM", "SOLO", "DUET", "SKUAD"]:
		f_tim.add_item(t)
	di(_isi, f_tim, Vector2(910, 10), Vector2(180, 34))
	var gulir := ScrollContainer.new()
	gulir.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	di(_isi, gulir, Vector2(180, 52), Vector2(920, 410))
	var kol := VBoxContainer.new()
	kol.add_theme_constant_override("separation", 6)
	gulir.add_child(kol)
	var isi_baris := func():
		for c in kol.get_children():
			c.queue_free()
		for i in _daftar.size():
			var r: Dictionary = _daftar[i]
			if f_mode.selected > 0 and r.mode != f_mode.selected - 1:
				continue
			if f_tim.selected > 0 and r.tim[0] != f_tim.get_item_text(f_tim.selected):
				continue
			kol.add_child(_baris(r, i))
	f_mode.item_selected.connect(func(_i): isi_baris.call())
	f_tim.item_selected.connect(func(_i): isi_baris.call())
	isi_baris.call()
	var cari := LineEdit.new()
	cari.placeholder_text = "Masukkan ID ruang"
	di(_isi, cari, Vector2(180, 478), Vector2(260, 36))
	var segar := UISigma.tombol("SEGARKAN", "SG_UI_Btn_01_Big", Vector2(150, 44), 16)
	di(_isi, segar, Vector2(452, 474))
	segar.pressed.connect(func():
		_buat_daftar_bot()
		_tampil_daftar())
	cari.text_submitted.connect(func(t: String):
		for i in _daftar.size():
			if str(_daftar[i].id) == t.strip_edges():
				_masuk_bot(i)
				return
		UISigma.toast(lobi.ui, "Ruang ID %s tidak ditemukan" % t))
	var gabung := UISigma.tombol("GABUNG", "SG_UI_Btn_02_Big", Vector2(160, 48), 18)
	di(_isi, gabung, Vector2(770, 472))
	gabung.pressed.connect(func():
		if _pilih < 0:
			UISigma.toast(lobi.ui, "Pilih ruang dulu")
		else:
			_masuk_bot(_pilih))
	var buat := UISigma.tombol("BUAT", "SG_UI_Btn_01_Big", Vector2(160, 48), 18)
	di(_isi, buat, Vector2(940, 472))
	buat.pressed.connect(_tampil_buat)

func _baris(r: Dictionary, i: int) -> Control:
	var b := Button.new()
	b.custom_minimum_size = Vector2(905, 62)
	var g := StyleBoxFlat.new()
	g.bg_color = PANEL
	var gp := g.duplicate() as StyleBoxFlat
	gp.border_width_left = 4
	gp.border_color = BIRU
	gp.bg_color = Color(1, 1, 1)
	for st in ["normal", "hover"]:
		b.add_theme_stylebox_override(st, g)
	b.add_theme_stylebox_override("pressed", gp)
	b.toggle_mode = true
	b.button_group = _grup()
	var p := _gambar_peta(r.peta, Vector2(120, 56))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	di(b, p, Vector2(3, 3))
	di(b, _lbl(r.nama + ("  🔒" if r.sandi else ""), 15), Vector2(136, 8))
	di(b, _lbl("ID:%d" % r.id, 12, Color(0.4, 0.42, 0.5)), Vector2(136, 34))
	di(b, _lbl(MODE[r.mode], 15), Vector2(420, 8))
	di(b, _lbl(r.tim[0], 12, Color(0.4, 0.42, 0.5)), Vector2(420, 34))
	di(b, _lbl("%d / %d" % [r.isi, r.maks], 15), Vector2(720, 20))
	for c in b.get_children():
		if c is Control:
			c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.pressed.connect(func(): _pilih = i)
	return b

var _grup_baris: ButtonGroup
func _grup() -> ButtonGroup:
	if _grup_baris == null:
		_grup_baris = ButtonGroup.new()
	return _grup_baris

func _masuk_bot(i: int) -> void:
	var r: Dictionary = _daftar[i]
	if r.sandi:
		UISigma.toast(lobi.ui, "Ruang ini dikunci sandi")
		return
	_ruang = {"nama": r.nama, "sandi": "", "mode": r.mode, "peta": r.peta, "tim": r.tim, "penonton": 30, "id": r.id, "tuan": false}
	_isi_slot(r.isi)
	_tampil_ruang()



func _tampil_buat() -> void:
	_kosong()
	var f := {"mode": 0, "peta": 0, "tim": 2, "penonton": 2}
	var tab_kiri := VBoxContainer.new()
	tab_kiri.add_theme_constant_override("separation", 4)
	di(_isi, tab_kiri, Vector2(0, 10))
	for t in ["RUANG", "GAME", "TONTON"]:
		var k := kotak(HIJAU if t == "RUANG" else Color(0.1, 0.12, 0.25, 0.9), Vector2(150, 38))
		di(k, _lbl(t, 15, Color.WHITE, 2), Vector2(14, 8))
		tab_kiri.add_child(k)
	var form := kotak(PANEL, Vector2(760, 420))
	di(_isi, form, Vector2(220, 10))
	var kol := kotak(Color(0.78, 0.8, 0.88), Vector2(170, 400))
	di(form, kol, Vector2(10, 10))

	var Y := {"NAMA RUANG": 18, "SANDI": 62, "MODE PERMAINAN": 106, "PETA": 150, "MODE TIM": 254, "PENONTON": 298}
	for k in Y:
		di(form, _lbl(k, 14), Vector2(26, Y[k] + 6))
	var baris := func(judul_b: String, _t := 0.0) -> float:
		return float(Y[judul_b])
	var nama := LineEdit.new()
	nama.text = "Ruang " + str(SesiSigma.d.nama)
	di(form, nama, Vector2(200, baris.call("NAMA RUANG")), Vector2(540, 34))
	var sandi := LineEdit.new()
	sandi.placeholder_text = "Klik untuk memasukkan sandi (boleh kosong)"
	sandi.secret = true
	di(form, sandi, Vector2(200, baris.call("SANDI")), Vector2(540, 34))
	var mode := OptionButton.new()
	for m in MODE:
		mode.add_item(m)
	di(form, mode, Vector2(200, baris.call("MODE PERMAINAN")), Vector2(540, 34))
	var y_peta: float = baris.call("PETA")
	var peta_box := HBoxContainer.new()
	peta_box.add_theme_constant_override("separation", 8)
	di(form, peta_box, Vector2(200, y_peta))
	var tim := HBoxContainer.new()
	tim.add_theme_constant_override("separation", 14)
	di(form, tim, Vector2(200, baris.call("MODE TIM")))
	var grup_tim := ButtonGroup.new()
	for i in TIM.size():
		var c := CheckBox.new()
		c.text = TIM[i][0]
		c.button_group = grup_tim
		c.button_pressed = i == f.tim
		c.add_theme_color_override("font_color", TEKS_GELAP)
		c.add_theme_color_override("font_pressed_color", TEKS_GELAP)
		var n := i
		c.pressed.connect(func(): f.tim = n)
		tim.add_child(c)
	var pen := OptionButton.new()
	for p in PENONTON:
		pen.add_item(str(p))
	pen.selected = f.penonton
	pen.item_selected.connect(func(i): f.penonton = i)
	di(form, pen, Vector2(200, baris.call("PENONTON")), Vector2(200, 34))
	var isi_peta := func():
		for c in peta_box.get_children():
			c.queue_free()
		for i in PETA.size():
			var p: Array = PETA[i]
			var cocok: bool = (p[2] == "duel") == (f.mode == 1)
			var k := _gambar_peta(p, Vector2(170, 90))
			if not cocok:
				k.modulate = Color(0.45, 0.45, 0.5)
			elif i == f.peta:
				var garis := ReferenceRect.new()
				garis.border_color = Color(1, 0.8, 0.15)
				garis.border_width = 3
				garis.editor_only = false
				garis.mouse_filter = Control.MOUSE_FILTER_IGNORE
				garis.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				k.add_child(garis)
			var n := i
			k.gui_input.connect(func(e: InputEvent):
				if cocok and e is InputEventMouseButton and e.pressed:
					f.peta = n
					_segar_peta.call())
			peta_box.add_child(k)
	_segar_peta = isi_peta
	mode.item_selected.connect(func(i):
		f.mode = i
		f.peta = 2 if i == 1 else 0
		isi_peta.call())
	isi_peta.call()
	var ok := UISigma.tombol("KONFIRMASI", "SG_UI_Btn_02_Big", Vector2(190, 48), 18)
	di(_isi, ok, Vector2(505, 448))
	ok.pressed.connect(func():
		_ruang = {"nama": nama.text.strip_edges() if nama.text.strip_edges() != "" else "Ruang", "sandi": sandi.text,
			"mode": f.mode, "peta": PETA[f.peta], "tim": TIM[f.tim], "penonton": PENONTON[f.penonton],
			"id": randi_range(150000, 169999), "tuan": true}
		_isi_slot(1)
		_tampil_ruang())
	var kembali := UISigma.tombol("KEMBALI", "SG_UI_Btn_01_Big", Vector2(150, 44), 16)
	di(_isi, kembali, Vector2(0, 450))
	kembali.pressed.connect(_tampil_daftar)

var _segar_peta: Callable




func _isi_slot(n: int) -> void:
	var per: int = _ruang.tim[1]
	var slot := []
	for i in per * 2:
		slot.append("")
	slot[0] = str(SesiSigma.d.nama)
	var nama := TemanSigma.DAFTAR.map(func(t): return t[0])
	nama.shuffle()
	var k := 0
	for i in range(1, slot.size()):
		if k >= n - (1 if _ruang.tuan else 0) or k >= nama.size():
			break
		slot[i] = nama[k]
		k += 1
	_ruang.slot = slot

## Ruang kustom sesuai prefab UICustomRoom: kiri = InfoPanel (ID + ikon, peta 418x194, mode, jumlah pemain,
## info ronde/tim) + chat ruang; kanan = panel 984x544 (nama ruang + status, daftar tim UIRoomQuadPlayerWithTeamItem,
## tombol Undang teman, Penonton, MULAI).
func _tampil_ruang() -> void:
	_kosong()
	var r := _ruang
	var per: int = r.tim[1]
	var A := NguiSigma.akar(self, 0.5, "Ruang")
	_akar_ruang = A
	var GELAP := Color(0.247, 0.247, 0.247)
	var ABU_T := Color(0.682, 0.675, 0.675)
	var IKON := Color(0.278, 0.333, 0.455)
	var isi_n: int = r.slot.filter(func(x): return x != "").size()
	# ---- kiri: InfoPanel
	NguiSigma.sp(A, "SG_UI_White", -743, 302, 465, 438, Color(0.843, 0.847, 0.867), 0)
	NguiSigma.sp(A, "SG_UI_White", -511, 299, 462, 4, Color(0.255, 0.62, 0.898))
	NguiSigma.teks(A, "ID", -719, 266, 40, 20, GELAP, 3)
	NguiSigma.teks(A, str(r.id), -687, 266, 140, 20, GELAP, 3)
	if str(r.sandi) != "":
		NguiSigma.ikon(A, "SG_UI_Icon_Lock", -551, 266, 24, 28)
	var tb := [["SG_UI_Icon_Site_new02", "Pengaturan ruang"], ["SG_UI_Icon_search", "Lihat detail"], ["SG_UI_Icon_other", "Lainnya"], ["SG_Icon_Community", "Bagikan"]]
	for i in tb.size():
		var x := -466.0 + 50.0 * i
		NguiSigma.ikon(A, tb[i][0], x, 266, 30, 30, IKON)
		var tip: String = tb[i][1]
		NguiSigma.sentuh(A, x, 266, 46, 46, func(): UISigma.toast(lobi.ui, tip))
	NguiSigma.sp(A, "SG_ui_room_map_bg", -510, 134, 428, 202)
	NguiSigma.ikon(A, str(r.peta[3]), -510, 134, 418, 194)
	NguiSigma.sp(A, "SG_ui_room_mapname_bg", -510, 54, 418, 40)
	NguiSigma.teks(A, str(r.peta[1]), -510, 53, 300, 18, Color(0.953, 0.953, 0.953), 4, 2)
	NguiSigma.sp(A, "SG_UI_White3", -323, 209, 44, 44, Color(0.318, 0.678, 0.937))
	NguiSigma.ikon(A, "SG_UI_Icon_DayMap", -315, 218, 24, 24)
	NguiSigma.teks(A, MODE[r.mode], -718, 12, 373, 20, Color(0.361, 0.863, 0.502), 3, 0)
	NguiSigma.ikon(A, "SG_UI_Qualifying_Details_icon", -315, 14, 32, 32)
	NguiSigma.teks(A, "Kasual", -719, -22, 120, 18, GELAP, 3)
	NguiSigma.teks(A, str(per * 2), -301, -22, 60, 18, GELAP, 5)
	var info := [["Mode tim", str(r.tim[0])], ["Ronde", "7" if r.mode == 1 else "1"], ["Pemain", "%d/%d" % [isi_n, per * 2]]]
	for i in info.size():
		var y := -54.0 - 30.0 * i
		NguiSigma.teks(A, info[i][0], -717, y, 200, 18, ABU_T, 3)
		NguiSigma.teks(A, info[i][1], -303, y, 200, 18, GELAP, 5)
	# chat ruang (BottomLeft)
	NguiSigma.sp(A, "SG_UI_Frame_Common_Tips", -742, -377, 466, 184, Color.WHITE, 6)
	NguiSigma.teks(A, "Belum ada obrolan", -516, -260, 288, 16, ABU_T, 4)
	NguiSigma.sp(A, "SG_UI_chat_input_bg", -508, -355, 466, 50)
	NguiSigma.ikon(A, "SG_UI_Icon_Chat_02", -702, -350, 38, 26)
	NguiSigma.sp(A, "SG_UI_White", -673, -353, 2, 30, Color(0.449, 0.906, 0.608))
	NguiSigma.teks(A, "Ketuk untuk mengobrol", -518, -355, 274, 16, ABU_T, 4)
	NguiSigma.sentuh(A, -508, -355, 466, 50, func(): ChatSigma.buka(lobi))
	# ---- kanan: panel pemain
	NguiSigma.sp(A, "SG_UI_White", 742, 30, 984, 544, Color(0.843, 0.847, 0.867), 5)
	NguiSigma.sp(A, "SG_rank_smallline", -242, 299, 984, 4, Color(0.251, 0.612, 0.89), 3)
	NguiSigma.ikon(A, "SG_UI_Decorate_04", 707, 254, 80, 80)
	NguiSigma.teks(A, str(r.nama), -202, 265, 390, 20, GELAP, 3)
	var cukup: bool = r.slot.slice(per).any(func(x): return x != "")
	NguiSigma.teks(A, "Menunggu" if cukup else "Pemain kurang", 198, 265, 200, 17, Color(0.353, 0.353, 0.353) if cukup else Color(0.85, 0.3, 0.3), 3)
	NguiSigma.sp(A, "SG_UI_Btn_01_Small_Normal", 664, 267, 116, 38)
	NguiSigma.teks(A, "Nama", 646, 267, 71, 17, GELAP, 4)
	for t in 2:
		var x0 := -215.0 + 505.0 * t
		var y0 := 234.0
		NguiSigma.sp(A, "SG_UI_Frame_Icon", x0 + 212, y0 - 16, 326, 30)
		NguiSigma.teks(A, "TIM %d" % (t + 1), x0 + 145, y0 - 15, 186, 20, GELAP, 4)
		var tinggi := 30.0 + 52.0 * per
		NguiSigma.sp(A, "SG_UI_Frame_Icon", x0 + 26, y0 - tinggi * 0.5 - 2, 52, tinggi)
		NguiSigma.teks(A, str(t + 1), x0 + 24, y0 - 32 - 26.0 * per, 60, 22, GELAP, 4)
		for k in per:
			var nm: String = r.slot[t * per + k]
			var yy := y0 - 57.0 - 52.0 * k
			var sendiri := t == 0 and k == 0
			NguiSigma.sp(A, "SG_ui_room_selfbg" if sendiri else "SG_ui_room_playerbg", x0 + 49 + 163, yy, 326, 52)
			if nm != "":
				if k == 0:
					NguiSigma.ikon(A, "SG_ui_room_Tag", x0 + 58, yy + 17, 18, 18)
				NguiSigma.teks(A, nm, x0 + 49 + 148, yy - 2, 200, 18, Color.WHITE if not sendiri else GELAP, 4, 0 if sendiri else 2)
				NguiSigma.ikon(A, "SG_UI_Icon_voice", x0 + 49 + 298, yy, 22, 22, IKON)
	# penonton (OBShowBtn)
	NguiSigma.sp(A, "SG_UI_Frame_Switch_Selected", 212, -227, 82, 28)
	NguiSigma.ikon(A, "SG_Icon_Arrow_New03", 212, -227, 38, 38)
	NguiSigma.teks(A, "Penonton", 258, -227, 120, 18, GELAP, 3)
	NguiSigma.teks(A, "(0/%d)" % int(r.penonton), 334, -227, 106, 16, GELAP, 3)
	# tombol bawah
	NguiSigma.sp(A, "SG_UI_Btn_01_Big_Normal", -162, -277, 170, 57)
	NguiSigma.teks(A, "Undang teman", -162, -278, 154, 18, GELAP, 4)
	NguiSigma.sentuh(A, -162, -277, 176, 62, _undang)
	NguiSigma.sp(A, "SG_UI_Btn_01_Big_Normal", 330, -327, 170, 57)
	NguiSigma.teks(A, "Keluar", 330, -328, 154, 18, GELAP, 4)
	NguiSigma.sentuh(A, 330, -327, 176, 62, _tampil_daftar)
	var siap: bool = r.tuan
	NguiSigma.sp(A, "SG_UI_Btn_02_Big_Normal", 600, -327, 284, 78, Color.WHITE if cukup else Color(0.451, 0.451, 0.451))
	NguiSigma.teks(A, ("MULAI" if r.tuan else "SIAP") if cukup else "MENUNGGU", 600, -327, 260, 30, GELAP, 4)
	NguiSigma.sentuh(A, 600, -327, 290, 84, func():
		if not cukup:
			UISigma.toast(lobi.ui, "Pemain tidak cukup (%d/%d)" % [isi_n, per * 2])
		elif siap:
			_mulai()
		else:
			UISigma.toast(lobi.ui, "Menunggu tuan ruang memulai...")
			get_tree().create_timer(2.0).timeout.connect(func():
				if is_instance_valid(self):
					_mulai()))


func _undang() -> void:
	var ada := (_ruang.slot as Array).filter(func(s): return s != "")
	var calon := TemanSigma.DAFTAR.filter(func(t): return t[2] and not ada.has(t[0]))
	var kosong: int = _ruang.slot.find("")
	if kosong < 0:
		UISigma.toast(lobi.ui, "Ruang sudah penuh")
		return
	if calon.is_empty():
		calon = [["BOT_%d" % randi_range(100, 999)]]
	var t: Array = calon.pick_random()
	_ruang.slot[kosong] = t[0]
	UISigma.toast(lobi.ui, "Undangan tim terkirim - %s bergabung" % t[0])
	_tampil_ruang()


func _mulai() -> void:
	var d := SesiSigma.d
	var r := _ruang
	if r.peta[2] == "pvp" and SesiSigma.mode_dikunci("pvp"):
		UISigma.toast(lobi.ui, "Mode Battle Royale sedang dikunci oleh Limited Studio")
		return
	var per: int = r.tim[1]
	var tim1: int = r.slot.slice(0, per).filter(func(s): return s != "").size()
	var tim2: int = r.slot.slice(per).filter(func(s): return s != "").size()
	if r.peta[2] == "duel":
		d.mode = "duel"
		d.duel_format = "2v2" if per >= 2 else "1v1"
	else:
		d.mode = "pvp"
		d.kota = r.peta[0]
		d.jumlah_teman = clampi(tim1 - 1, 0, 3)
		d.jumlah_musuh = clampi(maxi(tim2, 1) * 2, 3, 10)
	SesiSigma.simpan()
	lobi.segarkan()
	tutup()
	lobi._berangkat()
