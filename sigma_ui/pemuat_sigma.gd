extends CanvasLayer
class_name PemuatSigma

const TIPS: = [
	"Bidik (tombol BIDIK) membuat tembakan lebih akurat.",
	"Jongkok di balik peti untuk berlindung dari BOT.",
	"Tembakan ke kepala memberi damage 2x lipat.",
	"Kumpulkan emas dari pertandingan untuk membeli pakaian di Toko.",
	"Selesaikan Misi di lobi untuk hadiah emas tambahan.",
	"Atur sensitivitas kamera di menu Pengaturan.",
	"Keluar dari mobil yang hampir meledak untuk menyelamatkan diri!",
	"Pakai skill hero di saat yang tepat untuk membalikkan keadaan.",
]
const M: = "res://sigma_ui/memuat/"

const PANEL: = [
	["bg/SG_start_bg.jpg", 0.28, 0.5, 1.0, 2.0],
	["bg/ADlogo.jpg", 0.21, 0.36, 0.72, 2.0],
	["bg/SG_start_bg.jpg", 0.555, 0.5, 1.0, 2.0],
]

var _path: = ""
var _props: = {}
var _bar: ProgressBar
var _akar: Control
var _latar: ColorRect
var _panel: Array[TextureRect] = []
var _sedang: = false
var _arena_siap: = false
var _tombol_kembali: Button

func _ready() -> void :
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_akar = Control.new()
	_akar.set_anchors_preset(Control.PRESET_FULL_RECT)
	_akar.theme = UISigma.tema()
	add_child(_akar)
	TataLetak.pasang.call_deferred(_akar, "layar_memuat")
	_latar = ColorRect.new()
	_latar.set_anchors_preset(Control.PRESET_FULL_RECT)
	var ml: = ShaderMaterial.new()
	ml.shader = load(M + "latar_titik.gdshader")
	_latar.material = ml
	_akar.add_child(_latar)
	var sh: Shader = load(M + "panel_miring.gdshader")
	for p in PANEL:
		var r: = TextureRect.new()
		r.texture = load(UISigma.dir() + p[0])
		r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		r.stretch_mode = TextureRect.STRETCH_SCALE
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var mt: = ShaderMaterial.new()
		mt.shader = sh
		r.material = mt
		_akar.add_child(r)
		_panel.append(r)
	var tips: = UISigma.label(str(TIPS.pick_random()).to_upper(), 19, Color.WHITE, 4)
	tips.add_theme_color_override("font_outline_color", Color(0.35, 0.18, 0.02))
	tips.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tips.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	tips.offset_top = -86
	tips.offset_bottom = -60
	_akar.add_child(tips)
	_bar = ProgressBar.new()
	_bar.show_percentage = false
	var jalur: = StyleBoxFlat.new()
	jalur.bg_color = Color(0.3, 0.2, 0.15, 0.85)
	jalur.set_corner_radius_all(6)
	var isi: = StyleBoxFlat.new()
	isi.bg_color = Color(1.0, 0.88, 0.2)
	isi.set_corner_radius_all(6)
	_bar.add_theme_stylebox_override("background", jalur)
	_bar.add_theme_stylebox_override("fill", isi)
	_bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_bar.offset_top = -30
	_bar.offset_bottom = -16
	_akar.add_child(_bar)
	_akar.resized.connect(_susun)
	_susun.call_deferred()

func _susun() -> void :
	var L: = _akar.size
	if L.x <= 0.0:
		return
	(_latar.material as ShaderMaterial).set_shader_parameter("ukuran", L)
	var atas: = L.y * 0.1
	var tinggi: = L.y * 0.76
	var geser: = tinggi * 0.2
	var celah: = L.x * 0.012
	var lebar_total: = L.x * 0.94
	var lebar: = (lebar_total + 2.0 * geser - 2.0 * celah) / 3.0
	var x0: = (L.x - lebar_total) * 0.5
	for i in _panel.size():
		var r: = _panel[i]
		r.position = Vector2(x0 + i * (lebar - geser + celah), atas)
		r.size = Vector2(lebar, tinggi)
		var p: Array = PANEL[i]
		var zh: float = p[3]
		var zw: float = minf(1.0, zh * (lebar / tinggi) / float(p[4]))
		var w: = Vector4(clampf(float(p[1]) - zw * 0.5, 0.0, 1.0 - zw), clampf(float(p[2]) - zh * 0.5, 0.0, 1.0 - zh), zw, zh)
		var mt: = r.material as ShaderMaterial
		mt.set_shader_parameter("wilayah", w)
		mt.set_shader_parameter("miring", geser / lebar)
		mt.set_shader_parameter("ukuran", Vector2(lebar, tinggi))
	_bar.offset_left = L.x * 0.06
	_bar.offset_right = - L.x * 0.06

func mulai(path: String, props: Dictionary) -> void :
	if _sedang:
		return
	_sedang = true
	_arena_siap = false
	_path = path
	_props = props
	_bar.value = 0.0
	_akar.modulate.a = 0.0
	var tw: = create_tween()
	tw.tween_property(_akar, "modulate:a", 1.0, 0.2)
	await tw.finished

	var tree: = Engine.get_main_loop() as SceneTree
	if tree == null:
		return
	var lama: = get_tree().current_scene
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if not await PersiapanArena.muat(PersiapanArena.manifest(_path, _props), _progres_resource):
		_gagal("Gagal menyiapkan resource")
		return

	_bar.value = maxf(_bar.value, 75.0)
	await tree.process_frame
	var ps: PackedScene = ResourceLoader.load(_path) as PackedScene
	if ps == null:
		_gagal("Arena tidak valid")
		return
	if lama and is_instance_valid(lama):
		lama.queue_free()
	await tree.process_frame
	var s: Node = ps.instantiate()
	if s == null:
		_gagal("Gagal membuat arena")
		return
	for k in _props:
		if k in s:
			s.set(k, _props[k])
	if s.has_signal("siap"):
		s.connect("siap", _on_siap)
	if _path.begins_with("res://sigma_tps/"):
		s.add_child(HudArenaSigma.new())
	get_tree().root.add_child(s)
	get_tree().current_scene = s
	await _tunggu_siap(s)
	await PersiapanArena.pemanasan(_path, _props)
	_bar.value = 100.0
	await tree.process_frame
	var keluar: = create_tween()
	keluar.tween_property(_akar, "modulate:a", 0.0, 0.3)
	keluar.tween_callback(queue_free)

func _progres_resource(frac: float, _teks: String) -> void :
	_bar.value = maxf(_bar.value, 5.0 + clampf(frac, 0.0, 1.0) * 55.0)

func _on_siap() -> void :
	_arena_siap = true

func _tunggu_siap(s: Node) -> void :
	var tree: = Engine.get_main_loop() as SceneTree
	if tree == null:
		return
	if not s.has_signal("siap"):
		await tree.process_frame
		await tree.process_frame
		return
	var mulai_waktu: = Time.get_ticks_msec()
	while not _arena_siap:
		var p = s.get("progres_siap")
		if p != null:
			_bar.value = maxf(_bar.value, 75.0 + clampf(float(p), 0.0, 1.0) * 18.0)
		if Time.get_ticks_msec() - mulai_waktu > 60000:
			_gagal("Arena tidak siap")
			return
		await tree.process_frame

func _gagal(alasan: String) -> void :
	push_error(alasan)
	_sedang = false
	_bar.value = 0.0
	if _tombol_kembali == null:
		_tombol_kembali = UISigma.tombol("KEMBALI", "SG_UI_Btn_02_Big", Vector2(180, 52))
		_tombol_kembali.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		_tombol_kembali.pressed.connect(_kembali)
		_akar.add_child(_tombol_kembali)
	_tombol_kembali.visible = true

func _kembali() -> void :
	get_tree().change_scene_to_file(SesiSigma.lobi())
	queue_free()
