extends Control
class_name FakeLoading

var _bar: ProgressBar
var _judul: Label
var _target: = 0.0
const KECEPATAN_BAR: = 8.0

func _process(delta: float) -> void :
	if is_instance_valid(_bar):
		_bar.value = lerp(_bar.value, _target, clampf(delta * KECEPATAN_BAR, 0.0, 1.0))

func _ready() -> void:
	SesiSigma.atur_layar(get_tree())
	SesiSigma.muat()
	UISigma.pasang_suara_klik(get_tree())
	PengaturanSigma.terapkan_suara()
	theme = UISigma.tema()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(UISigma.latar("res://sigma_ui/bg/FF_fakeloading_img.png"))
	_judul = UISigma.label("LOADING", 18, UISigma.KUNING, 3)
	_judul.add_theme_font_override("font", UISigma.font())
	_judul.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.1, 0.85))
	_judul.add_theme_color_override("font_shadow_color", Color(0.1, 0.08, 0.35, 0.9))
	_judul.add_theme_constant_override("shadow_offset_y", 3)
	_judul.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_judul.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_judul.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_judul.offset_left = 90.0
	_judul.offset_right = -110.0
	_judul.offset_top = -78.0
	_judul.offset_bottom = -50.0
	add_child(_judul)
	_bar = ProgressBar.new()
	_bar.custom_minimum_size = Vector2(100, 10)
	_bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_bar.offset_left = 90.0
	_bar.offset_right = -110.0
	_bar.offset_top = -36.0
	_bar.offset_bottom = -26.0
	_bar.show_percentage = false
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.add_theme_stylebox_override("background", UISigma.kotak("SG_UI_White3", Color(0, 0, 0, 0.55), Vector4.ZERO))
	_bar.add_theme_stylebox_override("fill", UISigma.kotak("SG_UI_White3", Color(1, 0.85, 0.25, 1), Vector4.ZERO))
	add_child(_bar)
	_mulai.call_deferred()

func _mulai() -> void:
	if not is_inside_tree():
		return
	var tombol: = get_node_or_null("CobaLagi") as Button
	if tombol:
		tombol.visible = false
	_judul.text = "LOADING"
	_bar.value = 0.0
	_target = 0.0
	if is_instance_valid(ServerSigma):
		await ServerSigma.muat_pengaturan()
	var daftar: Array = PersiapanArena.manifest_boot()
	if not await PersiapanArena.muat(daftar, _progres):
		_gagal()
		return
	_target = 90.0
	var path: = SesiSigma.menu()
	ResourceLoader.load_threaded_request(path, "", true)
	var persen: = []
	var mulai: = Time.get_ticks_msec()
	while true:
		var st: = ResourceLoader.load_threaded_get_status(path, persen)
		if st == ResourceLoader.THREAD_LOAD_LOADED:
			break
		if st == ResourceLoader.THREAD_LOAD_FAILED or st == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			_gagal()
			return
		_target = 90.0 + (float(persen[0]) if persen.size() > 0 else 0.0) * 10.0
		if Time.get_ticks_msec() - mulai > 120000:
			_gagal()
			return
		await get_tree().process_frame
	var ps: PackedScene = ResourceLoader.load_threaded_get(path) as PackedScene
	if ps == null:
		_gagal()
		return
	_target = 100.0
	var t_akhir: = Time.get_ticks_msec()
	while _bar.value < 99.0 and Time.get_ticks_msec() - t_akhir < 1000:
		await get_tree().process_frame
	if not is_inside_tree():
		return
	get_tree().change_scene_to_packed(ps)

func _progres(frac: float, _teks: String) -> void:
	if not is_inside_tree() or not is_instance_valid(_bar):
		return
	_target = clampf(frac, 0.0, 1.0) * 90.0

func _gagal() -> void:
	if not is_inside_tree():
		return
	_judul.text = "GAGAL MEMUAT"
	UISigma.toast(self, PersiapanArena.laporan_teks(), 4.0)
	var tombol: = get_node_or_null("CobaLagi") as Button
	if tombol == null:
		tombol = UISigma.tombol("COBA LAGI", "SG_UI_Btn_02_Big", Vector2(180, 52))
		tombol.name = "CobaLagi"
		tombol.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		tombol.pressed.connect(_mulai)
		add_child(tombol)
	tombol.visible = true
