extends Control
class_name PembukaanSigma





const LAMA := 4.6
const GELAP := Color(0.18, 0.184, 0.325)
@export var nama_peta := "SOMERS"

var _akar: Control
var _kaca: NinePatchRect
var _hidung: TextureRect
var _masker := []
var _judul: Label
var _tanggal: Label
var _t := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_akar = NguiSigma.akar(self, 0.5, "Akar")
	_akar.anchor_left = 0.0
	_akar.anchor_right = 0.0
	_akar.anchor_top = 0.0
	_akar.anchor_bottom = 0.0
	for i in 4:
		var m := ColorRect.new()
		m.color = GELAP
		m.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_akar.add_child(m)
		_masker.append(m)
	_kaca = NguiSigma.sp(_akar, "SG_UI_Gameopening_Glasses", 0, 0, 600, 220) as NinePatchRect
	_hidung = NguiSigma.sp(_akar, "SG_UI_Gameopening_Glasses_1", 0, -62, 412, 102) as TextureRect
	_judul = NguiSigma.teks(_akar, nama_peta, 0, 171, 900, 110, Color.WHITE, 4, 0)
	_judul.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.25))
	_judul.add_theme_constant_override("shadow_offset_y", 4)
	_judul.modulate.a = 0.0
	var w := Time.get_datetime_dict_from_system()
	_tanggal = NguiSigma.teks(_akar, "20XX %02d-%d %02d:%02d:%02d" % [w.day, w.month, w.hour, w.minute, w.second], 0, 270, 300, 22, Color(0.176, 0.184, 0.322), 4, 0)
	_tanggal.modulate.a = 0.0
	_atur(Vector2(600, 220) * 0.6)


func _atur(uk: Vector2) -> void:
	_kaca.size = uk
	_kaca.position = Vector2(-uk.x * 0.5, -uk.y * 0.5)
	var s := uk.x / 600.0
	_hidung.size = Vector2(412, 102) * s
	_hidung.position = Vector2(-206 * s, uk.y * 0.5 - 102 * s + 3)
	var B := 6000.0
	var tepi := 2.0
	_masker[0].position = Vector2(-B, -B); _masker[0].size = Vector2(B * 2, B - uk.y * 0.5 + tepi)
	_masker[1].position = Vector2(-B, uk.y * 0.5 - tepi); _masker[1].size = Vector2(B * 2, B)
	_masker[2].position = Vector2(-B, -uk.y * 0.5); _masker[2].size = Vector2(B - uk.x * 0.5 + tepi, uk.y)
	_masker[3].position = Vector2(uk.x * 0.5 - tepi, -uk.y * 0.5); _masker[3].size = Vector2(B, uk.y)

func _process(delta: float) -> void:
	_t += delta
	var vp := get_viewport_rect().size
	_akar.position = vp * 0.5
	_akar.scale = Vector2.ONE * vp.y / 750.0
	var uk: Vector2
	if _t < 0.35:
		uk = Vector2(600, 220) * lerpf(0.6, 1.0, ease(_t / 0.35, 0.4))
	elif _t < 1.4:
		uk = Vector2(600, 220)
	elif _t < 2.1:
		uk = Vector2(600, 220).lerp(Vector2(1466, 560), ease((_t - 1.4) / 0.7, -2.0))
	elif _t < 3.6:
		uk = Vector2(1466, 560)
	else:
		uk = Vector2(1466, 560).lerp(Vector2(4200, 2400), ease(clampf((_t - 3.6) / 0.8, 0.0, 1.0), 2.0))
	_atur(uk)
	var a := clampf((_t - 2.0) / 0.3, 0.0, 1.0) * (1.0 - clampf((_t - 3.6) / 0.4, 0.0, 1.0))
	_judul.modulate.a = a
	_tanggal.modulate.a = a
	_judul.scale = Vector2.ONE * lerpf(1.25, 1.0, clampf((_t - 2.0) / 0.35, 0.0, 1.0))
	_judul.pivot_offset = _judul.size * 0.5
	if _t >= LAMA:
		queue_free()
