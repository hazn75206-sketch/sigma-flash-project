extends Control
class_name HudPertandinganSigma












const PUSAT := Vector2(-532.0, 27.3)
const LEBAR := 1739.0
const ZOOM := 260.0
const UK_MINI := Vector2(206, 196)
const KIRI_MINI := 60.0
const PUSAT_PULAU := Vector3(-532, 0, 114.25)
const WARNA_TIM := [Color(0.2, 0.75, 1.0), Color(1.0, 0.82, 0.2), Color(0.75, 0.45, 1.0), Color(0.35, 0.9, 0.55)]

var arena: Node
var _peta: TextureRect
var _peta_at: AtlasTexture
var _panah: TextureRect
var _kerucut: TextureRect
var _tanda := []
var _kompas: Control
var _arah := 0.0
var _banner: Label
var _t_mulai := 0.0
var _batas := 300.0
var _lbl := {}
var _tim: VBoxContainer
var _slot := []
var _senjata_ikon: TextureRect
var _bar_reload: ProgressBar
var _bar_hp: ProgressBar
var _bar_ep: ProgressBar
var _ikon_rompi: TextureRect
var _feed: VBoxContainer
var _feed_lama := []
var _merah: ColorRect
var _hit: Control
var _medis := 2
var _menu: Control
var _sambung := false
var _bidik_dari_tahan := false
var _zoom := ZOOM
var _nosignal: Control
var _garis: Control
var _garis_ab: Array = []
var _ikon_pesawat: TextureRect
var _tunggu: Control
var _senjata_akar: Control
var _bidikan: Control
var _koin: Array = []
var _lingkar: Control
var _putar: Control
const LEBIH := 46.0
var _alert: Control
var _alert_titik: Array = []
var _luka: Array = []
var _luka_pm: Node = null
var _tonton_ui: Control
var _tonton_nama: Label
var _pos_lalu := Vector3.INF
var _laju := 0.0
var _t_atur := 0.0
var _zona_gambar := {}
var _luar: Control
var _suara_luar: Node

static func ikon_senjata(nama: String) -> String:
	var alias := {"AK47": "AK", "SCAR": "Scar", "UMP45": "UMP", "USP45": "USP", "Groza": "GROZA", "M249": "M249",
		"Pan": "Changuo", "Baseballbat": "BASEBALLPOLE", "TreatmentGun": "TREATMENTGUN", "ChargeShot": "Chargeshot"}
	var n: String = alias.get(nama, nama)
	for c in ["SG_Icon_HUD_" + n, "SG_Icon_HUD_" + n.to_upper(), "SG_Icon_HUD_" + n.capitalize()]:
		if UISigma.ada(c):
			return c
	return ""

func _ready() -> void:
	TataLetak.pasang.call_deferred(self, "hud_pertandingan")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = UISigma.tema()
	_t_mulai = Time.get_ticks_msec() / 1000.0
	_buat_minimap()
	_buat_tim()
	_buat_kompas()
	_buat_kanan_atas()
	_buat_senjata()
	_buat_tengah()
	_buat_alert()
	_buat_tonton()
	_baca_atur()



func _jangkar(c: Control, ax: float, ay: float, gx: float, gy: float) -> Control:
	if c.get_parent() == null:
		add_child(c)
	c.anchor_left = ax
	c.anchor_right = ax
	c.anchor_top = ay
	c.anchor_bottom = ay
	c.offset_left = gx
	c.offset_right = gx
	c.offset_top = gy
	c.offset_bottom = gy
	c.grow_horizontal = Control.GROW_DIRECTION_BEGIN if ax > 0.9 else (Control.GROW_DIRECTION_BOTH if ax > 0.1 else Control.GROW_DIRECTION_END)
	c.grow_vertical = Control.GROW_DIRECTION_BEGIN if ay > 0.9 else (Control.GROW_DIRECTION_BOTH if ay > 0.1 else Control.GROW_DIRECTION_END)
	return c

func _di(induk: Control, c: Control, pos: Vector2, uk := Vector2.ZERO) -> Control:
	induk.add_child(c)
	c.position = pos
	if uk != Vector2.ZERO:
		c.size = uk
	return c

func _kotak(warna: Color, uk: Vector2, sprite := "SG_UI_White3") -> Panel:
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", UISigma.kotak(sprite, warna, Vector4.ZERO))
	p.size = uk
	p.custom_minimum_size = uk
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p

func _pemain() -> Node:
	return arena.get("pemain")

func _target() -> Node:
	var t = arena.get("_target_tonton") if arena else null
	if t != null and is_instance_valid(t) and t is PrajuritTPS and t.hidup:
		return t
	return _pemain()

func spektator_aktif() -> bool:
	var t = arena.get("_target_tonton") if arena else null
	return t != null and is_instance_valid(t) and t is PrajuritTPS and t.hidup

func _buat_tonton() -> void:
	_tonton_ui = VBoxContainer.new()
	_tonton_ui.visible = false
	_tonton_ui.add_theme_constant_override("separation", 2)
	_tonton_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_jangkar(_tonton_ui, 1, 1, -80, -80)
	_tonton_nama = UISigma.label("", 15, Color(1, 0.86, 0.3), 3)
	_tonton_nama.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tonton_ui.add_child(_tonton_nama)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 8)
	_tonton_ui.add_child(h)
	var kiri := UISigma.tombol("<", "SG_UI_Btn_01_Big", Vector2(54, 42), 18)
	kiri.pressed.connect(func(): _ganti_tonton(-1))
	h.add_child(kiri)
	var kanan := UISigma.tombol(">", "SG_UI_Btn_01_Big", Vector2(54, 42), 18)
	kanan.pressed.connect(func(): _ganti_tonton(1))
	h.add_child(kanan)

func _ganti_tonton(arah: int) -> void:
	if arena == null:
		return
	var s = arena.get("_tonton")
	if s != null and is_instance_valid(s) and s.has_method("ganti"):
		s.call("ganti", arah)

func _buat_minimap() -> void:
	var bingkai := _kotak(Color(1, 1, 1, 0.95), UK_MINI + Vector2(4, 4))
	_jangkar(bingkai, 0, 0, KIRI_MINI, 2)
	_lbl.minimap = bingkai
	_pakai_peta_mini.call_deferred()
	var klip := Control.new()
	klip.clip_contents = true
	klip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_di(bingkai, klip, Vector2(2, 2), UK_MINI)
	_putar = Control.new()
	_putar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_putar.pivot_offset = UK_MINI * 0.5
	_di(klip, _putar, Vector2.ZERO, UK_MINI)
	_peta_at = AtlasTexture.new()
	_peta_at.atlas = load(UISigma.dir() + "bg/minimap.png")
	_peta = TextureRect.new()
	_peta.texture = _peta_at
	_peta.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_peta.stretch_mode = TextureRect.STRETCH_SCALE
	_peta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_di(_putar, _peta, -Vector2(LEBIH, LEBIH), UK_MINI + Vector2(LEBIH, LEBIH) * 2.0)

	_garis = Control.new()
	_garis.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_garis.draw.connect(func():
		if _garis_ab.size() == 2:
			_garis.draw_dashed_line(_garis_ab[0], _garis_ab[1], Color(1, 1, 1, 0.95), 2.0, 5.0))
	_di(_putar, _garis, Vector2.ZERO, UK_MINI)
	_ikon_pesawat = UISigma.gambar("SG_Minimap_plane_icon", Vector2(20, 20))
	_ikon_pesawat.pivot_offset = Vector2(10, 10)
	_ikon_pesawat.visible = false
	_kerucut = UISigma.gambar("SG_minimap_area_01", Vector2(62, 60), Color(1, 1, 1, 0.55))
	_kerucut.pivot_offset = Vector2(31, 60)
	_di(_putar, _kerucut, UK_MINI * 0.5 - Vector2(31, 60), Vector2(62, 60))
	_panah = UISigma.gambar("SG_UI_icon_minimap_coordinate", Vector2(22, 22))
	_panah.pivot_offset = Vector2(11, 11)
	_di(_putar, _panah, UK_MINI * 0.5 - Vector2(11, 11), Vector2(22, 22))
	for i in 4:
		var t := UISigma.gambar("SG_Minimap_teammateSign%d" % (i + 2), Vector2(16, 16))
		t.visible = false
		_di(_putar, t, Vector2.ZERO, Vector2(16, 16))
		_tanda.append(t)
	_di(_putar, _ikon_pesawat, Vector2.ZERO, Vector2(20, 20))

	_nosignal = ColorRect.new()
	(_nosignal as ColorRect).color = Color(0.1, 0.16, 0.42)
	_nosignal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_di(klip, _nosignal, Vector2.ZERO, UK_MINI)
	var kotak_ns := TextureRect.new()
	kotak_ns.texture = _tekstur_ulang("SG_miniMpa_noSignal")
	kotak_ns.stretch_mode = TextureRect.STRETCH_TILE
	kotak_ns.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	kotak_ns.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_di(_nosignal, kotak_ns, Vector2.ZERO, UK_MINI)
	var ns := UISigma.label("NO SIGNAL", 15, Color(0.55, 0.8, 1.0), 3)
	ns.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ns.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_di(_nosignal, ns, Vector2.ZERO, UK_MINI)

	_lingkar = Control.new()
	_lingkar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lingkar.draw.connect(_gambar_zona)
	_di(_putar, _lingkar, Vector2.ZERO, UK_MINI)
	_putar.move_child(_lingkar, 1)
	_nosignal.visible = false

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 18)
	var pin := UISigma.tombol_gambar("SG_UI_Icon_Site1", Vector2(32, 32))
	pin.pressed.connect(func(): UISigma.toast(self, "Penanda peta segera hadir"))
	v.add_child(pin)
	var chat := UISigma.tombol_gambar("SG_UI_Icon_talk", Vector2(32, 32))
	chat.pressed.connect(func(): UISigma.toast(self, "Quick chat tidak tersedia (offline)"))
	v.add_child(chat)
	_jangkar(v, 0, 0, KIRI_MINI + UK_MINI.x + 20, 118)
	_kolom_br = v


func _tekstur_ulang(nama: String) -> Texture2D:
	var t := UISigma.tex(nama)
	if t == null:
		return null
	var img := t.get_image()
	return ImageTexture.create_from_image(img) if img else t

func _fase() -> String:
	var f = arena.get("fase")
	return str(f) if f != null else "darat"


var _m_pusat := PUSAT
var _m_lebar := LEBAR
var _m_v0 := 0.55
var _m_zoom := ZOOM
func _peta_uv(p: Vector3) -> Vector2:
	return Vector2(0.5 - (p.x - _m_pusat.x) / _m_lebar, _m_v0 - (p.z - _m_pusat.y) / _m_lebar)

func _pakai_peta_mini() -> void:
	var pm_ = arena.get("peta_mini") if arena else null
	if not pm_ is Dictionary or (pm_ as Dictionary).is_empty():
		return
	var t = load(pm_.tex) if ResourceLoader.exists(pm_.tex) else null
	if t == null:
		return
	_peta_at.atlas = t
	_m_pusat = pm_.pusat
	_m_lebar = pm_.lebar
	_m_v0 = pm_.get("v0", 0.5)
	_m_zoom = pm_.get("zoom", 60.0)
	_zoom = _m_zoom

func _update_minimap(delta: float) -> void:
	var pm := _target()
	var f := _fase()
	_nosignal.visible = f == "tunggu"
	if pm == null or f == "tunggu":
		return
	var di_udara := f == "pesawat" or f == "terjun" or f == "parasut"
	var px := 1024.0

	if _pos_lalu != Vector3.INF and delta > 0.0:
		_laju = lerpf(_laju, Vector2(pm.global_position.x - _pos_lalu.x, pm.global_position.z - _pos_lalu.z).length() / delta, 1.0 - exp(-2.0 * delta))
	_pos_lalu = pm.global_position
	var zoom_darat := _m_zoom
	if int(SesiSigma.atur("minimap_auto", 0)) == 1:
		zoom_darat *= 1.0 + clampf((_laju - 6.0) / 20.0, 0.0, 1.0) * 0.9
	_zoom = lerpf(_zoom, 1500.0 if f == "pesawat" else (650.0 if di_udara else zoom_darat), 1.0 - exp(-3.0 * delta))
	var luas := _zoom / _m_lebar * px
	var asp := UK_MINI.y / UK_MINI.x
	var uv := _peta_uv(pm.global_position)

	var bobot := clampf((_zoom - 650.0) / (1500.0 - 650.0), 0.0, 1.0) if _m_lebar == LEBAR else 0.0
	var uv_c := uv.lerp(_peta_uv(PUSAT_PULAU), bobot)
	var lx := luas * (UK_MINI.x + LEBIH * 2.0) / UK_MINI.x
	var ly := luas * asp * (UK_MINI.y + LEBIH * 2.0) / UK_MINI.y
	_peta_at.region = Rect2(uv_c.x * px - lx * 0.5, uv_c.y * px - ly * 0.5, lx, ly)
	var skala := (px / luas) * UK_MINI.x
	var pos_saya := UK_MINI * 0.5 + (uv - uv_c) * skala
	var kam = pm.get("kamera")
	var maju := Vector3(0, 0, -1)
	if kam:
		maju = kam.depan_datar()

	var sudut := atan2(-maju.x, maju.z)
	_arah = rad_to_deg(sudut)
	_kerucut.rotation = sudut

	var putar := int(SesiSigma.atur("minimap_putar", 1)) == 0 and f != "pesawat"
	_putar.rotation = lerp_angle(_putar.rotation, -sudut if putar else 0.0, 1.0 - exp(-12.0 * delta))
	_kerucut.position = pos_saya - Vector2(31, 60)
	_panah.position = pos_saya - Vector2(11, 11)
	var badan := Vector3(0, 0, 1).rotated(Vector3.UP, pm.global_rotation.y)
	_panah.rotation = atan2(-badan.x, badan.z)
	_panah.visible = f != "pesawat"
	_kerucut.visible = f != "pesawat"

	var rute = arena.get("rute")
	_garis.visible = di_udara and rute is Array and rute.size() == 2
	if _garis.visible:
		_garis_ab = [UK_MINI * 0.5 + (_peta_uv(rute[0]) - uv_c) * skala, UK_MINI * 0.5 + (_peta_uv(rute[1]) - uv_c) * skala]
		_garis.queue_redraw()
	var ps = arena.get("pesawat")
	_ikon_pesawat.visible = di_udara and ps != null and is_instance_valid(ps) and ps is Node3D
	if _ikon_pesawat.visible:
		var pp: Vector2 = UK_MINI * 0.5 + (_peta_uv(ps.global_position) - uv_c) * skala
		_ikon_pesawat.position = pp - Vector2(10, 10)
		var dp: Vector3 = -ps.global_basis.z
		_ikon_pesawat.rotation = atan2(-dp.x, dp.z)

	var k := 0
	var bots = arena.get("bots")
	if bots is Array:
		for bt in bots:
			if k >= _tanda.size():
				break
			if not is_instance_valid(bt) or bt.tim != pm.tim or not bt.hidup:
				continue
			var pos := UK_MINI * 0.5 + (_peta_uv(bt.global_position) - uv_c) * skala
			var t: TextureRect = _tanda[k]
			t.visible = Rect2(Vector2.ZERO, UK_MINI).has_point(pos)
			t.position = pos - Vector2(8, 8)
			k += 1
	for j in range(k, _tanda.size()):
		_tanda[j].visible = false
	var z = arena.get("zona")
	_zona_gambar = {}
	if z != null and is_instance_valid(z) and not di_udara:
		var per_m: float = skala / _m_lebar
		_zona_gambar = {
			"c": UK_MINI * 0.5 + (_peta_uv(Vector3(z.pusat.x, 0, z.pusat.y)) - uv_c) * skala, "r": z.jari * per_m,
			"c2": UK_MINI * 0.5 + (_peta_uv(Vector3(z.pusat_baru.x, 0, z.pusat_baru.y)) - uv_c) * skala, "r2": z.jari_baru * per_m,
			"saya": pos_saya, "luar": not z.di_dalam(pm.global_position)}
	_lingkar.queue_redraw()

func _gambar_zona() -> void:
	if _zona_gambar.is_empty():
		return
	var g := _zona_gambar
	_lingkar.draw_arc(g.c2, maxf(g.r2, 1.5), 0, TAU, 64, Color(1, 1, 1, 0.95), 1.5)
	_lingkar.draw_arc(g.c, maxf(g.r, 1.5), 0, TAU, 96, Color(0.3, 0.6, 1.0), 2.5)
	if g.luar:
		_lingkar.draw_dashed_line(g.saya, g.c2, Color(1, 1, 1, 0.9), 1.5, 4.0)



func _buat_tim() -> void:
	var sinyal := HBoxContainer.new()
	sinyal.add_child(UISigma.gambar("SG_icon_wifi_green", Vector2(18, 14)))
	_lbl.ping = UISigma.label(str(randi_range(24, 60)), 11, Color(0.75, 1, 0.75), 2)
	sinyal.add_child(_lbl.ping)
	_jangkar(sinyal, 0, 0, KIRI_MINI + UK_MINI.x + 120, 6)
	_sinyal = sinyal
	_tim = VBoxContainer.new()
	_tim.add_theme_constant_override("separation", 4)
	_jangkar(_tim, 0, 0, KIRI_MINI + UK_MINI.x + 80, 62)

func _baris_tim(no: int, nama: String, hp: float, hidup: bool) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(110, 24)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var kotak := _kotak(WARNA_TIM[(no - 1) % 4], Vector2(14, 16))
	_di(c, kotak, Vector2(0, 0))
	var n := UISigma.label(str(no), 11, Color.WHITE, 2)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_di(kotak, n, Vector2(0, -1), Vector2(14, 16))
	var l := UISigma.label(nama, 11, UISigma.KUNING if no == 1 else Color.WHITE, 2)
	l.clip_text = true
	_di(c, l, Vector2(17, -1), Vector2(80, 15))
	if no == 1:
		UISigma.pasang_v(l, 13)
	var bg := _kotak(Color(0, 0, 0, 0.45), Vector2(92, 4))
	_di(c, bg, Vector2(17, 16))
	var isi := _kotak(Color.WHITE if hidup else Color(1, 0.3, 0.3), Vector2(92 * clampf(hp, 0.0, 1.0), 4))
	_di(c, isi, Vector2(17, 16))
	return c

var _t_tim := 0.0

func _update_tim(delta: float) -> void:
	_t_tim -= delta
	if _t_tim > 0.0:
		return
	_t_tim = 0.25
	for c in _tim.get_children():
		c.queue_free()
	var pm := _target()
	if pm == null:
		return
	var nama: String = "Kamu"
	if pm != _pemain():
		var nt = pm.get("nama_tampil")
		nama = str(nt) if nt != null and str(nt) != "" else "Bot"
	elif SesiSigma.d.nama != "":
		nama = SesiSigma.d.nama
	_tim.add_child(_baris_tim(1, nama, float(pm.hp) / float(pm.hp_maks), pm.hidup))
	var no := 2
	var bots = arena.get("bots")
	if bots is Array:
		for b in bots:
			if is_instance_valid(b) and b.tim == pm.tim:
				_tim.add_child(_baris_tim(no, b.nama_tampil, float(b.hp) / float(b.hp_maks), b.hidup))
				no += 1



func _buat_kompas() -> void:
	_kompas = Control.new()
	_kompas.custom_minimum_size = Vector2(250, 34)
	_kompas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kompas.draw.connect(_gambar_kompas)
	_jangkar(_kompas, 0.5, 0, 0, 0)
	var box := _kotak(Color(0.05, 0.15, 0.1, 0.85), Vector2(36, 16), "SG_UI_White3")
	_lbl.arah = UISigma.label("0", 13, Color(0.35, 1.0, 0.55), 2)
	_lbl.arah.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_di(box, _lbl.arah, Vector2(0, -2), Vector2(36, 16))
	_jangkar(box, 0.5, 0, 0, 34)

	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UISigma.kotak("SG_UI_normal_BG03", Color(0.08, 0.08, 0.08, 0.85), Vector4(30, 2, 14, 2)))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	p.add_child(h)
	h.add_child(UISigma.gambar("SG_UI_Icon_Time", Vector2(16, 16), UISigma.KUNING))
	_banner = UISigma.label("", 13, Color.WHITE, 2)
	h.add_child(_banner)
	_jangkar(p, 0.5, 0, 0, 52)
	_lbl.banner_panel = p

	_tunggu = Control.new()
	_tunggu.custom_minimum_size = Vector2(64, 64)
	_tunggu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ring := UISigma.gambar("SG_UI_WaitingCountDown_bg", Vector2(64, 64))
	_di(_tunggu, ring, Vector2.ZERO, Vector2(64, 64))
	_lbl.tunggu = UISigma.label("20", 26, Color.WHITE, 3)
	_lbl.tunggu.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl.tunggu.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_di(_tunggu, _lbl.tunggu, Vector2(0, -2), Vector2(64, 64))
	var ket := UISigma.label("Match starts soon", 13, Color.WHITE, 2)
	ket.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_di(_tunggu, ket, Vector2(-68, 64), Vector2(200, 18))
	_jangkar(_tunggu, 0.5, 0, -32, 8)
	_tunggu.visible = false

func _gambar_kompas() -> void:
	var w := _kompas.size.x
	var f := UISigma.font()
	var tengah := w * 0.5
	var px_per_deg := w / 120.0
	var arah := fposmod(_arah, 360.0)
	var huruf := {0: "N", 45: "NE", 90: "E", 135: "SE", 180: "S", 225: "SW", 270: "W", 315: "NW"}
	_kompas.draw_rect(Rect2(0, 0, w, 30), Color(0, 0, 0, 0.18))
	var mulai := int(floor((arah - 60.0) / 15.0)) * 15
	for d in range(mulai, int(arah + 61.0), 15):
		var x := tengah + (d - arah) * px_per_deg
		if x < 4 or x > w - 4:
			continue
		var dd := int(fposmod(d, 360))
		var a := 1.0 - absf(x - tengah) / tengah * 0.7
		if huruf.has(dd):
			_kompas.draw_string(f, Vector2(x - 10, 24), huruf[dd], HORIZONTAL_ALIGNMENT_CENTER, 20, 17, Color(1, 1, 1, a))
			_kompas.draw_line(Vector2(x, 27), Vector2(x, 32), Color(1, 1, 1, a), 2)
		else:
			_kompas.draw_string(f, Vector2(x - 12, 15), str(dd), HORIZONTAL_ALIGNMENT_CENTER, 24, 11, Color(1, 1, 1, a * 0.9))
			_kompas.draw_line(Vector2(x, 19), Vector2(x, 25), Color(1, 1, 1, a * 0.8), 1.5)
	_kompas.draw_line(Vector2(tengah, 26), Vector2(tengah, 34), UISigma.HIJAU, 2)

var _pembukaan_sudah := false
var _fo_siap := false
var _kolom_br: Control
var _sinyal: Control
var _kanan_atas: Control

## Fight Out (video gameplay asli): minimap menempel kiri atas + kolom tombol pengaturan/suara/mic/chat,
## daftar teman di bawah minimap, sinyal di kiri bawah; panel koin/hidup/kill BR disembunyikan (uang FO dari FightOut).
func _atur_fo() -> void:
	_fo_siap = true
	_jangkar(_lbl.minimap, 0, 0, 0, 2)
	_lbl.minimap.visible = true
	if _kolom_br:
		_kolom_br.visible = false
	if _kanan_atas:
		_kanan_atas.visible = false
	if _sinyal:
		_jangkar(_sinyal, 0, 1, 70, -22)
	_jangkar(_tim, 0, 0, 2, UK_MINI.y + 14)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	var ikon := [["SG_UI_Icon_Site_new02", _buka_menu], ["SG_UI_Icon_speaker", func(): UISigma.toast(self, "Suara tim")],
		["SG_UI_Icon_voice", func(): UISigma.toast(self, "Mikrofon")], ["SG_UI_Icon_talk", func(): UISigma.toast(self, "Quick chat")]]
	for it in ikon:
		var b := UISigma.tombol_gambar(it[0], Vector2(26, 26))
		b.modulate = Color(0.55, 0.85, 1.0) if it[0] == "SG_UI_Icon_Site_new02" else Color(1, 1, 1, 0.9)
		b.pressed.connect(it[1])
		v.add_child(b)
	_jangkar(v, 0, 0, UK_MINI.x + 18, 14)

func _update_banner() -> void:
	var f := _fase()

	if arena.get("fight_out") == true:
		if not _fo_siap:
			_atur_fo()
		_kompas.visible = false
		_lbl.arah.get_parent().visible = false
		_lbl.banner_panel.visible = false
		_tunggu.visible = false
		return
	if arena.get("mode_duel") == true:
		_lbl.minimap.visible = false
		_kompas.visible = false
		_lbl.arah.get_parent().visible = false
		_lbl.banner_panel.visible = false
		_tunggu.visible = false
		return

	if f == "pesawat" and not _pembukaan_sudah:
		_pembukaan_sudah = true
		var cl := CanvasLayer.new()
		cl.layer = 20
		add_child(cl)
		var pb := PembukaanSigma.new()
		pb.tree_exited.connect(cl.queue_free)
		cl.add_child(pb)

	var zm = arena.get_meta("zona_muncul") if arena.has_meta("zona_muncul") else null
	var zn = arena.get("zona")
	if zm != null and f != "tunggu" and (zn == null or not is_instance_valid(zn)):
		var sisa_z := maxf(0.0, float(zm) - Time.get_unix_time_from_system())
		_lbl.banner_panel.visible = true
		_banner.text = "Zona Aman akan muncul dalam %02d:%02d" % [int(sisa_z) / 60, int(sisa_z) % 60]
		_kompas.visible = true
		_lbl.arah.get_parent().visible = true
		_tunggu.visible = false
		return
	_kompas.visible = f != "tunggu"
	_lbl.arah.get_parent().visible = f != "tunggu"
	_lbl.banner_panel.visible = f == "darat"
	_tunggu.visible = f == "tunggu"
	if f == "tunggu":
		_lbl.tunggu.text = str(maxi(0, ceili(float(arena.get("hitung_mundur")))))
	if f != "darat":
		_t_mulai = Time.get_ticks_msec() / 1000.0
		return
	var z = arena.get("zona")
	if z != null and is_instance_valid(z):

		_banner.text = z.teks()
		if z.selesai and not arena.has_meta("waktu_habis"):
			arena.set_meta("waktu_habis", true)
			var hud2 = get_parent().get_parent()
			if hud2 and hud2.has_method("waktu_habis"):
				get_tree().create_timer(3.0).timeout.connect(hud2.waktu_habis)
		return
	var sisa := maxf(0.0, _batas - (Time.get_ticks_msec() / 1000.0 - _t_mulai))
	var mm := int(sisa) / 60
	var ss := int(sisa) % 60
	if arena.get("kill") != null:
		_banner.text = "Match ends in %02d:%02d" % [mm, ss]
		if sisa <= 0.0 and not arena.has_meta("waktu_habis"):
			arena.set_meta("waktu_habis", true)
			var hud = get_parent().get_parent()
			if hud and hud.has_method("waktu_habis"):
				hud.waktu_habis()
	else:
		_banner.text = "Training: shoot the targets"



func _buat_kanan_atas() -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	var ik_koin := UISigma.gambar("SG_UI_Icon_Coin", Vector2(26, 26))
	h.add_child(ik_koin)
	_lbl.koin = UISigma.label("0", 20, Color.WHITE, 3)
	_lbl.koin.custom_minimum_size.x = 56
	h.add_child(_lbl.koin)
	_koin = [ik_koin, _lbl.koin]
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UISigma.kotak("SG_UI_White3", Color(0.12, 0.2, 0.45, 0.85), Vector4(12, 1, 8, 1)))
	var hh := HBoxContainer.new()
	hh.add_theme_constant_override("separation", 6)
	p.add_child(hh)
	hh.add_child(UISigma.gambar("SG_ingame_hud_people_icon", Vector2(25, 22)))
	_lbl.hidup = UISigma.label("1", 19, Color.WHITE, 3)
	_lbl.hidup.custom_minimum_size.x = 32
	hh.add_child(_lbl.hidup)
	hh.add_child(UISigma.gambar("SG_ingame_hud_kill_icon", Vector2(25, 21), Color(1, 0.4, 0.45)))
	_lbl.kill = UISigma.label("0", 19, Color(1, 0.45, 0.5), 3)
	_lbl.kill.custom_minimum_size.x = 32
	hh.add_child(_lbl.kill)
	var gear := UISigma.tombol_gambar("SG_UI_Icon_Site_new02", Vector2(28, 28))
	gear.modulate = Color(0.45, 0.85, 1.0)
	gear.pressed.connect(_buka_menu)
	hh.add_child(gear)
	h.add_child(p)
	_jangkar(h, 1, 0, -70, 2)
	_kanan_atas = h

func _buka_menu() -> void:
	if is_instance_valid(_menu):
		return
	var hud = get_parent().get_parent()
	var j := UISigma.jendela("Menu", Vector2(380, 250))
	_menu = j.akar
	get_parent().add_child(_menu)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for it in [["PENGATURAN", "SG_UI_Btn_01_Big", func():
				UISigma.tutup_jendela(_menu)
				var pg := PengaturanSigma.buka(get_parent())
				pg.tree_exited.connect(func(): HudArenaSigma.terapkan_grafis(get_viewport()))],
			["KELUAR PERTANDINGAN", "SG_UI_Btn_02_Big", func():
				UISigma.tutup_jendela(_menu)
				hud.tanya_keluar()]]:
		var b := UISigma.tombol(it[0], it[1], Vector2(260, 52), 20)
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		b.pressed.connect(it[2])
		j.isi.add_child(b)






const S := 0.8
const WARNA_HP_KENDARAAN := Color(0.12, 0.92, 0.89)

func _gaya_kotak(b: Button, warna: Color) -> void:
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(st, UISigma.kotak("SG_UI_Weapon_Bg", warna, Vector4.ZERO))


func _bar_putih(induk: Control, tengah: Vector2, lebar: float) -> ProgressBar:
	var p := ProgressBar.new()
	p.show_percentage = false
	p.add_theme_stylebox_override("background", UISigma.kotak("SG_UI_White3", Color(1, 1, 1, 0.22), Vector4.ZERO))
	p.add_theme_stylebox_override("fill", UISigma.kotak("SG_UI_White3", Color.WHITE, Vector4.ZERO))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.size = Vector2(lebar, 5)
	p.position = tengah - p.size * 0.5
	induk.add_child(p)
	return p

func _buat_senjata() -> void:
	var akar := Control.new()
	akar.mouse_filter = Control.MOUSE_FILTER_IGNORE

	_jangkar(akar, 1, 0, -130.1 * S, 82.0 * S)
	_senjata_akar = akar
	var k := S * 0.99
	var utama := Button.new()
	_gaya_kotak(utama, Color.WHITE)
	utama.size = Vector2(256, 80) * k
	utama.position = -utama.size * 0.5
	akar.add_child(utama)
	utama.pressed.connect(func():
		var pm := _pemain()
		if int(SesiSigma.atur("reload_cepat", 1)) != 1:
			return
		if pm and pm.has_method("_mulai_reload"):
			pm._mulai_reload())
	var o := utama.size * 0.5
	_senjata_ikon = UISigma.gambar("SG_Icon_HUD_Scar", Vector2(150, 52) * k)
	_senjata_ikon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_senjata_ikon.size = Vector2(150, 52) * k
	_senjata_ikon.position = o + Vector2(35, 0) * k - _senjata_ikon.size * 0.5
	utama.add_child(_senjata_ikon)
	_lbl.amunisi = UISigma.label("30", 30, Color.WHITE, 3)
	_lbl.amunisi.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_lbl.amunisi.size = Vector2(60, 40)
	_lbl.amunisi.position = o + Vector2(-90, -8) * k - Vector2(60, 20)
	utama.add_child(_lbl.amunisi)
	_lbl.maks = UISigma.label("/∞", 17, Color(1, 1, 1, 0.85), 2)
	_lbl.maks.position = o + Vector2(-88, -5) * k - Vector2(0, 11)
	utama.add_child(_lbl.maks)
	_lbl.mode = UISigma.label("", 12, Color(1, 1, 1, 0.9), 2)
	_lbl.mode.position = o + Vector2(-120, 12) * k
	utama.add_child(_lbl.mode)
	_bar_reload = _bar_putih(utama, o + Vector2(0, 30) * k, 239 * k)

	for i in 2:
		var b := Button.new()
		_gaya_kotak(b, Color.WHITE)
		b.size = Vector2(128, 86) * k
		b.position = Vector2(-63 if i == 0 else 65, 82) * k - b.size * 0.5
		akar.add_child(b)
		var bo := b.size * 0.5
		var g := UISigma.gambar("SG_icon_HUD_fist", Vector2(65, 31) * k)
		g.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		g.size = Vector2(65, 34) * k
		g.position = bo + Vector2(-2, -5) * k - g.size * 0.5
		b.add_child(g)
		var l := UISigma.label("", 13, Color.WHITE, 2)
		l.position = Vector2(6, b.size.y - 30)
		b.add_child(l)
		var br := _bar_putih(b, bo + Vector2(0, 32) * k, 112 * k)
		var idx := i
		b.pressed.connect(func(): _ganti_ke_slot(idx))
		_slot.append([b, g, l, -1, br])

func _ganti_ke_slot(i: int) -> void:
	if spektator_aktif():
		return
	var pm := _pemain()
	if pm == null:
		return
	var s: int = _slot[i][3]
	if s >= 0 and s != pm.slot and (s == 2 or [pm.senjata_utama, pm.senjata_kedua][s] != ""):
		pm.ganti_senjata(s)

func _update_senjata() -> void:
	var pm := _target()
	if pm == null:
		return
	var s: int = pm.slot
	var pegang: int = s if s == 2 or [pm.senjata_utama, pm.senjata_kedua][s] != "" else 2
	var kap: int = pm.kapasitas[pegang]
	_lbl.amunisi.text = ("%d" % pm.isi[pegang]) if kap > 0 else ""
	var cd: int = int(pm.cadangan[pegang]) if "cadangan" in pm else -1
	_lbl.maks.text = ("/%d" % cd if cd >= 0 else "/∞") if kap > 0 else ""
	_lbl.amunisi.add_theme_color_override("font_color", Color(1, 0.45, 0.4) if kap > 0 and pm.isi[pegang] <= kap / 4 else Color.WHITE)
	_lbl.mode.text = "Reloading..." if pm._reload else ("Reload Cepat" if _fo_siap and kap > 0 else "")
	_bar_reload.visible = kap > 0
	_bar_reload.max_value = maxf(1, kap)
	_bar_reload.value = pm.isi[pegang]
	var ik := _ikon_slot(pm, pegang)
	_senjata_ikon.texture = UISigma.tex(ik) if ik != "" else null

	var lain := [0, 1, 2].filter(func(x): return x != pegang)
	for i in 2:
		var sl: Array = _slot[i]
		var w: int = lain[i]
		sl[3] = w
		var ada: bool = w == 2 or [pm.senjata_utama, pm.senjata_kedua][w] != ""
		var ik2 := _ikon_slot(pm, w) if ada else ""
		if w == 2 and ik2 == "":
			ik2 = "SG_icon_HUD_fist"
		(sl[1] as TextureRect).texture = UISigma.tex(ik2) if ik2 != "" else null
		var kp: int = pm.kapasitas[w]
		var cd2: int = int(pm.cadangan[w]) if "cadangan" in pm else -1
		(sl[2] as Label).text = ("%d" % (pm.isi[w] + maxi(cd2, 0))) if ada and kp > 0 else ""
		var br: ProgressBar = sl[4]
		br.visible = ada and kp > 0
		br.max_value = maxf(1, kp)
		br.value = pm.isi[w]

func _ikon_slot(pm: Node, s: int) -> String:
	var p: String = [pm.senjata_utama, pm.senjata_kedua, pm.get("senjata_jarak_dekat") if pm.get("senjata_jarak_dekat") else ""][s]
	if s == 2 and p != "":
		var m: Dictionary = PrajuritTPS.MELEE.get(p.get_file(), {})
		return str(m.get("ikon", "SG_icon_HUD_fist"))
	if p == "":

		return "SG_icon_HUD_fist" if s == 2 or s == pm.slot else ""
	var ik := ikon_senjata(p.get_file())
	return ik if ik != "" else ("SG_Icon_HUD_Scar" if s == 0 else "SG_Icon_HUD_USP")






const CROSSHAIR_CINCIN := true
const BIDIK_TIPE := {
	"1": [["SG_icon_aim", 50, 50, 4, Vector2(0, 0), 0.0]],
	"2": [["SG_Icon_Crosshair_Type5", 22, 36, 5, Vector2(-10, 0), 0.0], ["SG_Icon_Crosshair_Type5", 22, 36, 5, Vector2(10, 0), 180.0]],
	"3": [["SG_Icon_Crosshair_Type1", 20, 20, 8, Vector2(0, 5), 315.0], ["SG_Icon_Crosshair_Type1", 20, 20, 8, Vector2(5, -5), 195.0],
		["SG_Icon_Crosshair_Type1", 20, 20, 8, Vector2(-5, -5), 75.0]],
	"41": [["SG_Icon_Crosshair_Type3", 20, 8, 5, Vector2(-7, 0), 0.0], ["SG_Icon_Crosshair_Type3", 20, 8, 5, Vector2(0, 7), 270.0],
		["SG_Icon_Crosshair_Type3", 20, 8, 3, Vector2(7, 0), 0.0], ["SG_Icon_Crosshair_Type3", 20, 8, 5, Vector2(0, -7), 90.0]],
	"42": [["SG_Icon_Crosshair_Type4", 20, 20, 8, Vector2(-2, 2), 0.0], ["SG_Icon_Crosshair_Type4", 20, 20, 8, Vector2(2, 2), 270.0],
		["SG_Icon_Crosshair_Type4", 20, 20, 8, Vector2(2, -2), 180.0], ["SG_Icon_Crosshair_Type4", 20, 20, 8, Vector2(-2, -2), 90.0]],
}
const PIVOT_NGUI := [Vector2(0, 0), Vector2(0.5, 0), Vector2(1, 0), Vector2(0, 0.5), Vector2(0.5, 0.5), Vector2(1, 0.5),
	Vector2(0, 1), Vector2(0.5, 1), Vector2(1, 1)]
var _bidik_bagian := {}
var _bidik_tipe := ""


func _potongan(induk: Control, nama: String, w: float, h: float, pivot: int, pos: Vector2, rot: float, warna := Color.WHITE) -> TextureRect:
	var t := TextureRect.new()
	t.texture = UISigma.tex(nama)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.size = Vector2(w, h) * S
	t.pivot_offset = t.size * PIVOT_NGUI[pivot]
	t.position = Vector2(pos.x, -pos.y) * S - t.pivot_offset
	t.rotation = -deg_to_rad(rot)
	t.modulate = warna
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.set_meta("asal", t.position)
	t.set_meta("arah", Vector2(pos.x, -pos.y).normalized())
	induk.add_child(t)
	return t


func _tipe_bidik(pm: Node) -> String:


	if CROSSHAIR_CINCIN:
		return "1"
	var n: String = pm.nama_senjata()
	match pm._jenis():
		"secondary":
			return "3"
	if n in PrajuritTPS.SNIPER:
		return "1"
	if n in PrajuritTPS.SHOTGUN:
		return "2"
	if n in ["UMP45", "MP40", "MP5", "P90", "Vector", "Thompson", "Mac10", "PP19", "UZI", "HealingSub"]:
		return "42"
	return "41"

func _buat_tengah() -> void:
	var ch := Control.new()
	ch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_jangkar(ch, 0.5, 0.5, 0, 0)
	_bidikan = ch
	if not CROSSHAIR_CINCIN:
		_potongan(ch, "SG_Icon_Aim_Center", 10, 10, 4, Vector2.ZERO, 0.0)
	for tp in BIDIK_TIPE:
		var g := Control.new()
		g.mouse_filter = Control.MOUSE_FILTER_IGNORE
		g.visible = false
		ch.add_child(g)
		for p in BIDIK_TIPE[tp]:
			_potongan(g, p[0], p[1], p[2], p[3], p[4], p[5])
		_bidik_bagian[tp] = g

	_hit = Control.new()
	_hit.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hit.visible = false
	_jangkar(_hit, 0.5, 0.5, 0, 0)
	for it in [[Vector2(-15, 15), 225.0], [Vector2(15, 15), 135.0], [Vector2(-15, -15), 315.0], [Vector2(15, -15), 45.0]]:
		_potongan(_hit, "SG_Icon_ReplacementStrip_Kill", 7, 34, 4, it[0], it[1])

	var ps := Control.new()
	ps.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_jangkar(ps, 0.5, 1, -146.3 * S, -48.5 * S)
	_potongan(ps, "SG_UI_fire_bg", 40, 40, 4, Vector2(-50.9, 0), 0.0, Color(0.357, 0.357, 0.388))
	_ikon_rompi = _potongan(ps, "SG_UI_Armor_P1", 36, 34, 4, Vector2(-50.9, 1.1), 0.0, Color(1, 1, 1, 0.35))
	_lbl.hp = UISigma.label("HP", 12, Color.WHITE, 2)
	_lbl.hp.position = Vector2(-24, 2 - 9) * S
	ps.add_child(_lbl.hp)
	_lbl.hp_angka = UISigma.label("200", 12, Color.WHITE, 2)
	_lbl.hp_angka.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_lbl.hp_angka.size = Vector2(40, 16)
	_lbl.hp_angka.position = Vector2(51 - 40 / S - 4, 2 - 9) * S
	ps.add_child(_lbl.hp_angka)
	_lbl.ep = UISigma.label("EP", 12, Color(0.992, 0.898, 0.263), 2)
	_lbl.ep.position = Vector2(-24, -15 - 9) * S
	ps.add_child(_lbl.ep)
	_lbl.ep_angka = UISigma.label("0", 12, Color(0.992, 0.898, 0.263), 2)
	_lbl.ep_angka.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_lbl.ep_angka.size = Vector2(40, 16)
	_lbl.ep_angka.position = Vector2(51 - 40 / S - 4, -15 - 9) * S
	ps.add_child(_lbl.ep_angka)
	_bar_hp = _bar_asli(ps, Vector2(51, 2.6), Vector2(280, 16), Vector2(276, 10), Color(0.3, 0.92, 0.45))
	_bar_ep = _bar_asli(ps, Vector2(51, -14.4), Vector2(280, 12), Vector2(276, 7), Color(0.992, 0.898, 0.263))


	_feed = VBoxContainer.new()
	_feed.add_theme_constant_override("separation", 2)
	_jangkar(_feed, 0.5, 1, 0, -70)

	_luar = Control.new()
	_luar.set_anchors_preset(Control.PRESET_FULL_RECT)
	_luar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_luar.visible = false
	add_child(_luar)
	var biru := ColorRect.new()
	biru.color = Color(0.2, 0.45, 1.0, 0.16)
	biru.set_anchors_preset(Control.PRESET_FULL_RECT)
	biru.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_luar.add_child(biru)
	for i in 3:
		var path := "res://sigma_tps/zona/VFX_ElectricZone_Damage00%d_A.png" % (i + 1)
		if not ResourceLoader.exists(path):
			continue
		var t := TextureRect.new()
		t.texture = load(path)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_SCALE
		t.modulate = Color(0.45, 0.75, 1.0, 0.6)
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		t.size = Vector2(420, 420)
		_luar.add_child(t)
		t.set_anchors_preset([Control.PRESET_TOP_LEFT, Control.PRESET_BOTTOM_RIGHT, Control.PRESET_BOTTOM_LEFT][i])
		t.position = [Vector2(-120, -120), Vector2(-300, -300), Vector2(-120, -300)][i]
	var peringatan := UISigma.label("You are outside the Safe Zone!", 18, Color(0.6, 0.85, 1.0), 4)
	peringatan.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_luar.add_child(peringatan)
	peringatan.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	peringatan.position.y = 92
	_merah = ColorRect.new()
	_merah.color = Color(1, 0, 0, 0)
	_merah.set_anchors_preset(Control.PRESET_FULL_RECT)
	_merah.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_merah)
	move_child(_merah, 0)
	_lbl.info = UISigma.label("", 24, Color.WHITE, 5)
	_lbl.info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_jangkar(_lbl.info, 0.5, 0.5, 0, -110)


func _bar_asli(induk: Control, kiri_tengah: Vector2, uk_bg: Vector2, uk_isi: Vector2, warna: Color) -> ProgressBar:
	var p := ProgressBar.new()
	p.show_percentage = false
	var bg := UISigma.kotak("SG_HP_BG", Color(1, 1, 1, 0.588), Vector4.ZERO)
	p.add_theme_stylebox_override("background", bg)
	var isi := UISigma.kotak("SG_HP_Bar", warna, Vector4.ZERO)
	var pad := (uk_bg - uk_isi) * 0.5 * S
	isi.expand_margin_top = -pad.y
	isi.expand_margin_bottom = -pad.y
	isi.expand_margin_left = -pad.x
	isi.expand_margin_right = -pad.x
	p.add_theme_stylebox_override("fill", isi)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.size = uk_bg * S
	p.position = Vector2(kiri_tengah.x * S, kiri_tengah.y * S - p.size.y * 0.5)
	induk.add_child(p)
	return p

const WARNA_BIDIK_MUSUH := Color(1.0, 0.08, 0.08)



const WARNA_DAMAGE := Color(1.0, 0.93, 0.03)
const WARNA_DAMAGE_KEPALA := Color(1.0, 0.13, 0.1)
const UMUR_DAMAGE := 0.85
var _damage := []
var _n_damage := 0


func teks_damage(nilai: int, titik: Vector3, kepala: bool) -> void:
	var l := Label.new()
	l.text = str(nilai)
	l.add_theme_font_size_override("font_size", 30 if kepala else 26)
	l.add_theme_color_override("font_color", WARNA_DAMAGE_KEPALA if kepala else WARNA_DAMAGE)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("outline_size", 6)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.size = Vector2(90, 40)
	l.pivot_offset = l.size * 0.5
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	_n_damage += 1
	var geser: float = [0.0, 22.0, -22.0, 12.0, -12.0][_n_damage % 5]
	_damage.append([l, titik, 0.0, geser])
	_atur_damage(_damage[-1])

func _atur_damage(d: Array) -> void:
	var l: Label = d[0]
	var cam := get_viewport().get_camera_3d()
	if cam == null or cam.is_position_behind(d[1]):
		l.visible = false
		return
	l.visible = true
	var u: float = d[2] / UMUR_DAMAGE
	var p := cam.unproject_position(d[1])
	l.position = p - l.size * 0.5 + Vector2(float(d[3]), -28.0 - 46.0 * u)
	var sk := 1.0 + 0.5 * maxf(0.0, 1.0 - d[2] / 0.12)
	l.scale = Vector2(sk, sk)
	l.modulate.a = 1.0 if u < 0.55 else maxf(0.0, 1.0 - (u - 0.55) / 0.45)

func _update_damage(delta: float) -> void:
	for i in range(_damage.size() - 1, -1, -1):
		var d: Array = _damage[i]
		d[2] += delta
		if d[2] >= UMUR_DAMAGE or not is_instance_valid(d[0]):
			if is_instance_valid(d[0]):
				(d[0] as Label).queue_free()
			_damage.remove_at(i)
		else:
			_atur_damage(d)
var _t_bidik := 0.0
var _bidik_merah := false


func _bidik_musuh(pm: Node) -> bool:
	_t_bidik -= get_process_delta_time()
	if _t_bidik > 0.0:
		return _bidik_merah
	_t_bidik = 0.05
	_bidik_merah = false
	if not pm.has_method("_sinar") or not pm is Node3D:
		return false
	var r: Array = pm.call("_sinar")
	var jarak := 120.0
	if pm.has_method("_statistik"):
		jarak = float((pm.call("_statistik") as Dictionary).get("jarak", 120.0))
	var q := PhysicsRayQueryParameters3D.create(r[0], r[0] + (r[1] as Vector3) * jarak)
	q.exclude = [(pm as CollisionObject3D).get_rid()]
	var h := (pm as Node3D).get_world_3d().direct_space_state.intersect_ray(q)
	if h.is_empty() or h.collider == null:
		return false
	var c: Object = h.collider
	if c is PrajuritTPS:
		var p := c as PrajuritTPS
		_bidik_merah = p.hidup and p.tim != int(pm.get("tim"))
	elif c is Node and ((c as Node).is_in_group("sasaran_latihan") or (c as Node).get_parent() and (c as Node).get_parent().is_in_group("sasaran_latihan")):
		var n: Node = c if (c as Node).is_in_group("sasaran_latihan") else (c as Node).get_parent()
		_bidik_merah = not n.has_method("aa_hidup") or bool(n.call("aa_hidup"))
	return _bidik_merah


func _update_bidikan(pm: Node) -> void:
	if not _bidikan.visible or pm == null:
		return
	var tp := _tipe_bidik(pm)
	if tp != _bidik_tipe:
		for k in _bidik_bagian:
			_bidik_bagian[k].visible = k == tp
		_bidik_tipe = tp

	var merah := _bidik_musuh(pm)
	_bidikan.modulate = WARNA_BIDIK_MUSUH if merah else Color.WHITE
	var sebar := float(pm.call("sebar_sekarang")) if pm.has_method("sebar_sekarang") else 0.0
	var cam: Camera3D = get_viewport().get_camera_3d()
	var fov := deg_to_rad(cam.fov if cam else 62.0)
	var tinggi := get_viewport_rect().size.y
	var px := tan(sebar) / tan(fov * 0.5) * tinggi * 0.5
	var g: Control = _bidik_bagian[tp]
	if tp == "1":

		var t: TextureRect = g.get_child(0)
		var dasar := 0.0
		if pm.has_method("_statistik"):
			dasar = float((pm.call("_statistik") as Dictionary).get("sebar", 0.0)) * (0.4 if pm.get("bidik") else 1.0)
		var rasio := (sebar / dasar - 1.0) if dasar > 0.0 else 0.0
		var sk := 1.0 + clampf(rasio, 0.0, 2.0) * 0.3
		t.scale = t.scale.lerp(Vector2(sk, sk), 0.35)
		return
	for t in g.get_children():
		var tr := t as TextureRect
		tr.position = tr.position.lerp(tr.get_meta("asal") + tr.get_meta("arah") * px, 0.5)

func _update_feed() -> void:
	var hud = arena.get("_hud")
	var daftar: Array = []
	if hud is Dictionary and hud.has("feed_list"):
		daftar = hud.feed_list
	if daftar == _feed_lama:
		return
	_feed_lama = daftar.duplicate()
	for c in _feed.get_children():
		c.queue_free()
	for t in daftar.slice(maxi(0, daftar.size() - 3)):
		var bag: PackedStringArray = str(t).split("  ➜  ")
		var h := HBoxContainer.new()
		h.alignment = BoxContainer.ALIGNMENT_CENTER
		h.add_theme_constant_override("separation", 6)
		h.add_child(UISigma.label(bag[0], 14, Color.WHITE, 3))
		h.add_child(UISigma.label("Eliminated", 14, Color(1, 0.3, 0.3), 3))
		h.add_child(UISigma.label(bag[1] if bag.size() > 1 else "", 14, Color.WHITE, 3))
		_feed.add_child(h)

func _update_luar_zona(pm: Node) -> void:
	var z = arena.get("zona")
	var luar: bool = z != null and is_instance_valid(z) and pm != null and pm.hidup and not z.di_dalam(pm.global_position)
	_luar.visible = luar
	if luar:
		_luar.modulate.a = 0.7 + 0.3 * sin(Time.get_ticks_msec() / 180.0)
		if not is_instance_valid(_suara_luar) and UISigma._S:
			_suara_luar = UISigma._S.loop(self, "SFX_Ingame_KillZoneNew", -8.0)
	elif is_instance_valid(_suara_luar):
		_suara_luar.queue_free()



var _notif: Control



func notif_kill(korban: String, kepala: bool, beruntun: int, tangan: bool) -> void:
	if is_instance_valid(_notif):
		_notif.queue_free()
	var n := Control.new()
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	n.custom_minimum_size = Vector2(240, 170)
	_jangkar(n, 0.5, 0.0, 0, 92)
	_notif = n
	var burst := UISigma.gambar("SG_UI_FirstBlood_BG_02" if beruntun >= 2 else "SG_UI_FirstBlood_BG_01", Vector2(187, 111))
	_di(n, burst, Vector2(26, 0), Vector2(187, 111))
	var ikon := "SG_UI_FirstBlood_icon_kill01"
	if tangan:
		ikon = "SG_UI_FirstBlood_icon_kill04"
	elif kepala:
		ikon = "SG_UI_FirstBlood_icon_kill02"
	elif beruntun >= 3:
		ikon = "SG_UI_FirstBlood_icon_kill03"
	var ik := UISigma.gambar(ikon, Vector2(84, 80))
	_di(n, ik, Vector2(78, 14), Vector2(84, 80))
	if beruntun >= 2:
		var garis := UISigma.gambar("SG_UI_FirstBlood_BG_Blood_YES", Vector2(90, 15))
		_di(n, garis, Vector2(20, 92), Vector2(90, 15))
	var teks: String = ["ELIMINATED", "DOUBLE KILL", "TRIPLE KILL", "QUADRA KILL", "PENTA KILL"][clampi(beruntun, 1, 5) - 1]
	if beruntun == 1 and kepala:
		teks = "HEADSHOT"
	var l := UISigma.label(teks, 26, UISigma.KUNING if beruntun < 2 else Color(0.45, 0.95, 1.0), 4)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_di(n, l, Vector2(0, 104), Vector2(240, 34))
	var nm := UISigma.label(korban, 15, Color.WHITE, 3)
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_di(n, nm, Vector2(0, 136), Vector2(240, 22))
	n.pivot_offset = Vector2(120, 60)
	n.scale = Vector2(1.7, 1.7)
	n.modulate.a = 0.0
	var tw := n.create_tween()
	tw.set_parallel()
	tw.tween_property(n, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(n, "modulate:a", 1.0, 0.12)
	tw.chain().tween_interval(1.4)
	tw.chain().tween_property(n, "modulate:a", 0.0, 0.35)
	tw.chain().tween_callback(n.queue_free)
	ik.pivot_offset = Vector2(42, 40)
	ik.create_tween().tween_property(ik, "rotation", 0.0, 0.3).from(-0.5).set_trans(Tween.TRANS_BACK)

func kena(tewas: bool) -> void:
	_hit.visible = true
	_hit.modulate = Color(1, 0.25, 0.25) if tewas else Color.WHITE
	get_tree().create_timer(0.14).timeout.connect(func(): _hit.visible = false)

func terluka() -> void:
	_merah.color.a = 0.3
	create_tween().tween_property(_merah, "color:a", 0.0, 0.4)




var _cincin: Control
var _obat_sambung := false
func pakai_medis() -> void:
	var pm := _pemain()
	if pm == null or not pm.hidup:
		return
	if pm.get("obat") != null and float(pm.obat) > 0.0:
		pm.batal_obat()
		return
	if jumlah_medis() <= 0:
		UISigma.toast(self, "Kotak P3K habis")
		return
	if pm.hp >= pm.hp_maks:
		UISigma.toast(self, "HP is full")
		return
	if not pm.has_method("mulai_obat"):
		return
	if not _obat_sambung:
		_obat_sambung = true
		pm.obat_selesai.connect(func():
			if pm.get("medkit") != null:
				pm.medkit -= 1
			else:
				_medis -= 1
			UISigma.toast(self, "+%d HP" % pm.PULIH_OBAT))
	if not pm.mulai_obat():
		UISigma.toast(self, "Tidak bisa memakai P3K sekarang")
		return
	if _cincin == null:
		_cincin = Control.new()
		_cincin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_cincin.custom_minimum_size = Vector2(120, 120)
		_cincin.size = Vector2(120, 120)
		_jangkar(_cincin, 0.5, 0.5, 0, 60)
		_cincin.draw.connect(func():
			var p2 := _pemain()
			if p2 == null or float(p2.get("obat")) <= 0.0:
				return
			var sisa: float = p2.obat
			var c := Vector2(60, 60)
			_cincin.draw_circle(c, 44, Color(0, 0, 0, 0.45))
			_cincin.draw_arc(c, 40, 0, TAU, 48, Color(1, 1, 1, 0.2), 6, true)
			_cincin.draw_arc(c, 40, -PI / 2, -PI / 2 + TAU * (1.0 - sisa / p2.WAKTU_OBAT), 48, UISigma.HIJAU, 6, true)
			var f := UISigma.font()
			_cincin.draw_string(f, c + Vector2(-30, 9), "%.1f" % sisa, HORIZONTAL_ALIGNMENT_CENTER, 60, 24, Color.WHITE)
			_cincin.draw_string(f, c + Vector2(-80, 66), "Memakai Kotak P3K", HORIZONTAL_ALIGNMENT_CENTER, 160, 15, Color.WHITE))
		_cincin.set_process(true)

func jumlah_medis() -> int:
	var pm := _pemain()
	if pm and pm.get("medkit") != null:
		return int(pm.medkit)
	return _medis

func _process(delta: float) -> void:
	_update_damage(delta)
	if _cincin:
		_cincin.queue_redraw()
	var pm := _target()
	if not _sambung:
		var pu := _pemain()
		if pu:
			_sambung = true
			if pu.has_signal("kena_target"):
				pu.kena_target.connect(kena)
			if pu.has_signal("terluka"):
				pu.terluka.connect(func(_d, _s): terluka())
			if arena.has_signal("kill_pemain"):
				arena.kill_pemain.connect(notif_kill)
	_update_minimap(delta)
	_update_tim(delta)
	_t_atur -= delta
	if _t_atur <= 0.0:
		_t_atur = 0.5
		_baca_atur()
	_update_alert(pm)
	_kompas.queue_redraw()
	_lbl.arah.text = str(int(fposmod(_arah, 360.0)))
	_update_banner()
	_update_feed()
	if _tonton_ui:
		_tonton_ui.visible = spektator_aktif()
		if _tonton_ui.visible and pm:
			_tonton_nama.text = "MENONTON: " + str(pm.get("nama_tampil"))
	var f := _fase()
	_update_luar_zona(pm)
	_senjata_akar.visible = f == "darat" or f == "tunggu"
	for c in _koin:
		c.visible = f == "darat"
	_bidikan.visible = (f == "darat" or f == "tunggu") and pm != null and pm.get("kendaraan") == null and not (pm.get("kamera") != null and bool(pm.kamera.get("scope_aktif")))


	if pm:
		_update_senjata()
		_bar_hp.max_value = pm.hp_maks
		_bar_hp.value = pm.hp
		var ar := float(pm.get("armor")) if pm.get("armor") != null else 0.0
		var he := float(pm.get("helmet")) if pm.get("helmet") != null else 0.0
		_lbl.hp.text = "TUMBANG" if pm.get("tumbang") else ("HP +A" if ar > 0.0 else ("HP +H" if he > 0.0 else "HP"))
		_lbl.hp_angka.text = str(pm.hp)
		_bar_hp.self_modulate = Color(1, 0.35, 0.3) if pm.get("tumbang") else Color.WHITE

		var kd = pm.get("kendaraan")
		if kd != null and is_instance_valid(kd):
			_bar_ep.max_value = maxf(1.0, float(kd.hp_maks))
			_bar_ep.value = float(kd.hp)
			_bar_ep.self_modulate = WARNA_HP_KENDARAAN / Color(0.992, 0.898, 0.263)
			_lbl.ep.text = "MOBIL"
			_lbl.ep.add_theme_color_override("font_color", WARNA_HP_KENDARAAN)
			_lbl.ep_angka.add_theme_color_override("font_color", WARNA_HP_KENDARAAN)
			_bar_hp.self_modulate = Color(0.84, 0.84, 0.84) / Color(0.3, 0.92, 0.45)
		else:
			var ep_m := float(pm.get("ep_maks")) if pm.get("ep_maks") != null else 200.0
			_bar_ep.max_value = ep_m
			_bar_ep.value = float(pm.get("ep")) if pm.get("ep") != null else 0.0
			_bar_ep.self_modulate = Color.WHITE
			_lbl.ep.text = "EP"
			_lbl.ep.add_theme_color_override("font_color", Color(0.992, 0.898, 0.263))
			_lbl.ep_angka.add_theme_color_override("font_color", Color(0.992, 0.898, 0.263))
		_lbl.ep_angka.text = str(int(_bar_ep.value))
		_ikon_rompi.get_parent().get_child(0).visible = kd == null
		_ikon_rompi.visible = kd == null and (ar > 0.0 or he > 0.0)
		_ikon_rompi.self_modulate = Color.WHITE if ar > 0.0 or he > 0.0 else Color(1, 1, 1, 0.35)
		_update_bidikan(pm)
		if pm.has_signal("damage_diberikan") and not pm.is_connected("damage_diberikan", teks_damage):
			pm.connect("damage_diberikan", teks_damage)
		_update_tolong(pm)
	var kill := 0
	for k in ["kill", "_skor"]:
		var v = arena.get(k)
		if v != null:
			kill = int(v)
			break
	_lbl.kill.text = str(kill)
	_lbl.koin.text = str(kill * (25 if arena.get("kill") != null else 5))
	var hidup := 0
	var bots = arena.get("bots")
	if bots is Array and pm:
		for b in bots:
			if is_instance_valid(b) and b.hidup and b.tim != pm.tim:
				hidup += 1
	elif pm == null:
		hidup = 0
	else:
		hidup = arena.get_tree().get_nodes_in_group("target").size()
	_lbl.hidup.text = str(int(arena.get("sisa_hidup")) if arena.get("terjun") == true else hidup + 1)
	var hud = arena.get("_hud")
	if hud is Dictionary and hud.has("info"):
		_lbl.info.text = hud.info.text



var _tolong: Control
var _tolong_bar: ProgressBar
var _tolong_lbl: Label
var _merah_tumbang: ColorRect


func _update_tolong(pm: Node) -> void:
	if not ("tumbang" in pm):
		return
	if _tolong == null:
		_merah_tumbang = ColorRect.new()
		_merah_tumbang.color = Color(0.6, 0.0, 0.0, 0.18)
		_merah_tumbang.set_anchors_preset(Control.PRESET_FULL_RECT)
		_merah_tumbang.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_merah_tumbang)
		move_child(_merah_tumbang, 0)
		_tolong = VBoxContainer.new()
		_tolong.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_tolong)
		_jangkar(_tolong, 0.5, 0.5, 0, 70)
		_tolong_lbl = UISigma.label("", 16, Color.WHITE, 4)
		_tolong_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_tolong.add_child(_tolong_lbl)
		_tolong_bar = ProgressBar.new()
		_tolong_bar.custom_minimum_size = Vector2(220, 12)
		_tolong_bar.show_percentage = false
		_tolong_bar.max_value = 1.0
		var isi := StyleBoxFlat.new()
		isi.bg_color = Color(0.35, 1.0, 0.55)
		isi.set_corner_radius_all(6)
		var bg := StyleBoxFlat.new()
		bg.bg_color = Color(0, 0, 0, 0.55)
		bg.set_corner_radius_all(6)
		_tolong_bar.add_theme_stylebox_override("fill", isi)
		_tolong_bar.add_theme_stylebox_override("background", bg)
		_tolong.add_child(_tolong_bar)
		_tolong.position.x -= 110
	_merah_tumbang.visible = bool(pm.tumbang)
	var k := -1.0
	if pm.menolong != null:
		k = pm.kemajuan_tolong()
		_tolong_lbl.text = "Menolong teman..."
	elif pm.tumbang and pm._penolong != null and is_instance_valid(pm._penolong):
		k = pm._penolong.kemajuan_tolong()
		_tolong_lbl.text = "Sedang ditolong..."
	_tolong.visible = k >= 0.0
	if k >= 0.0:
		_tolong_bar.value = k




func _baca_atur() -> void:

	var tepi := 44.0 if int(SesiSigma.atur("notch", 0)) == 1 else 0.0
	offset_left = tepi
	offset_right = -tepi
	if _feed:
		_feed.visible = int(SesiSigma.atur("notif_kill", 1)) == 1
	if _tim:
		_tim.visible = int(SesiSigma.atur("info_tim", 1)) == 1


func _buat_alert() -> void:
	_alert = Control.new()
	_alert.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_alert.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_alert.draw.connect(_gambar_alert)
	add_child(_alert)

func _update_alert(pm: Node) -> void:

	if pm and pm != _luka_pm and pm.has_signal("terluka"):
		_luka_pm = pm
		pm.terluka.connect(func(_dmg, dari):
			if dari is Node3D and is_instance_valid(dari) and dari != pm:
				_luka.append([(dari as Node3D).global_position, 1.2]))
	var dt := get_process_delta_time()
	for l in _luka:
		l[1] -= dt
	_luka = _luka.filter(func(l): return l[1] > 0.0)
	var langkah := int(SesiSigma.atur("alert_langkah", 0)) == 1
	var tembak := int(SesiSigma.atur("alert_tembak", 0)) == 1
	var ada := not _alert_titik.is_empty() or not _luka.is_empty()
	_alert_titik.clear()
	if pm == null or _fase() != "darat" or not bool(pm.get("hidup")):
		if ada:
			_alert.queue_redraw()
		return
	var kam = pm.get("kamera")
	var maju := Vector3(0, 0, -1)
	if kam and kam.has_method("depan_datar"):
		maju = kam.depan_datar()
	var kanan := maju.cross(Vector3.UP)
	for l in _luka:
		var rel: Vector3 = l[0] - pm.global_position
		_alert_titik.append([atan2(rel.dot(kanan), rel.dot(maju)), "luka", 0.0, float(l[1])])
	var kini := Time.get_ticks_msec() * 0.001
	var bots = arena.get("bots")
	if (langkah or tembak) and bots is Array:
		for b in bots:
			if not is_instance_valid(b) or not (b is PrajuritTPS) or not b.hidup or b.tim == pm.tim:
				continue
			var rel: Vector3 = b.global_position - pm.global_position
			var jarak := Vector2(rel.x, rel.z).length()
			var jenis := ""
			if tembak and jarak < 60.0 and kini - float(b.t_tembak) < 0.8:
				jenis = "tembak"
			elif langkah and jarak < 25.0 and Vector2(b.velocity.x, b.velocity.z).length() > 1.0 and not b.jongkok and not b.tiarap:
				jenis = "langkah"
			if jenis != "":
				_alert_titik.append([atan2(rel.dot(kanan), rel.dot(maju)), jenis, jarak, 1.0])
	if ada or not _alert_titik.is_empty():
		_alert.queue_redraw()

func _gambar_alert() -> void:

	var pusat := _alert.size * 0.5
	for t in _alert_titik:
		var sudut: float = t[0]
		var jenis: String = t[1]
		if jenis == "luka":
			var tl := UISigma.tex("SG_damage-new")
			if tl:
				var uk := tl.get_size() * 0.8
				_alert.draw_set_transform(pusat + Vector2(sin(sudut), -cos(sudut)) * 170.0, sudut)
				_alert.draw_texture_rect(tl, Rect2(-uk * 0.5, uk), false, Color(1, 1, 1, clampf(float(t[3]), 0.0, 1.0)))
			continue
		var tembak := jenis == "tembak"
		var dekat := float(t[2]) < (25.0 if tembak else 12.0)
		var busur := UISigma.tex(("SG_enemyfire_" if tembak else "SG_footstep_") + ("near" if dekat else "far"))
		var ikon := UISigma.tex(("SG_enemyfireIcon_" if tembak else "SG_footstepIcon_") + ("near" if dekat else "far"))
		if busur:
			var ub := busur.get_size() * 0.7
			_alert.draw_set_transform(pusat + Vector2(sin(sudut), -cos(sudut)) * 140.0, sudut)
			_alert.draw_texture_rect(busur, Rect2(-ub * 0.5, ub), false)
		if ikon:
			var ui := ikon.get_size() * 0.7
			_alert.draw_set_transform(pusat + Vector2(sin(sudut), -cos(sudut)) * 172.0, 0.0)
			_alert.draw_texture_rect(ikon, Rect2(-ui * 0.5, ui), false)
	_alert.draw_set_transform(Vector2.ZERO)
