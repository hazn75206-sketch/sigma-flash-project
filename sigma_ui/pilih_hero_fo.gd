extends Control
class_name PilihHeroFO
## Layar pilih hero sebelum Fight Out = prefab asli UICSChangeHero (+ UICSChangeHeroPlayerInfoItem,
## UICSChangeHeroEnemyPlayerInfoItem, UICSChangeHeroHeroInfo), posisi dicocokkan dengan video gameplay.
## Kiri: 4 anggota tim (potret hero + nomor + nama), kanan: 4 lawan ("?" sampai memilih),
## atas: "FIGHT OUT / PIONEER ARENA" + hitung mundur 60 dtk, tengah: model hero + ikon skill + nama + Talent Set 1,
## bawah: deretan 8 hero + tombol PILIH / BATALKAN PILIHAN.

const WAKTU := 60
const HIJAU_NO := Color(0.302, 0.811, 0.305)
const MERAH_NO := Color(1.0, 0.424, 0.424)
const BIRU_PILIH := Color(0.455, 0.71, 0.945)
const OUTFIT_HERO := {"ECHO": ["Female", ""], "INO": ["Female", "Saturn"], "HOTLINE": ["Male", "Hotline"], "PHANTA": ["Female", "Tutu"],
	"FURY": ["Female", "Tanya"], "REK": ["Male", "Smash"], "ZERO": ["Male", "Zero"], "KAIO": ["Male", "Kyle"]}

var lobi
var _sisa := float(WAKTU)
var _pilih := 0
var _kunci := false
var _tim := []          # [{nama, hero (indeks DATA) atau -1, kunci, t_pilih, t_kunci}]
var _lawan := []
var _kiri: Control
var _tengah: Control
var _kanan: Control
var _isi_tengah: Control
var _lbl_waktu: Label
var _bar := []
var _latar: CanvasLayer
var _potret_besar: TextureRect
var _selesai := false

static func buka(l) -> PilihHeroFO:
	var p := PilihHeroFO.new()
	p.lobi = l
	l.ui.add_child(p)
	return p

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	for c in lobi.ui.get_children():
		if c != self:
			c.set_meta("lobi_vis", c.visible)
			c.visible = false
	_latar = CanvasLayer.new()
	_latar.layer = -2
	add_child(_latar)
	_latar.add_child(UISigma.latar(UISigma.dir() + "bg/SG_UI_Character_bg.png"))
	lobi.panggung.set_latar("hero")
	lobi.panggung.geser_layar = 0.0
	_potret_besar = TextureRect.new()
	_potret_besar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_potret_besar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_potret_besar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_potret_besar.anchor_left = 0.5
	_potret_besar.anchor_right = 0.5
	_potret_besar.anchor_top = 0.1
	_potret_besar.anchor_bottom = 0.98
	_potret_besar.offset_left = -220
	_potret_besar.offset_right = 220
	add_child(_potret_besar)
	_kiri = NguiSigma.akar(self, 0.0, "Kiri")
	_tengah = NguiSigma.akar(self, 0.5, "Tengah")
	_kanan = NguiSigma.akar(self, 1.0, "Kanan")
	_isi_tengah = NguiSigma.wadah(_tengah, "Isi")
	var d := SesiSigma.d
	var bf: Dictionary = SesiSigma.bot_fo if SesiSigma.bot_fo is Dictionary and not SesiSigma.bot_fo.is_empty() else SesiSigma.buat_bot_fo()
	_tim.append({"nama": str(d.get("nama", "Pemain")), "hero": -1, "kunci": false, "saya": true})
	for t in bf.teman:
		_tim.append({"nama": str(t.nama), "hero": -1, "kunci": false, "t_pilih": randf_range(3.0, 14.0), "t_kunci": randf_range(16.0, 30.0)})
	for m in bf.musuh:
		_lawan.append({"nama": str(m.nama), "hero": -1, "kunci": false, "t_kunci": randf_range(8.0, 40.0)})
	_pilih = _hero_awal()
	_atas()
	_gambar()
	UISigma.suara("SFX_UI_Common_Enter")

func _hero_awal() -> int:
	var d := SesiSigma.d
	for i in KarakterSigma.DATA.size():
		var h: Array = KarakterSigma.DATA[i]
		if str(h[3]) == str(d.outfit) and str(h[2]) == str(d.gender):
			return i
	return 0

func _terbuka(i: int) -> bool:
	var h: Array = KarakterSigma.DATA[i]
	var d := SesiSigma.d
	if str(h[5]) == "":
		return true
	if str(h[5]) == "event":
		return d.milik.has(h[3])
	return int(d.level) >= int(str(h[5]).trim_prefix("lv")) or d.milik.has(h[3])

func _atas() -> void:
	# judul mode (TitleBg SG_UI_Common_Modebg 330x36)
	NguiSigma.sp(_kiri, "SG_UI_Common_Modebg", 0, 343, 330, 36, Color.WHITE, 3)
	NguiSigma.teks(_kiri, "FIGHT OUT", 12, 350, 300, 20, Color.WHITE, 3, 2)
	NguiSigma.teks(_kiri, "PIONEER ARENA", 13, 332, 300, 12, Color.WHITE, 3, 2)
	# hitung mundur (CountDown): dua bar 242x16 + kotak angka 80x36
	for s in [-1, 1]:
		NguiSigma.sp(_tengah, "SG_UI_Common_Assets_Frame_Bg", 150 * s, 338, 242, 16, Color(0.412, 0.412, 0.412, 0.7))
		var b := NguiSigma.sp(_tengah, "SG_UI_White", 150 * s, 338, 232, 10)
		_bar.append(b)
	NguiSigma.sp(_tengah, "SG_UI_Cast_Countdownbg", 0, 338, 80, 36)
	_lbl_waktu = NguiSigma.teks(_tengah, str(WAKTU), 0, 338, 80, 20, Color.WHITE, 4, 2)

func _process(delta: float) -> void:
	if _selesai:
		return
	_sisa -= delta
	var t := float(WAKTU) - _sisa
	var ubah := false
	for a in _tim:
		if a.has("saya"):
			continue
		if a.hero < 0 and t >= a.t_pilih:
			a.hero = _hero_bot(a)
			ubah = true
		if not a.kunci and t >= a.t_kunci:
			a.kunci = true
			ubah = true
	for a in _lawan:
		if not a.kunci and t >= a.t_kunci:
			a.kunci = true
			a.hero = randi() % KarakterSigma.DATA.size()
			ubah = true
	if _kunci and _semua_kunci() and _sisa > 3.0:
		_sisa = 3.0
	if _sisa <= 0.0:
		_mulai()
		return
	_lbl_waktu.text = str(maxi(0, ceili(_sisa)))
	var f := clampf(_sisa / WAKTU, 0.0, 1.0)
	for b in _bar:
		b.scale.x = f
	if ubah:
		_gambar_tim()

func _hero_bot(a: Dictionary) -> int:
	var dipakai := _tim.map(func(x): return x.hero)
	var bebas := []
	for i in KarakterSigma.DATA.size():
		if not dipakai.has(i):
			bebas.append(i)
	return bebas.pick_random() if not bebas.is_empty() else 0

func _semua_kunci() -> bool:
	for a in _tim + _lawan:
		if not a.kunci:
			return false
	return true

func _gambar() -> void:
	_gambar_tim()
	_gambar_tengah()
	_tampil_model()

## Kiri & kanan (UICSChangeHeroPlayerInfoItem / EnemyPlayerInfoItem)
func _gambar_tim() -> void:
	for c in [_kiri, _kanan]:
		for n in c.get_children():
			if n.has_meta("tim"):
				n.queue_free()
	for i in _tim.size():
		var a: Dictionary = _tim[i]
		var w := NguiSigma.wadah(_kiri, "T%d" % i)
		w.set_meta("tim", true)
		var y := 187.0 - 125.0 * i
		var h: int = _pilih if a.has("saya") else int(a.hero)
		if a.has("saya") and not _kunci:
			NguiSigma.sp(w, "SG_UI_Cast_Selecting", 150, y - 33, 300, 66, BIRU_PILIH, 8)
		NguiSigma.sp(w, "SG_UI_Shadow_Px30", 73, y, 120, 120, Color(0.059, 0.753, 0.902, 0.2))
		if h >= 0:
			NguiSigma.ikon(w, _ikon_hero(h), 73, y, 76, 76)
		NguiSigma.sp(w, "SG_UI_Lobby_Advertisement_Frame", 73, y, 79, 79)
		if a.kunci:
			NguiSigma.ikon(w, "SG_Ui_Cast_tickBLUE", 115, y - 20, 28, 28)
		NguiSigma.sp(w, "SG_UI_White", 29, y - 58, 151, 34, Color(0.11, 0.122, 0.196, 0.63), 3)
		NguiSigma.sp(w, "SG_UI_White", 45, y - 58, 28, 28, HIJAU_NO)
		NguiSigma.teks(w, str(i + 1), 45, y - 58, 24, 16, Color(0.229, 0.229, 0.229))
		NguiSigma.teks(w, a.nama, 64, y - 58, 113, 13, Color.WHITE, 3, 2)
	for i in _lawan.size():
		var a: Dictionary = _lawan[i]
		var w := NguiSigma.wadah(_kanan, "L%d" % i)
		w.set_meta("tim", true)
		var y := 187.0 - 125.0 * i
		NguiSigma.sp(w, "SG_UI_Shadow_Px30", -73, y, 120, 120, Color(0.996, 0.431, 0.431, 0.2))
		if a.kunci:
			NguiSigma.ikon(w, _ikon_hero(int(a.hero)), -73, y, 76, 76)
			NguiSigma.ikon(w, "SG_Ui_Cast_tickRED", -115, y - 20, 28, 28)
		else:
			NguiSigma.ikon(w, "SG_UI_EnemyUnselected", -73, y, 76, 76)
		NguiSigma.sp(w, "SG_UI_Lobby_Advertisement_Frame", -73, y, 79, 79)
		NguiSigma.sp(w, "SG_UI_White", -29, y - 58, 151, 34, Color(0.11, 0.122, 0.196, 0.63), 5)
		NguiSigma.sp(w, "SG_UI_White", -45, y - 58, 28, 28, MERAH_NO)
		NguiSigma.teks(w, str(i + 1), -45, y - 58, 24, 16, Color(0.229, 0.229, 0.229))
		NguiSigma.teks(w, a.nama, -64, y - 58, 113, 13, Color.WHITE, 5, 2)

func _ikon_hero(i: int) -> String:
	var p := str(KarakterSigma.DATA[i][4]).replace("SG_Portrait_Character_", "SG_Icon_Character_Item_")
	return p if UISigma.ada(p) else str(KarakterSigma.DATA[i][4])

## Tengah: info hero (CSHeroInfo), deretan hero, tombol.
func _gambar_tengah() -> void:
	NguiSigma.kosongkan(_isi_tengah)
	var h: Array = KarakterSigma.DATA[_pilih]
	NguiSigma.ikon(_isi_tengah, str(h[7][0]), 288, 208, 58, 58)
	NguiSigma.ikon(_isi_tengah, str(h[8][0]), 368, 208, 50, 50)
	NguiSigma.teks(_isi_tengah, str(h[0]), 400, 146, 300, 34, Color.WHITE, 5, 3)
	# Talent Set 1
	NguiSigma.sp(_isi_tengah, "SG_UI_White", 263, 50, 238, 118, Color(0.14, 0.16, 0.25, 0.85))
	NguiSigma.teks(_isi_tengah, "Talent Set 1", 152, 96, 160, 14, Color.WHITE, 3, 2)
	NguiSigma.ikon(_isi_tengah, "SG_Icon_Arrow_New02", 368, 96, 22, 14)
	var lv := ["Lv.2", "Lv.4", "Lv.7"]
	for j in 3:
		var x := 188.0 + 75.0 * j
		NguiSigma.sp(_isi_tengah, "SG_UI_White", x, 40, 56, 56, Color(0.07, 0.08, 0.14, 0.92))
		NguiSigma.ikon(_isi_tengah, "SG_UI_Icon_Lock", x, 46, 22, 26)
		NguiSigma.teks(_isi_tengah, lv[j], x, 20, 50, 10, Color.WHITE, 4, 2)
	if not _kunci:
		# deretan hero (ThirdScrollView): latar 890x180, kartu 0.45 x UICSChangeHeroHeroInfo
		NguiSigma.sp(_isi_tengah, "SG_UI_White", 0, -190, 890, 180, Color(0.184, 0.298, 0.424, 0.75))
		for i in KarakterSigma.DATA.size():
			var x := -389.0 + 111.0 * i
			var d: Array = KarakterSigma.DATA[i]
			NguiSigma.sp(_isi_tengah, "SG_UI_Character_role_bg", x, -190, 110, 158)
			NguiSigma.ikon(_isi_tengah, str(d[4]), x, -190, 98, 147)
			NguiSigma.ikon(_isi_tengah, KarakterSigma.PERAN.get(str(d[1]), "SG_UI_Character_icon_1"), x + 39, -127, 14, 14)
			var buka := _terbuka(i)
			if not buka:
				NguiSigma.sp(_isi_tengah, "SG_UI_White_mask", x, -191, 104, 154, Color(0, 0, 0, 0.5))
				NguiSigma.ikon(_isi_tengah, "SG_UI_Icon_Lock", x, -190, 27, 32, Color(1, 1, 1, 0.7))
			var dipakai := false
			for a in _tim:
				if not a.has("saya") and int(a.hero) == i:
					dipakai = true
			if dipakai:
				NguiSigma.sp(_isi_tengah, "SG_UI_White_mask", x, -191, 104, 154, Color(0, 0, 0, 0.35))
			if i == _pilih:
				NguiSigma.sp(_isi_tengah, "SG_UI_Button_Checked_01", x, -191, 113, 164)
			var ii := i
			NguiSigma.sentuh(_isi_tengah, x, -190, 110, 158, func():
				if not _terbuka(ii):
					UISigma.toast(self, "Hero terbuka di " + str(KarakterSigma.DATA[ii][5]).replace("lv", "Level "))
					return
				_pilih = ii
				UISigma.suara("SFX_UI_Common_Enter")
				_gambar())
		NguiSigma.sp(_isi_tengah, "SG_UI_Btn_02_Big_Normal", 0, -306, 172, 50)
		NguiSigma.teks(_isi_tengah, "PILIH", 0, -305, 149, 22, Color(0.247, 0.247, 0.247))
		NguiSigma.sentuh(_isi_tengah, 0, -306, 178, 56, _konfirmasi)
	else:
		NguiSigma.sp(_isi_tengah, "SG_UI_Btn_01_Big_Normal", 0, -306, 172, 50)
		NguiSigma.teks(_isi_tengah, "BATALKAN PILIHAN", 0, -306, 172, 17, Color.WHITE, 4, 2)
		NguiSigma.sentuh(_isi_tengah, 0, -306, 178, 56, func():
			_kunci = false
			_tim[0].kunci = false
			_gambar())

func _konfirmasi() -> void:
	_kunci = true
	_tim[0].kunci = true
	_tim[0].hero = _pilih
	UISigma.suara("SFX_UI_ClickAction_Lobby_Match_Ready")
	_gambar()

func _tampil_model() -> void:
	var h: Array = KarakterSigma.DATA[_pilih]
	var p = lobi.panggung
	if str(h[3]) == "":
		if p.model:
			p.model.visible = false
		_potret_besar.texture = UISigma.tex(str(h[4]))
		_potret_besar.visible = true
	else:
		_potret_besar.visible = false
		p.tampil(str(h[2]), str(h[3]), {})
		if p.model:
			p.model.visible = true

## Waktu habis: simpan hero pilihan, samakan rupa BOT dengan hero pilihannya, lalu ke pertandingan.
func _mulai() -> void:
	_selesai = true
	if not _kunci:
		_tim[0].hero = _pilih
	var d := SesiSigma.d
	var h: Array = KarakterSigma.DATA[int(_tim[0].hero)]
	if str(h[3]) != "":
		d.gender = str(h[2])
		d.outfit = str(h[3])
	d.hero_fo = str(h[0])
	var bf: Dictionary = SesiSigma.bot_fo
	for i in range(1, _tim.size()):
		var hi: int = int(_tim[i].hero) if int(_tim[i].hero) >= 0 else _hero_bot(_tim[i])
		_rupa(bf.teman[i - 1], hi)
	for i in _lawan.size():
		var hi: int = int(_lawan[i].hero) if int(_lawan[i].hero) >= 0 else randi() % KarakterSigma.DATA.size()
		_rupa(bf.musuh[i], hi)
	SesiSigma.simpan()
	SesiSigma.ke_scene(get_tree(), SesiSigma.path_arena(), SesiSigma.props_arena())

func _rupa(r: Dictionary, hi: int) -> void:
	var h: Array = KarakterSigma.DATA[hi]
	if str(h[3]) != "":
		r.gender = str(h[2])
		r.outfit = str(h[3])
	r.hero = str(h[0])
