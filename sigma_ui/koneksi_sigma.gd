extends Node
class_name KoneksiSigma
## Game online: wajib internet. Cek koneksi berkala; bila putus muncul jendela peringatan
## (tata letak prefab asli UIPopupMessageBox) dan game dijeda sampai koneksi kembali.

const ALAMAT := ["https://connectivitycheck.gstatic.com/generate_204", "https://www.google.com/generate_204", "https://www.cloudflare.com/cdn-cgi/trace"]
const JEDA_CEK := 6.0
const BATAS_WAKTU := 5.0
const TEKS_PUTUS := "Koneksi jaringan terputus.\nPeriksa data seluler atau WiFi kamu, lalu ketuk COBA LAGI."

static var paksa_uji := false   # untuk tes di PC: anggap selalu offline

var _http: HTTPRequest
var _t := 0.0
var _sibuk := false
var _ke := 0
var _gagal := 0
var _lapis: CanvasLayer
var _info: Label
var _jeda_lama := false

static func pasang(tree: SceneTree) -> void:
	if tree.root.has_node("KoneksiSigma"):
		return
	if OS.get_name() != "Android" and not paksa_uji:
		return
	var k := KoneksiSigma.new()
	k.name = "KoneksiSigma"
	k.process_mode = Node.PROCESS_MODE_ALWAYS
	tree.root.add_child.call_deferred(k)

func _ready() -> void:
	_http = HTTPRequest.new()
	_http.timeout = BATAS_WAKTU
	_http.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_http)
	_http.request_completed.connect(_selesai)
	_cek()

func _process(delta: float) -> void:
	_t += delta
	if not _sibuk and _t >= (2.0 if _lapis else JEDA_CEK):
		_cek()

func _cek() -> void:
	_t = 0.0
	if paksa_uji:
		_hasil(false)
		return
	_sibuk = true
	if _http.request(ALAMAT[_ke % ALAMAT.size()]) != OK:
		_sibuk = false
		_hasil(false)

func _selesai(hasil: int, kode: int, _h, _b) -> void:
	_sibuk = false
	var ok := hasil == HTTPRequest.RESULT_SUCCESS and kode > 0 and kode < 500
	if not ok:
		_ke += 1
	_hasil(ok)

func _hasil(ok: bool) -> void:
	if ok:
		_gagal = 0
		if _lapis:
			_tutup()
		return
	_gagal += 1
	if _info:
		_info.text = TEKS_PUTUS
	# satu kali gagal bisa karena server cek sibuk: coba alamat lain dulu
	if _gagal >= 2 and not _lapis:
		_tampil()
	elif _gagal == 1 and not _lapis:
		_t = JEDA_CEK - 1.0

func _tampil() -> void:
	_jeda_lama = get_tree().paused
	get_tree().paused = true
	_lapis = CanvasLayer.new()
	_lapis.layer = 128
	_lapis.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_lapis)
	var akar := Control.new()
	akar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	akar.mouse_filter = Control.MOUSE_FILTER_STOP
	akar.theme = UISigma.tema()
	_lapis.add_child(akar)
	var gelap := ColorRect.new()
	gelap.color = Color(0.03, 0.04, 0.08, 0.6)
	gelap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	gelap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	akar.add_child(gelap)
	var t := NguiSigma.akar(akar, 0.5, "Tengah")
	# UIPopupMessageBox: Frame 1700x316 + bayangan + hiasan kiri/kanan
	NguiSigma.sp(t, "SG_UI_Shadow_Px30", -2, 2, 1755, 370, Color(0.141, 0.161, 0.424, 0.93))
	NguiSigma.sp(t, "SG_UI_Common_Window_Big_bg", 0, -1, 1700, 316)
	NguiSigma.sp(t, "SG_UI_Common_Window_Content_Texture", -808, -277 + 100, 123, 200, Color.WHITE, 6)
	NguiSigma.sp(t, "SG_UI_Decorate_04", 811, 155, 123, 200, Color.WHITE, 2)
	NguiSigma.sp(t, "SG_PopupWindowsPic", -330, 64, 374, 432)
	NguiSigma.teks(t, "PERINGATAN", -110, 96, 300, 30, Color(0.18, 0.18, 0.329), 3)
	_info = NguiSigma.teks(t, TEKS_PUTUS, -110, 50, 560, 22, Color(0.208, 0.208, 0.278), 0, 0, true)
	NguiSigma.sp(t, "SG_UI_Btn_01_Big_Normal", 210, -95, 172, 56)
	NguiSigma.teks(t, "KELUAR", 210, -96, 150, 24, Color(0.114, 0.114, 0.114))
	NguiSigma.sentuh(t, 210, -95, 176, 60, func(): get_tree().quit())
	NguiSigma.sp(t, "SG_UI_Btn_02_Big_Normal", 400, -95, 172, 56)
	NguiSigma.teks(t, "COBA LAGI", 400, -95, 150, 24, Color(0.114, 0.114, 0.114))
	NguiSigma.sentuh(t, 400, -95, 176, 60, func():
		if _info:
			_info.text = "Menghubungkan ulang..."
		_t = 99.0)
	t.scale = Vector2(0.9, 0.9)
	create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).tween_property(t, "scale", Vector2.ONE, 0.15)

func _tutup() -> void:
	_lapis.queue_free()
	_lapis = null
	_info = null
	get_tree().paused = _jeda_lama
