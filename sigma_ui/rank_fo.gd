extends Control
class_name RankFO
## Layar FIGHT OUT - RANK (terbuka di Level 4), tata letak dicocokkan dengan video gameplay:
## kepala "FIGHT OUT - RANK" + X, kiri: "S1" + pita hijau + tanggal musim, panel "Eksklusif Musim" (5 hadiah + tier)
## + "Lihat semua >>", kanan: kartu biru medali + nama tier + bintang + tombol GO.
## Latar: adegan musim dari video (bagian tengah tajam, tepi diburamkan karena tertutup panel).

const HIJAU_PITA := Color(0.29, 0.86, 0.69)
const KUNING := Color(0.98, 0.86, 0.2)
const HADIAH := [
	["SG_Icon_Weapon_Skin_M4A1_Candy", "SG_Icon_CSRank_Medal_3_3_S", "Gold III", Color(0.25, 0.55, 0.95)],
	["SG_Icon_Emote_Hello", "SG_Icon_CSRank_Medal_4_1_S", "Platinum", Color(0.25, 0.55, 0.95)],
	["SG_Icon_avatar_cat_F", "SG_Icon_CSRank_Medal_4_1_S", "Platinum", Color(0.6, 0.3, 0.9)],
	["SG_Icon_Weapon_Skin_MINI_Wolf", "SG_Icon_CSRank_Medal_5_1_S", "Diamond", Color(0.6, 0.3, 0.9)],
	["SG_Icon_Emote_Max", "SG_Icon_CSRank_Medal_6_S", "Heroic", Color(0.6, 0.3, 0.9)],
]

var lobi
var _latar: CanvasLayer

static func buka(l) -> RankFO:
	var r := RankFO.new()
	r.lobi = l
	l.ui.add_child(r)
	return r

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	for c in lobi.ui.get_children():
		if c != self:
			c.set_meta("lobi_vis", c.visible)
			c.visible = false
	lobi.panggung.set_latar("rank")
	if lobi.panggung.model:
		lobi.panggung.model.visible = false
	_latar = CanvasLayer.new()
	_latar.layer = -2
	add_child(_latar)
	_latar.add_child(UISigma.latar(UISigma.dir() + "bg/SG_Rank_FO_BG.jpg"))
	var kiri := NguiSigma.akar(self, 0.0, "Kiri")
	var kanan := NguiSigma.akar(self, 1.0, "Kanan")
	var tengah := NguiSigma.akar(self, 0.5, "Tengah")
	# kepala
	NguiSigma.sp(tengah, "SG_UI_White", 0, 352, 4000, 47, Color(0.27, 0.27, 0.36, 0.55))
	NguiSigma.teks(kanan, "FIGHT OUT - RANK", -76, 352, 300, 22, Color.WHITE, 5, 2)
	NguiSigma.ikon(kanan, "SG_UI_Common_Window_Close_Icon", -24, 352, 30, 28, Color(1, 0.3, 0.3))
	NguiSigma.sentuh(kanan, -30, 352, 70, 50, tutup)
	# S1 + pita + tanggal
	NguiSigma.gradien(kiri, 0, 254, 410, 35, HIJAU_PITA, Color(HIJAU_PITA, 0.9), Vector2(1, 0), 3)
	NguiSigma.teks(kiri, "S1", 8, 272, 120, 44, KUNING, 3, 3)
	NguiSigma.teks(kiri, "26/07/2023 - 09/08/2030", 8, 220, 300, 15, Color.WHITE, 3, 2)
	# Eksklusif Musim
	NguiSigma.sp(kiri, "SG_UI_White", 9, -98, 231, 506, Color(0.22, 0.24, 0.36, 0.72), 3)
	NguiSigma.teks(kiri, "Eksklusif Musim", 20, 123, 220, 19, Color.WHITE, 3, 2)
	for i in HADIAH.size():
		var h: Array = HADIAH[i]
		var y := 63.0 - 82.0 * i
		NguiSigma.sp(kiri, "SG_UI_White3", 70, y, 66, 66, h[3])
		NguiSigma.ikon(kiri, h[0], 70, y, 58, 58)
		NguiSigma.ikon(kiri, h[1], 128, y, 30, 30)
		NguiSigma.teks(kiri, h[2], 148, y, 120, 16, Color.WHITE, 3, 2)
		var hh := h
		NguiSigma.sentuh(kiri, 120, y, 220, 76, func(): UISigma.toast(self, "Hadiah musim untuk tier " + hh[2]))
	NguiSigma.teks(kiri, "Lihat semua", 22, -320, 200, 17, KUNING, 3, 2)
	NguiSigma.ikon(kiri, "SG_Icon_Arrow_New", 178, -320, 20, 20, KUNING)
	# kartu tier
	var lv := int(SesiSigma.d.level)
	NguiSigma.sp(kanan, "SG_UI_White3", -234, -38, 363, 604, Color(0.32, 0.6, 0.92, 0.9))
	NguiSigma.sp(kanan, "SG_UI_White3", -234, 170, 363, 190, Color(0.25, 0.55, 0.92, 0.95))
	NguiSigma.ikon(kanan, "SG_Icon_CSRank_Medal_1_1", -234, 186, 100, 100)
	NguiSigma.sp(kanan, "SG_UI_White", -234, 96, 190, 36, Color(0.2, 0.42, 0.68))
	NguiSigma.teks(kanan, "BRONZE I", -234, 96, 180, 22, Color.WHITE, 4, 2)
	NguiSigma.sp(kanan, "SG_UI_White", -356, 96, 30, 30, Color.WHITE)
	NguiSigma.teks(kanan, "!", -356, 96, 30, 20, Color(0.2, 0.42, 0.68), 4)
	for j in 3:
		NguiSigma.ikon(kanan, "SG_CSRankMatchResul_Star_2", -274 + 40 * j, -108, 32, 32, Color(0.15, 0.3, 0.6))
	NguiSigma.sp(kanan, "SG_UI_Btn_02_Big_Normal", -234, -265, 274, 50)
	NguiSigma.teks(kanan, "GO", -234, -265, 200, 24, Color(0.196, 0.204, 0.22))
	NguiSigma.sentuh(kanan, -234, -265, 280, 56, func():
		UISigma.suara("SFX_UI_Common_Enter")
		tutup()
		lobi.jendela.mode())
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.15)

func tutup() -> void:
	for c in lobi.ui.get_children():
		if c != self and c.has_meta("lobi_vis"):
			c.visible = c.get_meta("lobi_vis")
	lobi.panggung.set_latar("lobi")
	if lobi.panggung.model:
		lobi.panggung.model.visible = true
	queue_free()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_inside_tree():
		tutup.call_deferred()
