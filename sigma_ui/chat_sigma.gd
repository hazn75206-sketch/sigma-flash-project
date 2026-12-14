extends Control
class_name ChatSigma
## Chat lobi = prefab asli UIChat (+ UIChatMessageItem, UIChatWorldContainer, UIChatRecruitItem), dicocokkan dengan video:
## panel ungu-biru menempel kiri (688 lebar), tab GLOBAL / REKRUT / TEMAN, pesan = avatar + nama + "Hari ini jj:mm" + gelembung,
## kartu ajakan main (SG_UI_Chat_Rank_bg: mode, SKUAD, PIONEER ARENA, ikon gabung), stiker (SG_UI_Emoji_yf_*),
## bawah: kolom "Jangan galak-galak(N waktu tersisa)", emoji, pengeras suara x0, KIRIM; tab panah "<" untuk menutup.

const LEBAR := 688.0
const TINGGI_ATAS := 47.0
const TINGGI_BAWAH := 90.0
const UNGU := Color(0.345, 0.369, 0.6)
const TAB := ["GLOBAL", "REKRUT", "TEMAN"]
const KUOTA_HARIAN := 20
## Ubah ke true dan isi URL/KUNCI ChatOnline untuk menyambungkan chat lagi.
const AKTIF := false
const TEKS_PERBAIKAN := "Chat server dalam perbaikan"

static var _pesan := []          # {nama, teks?, stiker?, ajak?, jam, saya?}

var lobi
var _tab := 0
var _kiri: Control
var _daftar: Control
var _isi: Control
var _masuk: LineEdit
var _geser := 0.0
var _tinggi_isi := 0.0
var _tekan := false
var _baru := 0
var _lbl_baru: Label
var _stiker: Control

static func buka(l) -> ChatSigma:
	var c := ChatSigma.new()
	c.lobi = l
	l.ui.add_child(c)
	return c

static func _jam() -> String:
	var t := Time.get_time_dict_from_system()
	return "Hari ini %02d:%02d" % [t.hour, t.minute]

static func ringkas(p: Dictionary) -> String:
	if p.has("ajak"):
		return "[Global] %s: Undangan tim %s" % [p.nama, p.ajak]
	if p.has("stiker"):
		return "[Global] %s: [Stiker]" % p.nama
	return "[Global] %s: %s" % [p.nama, p.teks]

var _online: ChatOnline

## Sumber pesan lama; tidak dipakai saat chat dinonaktifkan.
func _daftar_pesan() -> Array:
	return ChatOnline.pesan if _online else _pesan

func _ready() -> void:
	if AKTIF:
		_online = ChatOnline.pasang(get_tree())
		if _online:
			_online.pesan_masuk.connect(_masuk_online)
			_online.gagal.connect(func(a): if a.begins_with("pesan gagal"): UISigma.toast(self, "Pesan gagal terkirim, periksa koneksi"))
	else:
		_online = null
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.position.x > (LEBAR + 40) * NguiSigma.K:
			tutup())
	var redup := ColorRect.new()
	redup.color = Color(0.03, 0.04, 0.1, 0.55)
	redup.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	redup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(redup)
	_kiri = NguiSigma.akar(self, 0.0, "Kiri")
	NguiSigma.sp(_kiri, "SG_UI_White", 0, 375, LEBAR, 750, UNGU, 0)
	NguiSigma.sp(_kiri, "SG_UI_Frame_Bg_Team", 0, 375, LEBAR, 750, Color(1, 1, 1, 0.25), 0)
	# tab panah "<" (CloseBtn)
	NguiSigma.sp(_kiri, "SG_UI_White3", LEBAR + 18, -5, 44, 150, Color(0.93, 0.94, 0.97))
	var pn := NguiSigma.ikon(_kiri, "SG_Icon_Arrow_New", LEBAR + 20, -5, 26, 26, Color(0.345, 0.353, 0.478))
	pn.flip_h = true
	NguiSigma.sentuh(_kiri, LEBAR + 22, -5, 60, 150, tutup)
	# daftar pesan (terpotong)
	var klip := Control.new()
	klip.clip_contents = true
	klip.mouse_filter = Control.MOUSE_FILTER_STOP
	klip.position = Vector2(0, -375 + TINGGI_ATAS)
	klip.size = Vector2(LEBAR, 750 - TINGGI_ATAS - TINGGI_BAWAH)
	_kiri.add_child(klip)
	klip.gui_input.connect(_seret)
	_daftar = klip
	_isi = Control.new()
	_isi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	klip.add_child(_isi)
	_lbl_baru = NguiSigma.teks(_kiri, "", LEBAR - 30, -262, 300, 15, Color.WHITE, 5, 2)
	_atas()
	_bawah()
	_gambar()
	position.x = -LEBAR * NguiSigma.K
	create_tween().tween_property(self, "position:x", 0.0, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func tutup() -> void:
	if is_queued_for_deletion():
		return
	var tw := create_tween()
	tw.tween_property(self, "position:x", -LEBAR * NguiSigma.K, 0.15)
	tw.tween_callback(queue_free)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_inside_tree():
		tutup.call_deferred()

func _atas() -> void:
	var a := NguiSigma.wadah(_kiri, "Atas")
	a.name = "Atas"
	NguiSigma.kosongkan(a)
	NguiSigma.sp(a, "SG_UI_White", 0, 375, LEBAR, TINGGI_ATAS, Color(0.149, 0.157, 0.247, 0.96), 0)
	for i in TAB.size():
		var x := 88.0 + 160.0 * i
		if i == _tab:
			NguiSigma.gradien(a, x, 375 - 23, 157, 41, Color(0.24, 0.75, 0.9), Color(0.3, 0.85, 0.55), Vector2(1, 1))
		NguiSigma.teks(a, TAB[i], x, 375 - 23, 150, 19, Color.WHITE if i == _tab else Color(0.42, 0.44, 0.55), 4, 2 if i == _tab else 0)
		if i == 1 and _tab != 1:
			NguiSigma.sp(a, "SG_UI_White3", x + 70, 375 - 7, 10, 10, Color(0.93, 0.25, 0.3))
		var t := i
		NguiSigma.sentuh(a, x, 375 - 23, 157, 46, func():
			_tab = t
			_atas()
			_gambar())

func _bawah() -> void:
	var b := NguiSigma.wadah(_kiri, "Bawah")
	var y := -375.0 + TINGGI_BAWAH * 0.5
	NguiSigma.sp(b, "SG_UI_White", 0, -375 + TINGGI_BAWAH, LEBAR, TINGGI_BAWAH, Color(0.808, 0.812, 0.839, 0.97), 0)
	NguiSigma.sp(b, "SG_UI_White", 4, y, 356, 47, Color.WHITE, 3)
	_masuk = LineEdit.new()
	_masuk.max_length = 80
	_masuk.flat = true
	_masuk.add_theme_font_size_override("font_size", 17)
	_masuk.add_theme_color_override("font_color", Color(0.2, 0.21, 0.27))
	_masuk.add_theme_color_override("font_placeholder_color", Color(0.78, 0.78, 0.8))
	_masuk.position = NguiSigma.pos(3, 10, y, 346, 44)
	_masuk.size = Vector2(346, 44)
	_masuk.text_submitted.connect(func(_t): _kirim())
	b.add_child(_masuk)
	_segar_kuota()
	NguiSigma.ikon(b, "SG_Icon_Chat_Emoji", 394, y, 44, 44)
	NguiSigma.sentuh(b, 394, y, 54, 54, _buka_stiker)
	NguiSigma.ikon(b, "SG_Icon_Chat_Speaker", 449, y + 4, 40, 40, Color(0.55, 0.57, 0.62))
	NguiSigma.teks(b, "x0", 452, y - 16, 40, 13, Color.WHITE, 4, 2)
	NguiSigma.sentuh(b, 449, y, 54, 54, func(): UISigma.toast(self, "Pengeras suara habis"))
	NguiSigma.sp(b, "SG_UI_Btn_02_Big_Normal", 575, y, 172, 56)
	NguiSigma.teks(b, "KIRIM", 575, y + 1, 142, 24, Color(0.196, 0.325, 0.18))
	NguiSigma.sentuh(b, 575, y, 176, 60, _kirim)

func _kuota() -> int:
	var d := SesiSigma.d
	var hari := Time.get_date_string_from_system()
	if str(d.get("chat_hari", "")) != hari:
		d.chat_hari = hari
		d.chat_sisa = KUOTA_HARIAN
	return int(d.get("chat_sisa", KUOTA_HARIAN))

func _segar_kuota() -> void:
	if not AKTIF:
		_masuk.placeholder_text = TEKS_PERBAIKAN
		return
	_masuk.placeholder_text = "Jangan galak-galak(%d waktu tersisa)" % _kuota()

func _kirim() -> void:
	if not AKTIF:
		UISigma.toast(self, TEKS_PERBAIKAN)
		return
	var t := _masuk.text.strip_edges()
	if t == "":
		return
	if _tab != 0:
		UISigma.toast(self, "Pilih tab GLOBAL untuk mengirim pesan")
		return
	if _kuota() <= 0:
		UISigma.toast(self, "Kesempatan chat global hari ini sudah habis")
		return
	SesiSigma.d.chat_sisa = _kuota() - 1
	SesiSigma.simpan()
	_masuk.text = ""
	_segar_kuota()
	if _online:
		_online.kirim({"teks": t})
	else:
		_tambah({"nama": str(SesiSigma.d.nama), "teks": t, "jam": _jam(), "saya": true})
	UISigma.suara("SFX_UI_ClickAction_Lobby")

func _masuk_online(p: Dictionary) -> void:
	if is_instance_valid(_isi):
		_tambah(p, false)

func _tambah(p: Dictionary, simpan := true) -> void:
	if not AKTIF:
		return
	if simpan:
		_pesan.append(p)
	if lobi and lobi.has_method("chat_terakhir"):
		lobi.chat_terakhir(ringkas(p))
	var di_bawah := _geser >= _maks() - 30.0
	_gambar()
	if not di_bawah and not p.get("saya", false):
		_baru += 1
		_lbl_baru.text = "%d PESAN BARU" % _baru
		_geser = clampf(_geser, 0.0, _maks())
		_isi.position.y = -_geser

func _maks() -> float:
	return maxf(0.0, _tinggi_isi - (750.0 - TINGGI_ATAS - TINGGI_BAWAH) + 20.0)

func _seret(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		_tekan = e.pressed
	elif e is InputEventMouseMotion and _tekan:
		_geser = clampf(_geser - e.relative.y / NguiSigma.K, 0.0, _maks())
		_isi.position.y = -_geser
		if _geser >= _maks() - 30.0:
			_baru = 0
			_lbl_baru.text = ""

func _gambar() -> void:
	NguiSigma.kosongkan(_isi)
	var y := 12.0
	match _tab:
		0:
			for p in _daftar_pesan():
				y = _gambar_pesan(p, y)
		1:
			for p in _daftar_pesan():
				if p.has("ajak"):
					y = _gambar_pesan(p, y)
		2:
			pass
	if y <= 12.0:
		NguiSigma.ikon(_isi, "SG_UI_Icon_None_03", LEBAR * 0.5, -230, 130, 53, Color(0.667, 0.706, 1.0, 0.51))
		NguiSigma.ikon(_isi, "SG_UI_Icon_None_04", LEBAR * 0.5 - 10, -300, 130, 44, Color(0.667, 0.706, 1.0, 0.51))
		if AKTIF:
			NguiSigma.teks(_isi, "Belum ada pesan", LEBAR * 0.5, -360, 600, 20, Color(0.443, 0.471, 0.698), 4)
		else:
			NguiSigma.teks(_isi, "SERVER CHAT DALAM PERBAIKAN", LEBAR * 0.5, -360, 600, 20, Color(0.443, 0.471, 0.698), 4, 2)
			NguiSigma.teks(_isi, "Fitur chat akan segera hadir.", LEBAR * 0.5, -392, 600, 16, Color(0.522, 0.565, 0.706), 4)
	_tinggi_isi = y
	_geser = _maks()
	_isi.position.y = -_geser
	_baru = 0
	_lbl_baru.text = ""

## Satu pesan (UIChatMessageItem): pesan orang lain = LeftLayout (avatar kiri), pesan sendiri = RightLayout
## (avatar kanan, nama rata kanan, waktu di kiri nama, isi rata kanan) seperti prefab asli. Kembalikan y berikutnya.
func _gambar_pesan(p: Dictionary, y: float) -> float:
	var saya: bool = p.get("saya", false)
	var mx := func(x: float) -> float: return LEBAR - x if saya else x
	NguiSigma.sp(_isi, "SG_UI_White3", mx.call(35), -y - 29, 60, 60, Color(0.55, 0.45, 0.85))
	var av := str(p.get("avatar", ""))
	NguiSigma.ikon(_isi, SesiSigma.avatar() if saya else (av if UISigma.ada(av) else "SG_Icon_Avatar_Normal"), mx.call(35), -y - 29, 56, 56)
	var nama := NguiSigma.teks(_isi, str(p.nama), mx.call(90), -y - 12, 300, 17, Color(0.776, 0.796, 0.91), 5 if saya else 3, 0)
	var lebar_nama: float = minf(260.0, nama.get_theme_font("font").get_string_size(str(p.nama), HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x)
	var v_ada: bool = p.get("v", false) or (saya and SesiSigma.terverifikasi())
	if v_ada:
		NguiSigma.ikon(_isi, UISigma.LENCANA_V if UISigma.ada(UISigma.LENCANA_V) else "SG_Icon_Celebrity", mx.call(90 + lebar_nama + 12), -y - 12, 20, 20)
		lebar_nama += 26.0
	NguiSigma.teks(_isi, str(p.jam), mx.call(90 + lebar_nama + 12), -y - 12, 200, 15, Color(0.522, 0.565, 0.706), 5 if saya else 3, 0)
	var top := y + 30.0
	if p.has("ajak"):
		var rank: bool = p.ajak == "FO-RANK"
		var x0: float = LEBAR - 87.0 - 338.0 if saya else 87.0
		NguiSigma.sp(_isi, "SG_UI_Chat_Rank_bg", x0, -top, 338, 120, Color(0.85, 0.55, 1.0) if rank else Color.WHITE, 0)
		NguiSigma.teks(_isi, str(p.ajak), x0 + 20, -top - 20, 200, 17, Color(0.341, 0.349, 0.439), 3, 0)
		NguiSigma.teks(_isi, "SKUAD", x0 + 318, -top - 20, 100, 17, Color(0.286, 0.878, 0.506), 5, 0)
		NguiSigma.teks(_isi, "PIONEER ARENA", x0 + 20, -top - 90, 260, 22, Color.WHITE, 3, 2)
		NguiSigma.ikon(_isi, "SG_Icon_Group_Join", x0 + 303, -top - 82, 32, 34)
		var jenis: String = p.ajak
		NguiSigma.sentuh(_isi, x0 + 169, -top - 60, 338, 120, func(): _gabung(jenis), 4)
		return top + 120.0 + 30.0
	if p.has("stiker"):
		NguiSigma.ikon(_isi, str(p.stiker), mx.call(140), -top - 50, 100, 100)
		return top + 100.0 + 26.0
	var teks := str(p.teks)
	var f := nama.get_theme_font("font")
	var lebar_teks: float = f.get_string_size(teks, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
	var lebar_maks := 370.0
	var baris := maxi(1, ceili(lebar_teks / lebar_maks))
	var w := minf(lebar_teks, lebar_maks) + 42.0
	var h := 14.0 + 24.0 * baris
	var x0: float = LEBAR - 87.0 - w if saya else 87.0
	# Banner (Callsign Mini milik pengirim) di atas White_Bg (0.863) seperti UIChatMessageItem
	var gel := SesiSigma.callsign_mini() if saya else str(p.get("gelembung", ""))
	if not UISigma.ada(gel):
		gel = "SG_Icon_callsign_briefbg_Default"
	NguiSigma.sp(_isi, "SG_UI_White", x0 + 2, -top - 2, w - 4, h - 4, Color(0.863, 0.863, 0.878), 0)
	NguiSigma.sp(_isi, gel, x0, -top, w, h, Color.WHITE, 0)
	var l := NguiSigma.teks(_isi, teks, x0 + 26, -top - 6, lebar_maks + 4, 18, Color(0.341, 0.349, 0.439), 0, 0, true)
	l.size.y = 24.0 * baris + 4
	return top + h + 34.0

func _gabung(jenis: String) -> void:
	if not AKTIF:
		UISigma.toast(self, TEKS_PERBAIKAN)
		return
	if jenis == "FO-RANK" and int(SesiSigma.d.level) < 4:
		UISigma.toast(self, "FO-RANK terbuka di Level 4")
		return
	UISigma.toast(lobi.ui, "Bergabung ke tim...")
	tutup()
	if lobi.has_method("_tekan_mulai"):
		lobi._tekan_mulai()

## Panel stiker (StickerNode 684x200): 15 stiker asli, ketuk untuk mengirim.
func _buka_stiker() -> void:
	if is_instance_valid(_stiker):
		_stiker.queue_free()
		return
	_stiker = NguiSigma.wadah(_kiri, "Stiker")
	var y0 := -375.0 + TINGGI_BAWAH + 110.0
	NguiSigma.sentuh(_stiker, LEBAR * 0.5, 0, 3000, 3000, func(): _stiker.queue_free())
	NguiSigma.sp(_stiker, "SG_UI_White2", LEBAR * 0.5 - 4, y0, 684, 210, Color(0.91, 0.91, 0.91))
	for i in 15:
		var x := 56.0 + 82.0 * (i % 8)
		var yy := y0 + 50.0 - 98.0 * (i / 8)
		var n := "SG_UI_Emoji_yf_%02d" % (i + 1)
		NguiSigma.ikon(_stiker, n, x, yy, 76, 76)
		NguiSigma.sentuh(_stiker, x, yy, 80, 90, func():
			_stiker.queue_free()
			if not AKTIF:
				UISigma.toast(self, TEKS_PERBAIKAN)
				return
			if _tab != 0 or _kuota() <= 0:
				UISigma.toast(self, "Tidak bisa mengirim stiker sekarang")
				return
			SesiSigma.d.chat_sisa = _kuota() - 1
			SesiSigma.simpan()
			_segar_kuota()
			if _online:
				_online.kirim({"stiker": n})
			else:
				_tambah({"nama": str(SesiSigma.d.nama), "stiker": n, "jam": _jam(), "saya": true}))
