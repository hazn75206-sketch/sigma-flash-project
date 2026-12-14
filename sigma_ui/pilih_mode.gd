extends Control
class_name PilihMode
## Layar pilih mode = prefab asli UIGameModeMain (+ UIGameModeCSRankItem 510x494, UIGameModeLongItem 329x500,
## UIGameModeMediumItem 316x246, info UIGameModeCasualInfo). Posisi dicocokkan dengan video acuan.
## Kartu mode: FO-RANK (terkunci Lv.4), FIGHT OUT, TDM (terkunci Lv.6), dan LONE WOLF.

const ABU_INFO := Color(0.82, 0.82, 0.831)
const TEKS_MODE := Color(0.216, 0.212, 0.278)
const HIJAU_PETA := Color(0.29, 0.902, 0.518)
const PIL_PETA := Color(0.216, 0.212, 0.282)
const MASK_KUNCI := Color(0.067, 0.298, 0.467, 0.75)

## [kode, judul, peta, seni, x, y, lebar, tinggi, level_kunci, bisa_atur]
const KARTU := [
	["fo_rank", "FO-RANK", "Pioneer Arena", "bg/SG_Mode_Ranked.jpg", -340, 19, 508, 500, 4, false],
	["fo", "FIGHT OUT", "Pioneer Arena", "bg/SG_Mode_FO.jpg", 88, 19, 327, 500, 0, false],
	["tdm", "TDM", "Samba Town", "bg/SG_Mode_TDM.jpg", 432, 19, 327, 500, 6, true],
	["lone_wolf", "LONE WOLF", "Pilih map", "", 760, 19, 327, 500, 0, false],
]

var lobi
var jendela
var _strip: Control
var _geser := 0.0
var _tekan := Vector2.INF
var _seret := false

static func buka(l, j) -> PilihMode:
	var p := PilihMode.new()
	p.lobi = l
	p.jendela = j
	l.ui.add_child(p)
	return p

func _ready() -> void:
	if SesiSigma.d.mode not in ["fo", "duel"]:
		SesiSigma.d.mode = "fo"
		SesiSigma.simpan()
		lobi.segarkan()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	gui_input.connect(_input_layar)
	var bg := TextureRect.new()
	var gt := GradientTexture2D.new()
	gt.gradient = Gradient.new()
	gt.gradient.set_color(0, Color(0.18, 0.19, 0.36))
	gt.gradient.set_color(1, Color(0.36, 0.45, 0.7))
	gt.fill_from = Vector2(0.5, 0)
	gt.fill_to = Vector2(0.5, 1)
	bg.texture = gt
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	# tabel mode menempel kiri: kartu pertama mulai 73 unit dari tepi kiri (seperti video 16:9)
	var kiri := NguiSigma.akar(self, 0.0, "Kiri")
	var akar_strip := NguiSigma.wadah(kiri, "Akar")
	akar_strip.position.x = 667.0
	_strip = NguiSigma.wadah(akar_strip, "Kartu")
	_gambar()
	var kanan := NguiSigma.akar(self, 1.0, "Kanan")
	NguiSigma.sp(kanan, "SG_UI_Decorate_05", -70, 345, 105, 54, Color(0.05, 0.06, 0.1, 0.9))
	NguiSigma.ikon(kanan, "SG_UI_Common_Window_Close_Icon", -40, 345, 33, 32)
	NguiSigma.sentuh(kanan, -40, 345, 80, 60, tutup)
	# RightBottom: tombol ruang kustom (SG_UI_Mode_Btn_bg 226x48)
	NguiSigma.sp(kanan, "SG_UI_Mode_Btn_bg", -167, -293, 226, 48)
	NguiSigma.ikon(kanan, "SG_UI_Mode_Custom_icon", -228, -293, 40, 36, Color(0.173, 0.165, 0.169))
	NguiSigma.teks(kanan, "KUSTOM", -150, -294, 150, 19, Color(0.173, 0.165, 0.169), 4)
	NguiSigma.sentuh(kanan, -167, -293, 230, 54, func():
		tutup()
		lobi.buka_halaman(RuangKustom.new()))
	# tombol training di kiri KUSTOM
	NguiSigma.sp(kanan, "SG_UI_Mode_Btn_bg", -410, -293, 226, 48)
	var ikon_latihan := _ikon_training()
	if ikon_latihan != "":
		NguiSigma.ikon(kanan, ikon_latihan, -471, -293, 40, 36, Color(0.173, 0.165, 0.169))
		NguiSigma.teks(kanan, "TRAINING", -393, -294, 150, 19, Color(0.173, 0.165, 0.169), 4)
	else:
		NguiSigma.teks(kanan, "TRAINING", -410, -294, 226, 19, Color(0.173, 0.165, 0.169), 4)
	NguiSigma.sentuh(kanan, -410, -293, 230, 54, _mulai_latihan)
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.15)

func tutup() -> void:
	queue_free()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_inside_tree():
		tutup.call_deferred()

func _terkunci(k: Array) -> bool:
	if SesiSigma.dev():
		return false
	if SesiSigma.kunci_terbuka(str(k[0])):
		return false
	return int(SesiSigma.d.level) < int(k[8])

func _ikon_training() -> String:
	for n in ["SG_UI_Mode_Training_icon", "SG_UI_Mode_Training", "SG_UI_Icon_Training"]:
		if UISigma.ada(n):
			return n
	return ""

func _mulai_latihan() -> void:
	UISigma.suara("SFX_UI_Common_Enter")
	SesiSigma.d.mode = "pve"
	SesiSigma.simpan()
	lobi.segarkan()
	tutup()
	lobi._tekan_mulai()

func _gambar() -> void:
	NguiSigma.kosongkan(_strip)
	var d := SesiSigma.d
	for k in KARTU:
		var x: float = k[4]
		var y: float = k[5]
		var w: float = k[6]
		var h: float = k[7]
		var kunci := _terkunci(k)
		var pilih: bool = d.mode == k[0]
		if k[0] == "lone_wolf":
			pilih = d.mode == "duel" and str(d.get("peta_duel", "")) == "lone_wolf"
		var tinggi_info := 108.0 if h > 300 else 84.0
		var tinggi_seni := h - tinggi_info
		var y_seni := y + h * 0.5 - tinggi_seni * 0.5
		NguiSigma.sp(_strip, "SG_UI_White", x, y, w - 8, h - 6, Color(0, 0, 0, 0.5))
		if str(k[3]) != "" and ResourceLoader.exists(UISigma.dir() + str(k[3])):
			var t := UISigma.latar(UISigma.dir() + str(k[3]))
			t.set_anchors_preset(Control.PRESET_TOP_LEFT)
			t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			t.size = Vector2(w - 10, tinggi_seni - 4)
			t.position = NguiSigma.pos(4, x, y_seni - 2, w - 10, tinggi_seni - 4)
			_strip.add_child(t)
		else:
			NguiSigma.gradien(_strip, x, y_seni - 2, w - 10, tinggi_seni - 4, Color(0.3, 0.55, 0.9), Color(0.55, 0.35, 0.85), Vector2(1, 1))
			if k[0] != "lone_wolf":
				NguiSigma.ikon(_strip, "SG_UI_Lobby_icon_1p", x, y_seni, 90, 90)
		# info bawah (UIGameModeCasualInfo)
		var yi := y - h * 0.5 + tinggi_info * 0.5 + 3
		NguiSigma.sp(_strip, "SG_UI_White2", x, yi, w - 10, tinggi_info, ABU_INFO)
		var kiri := x - w * 0.5 + 18
		var tdm_kunci: bool = k[0] == "tdm" and SesiSigma.mode_dikunci("tdm")
		if tdm_kunci:
			NguiSigma.sp(_strip, "SG_UI_White", x, yi + tinggi_info * 0.22, w - 10, 34, MASK_KUNCI)
		NguiSigma.teks(_strip, k[1], kiri, yi + tinggi_info * 0.22, w - 40, 26 if h > 300 else 22, Color(0.45, 0.55, 0.72) if tdm_kunci else TEKS_MODE, 3)
		var lebar_pil := 30.0 + str(k[2]).length() * 11.5
		NguiSigma.sp(_strip, "SG_UI_Background_Mapmode", kiri - 6 + lebar_pil * 0.5, yi - tinggi_info * 0.2, lebar_pil, 34, PIL_PETA)
		NguiSigma.teks(_strip, k[2], kiri + 6, yi - tinggi_info * 0.2, lebar_pil, 18, HIJAU_PETA, 3)
		if k[9]:
			NguiSigma.sp(_strip, "SG_UI_White", x + w * 0.5 - 30, yi - tinggi_info * 0.2, 34, 34, Color(0.259, 0.659, 0.949))
			NguiSigma.ikon(_strip, "SG_UI_Icon_Switch", x + w * 0.5 - 30, yi - tinggi_info * 0.2, 22, 22)
		if not kunci and SesiSigma.mode_dikunci(str(k[0])):
			NguiSigma.ikon(_strip, "SG_UI_Icon_Lock", x, 44.0, 46, 54)
			NguiSigma.teks(_strip, "DIKUNCI", x, 0.0, 200, 26, Color.WHITE, 4, 2)
		if kunci:
			var ly := 83.0 if w > 400 else 44.0
			NguiSigma.ikon(_strip, "SG_UI_Icon_Lock", x, ly, 46, 54)
			NguiSigma.teks(_strip, "Level %d" % int(k[8]), x, ly - 44, 200, 28, Color.WHITE, 4, 2)
		# bingkai (StretchBox) / sorot kuning bila terpilih
		NguiSigma.sp(_strip, "SG_UI_Bg_ModeMap_StretchBox", x, y, w + 2, h + 2)
		if pilih:
			NguiSigma.sp(_strip, "SG_UI_Character_HightLight02", x, y - 2, w + 16, h + 20)
	_strip.position.x = -_geser

func _maks_geser() -> float:
	var lebar_layar := get_viewport_rect().size.x / NguiSigma.K
	return maxf(0.0, 760.0 + 164.0 + 30.0 + 667.0 - lebar_layar)

func _input_layar(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_tekan = e.position
			_seret = false
		else:
			if not _seret and _tekan != Vector2.INF:
				_ketuk(e.position)
			_tekan = Vector2.INF
	elif e is InputEventMouseMotion and (e.button_mask & MOUSE_BUTTON_MASK_LEFT) and _tekan != Vector2.INF:
		if absf(e.position.x - _tekan.x) > 12.0:
			_seret = true
		if _seret:
			_geser = clampf(_geser - e.relative.x / NguiSigma.K, 0.0, _maks_geser())
			_strip.position.x = -_geser

func _ketuk(p: Vector2) -> void:
	var vp := get_viewport_rect().size
	var u := Vector2(p.x / NguiSigma.K - 667.0, -(p.y - vp.y * 0.5) / NguiSigma.K)
	u.x += _geser
	for k in KARTU:
		var x: float = k[4]
		var y: float = k[5]
		if absf(u.x - x) <= float(k[6]) * 0.5 and absf(u.y - y) <= float(k[7]) * 0.5:
			_pilih(k, u)
			return

func _pilih(k: Array, u: Vector2) -> void:
	var d := SesiSigma.d
	if _terkunci(k):
		UISigma.toast(self, "Terbuka di Level %d" % int(k[8]))
		return
	if SesiSigma.mode_dikunci(str(k[0])):
		UISigma.toast(self, "Mode ini sedang dikunci oleh Limited Studio")
		return
	if k[0] == "lone_wolf":
		UISigma.suara("SFX_UI_Common_Enter")
		d.mode = "duel"
		d.peta_duel = "lone_wolf"
		SesiSigma.simpan()
		lobi.segarkan()
		tutup()
		jendela.pertandingan()
		return
	UISigma.suara("SFX_UI_Common_Enter")
	d.mode = k[0]
	if k[0] == "fo_rank" or k[0] == "tdm":
		SesiSigma.buat_bot_fo()
	SesiSigma.simpan()
	lobi.segarkan()
	var yi: float = float(k[5]) - float(k[7]) * 0.5 + 45.0
	if k[9] and u.x > float(k[4]) + float(k[6]) * 0.5 - 60.0 and absf(u.y - yi) < 40.0:
		tutup()
		jendela.pertandingan()
		return
	tutup()
