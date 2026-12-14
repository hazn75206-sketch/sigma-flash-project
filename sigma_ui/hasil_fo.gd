extends CanvasLayer
class_name HasilFO
## Layar sesudah Fight Out di lobi, urutan seperti video gameplay asli:
## 1) SELAMAT (prefab UIMatchResultRewardWnd): kartu "Hero's Growth" + level hero & bar EXP, kotak "Hadiah" emas & EXP,
##    "Ketuk untuk Melanjutkan".
## 2) Naik level akun (UILevelUp): pita biru + jajaran genjang putih "04 LEVEL", "Terbuka" + ikon fitur,
##    "Klik di area kosong manapun untuk mengambil hadiah naik level".
## 3) "Hadiah Level Up": kartu emas x150.

const KUNING := Color(0.937, 0.945, 0.0)
const ABU := Color(0.808, 0.851, 0.882)
const HADIAH_LEVEL := 150
## fitur yang terbuka di level tertentu (video: level 4 membuka RANK)
const TERBUKA := {4: ["SG_UI_Lobby_Btn_Rank_Enterance", "RANK"], 6: ["SG_UI_Lobby_Btn_Rank_Enterance", "TDM"]}

var lobi
var r: Dictionary
var _akar: Control
var _tahap := 0
var _level_ke := 0

static func buka(l, hasil: Dictionary) -> HasilFO:
	var h := HasilFO.new()
	h.lobi = l
	h.r = hasil
	h.layer = 40
	l.add_child(h)
	return h

func _ready() -> void:
	_akar = Control.new()
	_akar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_akar.mouse_filter = Control.MOUSE_FILTER_STOP
	_akar.theme = UISigma.tema()
	add_child(_akar)
	_akar.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			_lanjut())
	_selamat()

func _bersih() -> void:
	for c in _akar.get_children():
		c.queue_free()

func _lanjut() -> void:
	match _tahap:
		1:
			if int(r.get("naik", 0)) > 0:
				_level_ke = int(SesiSigma.d.level) - int(r.naik) + 1
				_naik_level()
			else:
				queue_free()
		2:
			_hadiah_level()
		3:
			if _level_ke < int(SesiSigma.d.level):
				_level_ke += 1
				_naik_level()
			else:
				if lobi:
					UISigma.toast(lobi.ui, "Kamu mendapatkan Emas x%d" % HADIAH_LEVEL)
				queue_free()

## 1) SELAMAT
func _selamat() -> void:
	_tahap = 1
	_bersih()
	var bg := TextureRect.new()
	var gt := GradientTexture2D.new()
	gt.gradient = Gradient.new()
	gt.gradient.set_color(0, Color(0.235, 0.255, 0.533))
	gt.gradient.set_color(1, Color(0.18, 0.2, 0.42))
	gt.fill_from = Vector2(0.5, 0)
	gt.fill_to = Vector2(0.5, 1)
	bg.texture = gt
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_akar.add_child(bg)
	# sudut putih-biru (LeftCorner / RightCorner)
	var ki := NguiSigma.akar(_akar, 0.0, "Kiri")
	NguiSigma.sp(ki, "SG_UI_White", 60, 372, 400, 8, Color(0.95, 0.97, 1.0), 3)
	NguiSigma.sp(ki, "SG_UI_Bg_Common_Congrat_01", 66, 352, 236, 12)
	var ka := NguiSigma.akar(_akar, 1.0, "Kanan")
	NguiSigma.sp(ka, "SG_UI_White", -200, -372, 420, 8, Color(0.95, 0.97, 1.0), 5)
	NguiSigma.sp(ka, "SG_UI_Bg_Common_Congrat_01", -150, -346, 306, 12, Color(0.4, 0.75, 1.0))
	var t := NguiSigma.akar(_akar, 0.5, "Isi")
	NguiSigma.teks(t, "SELAMAT", 0, 236, 600, 46, KUNING, 4, 3)
	# Hero's Growth
	NguiSigma.teks(t, "Hero's Growth", -503, 162, 220, 17, ABU, 3, 2)
	var hero: Array = _hero()
	NguiSigma.sp(t, "SG_UI_QualitySlotBg_03", -403, -21, 205, 296)
	if hero.size() > 4 and UISigma.ada(str(hero[4])):
		NguiSigma.ikon(t, str(hero[4]), -403, 4, 196, 246)
	NguiSigma.sp(t, "SG_UI_White3", -403, -133, 196, 48, Color(0.97, 0.97, 0.99))
	NguiSigma.teks(t, str(hero[0]) if hero.size() > 0 else "", -403, -133, 190, 20, Color(0.1, 0.1, 0.16), 4)
	var lv := int(r.get("hero_lv", 1))
	NguiSigma.sp(t, "SG_UI_Characterskillicon_04", -487, -213, 40, 35)
	NguiSigma.teks(t, "%02d" % lv, -487, -211, 40, 16, Color.WHITE, 4, 2)
	if bool(r.get("hero_naik", false)):
		NguiSigma.teks(t, "UP", -490, -188, 30, 10, Color(0.275, 0.761, 0.506), 4, 2)
	NguiSigma.sp(t, "SG_UI_White", -373, -206, 148, 30, Color(0.424, 0.522, 0.624))
	NguiSigma.sp(t, "SG_UI_White", -373, -215, 140, 8, Color(0.053, 0.065, 0.123))
	var ex := int(r.get("hero_exp", 0))
	var maks := 200
	var isi := 140.0 * clampf(float(ex) / maks, 0.02, 1.0)
	NguiSigma.sp(t, "SG_UI_White", -443 + isi * 0.5, -215, isi, 6, Color(0.992, 0.898, 0.263))
	NguiSigma.teks(t, "%d  /  %d" % [ex, maks], -400, -199, 120, 11, Color.WHITE, 4, 2)
	# Hadiah
	NguiSigma.teks(t, "Hadiah", -229, 162, 200, 17, ABU, 3, 2)
	var item := [["SG_Icon_Signin_Gold_big", int(r.get("emas", 0))], ["SG_Icon_Exp_big", int(r.get("exp", 0))]]
	for i in item.size():
		var x := -167.0 + 139.0 * i
		NguiSigma.sp(t, "SG_UI_QualitySlotBg_03", x, 53, 125, 156)
		NguiSigma.ikon(t, item[i][0], x, 64, 98 if i == 0 else 82, 78 if i == 0 else 82)
		NguiSigma.teks(t, "x%d" % item[i][1], x + 50, -5, 80, 14, Color.WHITE, 5, 2)
	NguiSigma.teks(t, "Ketuk untuk Melanjutkan", 90, -264, 400, 12, ABU, 4, 2)
	UISigma.suara("SFX_UI_Coin_Get_Mid")

func _hero() -> Array:
	var d := SesiSigma.d
	for h in KarakterSigma.DATA:
		if str(h[3]) == str(d.get("outfit", "")) and str(h[2]) == str(d.get("gender", "")):
			return h
	return KarakterSigma.DATA[0]

## 2) NAIK LEVEL (UILevelUp)
func _naik_level() -> void:
	_tahap = 2
	_bersih()
	var gelap := ColorRect.new()
	gelap.color = Color(0.02, 0.03, 0.08, 0.72)
	gelap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	gelap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_akar.add_child(gelap)
	var pita := ColorRect.new()
	pita.color = Color(0.2, 0.55, 0.88)
	pita.anchor_right = 1.0
	pita.anchor_top = 0.5
	pita.anchor_bottom = 0.5
	pita.offset_top = -108
	pita.offset_bottom = 108
	pita.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_akar.add_child(pita)
	var t := NguiSigma.akar(_akar, 0.5, "Level")
	NguiSigma.sp(t, "SG_UI_LevelUp_bg04", -135, 0, 480, 268)
	NguiSigma.teks(t, "%02d" % _level_ke, -170, 12, 260, 120, Color(0.13, 0.13, 0.18), 4)
	NguiSigma.teks(t, "LEVEL", -10, -78, 140, 26, Color(0.063, 0.369, 0.612), 4)
	if TERBUKA.has(_level_ke):
		var tb: Array = TERBUKA[_level_ke]
		NguiSigma.sp(t, "SG_UI_LevelUp_Labelbg03", 250, 85, 150, 28, Color(0.12, 0.35, 0.62))
		NguiSigma.teks(t, "Terbuka", 250, 86, 140, 16, Color.WHITE, 4, 2)
		NguiSigma.ikon(t, tb[0], 250, 12, 64, 52)
		NguiSigma.teks(t, tb[1], 250, -60, 160, 15, Color.WHITE, 4, 2)
	NguiSigma.teks(t, "Klik di area kosong manapun untuk mengambil hadiah naik level", 0, -285, 900, 13, Color(0.75, 0.78, 0.85), 4, 2)
	t.scale.x = 0.0
	create_tween().tween_property(t, "scale:x", NguiSigma.K, 0.2)
	UISigma.suara("SFX_UI_LevelUp_Popup")

## 3) HADIAH LEVEL UP
func _hadiah_level() -> void:
	_tahap = 3
	_bersih()
	var gelap := ColorRect.new()
	gelap.color = Color(0.02, 0.03, 0.08, 0.72)
	gelap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	gelap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_akar.add_child(gelap)
	var t := NguiSigma.akar(_akar, 0.5, "Hadiah")
	NguiSigma.teks(t, "Hadiah Level Up", 0, 175, 500, 34, KUNING, 4, 3)
	NguiSigma.sp(t, "SG_UI_QualitySlotBg_03", 0, 60, 120, 150)
	NguiSigma.ikon(t, "SG_Icon_Signin_Gold_big", 0, 72, 96, 76)
	NguiSigma.teks(t, "x%d" % HADIAH_LEVEL, 40, 6, 80, 13, Color.WHITE, 5, 2)
	SesiSigma.d.emas = int(SesiSigma.d.emas) + HADIAH_LEVEL
	SesiSigma.simpan()
	if lobi and lobi.has_method("segarkan"):
		lobi.segarkan()
	UISigma.suara("SFX_UI_Coin_Get_Mid")
