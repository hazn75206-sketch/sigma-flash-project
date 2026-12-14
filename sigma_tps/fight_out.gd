extends Node
class_name FightOut





signal ronde_selesai(pemenang: int)

const OBJEKTIF := 4
## Alur ronde (diukur dari video gameplay asli):
## persiapan 20 dtk di markas (penghalang tertutup, bisa beli) -> tempur 2:00 yang tampil 00:30 lalu 01:30
## -> ronde selesai: pita MENANG/DEFEAT + hitung mundur merah 5 dtk -> panel "Ronde N / nama peta".
const WAKTU_RONDE := 120.0
const WAKTU_JEDA := 20.0
const WAKTU_AKHIR := 5.0
const LAMA_BANNER := 3.0
const UANG_AWAL := 800
const UANG_MAKS := 9000
const HADIAH_MENANG := 1500
const HADIAH_KALAH := 1000
const HADIAH_KILL := 300
const NAMA_TIM := ["Chilli Demon", "Jeans Knight"]
const BIRU := Color(0.25, 0.78, 0.98)
const MERAH := Color(0.98, 0.33, 0.38)
const NAMA_PETA := {"kota_a": "Horn Town", "kota_b": "Range"}

var arena
var ronde := 0
var skor := [0, 0]
var uang := {}
var beli := {}
var sisa := WAKTU_RONDE
var sisa_jeda := 0.0
var _pita: Control
var _tombol_beli: Control
var _menang_ronde := -1
var fase := "jeda"
var markas := [Vector3.ZERO, Vector3.ZERO]

var _hud: Control
var _lbl_skor := []
var _lbl_waktu: Label
var _lbl_uang: Label
var _banner: Control
var _potret := {}
var _bar_hp := {}
## statistik per peserta untuk layar akhir (MVP & kartu): {peserta: {"kill", "assist", "dmg"}}
var stat := {}
var _penyerang := {}                       ## korban -> {penyerang: detik terakhir menyerang}
const JEDA_ASSIST := 10.0


const POTRET := {"Tutu": "TUTU", "Tanya": "TANYA", "Hotline": "HOTLINE", "Kyle": "KYLE", "Smash": "SMASH", "Zero": "ZERO", "Saturn": "INO"}

## Potret hero kecil dalam pertandingan (SG_Portrait_ingame_*), dari set baju peserta.
const POTRET_HERO := {"ECHO": "EHCO", "INO": "INO", "HOTLINE": "HOTLINE", "PHANTA": "TUTU", "FURY": "TANYA", "REK": "SMASH", "ZERO": "ZERO", "KAIO": "KYLE"}

static func potret(a) -> String:
	var h := str(a.get_meta("hero", "")) if a is Node else ""
	if a is PemainTPS:
		h = str(SesiSigma.d.get("hero_fo", ""))
	if POTRET_HERO.has(h):
		return "SG_Portrait_ingame_" + POTRET_HERO[h]
	return "SG_Portrait_ingame_" + str(POTRET.get(str(a.get("outfit")), "EHCO"))

static func avatar(a) -> String:
	if a is PemainTPS:
		return SesiSigma.avatar()
	return "SG_Icon_Avatar_%03d" % (1 + absi(str(a.nama_tampil).hash()) % 4)

func _ready() -> void:
	if arena.peta is PetaDuel:
		markas[0] = arena.peta.titik_tim(0)
		markas[1] = arena.peta.titik_tim(1)
		arena.peta.buat_penghalang()
	else:
		markas[0] = arena.pemain.global_position
		markas[1] = arena.titik_spawn(markas[0], 45.0)
	for a in _semua():
		stat[a] = {"kill": 0, "assist": 0, "dmg": 0, "mati": 0}
		a.terluka.connect(_on_luka.bind(a))
	for a in _semua():
		uang[a] = UANG_AWAL
		beli[a] = {"utama": "", "kedua": "secondary/UZI", "armor": 0}
	if arena.kontrol and arena.kontrol.has_method("pakai_fo"):
		arena.kontrol.pakai_fo()
	_buat_hud()
	mulai_ronde()

func _semua() -> Array:
	var r: Array = [arena.pemain]
	for b in arena.bots:
		if is_instance_valid(b):
			r.append(b)
	return r

func _tim(a) -> int:
	return 0 if a.tim == 0 else 1



func mulai_ronde() -> void:
	ronde += 1
	fase = "jeda"
	_tampil_banner()
	var no := [0, 0]
	for a in _semua():
		var t := _tim(a)
		var pos: Vector3 = arena.peta.titik_regu(t, no[t]) if arena.peta is PetaDuel else arena._titik_dekat(markas[t], 1.5 + no[t] * 1.2, 3.0 + no[t] * 1.2)
		no[t] += 1
		if not a.hidup or a.tumbang:
			a.bangkit(pos)
		else:
			a.global_position = pos
			a.hp = a.hp_maks
		_penyerang.erase(a)
		if arena.peta is PetaDuel:
			# hadap ke tengah peta; selama fase beli penghalang markas tertutup
			a.rotation.y = arena.peta.yaw_tim(t) + PI
			if a is PemainTPS and a.kamera:
				a.kamera.yaw = arena.peta.yaw_tim(t)
				a.kamera.pitch = -0.08
		if a is BotTPS:
			_belanja_bot(a)
			a.dikendalikan = true
			a.musuh = null
			a.status = "patroli"
		_pakai_beli(a)
	if arena.peta is PetaDuel:
		arena.peta.tutup_markas(true)
	sisa_jeda = WAKTU_JEDA
	if _pita:
		_pita.visible = false
	if ronde == 1:
		TokoFO.buka(self)
	get_tree().create_timer(LAMA_BANNER).timeout.connect(func():
		if is_instance_valid(_banner) and fase == "jeda":
			_banner.visible = false)
	while sisa_jeda > 0.0:
		await get_tree().process_frame
		if not is_inside_tree() or fase == "selesai":
			return
	if arena.peta is PetaDuel:
		arena.peta.tutup_markas(false)
	_banner.visible = false
	for a in _semua():
		if a is BotTPS:
			a.dikendalikan = false
	sisa = WAKTU_RONDE
	fase = "tempur"


## Peluru cadangan awal tiap senjata (video: Mini Uzi 25/400, M1887 2/96); lainnya 4x isi magasin.
const CADANGAN := {"UZI": 400, "M1887": 96}

func _isi_cadangan(a, i: int) -> void:
	if not a is PemainTPS:
		return
	var n: String = [a.senjata_utama, a.senjata_kedua, a.senjata_jarak_dekat][i].get_file()
	a.cadangan[i] = int(CADANGAN.get(n, int(a.kapasitas[i]) * 4)) if i < 2 else -1

func _pakai_beli(a) -> void:
	var b: Dictionary = beli[a]
	if a.senjata_jarak_dekat != "melee/Katana":
		a.senjata_jarak_dekat = "melee/Katana"
		a.isi[2] = 0
		a.kapasitas[2] = 0
	if b.kedua != "":
		a.ambil_senjata(b.kedua)
		_isi_cadangan(a, 1)
	if b.utama != "":
		a.ambil_senjata(b.utama)
		_isi_cadangan(a, 0)
	elif a.senjata_utama != "":
		a.senjata_utama = ""
		a._pasang_slot(1, false)
	a.hp_maks = 200 + [0, 50, 100][int(b.armor)]
	a.hp = a.hp_maks


func _belanja_bot(b: BotTPS) -> void:
	var u: int = uang[b]
	var pilihan := []
	for k in TokoFO.BARANG:
		if k.jenis == "utama" and k.path != "" and k.harga <= u - 600:
			pilihan.append(k)
	if beli[b].utama == "" and not pilihan.is_empty():
		var k: Dictionary = pilihan.pick_random()
		beli[b].utama = k.path
		u -= k.harga
	if beli[b].armor == 0 and u >= 600:
		beli[b].armor = 1
		u -= 600
	uang[b] = u

func on_mati(korban, pembunuh) -> void:
	if fase != "tempur":
		return
	beli[korban] = {"utama": "", "kedua": "secondary/UZI", "armor": 0}
	if stat.has(korban):
		stat[korban].mati = int(stat[korban].get("mati", 0)) + 1
	if pembunuh != null and uang.has(pembunuh) and _tim(pembunuh) != _tim(korban):
		uang[pembunuh] = mini(UANG_MAKS, uang[pembunuh] + HADIAH_KILL)
		if stat.has(pembunuh):
			stat[pembunuh].kill += 1
	var now := Time.get_ticks_msec() / 1000.0
	for p in _penyerang.get(korban, {}):
		if p != pembunuh and is_instance_valid(p) and stat.has(p) and now - float(_penyerang[korban][p]) <= JEDA_ASSIST:
			stat[p].assist += 1
	_penyerang.erase(korban)
	_cek_habis()

func _on_luka(dmg: int, dari, korban) -> void:
	if fase != "tempur" or dari == null or not stat.has(dari) or _tim(dari) == _tim(korban):
		return
	stat[dari].dmg += mini(int(dmg), int(korban.hp_maks))
	if not _penyerang.has(korban):
		_penyerang[korban] = {}
	_penyerang[korban][dari] = Time.get_ticks_msec() / 1000.0

## MVP: pemain terbaik di tim pemenang (eliminasi, lalu damage).
func mvp(pemenang: int):
	var terbaik = null
	var nilai := -1
	for a in _semua():
		if _tim(a) != pemenang or not stat.has(a):
			continue
		var v: int = int(stat[a].kill) * 100000 + int(stat[a].dmg)
		if v > nilai:
			nilai = v
			terbaik = a
	return terbaik

func nama_peta() -> String:
	return PetaDuel.NAMA if arena.peta is PetaDuel else str(NAMA_PETA.get(arena.kota, ""))

func _cek_habis() -> void:
	var hidup := [0, 0]
	for a in _semua():
		if a.hidup and not a.tumbang:
			hidup[_tim(a)] += 1
	if hidup[0] == 0:
		_akhir_ronde(1)
	elif hidup[1] == 0:
		_akhir_ronde(0)

func _akhir_ronde(pemenang: int) -> void:
	if fase != "tempur":
		return
	fase = "akhir"
	skor[pemenang] += 1
	var dapat := HADIAH_MENANG if _tim(arena.pemain) == pemenang else HADIAH_KALAH
	for a in _semua():
		uang[a] = mini(UANG_MAKS, uang[a] + (HADIAH_MENANG if _tim(a) == pemenang else HADIAH_KALAH))
	ronde_selesai.emit(pemenang)
	_menang_ronde = pemenang
	sisa_jeda = WAKTU_AKHIR
	_tampil_pita(_tim(arena.pemain) == pemenang)
	_segar_hud()
	if skor[pemenang] < OBJEKTIF:
		get_tree().create_timer(1.6).timeout.connect(func():
			if is_inside_tree() and fase == "akhir":
				_tampil_banner(dapat))
	while sisa_jeda > 0.0:
		await get_tree().process_frame
		if not is_inside_tree():
			return
	if skor[pemenang] >= OBJEKTIF:
		fase = "selesai"
		arena.peringkat = 1 if pemenang == 0 else 2
		arena._akhiri(pemenang == 0)
		return
	mulai_ronde()

func _process(delta: float) -> void:
	if fase == "jeda" or fase == "akhir":
		sisa_jeda -= delta
	if fase == "tempur":
		sisa -= delta
		if sisa <= 0.0:

			var n := [0, 0]
			var h := [0, 0]
			for a in _semua():
				if a.hidup and not a.tumbang:
					n[_tim(a)] += 1
					h[_tim(a)] += a.hp
			_akhir_ronde(0 if (n[0] > n[1] or (n[0] == n[1] and h[0] >= h[1])) else 1)
	_segar_hud()



func _buat_hud() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 6
	add_child(cl)
	_hud = Control.new()
	_hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(_hud)


	var tengah := Control.new()
	tengah.anchor_left = 0.5
	tengah.anchor_right = 0.5
	tengah.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.add_child(tengah)
	var kotak := Panel.new()
	var gk := StyleBoxFlat.new()
	gk.bg_color = Color(0.12, 0.13, 0.18, 0.75)
	kotak.add_theme_stylebox_override("panel", gk)
	kotak.position = Vector2(-72, 0)
	kotak.size = Vector2(144, 52)
	tengah.add_child(kotak)
	_lbl_waktu = UISigma.label("00:00", 22, Color.WHITE, 2)
	_lbl_waktu.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_waktu.position = Vector2(0, 0)
	_lbl_waktu.size = Vector2(144, 28)
	kotak.add_child(_lbl_waktu)
	var o := RichTextLabel.new()
	o.bbcode_enabled = true
	o.fit_content = true
	o.scroll_active = false
	o.text = "[center]Gol: [color=#ffc93a]%d[/color][/center]" % OBJEKTIF
	o.add_theme_font_size_override("normal_font_size", 15)
	if UISigma.font():
		o.add_theme_font_override("normal_font", UISigma.font())
	o.position = Vector2(0, 27)
	o.size = Vector2(144, 22)
	o.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kotak.add_child(o)
	for t in 2:
		var pil := UISigma.gambar("SG_UI_Score_bg", Vector2(76, 52))
		pil.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pil.stretch_mode = TextureRect.STRETCH_SCALE
		pil.modulate = BIRU if t == 0 else MERAH
		pil.flip_h = t == 1
		pil.position = Vector2(-146 if t == 0 else 70, 0)
		pil.size = Vector2(76, 52)
		tengah.add_child(pil)
		var l := UISigma.label("0", 30, Color.WHITE, 3)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.position = pil.position
		l.size = pil.size
		tengah.add_child(l)
		_lbl_skor.append(l)

	var biru := _semua().filter(func(a): return a.tim == 0)
	var merah := _semua().filter(func(a): return a.tim != 0)
	for t in 2:
		var daftar: Array = biru if t == 0 else merah
		for i in mini(daftar.size(), 4):
			var x := (-196.0 - i * 52.0) if t == 0 else (88.0 + 58.0 + i * 52.0)
			var bingkai := Panel.new()
			var gb := StyleBoxFlat.new()
			gb.bg_color = Color(0.2, 0.22, 0.3)
			gb.set_corner_radius_all(22)
			gb.set_border_width_all(2)
			gb.border_color = Color(1, 1, 1, 0.85)
			bingkai.add_theme_stylebox_override("panel", gb)
			bingkai.position = Vector2(x, 2)
			bingkai.size = Vector2(44, 44)
			bingkai.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
			tengah.add_child(bingkai)
			var av := UISigma.gambar(potret(daftar[i]), Vector2(40, 40))
			av.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			av.position = Vector2(2, 2)
			av.size = Vector2(40, 40)
			bingkai.add_child(av)
			_potret[daftar[i]] = bingkai
			if t == 0:
				var hp := ColorRect.new()
				hp.color = Color(0.3, 0.85, 0.4)
				hp.position = Vector2(x, 50)
				hp.size = Vector2(44, 5)
				tengah.add_child(hp)
				_bar_hp[daftar[i]] = hp

	var ku := Panel.new()
	var gu := StyleBoxFlat.new()
	gu.bg_color = Color(0.1, 0.11, 0.16, 0.7)
	ku.add_theme_stylebox_override("panel", gu)
	ku.anchor_left = 1.0
	ku.anchor_right = 1.0
	ku.offset_left = -245
	ku.offset_right = -8
	ku.offset_top = 8
	ku.offset_bottom = 38
	_hud.add_child(ku)
	var u := HBoxContainer.new()
	u.alignment = BoxContainer.ALIGNMENT_CENTER
	u.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	u.add_theme_constant_override("separation", 6)
	var koin := UISigma.gambar("SG_UI_Icon_Coin", Vector2(24, 24))
	koin.custom_minimum_size = Vector2(24, 24)
	u.add_child(koin)
	_lbl_uang = UISigma.label("0", 20, Color(1, 0.85, 0.25), 2)
	u.add_child(_lbl_uang)
	ku.add_child(u)

	var b := Button.new()
	b.flat = true
	for st in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	b.anchor_left = 0.659
	b.anchor_right = 0.659
	b.anchor_top = 0.514
	b.anchor_bottom = 0.514
	b.offset_left = -38
	b.offset_right = 38
	b.offset_top = -38
	b.offset_bottom = 70
	var bulat := UISigma.gambar("SG_UI_Hud_match_close_bg", Vector2(76, 76))
	bulat.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bulat.size = Vector2(76, 76)
	bulat.modulate = Color(0, 0, 0, 0.3)
	bulat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(bulat)
	var ik := UISigma.gambar("SG_UI_CS_buy", Vector2(40, 40))
	ik.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ik.position = Vector2(18, 18)
	ik.size = Vector2(40, 40)
	ik.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(ik)
	var bl := UISigma.label("BELI", 17, Color.WHITE, 3)
	bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bl.position = Vector2(0, 80)
	bl.size = Vector2(76, 24)
	bl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(bl)
	b.pressed.connect(func(): TokoFO.buka(self))
	_hud.add_child(b)
	_tombol_beli = b

	var cl2 := CanvasLayer.new()
	cl2.layer = 15
	add_child(cl2)
	_banner = Control.new()
	_banner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl2.add_child(_banner)

func _segar_hud() -> void:
	if _lbl_waktu == null:
		return
	_lbl_skor[0].text = str(skor[0])
	_lbl_skor[1].text = str(skor[1])
	var t := sisa
	if fase == "tempur":
		t = sisa - 90.0 if sisa > 90.0 else sisa
	else:
		t = sisa_jeda
	var s := maxi(0, ceili(t))
	_lbl_waktu.text = "%02d:%02d" % [s / 60, s % 60]
	var merah := s <= 10
	_lbl_waktu.add_theme_color_override("font_color", Color(1, 0.18, 0.18) if merah else Color.WHITE)
	if TokoFO.terbuka() and is_instance_valid(TokoFO.lbl_waktu):
		TokoFO.lbl_waktu.text = _lbl_waktu.text
		TokoFO.lbl_waktu.add_theme_color_override("font_color", Color(1, 0.18, 0.18) if merah else Color.WHITE)
	if is_instance_valid(_tombol_beli):
		_tombol_beli.visible = arena.pemain.hidup and (fase == "jeda" or arena.pemain.global_position.distance_to(markas[_tim(arena.pemain)]) < 14.0)
	_lbl_uang.text = str(uang.get(arena.pemain, 0))
	for a in _potret:
		if is_instance_valid(a):
			_potret[a].modulate = Color(1, 1, 1) if a.hidup and not a.tumbang else Color(0.35, 0.35, 0.4)
	for a in _bar_hp:
		if is_instance_valid(a):
			_bar_hp[a].size.x = 44.0 * clampf(float(a.hp) / maxf(1.0, a.hp_maks), 0.0, 1.0) if a.hidup else 0.0



const LAMBANG := ["SG_ingame_CS_wolf_1", "SG_ingame_CS_eagle_1"]
const R_BULAT := 105.0

## Pita hasil ronde (UIHudRoundTransition winSprite/loseSprite: SG_UI_CS_Whiteline 880x101, kuning/abu).
func _tampil_pita(menang: bool) -> void:
	if _pita:
		_pita.queue_free()
	_pita = NguiSigma.akar(_hud, 0.5, "Pita")
	var y := 200.0
	NguiSigma.sp(_pita, "SG_UI_CS_Whiteline", 0, y, 880, 101, Color(0.992, 0.898, 0.263) if menang else Color(0.824, 0.843, 0.925))
	for sx in [-1, 1]:
		var d := NguiSigma.sp(_pita, "SG_UI_CS_Whiteline_1", 301 * sx, y, 68, 99, Color(0.988, 0.965, 0.376) if menang else Color(0.859, 0.882, 0.973))
		if sx > 0 and d is TextureRect:
			(d as TextureRect).flip_h = true
	NguiSigma.teks(_pita, "MENANG" if menang else "DEFEAT", 0, y, 300, 40, Color(0.368, 0.167, 0.04) if menang else Color(0.174, 0.181, 0.191), 4)
	_pita.scale = Vector2(NguiSigma.K, 0)
	_pita.create_tween().tween_property(_pita, "scale", Vector2(NguiSigma.K, NguiSigma.K), 0.18)

func _tampil_banner(pendapatan := -1) -> void:
	for c in _banner.get_children():
		c.queue_free()
	_banner.visible = true
	for t in 2:
		var w := UISigma.gambar("SG_UI_Ingame_CS_prompt_BG", Vector2(216, 216))
		w.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		w.stretch_mode = TextureRect.STRETCH_TILE
		w.modulate = BIRU if t == 0 else MERAH
		w.anchor_left = 0.0 if t == 0 else 0.5
		w.anchor_right = 0.5 if t == 0 else 1.0
		w.anchor_top = 0.5
		w.anchor_bottom = 0.5
		w.offset_top = -78
		w.offset_bottom = 78
		w.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_banner.add_child(w)
		var lb := UISigma.gambar(LAMBANG[t], Vector2(120, 120))
		lb.anchor_left = 0.5
		lb.anchor_right = 0.5
		lb.anchor_top = 0.5
		lb.anchor_bottom = 0.5
		var x := -330.0 if t == 0 else 210.0
		lb.offset_left = x
		lb.offset_right = x + 120
		lb.offset_top = -72
		lb.offset_bottom = 48
		lb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_banner.add_child(lb)
		var n := UISigma.label(NAMA_TIM[t], 15, Color.WHITE, 3)
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		n.anchor_left = 0.5
		n.anchor_right = 0.5
		n.anchor_top = 0.5
		n.anchor_bottom = 0.5
		n.offset_left = x - 20
		n.offset_right = x + 140
		n.offset_top = 48
		_banner.add_child(n)
		var sk := UISigma.label(str(skor[t]), 60, Color.WHITE, 5)
		sk.anchor_left = 0.5
		sk.anchor_right = 0.5
		sk.anchor_top = 0.5
		sk.anchor_bottom = 0.5
		sk.offset_left = -185.0 if t == 0 else 140.0
		sk.offset_top = -44
		_banner.add_child(sk)

	var pusat := Control.new()
	pusat.anchor_left = 0.5
	pusat.anchor_right = 0.5
	pusat.anchor_top = 0.5
	pusat.anchor_bottom = 0.5
	pusat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner.add_child(pusat)
	for i in 4:
		var q := UISigma.gambar("SG_UI_Ingame_CS_prompt_Round", Vector2(R_BULAT, R_BULAT))
		q.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		q.stretch_mode = TextureRect.STRETCH_SCALE
		q.size = Vector2(R_BULAT, R_BULAT)
		q.pivot_offset = Vector2(R_BULAT, R_BULAT)
		q.position = Vector2(-R_BULAT, -R_BULAT)
		q.rotation = PI * 0.5 * i
		q.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pusat.add_child(q)
	var garis := UISigma.gambar("SG_UI_Ingame_CS_prompt_Round_2", Vector2(90, 46))
	garis.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	garis.position = Vector2(-20, -R_BULAT - 18)
	garis.size = Vector2(90, 46)
	pusat.add_child(garis)
	var titik := UISigma.gambar("SG_UI_Ingame_CS_prompt_Round_1", Vector2(18, 18))
	titik.position = Vector2(-48, -R_BULAT - 4)
	titik.size = Vector2(18, 18)
	pusat.add_child(titik)
	# isi lingkaran: saat ronde selesai = "Uang didapatkan" (ROUND INCOME), saat ronde mulai = "Ronde N" + peta (+ Match Point!)
	var judul := "Uang didapatkan" if pendapatan >= 0 else "Ronde %d" % ronde
	var r := UISigma.label(judul, 17 if pendapatan >= 0 else 34, Color(0.282, 0.286, 0.365), 0)
	r.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	r.position = Vector2(-R_BULAT, -40 if pendapatan >= 0 else -34)
	r.size = Vector2(R_BULAT * 2, 46)
	pusat.add_child(r)
	var titik_cocok: bool = pendapatan < 0 and (skor[0] == OBJEKTIF - 1 or skor[1] == OBJEKTIF - 1)
	var bawah := str(pendapatan) if pendapatan >= 0 else nama_peta()
	var p := UISigma.label(bawah, 24 if pendapatan >= 0 else 12, Color(0.992, 0.76, 0.1) if pendapatan >= 0 else Color(0.35, 0.38, 0.5), 2 if pendapatan >= 0 else 0)
	p.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p.position = Vector2(-R_BULAT, -8 if pendapatan >= 0 else 10)
	p.size = Vector2(R_BULAT * 2, 28)
	pusat.add_child(p)
	if titik_cocok:
		var mp := UISigma.label("Match Point!", 16, Color(0.282, 0.286, 0.365), 0)
		mp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		mp.position = Vector2(-R_BULAT, 30)
		mp.size = Vector2(R_BULAT * 2, 24)
		pusat.add_child(mp)
	_segar_hud()
