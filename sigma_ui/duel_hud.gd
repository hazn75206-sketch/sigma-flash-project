extends CanvasLayer
class_name DuelHudSigma







const BIRU: = Color(0.263, 0.773, 0.941)
const MERAH: = Color(1.0, 0.424, 0.424)
const ORANYE: = Color(1.0, 0.523, 0.309)
const GELAP: = Color(0.282, 0.286, 0.365)
const HIJAU: = Color(0.055, 1.0, 0.624)

var arena: Node
var _layar: Control
var _atas: Control
var _lbl: = {}
var _hp_baris: = [[], []]
var _transisi: Control
var _hasil: Control
var _pilih: Control
var _hitung: Label
var _detik_lama: = -1
var _keluar_ui: Control
var _tonton_ui: Control
var _tonton_nama: Label

func _ready() -> void :
	layer = 11
	arena = get_parent()
	_layar = Control.new()
	_layar.set_anchors_preset(Control.PRESET_FULL_RECT)
	_layar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layar.theme = UISigma.tema()
	add_child(_layar)
	_buat_atas()
	_buat_tonton()
	_hitung = UISigma.label("", 110, Color(1.0, 0.86, 0.25), 8)
	_hitung.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hitung.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hitung.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_hitung.size = Vector2(500, 160)
	_hitung.position = - _hitung.size * 0.5 + Vector2(0, -40)
	_hitung.pivot_offset = _hitung.size * 0.5
	_hitung.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layar.add_child(_hitung)
	if arena.has_signal("ronde_berubah"):
		arena.ronde_berubah.connect(_on_status)
	if arena.has_signal("pertandingan_selesai"):
		arena.pertandingan_selesai.connect( func(_m, _p): _tutup(_hasil))



func _buat_atas() -> void :
	_atas = NguiSigma.akar(_layar, 0.5, "SkorDuel")
	_atas.anchor_top = 0.0
	_atas.anchor_bottom = 0.0
	_atas.scale = Vector2.ONE * NguiSigma.K * 1.15
	var y: = -38.0
	NguiSigma.sp(_atas, "SG_UI_Frame_StoreCoin_Bg", 0, y, 180, 54, Color(0.11, 0.13, 0.17, 0.92))
	NguiSigma.sp(_atas, "SG_UI_Frame_StoreCoin_Bg", 0, y - 14, 144, 18, Color(0.251, 0.298, 0.361))
	_lbl.waktu = NguiSigma.teks(_atas, "01:30", 0, y + 8, 106, 26, HIJAU, 4, 3)
	_lbl.target = NguiSigma.teks(_atas, "TARGET %d" % ArenaDuel.TARGET, 0, y - 15, 140, 15, Color.WHITE, 4, 2)
	for t in 2:
		var x: = -108.0 if t == 0 else 108.0
		NguiSigma.sp(_atas, "SG_UI_Score_bg", x - 3 if t == 0 else x + 3, y + 2, 90, 56)
		NguiSigma.sp(_atas, "SG_UI_Score_bg", x - 3 if t == 0 else x + 3, y + 2, 84, 52, BIRU if t == 0 else MERAH)
		_lbl["skor%d" % t] = NguiSigma.teks(_atas, "0", x - 3 if t == 0 else x + 3, y + 2, 60, 40, Color.WHITE, 4, 4)


func _buat_tonton() -> void:
	_tonton_ui = VBoxContainer.new()
	_tonton_ui.visible = false
	_tonton_ui.anchor_left = 1.0
	_tonton_ui.anchor_right = 1.0
	_tonton_ui.anchor_top = 1.0
	_tonton_ui.anchor_bottom = 1.0
	_tonton_ui.offset_left = -230.0
	_tonton_ui.offset_right = -20.0
	_tonton_ui.offset_top = -130.0
	_tonton_ui.offset_bottom = -20.0
	_tonton_ui.add_theme_constant_override("separation", 2)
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
	_layar.add_child(_tonton_ui)

func _ganti_tonton(arah: int) -> void:
	var s = arena.get("_tonton") if arena else null
	if s != null and is_instance_valid(s) and s.has_method("ganti"):
		s.call("ganti", arah)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		tanya_keluar()

func tanya_keluar() -> void:
	if is_instance_valid(_keluar_ui) or not get_tree().get_nodes_in_group("keluar_sigma").is_empty():
		return
	_keluar_ui = KeluarSigma.buka(_layar, "Warning", "kamu yakin ingin keluar dari pertandingan?", func(): SesiSigma.ke_scene(get_tree(), SesiSigma.lobi()))
	_keluar_ui.tree_exited.connect(func(): _keluar_ui = null)

func _buat_hp() -> void :
	var y: = -38.0
	var ps: Array = arena.peserta()
	for t in 2:
		var anggota: = ps.filter( func(p): return p.tim == t)
		for i in anggota.size():
			var x: = (-190.0 - i * 62.0) if t == 0 else (190.0 + i * 62.0)
			NguiSigma.sp(_atas, "SG_UI_hreo_bg01", x, y + 6, 52, 52, BIRU if t == 0 else MERAH)
			var nama: String = anggota[i].nama_tampil
			NguiSigma.teks(_atas, nama.left(1).to_upper(), x, y + 6, 40, 26, Color.WHITE, 4, 3)
			NguiSigma.sp(_atas, "SG_HP_BG", x, y - 27, 52, 12)
			var bar: = NguiSigma.sp(_atas, "SG_HP_Bar", x - 25, y - 26, 50, 8, HIJAU if t == 0 else MERAH, 3)
			var mati: = NguiSigma.sp(_atas, "SG_UI_Hud_match_close_bg", x, y + 6, 45, 45, Color(0, 0, 0, 0.67))
			mati.visible = false
			_hp_baris[t].append([anggota[i], bar, mati])

func _process(_d: float) -> void :
	if arena == null or arena.get("status") == null:
		return
	if _hp_baris[0].is_empty() and arena.pemain != null:
		_buat_hp()
	_lbl.skor0.text = str(arena.skor[0])
	_lbl.skor1.text = str(arena.skor[1])
	var st: String = arena.status
	_lbl.waktu.text = arena.teks_waktu() if st == "main" else ("%02d:%02d" % [int(ArenaDuel.LAMA_RONDE) / 60, int(ArenaDuel.LAMA_RONDE) % 60])
	_lbl.waktu.modulate = Color(1, 0.35, 0.3) if st == "main" and arena.sisa_waktu < 10.0 else Color.WHITE
	for t in 2:
		for b in _hp_baris[t]:
			var p = b[0]
			if not is_instance_valid(p):
				continue
			var f: = clampf(float(p.hp) / float(p.hp_maks), 0.0, 1.0) if p.hidup else 0.0
			(b[1] as Control).size.x = 50.0 * f
			(b[2] as Control).visible = not p.hidup

	if st == "hitung":
		var d: = ceili(arena.sisa_waktu)
		_hitung.visible = d <= 3 and d >= 1
		if d != _detik_lama and d <= 3 and d >= 1:
			_detik_lama = d
			_hitung.text = str(d)
			_hitung.scale = Vector2.ONE * 1.6
			create_tween().tween_property(_hitung, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			UISigma.suara("SFX_Ingame_Countdown")
	if is_instance_valid(_pilih) and st == "pilih":
		_lbl.pilih_waktu.text = str(maxi(0, ceili(arena.sisa_waktu)))
	if _tonton_ui:
		var tt = arena.get("_target_tonton")
		var aktif: bool = tt != null and is_instance_valid(tt) and not tt.tumbang
		_tonton_ui.visible = aktif
		if aktif:
			_tonton_nama.text = "MENONTON: " + str(tt.get("nama_tampil"))

func _on_status(st: String) -> void :
	match st:
		"pilih":
			_tutup(_hasil)
			_tampil_pilih()
		"hitung":
			_tutup(_pilih)
			_tutup(_hasil)
			_detik_lama = -1
			_tampil_transisi()
			get_tree().create_timer(2.2).timeout.connect( func(): _tutup(_transisi))
		"main":
			_tutup(_transisi)
			_hitung.text = "MULAI!"
			_hitung.visible = true
			_hitung.scale = Vector2.ONE * 1.4
			var tw: = create_tween()
			tw.tween_property(_hitung, "scale", Vector2.ONE, 0.25)
			tw.tween_interval(0.6)
			tw.tween_callback( func(): if arena.status == "main": _hitung.visible = false)
		"hasil":
			_hitung.visible = false
			_tampil_hasil(false)
		"selesai":
			_hitung.visible = false
			_tampil_hasil(true)

func _tutup(c) -> void :
	if is_instance_valid(c):
		var tw: Tween = c.create_tween()
		tw.tween_property(c, "modulate:a", 0.0, 0.2)
		tw.tween_callback(c.queue_free)



func _tampil_transisi() -> void :
	if is_instance_valid(_transisi):
		_transisi.queue_free()
	var redup: = ColorRect.new()
	redup.color = Color(0.05, 0.06, 0.1, 0.45)
	redup.set_anchors_preset(Control.PRESET_FULL_RECT)
	redup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layar.add_child(redup)
	_transisi = redup
	var a: = NguiSigma.akar(redup, 0.5, "Transisi")

	NguiSigma.sp(a, "SG_UI_Ingame_CS_prompt_BG", -919, -16, 900, 312, BIRU, 3)
	var kanan: = NguiSigma.sp(a, "SG_UI_Ingame_CS_prompt_BG", 919, -16, 900, 312, ORANYE, 5)
	if kanan is TextureRect:
		(kanan as TextureRect).flip_h = true
	NguiSigma.ikon(a, "SG_ingame_CS_eagle_1", -540, 19, 174, 212)
	NguiSigma.ikon(a, "SG_ingame_CS_wolf_1", 535, 21, 174, 212)
	NguiSigma.teks(a, "TIMMU", -540, -108, 220, 28, Color.WHITE, 4, 3)
	NguiSigma.teks(a, "LAWAN", 535, -109, 220, 28, Color.WHITE, 4, 3)
	NguiSigma.teks(a, str(arena.skor[0]), -313, -12, 90, 110, Color.WHITE, 4, 5)
	NguiSigma.teks(a, str(arena.skor[1]), 300, -12, 90, 110, Color.WHITE, 4, 5)

	for q in [[-104, 84, false, false], [104, 84, true, false], [-104, -124, false, true], [104, -124, true, true]]:
		var s: = NguiSigma.sp(a, "SG_UI_Ingame_CS_prompt_Round", q[0], q[1], 210, 210)
		if s is TextureRect:
			(s as TextureRect).flip_h = q[2]
			(s as TextureRect).flip_v = q[3]
	NguiSigma.sp(a, "SG_UI_Ingame_CS_prompt_Round_1", -210, -20, 39, 150)
	NguiSigma.sp(a, "SG_UI_Ingame_CS_prompt_Round_1", 210, -20, 39, 150)
	NguiSigma.sp(a, "SG_UI_Ingame_CS_prompt_Round_2", -3, 193, 142, 78)
	NguiSigma.teks(a, "RONDE %d" % arena.ronde, 0, 37, 300, 64, GELAP, 4, 0)
	var pk: Array = ArenaDuel.PAKET[arena.paket]
	var info: String = "Pilih senjata..." if arena.status == "pilih" else str(pk[2])
	if arena.status != "pilih":
		if str(arena.get("peta_nama")) == "lone_wolf":
			info = arena.info_pemilih() + ": " + str(pk[2])
		elif (arena.ronde - 1) % 2 == 0:
			info = ("Kamu memilih: " if arena.pemilih == 0 else "Lawan memilih: ") + str(pk[2])
	NguiSigma.teks(a, info, 0, -40, 380, 22, GELAP, 4, 0, true)
	if arena.status != "pilih":
		var ik: = HBoxContainer.new()
		ik.alignment = BoxContainer.ALIGNMENT_CENTER
		ik.add_theme_constant_override("separation", 10)
		ik.position = Vector2(-170, 70)
		ik.size = Vector2(340, 60)
		ik.mouse_filter = Control.MOUSE_FILTER_IGNORE
		a.add_child(ik)
		for p in [pk[0], pk[1]]:
			var t: = UISigma.gambar(HudPertandinganSigma.ikon_senjata(str(p).get_file()), Vector2(140, 52))
			t.modulate = GELAP
			ik.add_child(t)
	var akhir: = int(arena.skor[0]) == ArenaDuel.TARGET - 1 and int(arena.skor[1]) == ArenaDuel.TARGET - 1
	var poin: = int(arena.skor[0]) == ArenaDuel.TARGET - 1 or int(arena.skor[1]) == ArenaDuel.TARGET - 1
	if akhir or poin:
		var mp: = NguiSigma.teks(a, "RONDE PENENTUAN!" if akhir else "MATCH POINT!", 0, -205, 420, 44, Color(1.0, 0.86, 0.25), 4, 6)
		mp.pivot_offset = mp.size * 0.5
		var tw: = mp.create_tween().set_loops(3)
		tw.tween_property(mp, "scale", Vector2.ONE * 1.08, 0.25)
		tw.tween_property(mp, "scale", Vector2.ONE, 0.25)
	redup.modulate.a = 0.0
	redup.create_tween().tween_property(redup, "modulate:a", 1.0, 0.2)



func _tampil_pilih() -> void :
	_tutup(_pilih)
	var p: = ColorRect.new()
	p.color = Color(0.05, 0.06, 0.1, 0.55)
	p.set_anchors_preset(Control.PRESET_FULL_RECT)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layar.add_child(p)
	_pilih = p
	var a: = NguiSigma.akar(p, 0.5, "Pilih")
	NguiSigma.ikon(a, "SG_UI_Icon_IngameVS", 0, 165, 90, 133)
	NguiSigma.teks(a, "RONDE %d" % arena.ronde, 0, 75, 400, 40, Color.WHITE, 4, 4)
	NguiSigma.sp(a, "SG_UI_Frame_StoreCoin_Bg", 0, -85, 1150, 270, Color(0.08, 0.1, 0.15, 0.92))
	var judul_pilih: String = ("KAMU MEMILIH SENJATA  (RONDE %d, untuk semua pemain)" % arena.ronde) if str(arena.get("peta_nama")) == "lone_wolf" else ("PILIH SENJATA  (RONDE %d-%d, untuk semua pemain)" % [arena.ronde, arena.ronde + 1])
	NguiSigma.teks(a, judul_pilih, -40, 20, 900, 26, Color(1.0, 0.86, 0.25), 4, 3)
	_lbl.pilih_waktu = NguiSigma.teks(a, "8", 520, 20, 60, 30, Color.WHITE, 4, 3)
	for i in ArenaDuel.PAKET.size():
		var pk: Array = ArenaDuel.PAKET[i]
		var x: = -455.0 + i * 182.0
		var y: = -105.0
		NguiSigma.sp(a, "SG_UI_Frame_StoreCoin_Bg", x, y, 170, 170, Color(0.22, 0.26, 0.34))
		NguiSigma.ikon(a, HudPertandinganSigma.ikon_senjata(str(pk[0]).get_file()), x, y + 38, 150, 56)
		NguiSigma.ikon(a, HudPertandinganSigma.ikon_senjata(str(pk[1]).get_file()), x, y - 18, 110, 40, Color(0.85, 0.88, 0.95))
		NguiSigma.teks(a, pk[2], x, y - 62, 166, 17, Color.WHITE, 4, 2)
		var idx: = i
		NguiSigma.sentuh(a, x, y, 170, 170, func():
			UISigma.suara("SFX_UI_Click_Common")
			arena.pilih_paket(idx))



func _tampil_hasil(akhir: bool) -> void :
	_tutup(_hasil)
	var c: = Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layar.add_child(c)
	_hasil = c
	var a: = NguiSigma.akar(c, 0.5, "Hasil")
	var w: int = arena.pemenang_ronde
	if akhir:
		w = 0 if arena.skor[0] > arena.skor[1] else 1
	var menang: = w == 0
	var seri: = w == -1
	var warna: = Color(0.992, 0.898, 0.263) if menang else Color(0.824, 0.843, 0.925)
	var deko: = Color(0.988, 0.965, 0.376) if menang else Color(0.859, 0.882, 0.973)
	var y: = 170.0
	NguiSigma.sp(a, "SG_UI_CS_Whiteline", 0, y, 880 if not akhir else 1100, 101 if not akhir else 130, warna)
	NguiSigma.sp(a, "SG_UI_CS_Whiteline_1", -301 if not akhir else -380, y, 68, 99, deko)
	NguiSigma.sp(a, "SG_UI_CS_Whiteline_1", 301 if not akhir else 380, y, 68, 99, deko)
	var judul: = "SERI" if seri else ("MENANG" if menang else "KALAH")
	if akhir:
		judul = "VIVA!" if menang else "KALAH"
	NguiSigma.teks(a, judul, 0, y, 420, 60 if not akhir else 80, Color(0.368, 0.167, 0.04) if menang else Color(0.174, 0.181, 0.191), 4, 0)
	var info: = ("RONDE %d" % arena.ronde) if not akhir else ("SKOR  %d - %d" % [arena.skor[0], arena.skor[1]])
	NguiSigma.sp(a, "SG_UI_White3", 0, y - 70, 260 if not akhir else 360, 34, Color(0, 0, 0, 0.35))
	NguiSigma.teks(a, info, 0, y - 70, 340, 24, Color.WHITE, 4, 3)
	var alasan: String = arena.alasan_ronde if not akhir else ("Kamu memenangkan Solo Duel!" if menang else "Lawan memenangkan Solo Duel")
	NguiSigma.sp(a, "SG_UI_White3", 0, y - 120, 600, 42, Color(0, 0, 0, 0.45))
	NguiSigma.teks(a, alasan, 0, y - 120, 580, 22, Color.WHITE, 4, 2)
	a.modulate.a = 0.0
	a.scale *= 1.15
	var tw: = a.create_tween().set_parallel()
	tw.tween_property(a, "modulate:a", 1.0, 0.2)
	tw.tween_property(a, "scale", a.scale / 1.15, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
