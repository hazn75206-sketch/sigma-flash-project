extends HalamanSigma
class_name KarakterSigma
## Halaman HERO sesuai video acuan: DAFTAR HERO (kartu potret 4 kolom, filter SEMUA/Serang/Bertahan/Dukung, "Terbuka 4/8")
## -> DETAIL (nama + deskripsi + skin, model 3D, panel skill aktif/pasif + talenta) dengan tab bawah
## KUSTOMISASI / DETAIL / TALENTA. Potret, ikon skill & ikon peran = sprite asli (SG_UI_Character*, SG_UI_Icon_Skill_*).
## Model 3D memakai set baju yang ada di data: ECHO tidak punya model (ditampilkan potret).

const BIRU_NAMA := Color(0.2, 0.72, 0.92)
const TEKS_KARTU := Color(0.188, 0.184, 0.329)
const PANEL := Color(0.16, 0.2, 0.42, 0.94)
const PERAN := {"serang": "SG_UI_Character_icon_2", "tahan": "SG_UI_Character_icon_3", "dukung": "SG_UI_Character_icon_1"}

## [nama, peran, gender, outfit (model), potret, buka ("" gratis / "lvN" / "event"), deskripsi,
##  [ikon, nama, ket] aktif, [ikon, nama, ket] pasif, skin lain [[nama, outfit atau "", ikon]], hero SkillTPS]
const DATA := [
	["ECHO", "dukung", "Female", "", "SG_Portrait_Character_EHCO", "",
		"ECHO melengkapi kemampuan alaminya dengan teknologi generasi terbaru. Karena itu, dia pemburu terbaik yang pernah kamu temui — atau sial bila berhadapan dengannya.",
		["SG_UI_Icon_Skill_Detect", "Penglihat", "Echo memindai area di sekitarnya dan mendeteksi musuh dalam jangkauan. Musuh terlihat oleh dia dan rekan setimnya."],
		["SG_UI_Icon_Skill_Trace", "Pelacakan", "Musuh meninggalkan jejak kaki untuk kamu ikuti. Echo bisa memakai jejak itu untuk memburu mereka."],
		[["Set Chazinhossauro", "", ""]], ""],
	["INO", "dukung", "Female", "Saturn", "SG_Portrait_Character_INO", "",
		"INO selalu mengikuti tren terbaru media sosial, penuh rasa ingin tahu dan tak pernah berhenti tersenyum. Sangat empatik dan ramah, ia selalu ditemani sahabat setianya: sebuah drone.",
		["SG_UI_Icon_Skill_DOC", "Drone Hidup", "Mengaktifkan drone yang menyembuhkan rekan dalam radius 3,5 m: 17 HP/detik dan 3 EP/detik (maks. 50 EP). Durasi 12 detik."],
		["SG_UI_Icon_Skill_QuickSave", "Penyelamatan", "Ino bisa memanggil drone untuk menyelamatkan rekan yang tumbang."],
		[["Set Dansa", "", ""]], ""],
	["HOTLINE", "serang", "Male", "Hotline", "SG_Portrait_Character_HOTLINE", "",
		"Bagi HOTLINE hanya satu hal yang penting: bertanding. Apa pun jenis kompetisinya, ia pasti ikut. Kini ia mengincar trofi Sigma dan siap mempertaruhkan segalanya demi hadiah utama.",
		["SG_ui_icon_skill_Excitant", "Stimulan", "Memakai sebagian HP untuk menambah kecepatan gerak 45% selama 6,5 detik. Menghapus semua efek perlambatan."],
		["SG_ui_icon_skill_selfhealing", "Hipermetabolisme", "3 detik setelah keluar dari pertarungan, memulihkan 2 HP per detik. Durasi 100 detik."],
		[["Set Solta o Grave", "", ""]], "Hotline"],
	["PHANTA", "tahan", "Female", "Tutu", "SG_Portrait_Character_TUTU", "",
		"Seniman sejati, suka menyendiri dan mendambakan kebebasan serta emosi besar. PHANTA berkepribadian kuat dan sangat tertarik pada segala yang menantang dan indah.",
		["SG_UI_Icon_Skill_SkillSmoke", "Ahli Asap", "Melempar granat asap yang membentuk kabut berjari-jari 5 m selama 10 detik."],
		["SG_UI_Icon_Skill_UpPace", "Ritme Cepat", "Kecepatan gerak +40% selama 4 detik saat menerima serangan."],
		[["Set Elang Cepat", "", ""], ["Kucing Neurotik", "Cat", "SG_Icon_avatar_cat_F"]], "Tutu"],
	["FURY", "serang", "Female", "Tanya", "SG_Portrait_Character_TANYA", "lv3",
		"Kegemarannya pada bahan peledak membuat FURY terkenal di sekolahnya. Salah satu semboyannya: \"tidak ada masalah yang tak bisa dibereskan dinamit.\"",
		["SG_UI_Icon_Skill_CBU", "Bom Serpihan", "Melempar sekumpulan bom yang memberi 18 kerusakan tiap 0,4 detik dalam radius 6 m. Durasi 7 detik."],
		["SG_UI_Icon_Skill_Grenadiers", "Terorganisir", "Melempar granat lebih jauh, lebih cepat, dan lebih presisi."],
		[], "Tanya"],
	["REK", "serang", "Male", "Smash", "SG_Portrait_Character_SMASH", "lv7",
		"Kapten tim dan kekuatan alam yang tak terbendung. Banyak orang tak sabar melihat apa yang akan diraih REK di Sigma.",
		["SG_UI_Icon_Skill_BusterBall", "Kecepatan Terminal", "Memunculkan bola yang meledak saat menabrak musuh, memberi 50 sampai 100 kerusakan."],
		["SG_UI_Icon_Skill_BusterMark", "Penandaan", "Menandai musuh yang terkena sehingga terlihat jelas."],
		[["Set Teknisi", "", ""]], "Smash"],
	["ZERO", "dukung", "Male", "Zero", "SG_Portrait_Character_ZERO", "event",
		"Introspektif, serius, dan misterius, ia dikenal sebagai orang dengan \"nol\" kata. Kostumnya bersimbol aneh, isyarat kekuatan misterius ZERO. Tak seorang pun pernah melihat wajah di balik topengnya.",
		["SG_UI_Icon_Skill_Block", "Di Bawah Nol", "Memanggil perisai magnetik yang mendorong pemain dalam jangkauannya. Perisai punya 300 HP dan bertahan 8 detik."],
		["SG_UI_Icon_Skill_Spacewalk", "Nol Benturan", "Zero tidak menerima kerusakan atau guncangan saat mendarat dari tempat tinggi, termasuk dari parasut."],
		[["Set Patroli Malam", "", ""]], "Zero"],
	["KAIO", "tahan", "Male", "Kyle", "SG_Portrait_Character_KYLE", "event",
		"KAIO tenang dan pendiam. Ahli strategi cemerlang yang sangat pandai melindungi rekannya. Cukup berada di dekatnya, timnya sudah merasa lebih aman.",
		["SG_UI_Icon_Skill_SD", "Pelindung", "Membuat perisai berjari-jari 6 m yang menahan serangan dari luar. Durasi 8 detik."],
		["SG_UI_Icon_Skill_DefBuff", "Tekad", "Mengurangi 15% kerusakan dari musuh (kecuali tembakan ke kepala)."],
		[["Set Raptor Warna", "", ""]], "Kyle"],
]
## dipakai halaman lain (profil): kode set baju hero
const HERO := ["Kyle", "Zero", "Smash", "Hotline", "Tutu", "Tanya", "Saturn"]
const TALENTA := [[2, 3], [4, 5, 6], [7, 8]]
## format lama untuk halaman lain (toko): [gender, nama, potret, "", deskripsi, kode set]
static var KARAKTER := _format_lama()

static func _format_lama() -> Array:
	var a := []
	for h in DATA:
		a.append([h[2], h[0], h[4], "", h[6], h[3]])
	return a

var _mode := "daftar"           ## daftar / detail / kustom / talenta
var _filter := ""
var _pilih := 0
var _kiri: Control
var _tengah: Control
var _kanan: Control
var _isi: Control
var _strip: Control
var _latar: CanvasLayer
var _geser := 0.0
var _tekan := Vector2.INF
var _seret := false
var _talenta_pilih := -1

func _init() -> void:
	judul = "DAFTAR HERO"

func _ready() -> void:
	super._ready()
	_latar = CanvasLayer.new()
	_latar.layer = -2
	add_child(_latar)
	_latar.add_child(UISigma.latar(UISigma.dir() + "bg/SG_UI_Character_bg.png"))
	lobi.panggung.set_latar("hero")
	_kiri = NguiSigma.akar(self, 0.0, "Kiri")
	_tengah = NguiSigma.akar(self, 0.5, "Tengah")
	_kanan = NguiSigma.akar(self, 1.0, "Kanan")
	_isi = Control.new()
	_isi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_isi)
	_isi.set_anchors_preset(Control.PRESET_FULL_RECT)
	buat_atas()
	_pilih = _hero_dipakai()
	_tampil_daftar()

func tutup() -> void:
	if _mode != "daftar":
		_tampil_daftar()
		return
	if lobi.panggung.model:
		lobi.panggung.model.visible = true
	var d := SesiSigma.d
	lobi.panggung.tampil(d.gender, d.outfit, SesiSigma.pakaian())
	super.tutup()

func _unhandled_input(e: InputEvent) -> void:
	if _mode != "daftar":
		super._unhandled_input(e)

func _bersih() -> void:
	for w in [_kiri, _tengah, _kanan]:
		NguiSigma.kosongkan(w)

func _judul(t: String) -> void:
	judul = t
	for c in get_children():
		if c is HBoxContainer:
			for l in c.get_children():
				if l is Label:
					(l as Label).text = t



func _terbuka(i: int) -> bool:
	var h: Array = DATA[i]
	var d := SesiSigma.d
	if str(h[5]) == "":
		return true
	if str(h[5]) == "event":
		return d.milik.has(h[3])
	return int(d.level) >= int(str(h[5]).trim_prefix("lv")) or d.milik.has(h[3])

func _syarat(i: int) -> String:
	var b := str(DATA[i][5])
	return "Terbuka di Event" if b == "event" else "Terbuka di Lv. %s" % b.trim_prefix("lv")

func _hero_dipakai() -> int:
	var d := SesiSigma.d
	for i in DATA.size():
		var h: Array = DATA[i]
		if h[3] != "" and h[2] == d.gender and (d.outfit == h[3] or (h[0] == "PHANTA" and d.outfit == "Cat")):
			return i
	return 0

func _jumlah_terbuka() -> int:
	var n := 0
	for i in DATA.size():
		if _terbuka(i):
			n += 1
	return n



## DAFTAR HERO (video): "Terbuka x/8" kiri atas, filter kanan atas, kartu 227x340, 4 kolom, digulir vertikal.
func _tampil_daftar() -> void:
	_mode = "daftar"
	_bersih()
	_judul("DAFTAR HERO")
	if lobi.panggung.model:
		lobi.panggung.model.visible = false
	lobi.panggung.sembunyi_objek()
	if lobi.panggung.model:
		lobi.panggung.model.visible = false
	NguiSigma.teks(_kiri, "Terbuka %d/%d" % [_jumlah_terbuka(), DATA.size()], 262, 248, 260, 19, Color.WHITE, 4, 2)
	# filter
	NguiSigma.sp(_tengah, "SG_UI_White", 248, 258, 504, 42, Color(0.13, 0.15, 0.3, 0.92))
	var f := ["", "serang", "tahan", "dukung"]
	for k in 4:
		var x := 62.0 + 126.0 * k
		if f[k] == _filter:
			NguiSigma.gradien(_tengah, x, 258, 126, 42, Color(0.26, 0.82, 0.9), Color(0.4, 0.92, 0.5), Vector2(1, 0))
		var warna := Color(0.224, 0.231, 0.322) if f[k] == _filter else Color(0.929, 0.937, 1.0)
		if k == 0:
			NguiSigma.teks(_tengah, "SEMUA", x, 258, 120, 21, warna, 4, 0 if f[k] == _filter else 2)
		else:
			NguiSigma.ikon(_tengah, PERAN[f[k]], x, 258, 30, 30, warna)
		var fk: String = f[k]
		NguiSigma.sentuh(_tengah, x, 258, 126, 44, func():
			_filter = fk
			_geser = 0.0
			_tampil_daftar())
	# kartu
	var klip := Control.new()
	klip.clip_contents = true
	klip.mouse_filter = Control.MOUSE_FILTER_STOP
	klip.position = NguiSigma.pos(1, 0, 222, 1200, 600)
	klip.size = Vector2(1200, 600)
	_tengah.add_child(klip)
	klip.gui_input.connect(_input_daftar.bind(klip))
	_strip = Control.new()
	_strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_strip.position = Vector2(600, 222)
	klip.add_child(_strip)
	var n := 0
	for i in DATA.size():
		if _filter != "" and DATA[i][1] != _filter:
			continue
		_kartu(i, -421.0 + 280.4 * (n % 4), -7.0 - 382.0 * (n / 4))
		n += 1
	_strip.position.y = 222 + _geser

func _kartu(i: int, x: float, y: float) -> void:
	var h: Array = DATA[i]
	var buka := _terbuka(i)
	NguiSigma.sp(_strip, "SG_UI_White", x, y, 227, 340, Color(0.36, 0.72, 0.98))
	NguiSigma.sp(_strip, "SG_UI_White", x, y + 2, 219, 332, Color(0.34, 0.33, 0.72))
	NguiSigma.ikon(_strip, h[4], x, y + 30, 219, 276)
	if not buka:
		NguiSigma.sp(_strip, "SG_UI_White", x, y, 219, 332, Color(0.1, 0.12, 0.3, 0.55))
		NguiSigma.ikon(_strip, "SG_UI_Icon_Lock", x - 88, y + 140, 26, 30, Color(0.85, 0.85, 0.9))
	else:
		NguiSigma.sp(_strip, "SG_UI_White", x - 80, y + 138, 48, 36, Color(0.95, 0.96, 1.0))
		NguiSigma.sp(_strip, "SG_UI_White", x - 80, y + 138, 42, 30, Color(0.62, 0.65, 0.74))
		NguiSigma.teks(_strip, "01", x - 80, y + 138, 50, 21, Color(0.2, 0.22, 0.34), 4)
		NguiSigma.sp(_strip, "SG_UI_White", x, y - 141, 219, 50, Color(0.97, 0.97, 0.99))
		NguiSigma.ikon(_strip, "SG_UI_Character_AwakenTipIcon02", x - 87, y - 141, 26, 28, Color(0.25, 0.25, 0.3))
		NguiSigma.teks(_strip, h[0], x + 10, y - 141, 180, 22, TEKS_KARTU, 4)
		if i == _hero_dipakai():
			NguiSigma.ikon(_strip, "SG_UI_Character_icon_home", x + 88, y - 92, 34, 32)
	NguiSigma.ikon(_strip, PERAN[h[1]], x + 88, y + 138, 28, 28, Color(1, 1, 1, 0.9 if buka else 0.6))
	if not buka:
		NguiSigma.sp(_strip, "SG_UI_White", x, y - 141, 219, 50, Color(0.55, 0.57, 0.7, 0.85))
		NguiSigma.ikon(_strip, "SG_UI_Character_AwakenTipIcon02", x - 87, y - 141, 26, 28, Color(0.25, 0.25, 0.3))
		NguiSigma.teks(_strip, h[0], x + 10, y - 141, 180, 22, TEKS_KARTU, 4)

func _maks_geser() -> float:
	var n := 0
	for h in DATA:
		if _filter == "" or h[1] == _filter:
			n += 1
	return maxf(0.0, ((n + 3) / 4) * 382.0 - 560.0)

func _input_daftar(e: InputEvent, klip: Control) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_tekan = e.position
			_seret = false
		else:
			if not _seret and _tekan != Vector2.INF:
				_ketuk_daftar(e.position)
			_tekan = Vector2.INF
		klip.accept_event()
	elif e is InputEventMouseMotion and (e.button_mask & MOUSE_BUTTON_MASK_LEFT) and _tekan != Vector2.INF:
		if absf(e.position.y - _tekan.y) > 10.0:
			_seret = true
		if _seret:
			_geser = clampf(_geser - e.relative.y, 0.0, _maks_geser())
			_strip.position.y = 222 + _geser
		klip.accept_event()

func _ketuk_daftar(p: Vector2) -> void:
	var u := Vector2(p.x - 600.0, -(p.y - 222.0 - _geser))
	var n := 0
	for i in DATA.size():
		if _filter != "" and DATA[i][1] != _filter:
			continue
		var x := -421.0 + 280.4 * (n % 4)
		var y := -7.0 - 382.0 * (n / 4)
		if absf(u.x - x) <= 113.0 and absf(u.y - y) <= 170.0:
			UISigma.suara("SFX_UI_Common_Enter")
			_pilih = i
			_tampil_detail()
			return
		n += 1



func _model_hero(geser: float, skin := "") -> void:
	var h: Array = DATA[_pilih]
	var p = lobi.panggung
	p.sembunyi_objek()
	p.geser_layar = geser
	var o: String = skin if skin != "" else str(h[3])
	if o == "":
		if p.model:
			p.model.visible = false
		var x := geser * 1667.0
		NguiSigma.ikon(_tengah, h[4], x, 0, 330, 494)
		return
	var d := SesiSigma.d
	if _hero_dipakai() == _pilih and d.gender == h[2] and skin == "":
		p.tampil(d.gender, d.outfit, SesiSigma.pakaian())
	else:
		p.tampil(h[2], o, {})
	if p.model:
		p.model.visible = true
	p.pose_lobi()

func _tab_bawah(aktif: int) -> void:
	var t := [["SG_UI_Character_icon_clothes", "Kustomisasi"], ["SG_UI_Character_icon_role", "Detail"], ["SG_UI_Character_icon_gift", "Talenta"]]
	for k in 3:
		var x := 70.0 + 145.0 * k
		if k == aktif:
			NguiSigma.gradien(_kiri, x, -324, 142, 44, Color(0.26, 0.6, 0.95), Color(0.4, 0.92, 0.5), Vector2(1, 0))
		else:
			NguiSigma.sp(_kiri, "SG_UI_White", x, -324, 142, 44, Color(0.13, 0.16, 0.32, 0.92))
		NguiSigma.ikon(_kiri, t[k][0], x - 46, -324, 28, 26, Color.WHITE)
		NguiSigma.teks(_kiri, t[k][1], x + 14, -324, 100, 15 if k == 0 else 17, Color.WHITE if k != aktif else Color(0.12, 0.15, 0.3), 4, 2 if k != aktif else 0)
		var kk := k
		NguiSigma.sentuh(_kiri, x, -324, 144, 48, func(): [_tampil_kustom, _tampil_detail, _tampil_talenta][kk].call())



## DETAIL (video): pita nama 490 px + ikon peran + "01", deskripsi, kartu skin, model tengah, panel skill kanan.
func _tampil_detail() -> void:
	_mode = "detail"
	_bersih()
	_judul("DETAIL")
	var h: Array = DATA[_pilih]
	_model_hero(0.0)
	_kepala_hero(h)
	# skin
	var skin: Array = [[h[0], h[3], ""]] + h[9]
	var x := 240.0
	for k in skin.size():
		var s: Array = skin[k]
		var utama := k == 0
		var w := 136.0 if utama else 112.0
		var tg := 176.0 if utama else 142.0
		var punya: bool = utama or (str(s[1]) != "" and SesiSigma.d.milik.has(s[1]))
		NguiSigma.sp(_kiri, "SG_UI_White", x, -27, w + 4, tg + 4, Color(0.8, 0.9, 1.0) if utama else Color(0.36, 0.72, 0.98))
		NguiSigma.sp(_kiri, "SG_UI_White", x, -27, w, tg, Color(0.17, 0.33, 0.55))
		var ik: String = str(s[2]) if str(s[2]) != "" else ("SG_Icon_avatar_" + str(h[3]) if utama and UISigma.ada("SG_Icon_avatar_" + str(h[3])) else str(h[4]))
		var g := NguiSigma.ikon(_kiri, ik, x, -18, w - 8, tg - 30)
		if not punya:
			g.modulate = Color(0.55, 0.55, 0.65)
			NguiSigma.sp(_kiri, "SG_UI_White", x, 4, w - 8, 22, Color(0.95, 0.95, 1, 0.9))
			NguiSigma.teks(_kiri, "Belum punya", x, 4, w - 10, 13, TEKS_KARTU, 4)
		NguiSigma.sp(_kiri, "SG_UI_White", x, -27 - tg * 0.5 + 12, w, 24, Color(0.08, 0.12, 0.25, 0.8))
		NguiSigma.teks(_kiri, s[0], x - w * 0.5 + 6, -27 - tg * 0.5 + 12, w - 10, 13, Color.WHITE, 3, 2)
		if utama:
			NguiSigma.ikon(_kiri, "SG_UI_Character_useIcon", x + w * 0.5 - 12, -27 - tg * 0.5 + 12, 18, 18)
			NguiSigma.sp(_kiri, "SG_UI_Btn_0102_Small_Disable", x, -148, 88, 32)
			NguiSigma.teks(_kiri, "Dipakai", x, -148, 80, 14, Color(0.4, 0.4, 0.45), 4)
		else:
			var ss: Array = s
			NguiSigma.sentuh(_kiri, x, -27, w, tg, func(): _ketuk_skin(ss))
		x += (w * 0.5 + 6 + 56) if utama else (w + 8)
	if skin.size() > 1:
		NguiSigma.ikon(_kiri, "SG_Icon_Arrow_New", x - 40, -27, 18, 26, Color.WHITE)
	# status bawah model
	var buka := _terbuka(_pilih)
	if not buka:
		NguiSigma.sp(_tengah, "SG_UI_White", 0, -323, 270, 34, Color(0.13, 0.16, 0.32, 0.9))
		NguiSigma.ikon(_tengah, "SG_UI_Icon_Lock", -110, -323, 20, 23)
		NguiSigma.teks(_tengah, _syarat(_pilih), 10, -323, 240, 17, Color.WHITE, 4, 2)
	elif _hero_dipakai() == _pilih:
		NguiSigma.teks(_tengah, "SEDANG TAMPIL", 0, -323, 300, 24, Color.WHITE, 4, 3)
	else:
		NguiSigma.sp(_tengah, "SG_UI_Btn_02_Mid_Normal", 0, -323, 186, 36)
		NguiSigma.teks(_tengah, "TAMPILKAN DI LOBI", 0, -323, 170, 13, Color(0.06, 0.29, 0.13), 4)
		NguiSigma.sentuh(_tengah, 0, -323, 190, 42, _pakai_hero)
	_panel_skill(h, buka)
	_tab_bawah(1)

func _kepala_hero(h: Array) -> void:
	NguiSigma.gradien(_kiri, 250, 255, 500, 38, Color(0.22, 0.75, 0.92), Color(0.2, 0.62, 0.9, 0.6), Vector2(1, 0))
	NguiSigma.sp(_kiri, "SG_UI_White", 32, 255, 42, 38, Color(0.25, 0.65, 0.55))
	NguiSigma.ikon(_kiri, PERAN[h[1]], 32, 255, 30, 30)
	NguiSigma.teks(_kiri, h[0], 92, 257, 300, 38, Color.WHITE, 3, 3)
	if _terbuka(_pilih):
		NguiSigma.sp(_kiri, "SG_UI_White", 440, 256, 48, 36, Color(0.95, 0.96, 1.0))
		NguiSigma.sp(_kiri, "SG_UI_White", 440, 256, 42, 30, Color(0.62, 0.65, 0.74))
		NguiSigma.teks(_kiri, "01", 440, 257, 46, 19, Color(0.2, 0.22, 0.34), 4)
	var l := NguiSigma.teks(_kiri, h[6], 14, 214, 360, 15, Color.WHITE, 0, 1, true)
	l.size.y = 90

func _panel_skill(h: Array, buka: bool) -> void:
	var cx := -186.0
	NguiSigma.sp(_kanan, "SG_UI_White", cx, -12, 347, 600, Color(0.55, 0.75, 1.0, 0.7))
	NguiSigma.sp(_kanan, "SG_UI_White", cx, -16, 335, 588, PANEL)
	NguiSigma.sp(_kanan, "SG_UI_White", cx, 276, 335, 20, Color(0.93, 0.95, 1.0))
	var y := 200.0
	for k in 2:
		var s: Array = h[7 + k]
		NguiSigma.sp(_kanan, "SG_UI_Character_Icon_Bg1" if k == 0 else "SG_UI_Character_Icon_Bg2", cx - 106, y, 76, 72)
		NguiSigma.ikon(_kanan, s[0], cx - 106, y, 50, 50)
		NguiSigma.teks(_kanan, s[1], cx - 58, y + 16, 260, 23, Color.WHITE, 3, 2)
		NguiSigma.sp(_kanan, "SG_UI_Character_label_Bg", cx - 22, y - 13, 72, 24, Color(0.376, 0.404, 0.988) if k == 0 else Color(0.333, 0.337, 0.451))
		NguiSigma.teks(_kanan, "Aktif" if k == 0 else "Pasif", cx - 22, y - 13, 70, 16, Color.WHITE, 4, 1)
		var ket := NguiSigma.teks(_kanan, s[2], cx - 152, y - 52, 304, 15, Color(0.82, 0.86, 0.96), 0, 0, true)
		ket.size.y = 70
		y -= 168.0
	if buka:
		NguiSigma.sp(_kanan, "SG_UI_White", cx, -165, 292, 152, Color(0.1, 0.13, 0.27, 0.9))
		NguiSigma.sp(_kanan, "SG_UI_White", cx, -125, 180, 28, Color(0.36, 0.38, 0.5))
		NguiSigma.teks(_kanan, "Talenta", cx, -125, 170, 17, Color.WHITE, 4, 1)
		for k in 3:
			var x := cx - 80 + 80 * k
			NguiSigma.sp(_kanan, "SG_UI_White", x, -190, 64, 64, Color(0.07, 0.09, 0.18))
			NguiSigma.ikon(_kanan, "SG_UI_Icon_Lock", x, -184, 20, 24)
			NguiSigma.teks(_kanan, "Lv.%d" % [2, 4, 7][k], x, -210, 60, 11, Color.WHITE, 4, 1)
		NguiSigma.sentuh(_kanan, cx, -165, 292, 152, _tampil_talenta)

func _ketuk_skin(s: Array) -> void:
	var h: Array = DATA[_pilih]
	if str(s[1]) == "":
		UISigma.toast(lobi.ui, s[0] + ": terbuka di Event")
		return
	_model_hero(0.0, str(s[1]))
	var d := SesiSigma.d
	if not d.milik.has(s[1]):
		UISigma.toast(lobi.ui, s[0] + ": terbuka di Event")
	elif _terbuka(_pilih):
		d.gender = h[2]
		d.outfit = s[1]
		if d.pakaian is Dictionary:
			d.pakaian.erase(h[2])
		SesiSigma.simpan()
		UISigma.toast(lobi.ui, s[0] + " dipakai")

func _pakai_hero() -> void:
	var h: Array = DATA[_pilih]
	if str(h[3]) == "":
		UISigma.toast(lobi.ui, "Model 3D ECHO tidak ada di data game")
		return
	var d := SesiSigma.d
	d.gender = h[2]
	d.outfit = h[3]
	if d.pakaian is Dictionary:
		d.pakaian.erase(h[2])
	SesiSigma.simpan()
	UISigma.suara("SFX_UI_Common_Enter")
	UISigma.toast(lobi.ui, h[0] + " tampil di lobi")
	_tampil_detail()



## TALENTA (video): model kiri, panel kanan "0/200 TINGKATKAN", "SET TALENTA 1", 3 baris (Lv2-3 / Lv4-6 / Lv7-8), "Set bawaan".
func _tampil_talenta() -> void:
	_mode = "talenta"
	_bersih()
	_judul("TALENTA")
	var h: Array = DATA[_pilih]
	_model_hero(-0.27)
	var cx := -186.0
	NguiSigma.sp(_kanan, "SG_UI_White", cx, -10, 200 + 160, 604, Color(0.55, 0.75, 1.0, 0.7))
	NguiSigma.sp(_kanan, "SG_UI_White", cx, -14, 348, 592, PANEL)
	NguiSigma.sp(_kanan, "SG_UI_White", cx - 146, 262, 40, 30, Color(0.62, 0.65, 0.74))
	NguiSigma.teks(_kanan, "01", cx - 146, 263, 40, 16, Color(0.2, 0.22, 0.34), 4)
	NguiSigma.sp(_kanan, "SG_UI_White", cx - 32, 262, 170, 18, Color(0.07, 0.09, 0.18))
	NguiSigma.teks(_kanan, "0/200", cx - 32, 262, 160, 12, Color.WHITE, 4, 1)
	NguiSigma.sp(_kanan, "SG_UI_White", cx + 112, 262, 96, 26, Color(0.4, 0.92, 0.5))
	NguiSigma.teks(_kanan, "TINGKATKAN", cx + 116, 262, 90, 11, Color(0.1, 0.3, 0.15), 4)
	NguiSigma.sentuh(_kanan, cx + 112, 262, 100, 34, func(): UISigma.toast(lobi.ui, "Butuh 200 EXP hero untuk naik level"))
	NguiSigma.sp(_kanan, "SG_UI_White", cx, 218, 330, 40, Color(0.11, 0.14, 0.3))
	NguiSigma.ikon(_kanan, "SG_UI_Character_Icon13", cx - 142, 218, 24, 24)
	NguiSigma.teks(_kanan, "SET TALENTA 1", cx - 124, 218, 220, 15, Color.WHITE, 3, 1)
	NguiSigma.ikon(_kanan, "SG_Icon_Arrow_New02", cx + 140, 218, 18, 12)
	var y := 140.0
	for r in TALENTA.size():
		var baris: Array = TALENTA[r]
		NguiSigma.sp(_kanan, "SG_UI_White", cx, y - 36, 330, 128, Color(0.13, 0.16, 0.33, 0.95))
		NguiSigma.teks(_kanan, str(r + 1), cx - 146, y - 36, 30, 16, Color(0.7, 0.75, 0.9), 4)
		for k in baris.size():
			var x := cx - 20.0 + (k - (baris.size() - 1) * 0.5) * 70.0
			var lv: int = baris[k]
			var on := _talenta_pilih == lv
			NguiSigma.sp(_kanan, "SG_UI_White", x, y - 30, 52, 52, Color(1.0, 0.85, 0.1) if on else Color(0.07, 0.09, 0.18))
			NguiSigma.sp(_kanan, "SG_UI_White", x, y - 30, 46, 46, Color(0.18, 0.2, 0.32))
			NguiSigma.ikon(_kanan, "SG_UI_Icon_Lock", x, y - 24, 18, 22)
			NguiSigma.teks(_kanan, "Lv.%d" % lv, x, y - 46, 50, 10, Color.WHITE, 4, 1)
			NguiSigma.sentuh(_kanan, x, y - 30, 60, 60, func():
				_talenta_pilih = lv
				_tampil_talenta())
		y -= 136.0
	NguiSigma.ikon(_kanan, "SG_UI_Character_useIcon", cx - 80, -280, 20, 20)
	NguiSigma.teks(_kanan, "Set bawaan", cx - 66, -280, 200, 14, Color.WHITE, 3, 1)
	if _talenta_pilih > 0:
		var px := cx - 362.0
		NguiSigma.sp(_kanan, "SG_UI_White", px, 0, 230, 560, Color(0.14, 0.18, 0.38, 0.95))
		NguiSigma.sp(_kanan, "SG_UI_White", px, 200, 56, 56, Color(0.18, 0.2, 0.32))
		NguiSigma.ikon(_kanan, "SG_UI_Icon_Lock", px, 206, 20, 24)
		NguiSigma.teks(_kanan, "Lv.%d" % _talenta_pilih, px, 182, 60, 11, Color.WHITE, 4, 1)
		NguiSigma.teks(_kanan, "Talenta Lv.%d" % _talenta_pilih, px, 140, 210, 17, Color.WHITE, 4, 2)
		var ket := NguiSigma.teks(_kanan, "Terbuka saat %s mencapai level hero %d." % [h[0], _talenta_pilih], px - 100, 100, 200, 13, Color(0.82, 0.86, 0.96), 0, 0, true)
		ket.size.y = 120
		NguiSigma.sp(_kanan, "SG_UI_Btn_0102_Small_Disable", px, -240, 110, 34)
		NguiSigma.teks(_kanan, "AKTIFKAN", px, -240, 100, 13, Color(0.45, 0.45, 0.5), 4)
	_tab_bawah(2)



## KUSTOMISASI (video): kolom kiri BAGIAN/KOLEKSI/GESTUR, kolom ikon bagian, panel isi putih, model di kanan.
var _kat := 0
var _bagian := 0

func _tampil_kustom() -> void:
	_mode = "kustom"
	_bersih()
	_judul("KUSTOMISASI")
	var h: Array = DATA[_pilih]
	_model_hero(0.28)
	NguiSigma.sp(_kiri, "SG_UI_White", 85, 18, 150, 570, Color(0.13, 0.15, 0.3, 0.95))
	var kat := ["BAGIAN", "KOLEKSI", "GESTUR"]
	for k in 3:
		var y := 260.0 - 40.0 * k
		if k == _kat:
			NguiSigma.gradien(_kiri, 85, y, 140, 34, Color(0.26, 0.82, 0.9), Color(0.4, 0.92, 0.5), Vector2(1, 0))
		NguiSigma.teks(_kiri, kat[k], 85, y, 130, 15, Color(0.12, 0.15, 0.3) if k == _kat else Color.WHITE, 4, 0 if k == _kat else 1)
		var kk := k
		NguiSigma.sentuh(_kiri, 85, y, 140, 38, func():
			_kat = kk
			_tampil_kustom())
	NguiSigma.sp(_kiri, "SG_UI_White", 205, 18, 70, 570, Color(0.25, 0.6, 0.92))
	NguiSigma.sp(_kiri, "SG_UI_White", 390, 18, 290, 570, Color(0.9, 0.91, 0.94))
	var d := SesiSigma.d
	if str(h[3]) == "":
		NguiSigma.teks(_kiri, "Model ECHO tidak ada di data game", 390, 200, 270, 14, TEKS_KARTU, 4, 0, true)
		_tab_bawah(0)
		return
	if _kat == 2:
		var y := 250.0
		for e in d.get("emote_milik", []):
			NguiSigma.sp(_kiri, "SG_UI_White", 390, y, 260, 44, Color.WHITE)
			NguiSigma.teks(_kiri, str(e).to_upper(), 290, y, 200, 15, TEKS_KARTU, 3)
			var ee: String = str(e)
			NguiSigma.sentuh(_kiri, 390, y, 260, 46, func(): lobi.panggung.emote(ee))
			y -= 52.0
		if (d.get("emote_milik", []) as Array).is_empty():
			NguiSigma.teks(_kiri, "Belum punya gestur", 390, 200, 260, 15, TEKS_KARTU, 4)
	else:
		var pk_set: Array = SesiSigma.set_pakaian(h[2], h[3])
		var ikon := [pk_set[2], pk_set[3], pk_set[4]] if _kat == 0 else [pk_set[1]]
		for k in ikon.size():
			var y := 250.0 - 66.0 * k
			NguiSigma.sp(_kiri, "SG_UI_White", 205, y, 52, 52, Color(1, 1, 1, 0.9) if k == _bagian else Color(1, 1, 1, 0.25))
			NguiSigma.ikon(_kiri, ikon[k], 205, y, 46, 46)
			var kk := k
			NguiSigma.sentuh(_kiri, 205, y, 60, 60, func():
				_bagian = kk
				_tampil_kustom())
		var b: int = mini(_bagian, ikon.size() - 1)
		NguiSigma.sp(_kiri, "SG_UI_Lobby_Advertisement_Frame", 300, 228, 100, 100)
		NguiSigma.ikon(_kiri, ikon[b], 300, 228, 90, 90)
		NguiSigma.ikon(_kiri, "SG_UI_Character_useIcon", 338, 192, 18, 18)
		NguiSigma.sp(_kiri, "SG_UI_White", 610, -230, 200, 46, Color(0.9, 0.92, 0.97, 0.95))
		NguiSigma.teks(_kiri, "Bawaan", 520, -222, 180, 13, Color(0.25, 0.4, 0.8), 3)
		NguiSigma.teks(_kiri, pk_set[0], 520, -240, 180, 12, TEKS_KARTU, 3)
	_tab_bawah(0)
