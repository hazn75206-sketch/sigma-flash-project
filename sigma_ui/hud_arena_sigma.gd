extends CanvasLayer
class_name HudArenaSigma



var arena: Node
var _akar: Control
var hud: HudPertandinganSigma
var _hud_lama_ok := false
var _kontrol_ok := false
var _jendela: Control
var _keluar_ui: Control
var _selesai := false
var _kontrol_siap := false

func _ready() -> void:
	layer = 8
	arena = get_parent()
	_akar = Control.new()
	_akar.set_anchors_preset(Control.PRESET_FULL_RECT)
	_akar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_akar.theme = UISigma.tema()
	add_child(_akar)

	hud = HudPertandinganSigma.new()
	hud.arena = arena
	_akar.add_child(hud)
	SesiSigma.muat()
	terapkan_grafis(get_viewport())
	pasang_hud()
	UISigma.musik("")

	if arena.has_signal("selesai"):
		arena.connect("selesai", func():
			SesiSigma.ke_scene(get_tree(), SesiSigma.ARENA_PVP, SesiSigma.props_arena().merged({"terjun": true})))

	if arena.has_signal("pertandingan_selesai"):
		arena.connect("pertandingan_selesai", func(menang: bool, _p: int):
			if not _selesai:
				_selesai = true
				if arena.get("fight_out") == true:
					# seperti game asli: semua HUD & tombol disembunyikan selama layar akhir
					var tersembunyi := []
					for cl in arena.find_children("*", "CanvasLayer", true, false):
						if cl != self and cl.visible:
							cl.visible = false
							tersembunyi.append(cl)
					_akar.visible = false
					_layar_akhir = true
					var akhir := AkhirTanding.buat(arena, menang)
					akhir.selesai.connect(func():
						_keluar_fo(menang))
					add_child(akhir)
				else:
					_tampil_hasil(menang))


var _layar_akhir := false

static func pasang_hud() -> void:
	Engine.set_meta("sigma_hud", {
		"gaya": EditorHudSigma.gaya(),
		"letak": EditorHudSigma.letak(EditorHudSigma.preset_aktif()),
		"tembak_kiri": int(SesiSigma.atur("tembak_kiri", 0)),
		"gloo_skin": str(SesiSigma.d.get("gloo_skin", "Default")),
	})


static func terapkan_grafis(vp: Viewport) -> void:
	var g := clampi(int(SesiSigma.atur("grafis", 2)), 0, 3)
	var skala: float = [0.6, 0.8, 1.0, 1.0][g]
	if int(SesiSigma.atur("resolusi_tinggi", 0)) == 1:
		skala = 1.0

	if RenderingServer.get_rendering_device() == null:
		skala = 1.0
	vp.scaling_3d_scale = skala
	vp.msaa_3d = Viewport.MSAA_2X if g == 3 else Viewport.MSAA_DISABLED
	Engine.max_fps = 60 if int(SesiSigma.atur("fps_tinggi", 1)) == 1 else 30
	PengaturanSigma.terapkan_suara()

	CahayaSigma.terapkan_semua(vp)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		tanya_keluar()

func _process(_d: float) -> void:

	var k = arena.get("kontrol")
	if _layar_akhir:
		if k is CanvasLayer:
			k.visible = false
		return
	if k is Node and k.has_method("aktifkan"):
		k.aktifkan(_akar.get_child_count() <= 1 and not is_instance_valid(hud._menu) and not hud.spektator_aktif())
	_terapkan_kontrol()
	_sembunyikan_hud_lama()
	_sambung_kontrol()
	if not _selesai and arena.get("target_kill") != null and int(arena.get("kill")) >= int(arena.get("target_kill")):
		_selesai = true
		get_tree().create_timer(2.5).timeout.connect(func(): _tampil_hasil(true))

var _sens_dasar := -1.0
var _isi_lalu := 0
var _senjata_lalu := ""
var _pemain_ok := false


func _terapkan_kontrol() -> void:
	var k = arena.get("kontrol")
	var p = arena.get("pemain")
	if k is Node and "sensitivitas" in k:
		if _sens_dasar < 0.0:
			_sens_dasar = float(k.sensitivitas)
		var kunci := "sens_umum"
		var bawaan := 65
		if p is Node and bool(p.get("bidik")):
			var cam = p.get("kamera")
			var sc := str(cam.get("scope")) if cam else ""
			kunci = {"2x": "sens_2x", "4x": "sens_4x", "8x": "sens_sniper"}.get(sc, "sens_reddot")
			bawaan = {"2x": 75, "4x": 65, "8x": 50}.get(sc, 85)
		k.sensitivitas = _sens_dasar * maxf(float(SesiSigma.atur(kunci, bawaan)), 5.0) / 65.0
	if p is Node and not _pemain_ok and p.has_signal("terluka"):
		_pemain_ok = true

		p.terluka.connect(func(_dmg, _dari):
			if int(SesiSigma.atur("getar", 0)) == 1 and int(SesiSigma.atur("getar_luka", 1)) == 1:
				Input.vibrate_handheld(60))
		if p.has_signal("amunisi_berubah"):
			p.amunisi_berubah.connect(func(isi: int, _kap: int, nama: String):
				if isi < _isi_lalu and nama == _senjata_lalu and int(SesiSigma.atur("getar", 0)) == 1 and int(SesiSigma.atur("getar_tembak", 0)) == 1:

					Input.vibrate_handheld(18)
				_isi_lalu = isi
				_senjata_lalu = nama)
	var lihat := int(SesiSigma.atur("lihat_fps", 1)) == 1
	var hud = arena.get("_hud")
	if hud is Dictionary and hud.has("fps"):
		hud.fps.visible = lihat
	var lf = arena.get("_label_fps")
	if lf is Control:
		lf.visible = lihat


func _sembunyikan_hud_lama() -> void:
	if _hud_lama_ok:
		return
	for c in arena.get_children():
		if c is CanvasLayer and c != self and c.layer == 5:
			c.visible = false
			_hud_lama_ok = true


func _sambung_kontrol() -> void:
	var k = arena.get("kontrol")
	var p = arena.get("pemain")
	if not (k is Node):
		return
	if not _kontrol_ok and k.has_signal("aksi"):
		_kontrol_ok = true
		k.aksi.connect(_aksi_kontrol)
		var tb: Dictionary = k.get("_tombol")
		if tb.has("MEDIS"):
			var l := UISigma.label("2", 14, Color.WHITE, 3)
			l.name = "Jumlah"
			l.position = Vector2(66, 50)
			tb.MEDIS.add_child(l)
	var tb2: Dictionary = k.get("_tombol")
	if tb2 and tb2.has("MEDIS") and tb2.MEDIS.has_node("Jumlah"):
		tb2.MEDIS.get_node("Jumlah").text = str(hud.jumlah_medis())

	if p is Node and not _ikon_skill_ok and p.get("skill") != null and k.has_method("atur_ikon"):
		_ikon_skill_ok = true
		k.atur_ikon("SKILL", UISigma.tex(SkillTPS.DATA[p.skill.hero].hud))
	if p is Node and "drag_headshot" in p:
		p.drag_headshot = int(SesiSigma.atur("drag_headshot", 1)) == 1
	if p is Node and "aim_assist" in p:

		var aa := int(SesiSigma.atur("aa_mode", 0))
		p.aim_assist = 0 if aa == 2 or (aa == 1 and bool(p.get("bidik"))) else 1

	if p is Node and int(SesiSigma.atur("tahan_bidik", 1)) == 1 and not p.call("_tangan"):
		if float(k.get("lama_tembak")) > 0.3 and not p.bidik:
			p.bidik = true
			_bidik_dari_tahan = true
		elif not k.tembak and _bidik_dari_tahan:
			p.bidik = false
			_bidik_dari_tahan = false

var _bidik_dari_tahan := false
var _ikon_skill_ok := false

func _aksi_kontrol(n: String) -> void:
	var p = arena.get("pemain")
	if n == "MEDIS":
		hud.pakai_medis()
	elif n == "TAS" and p:
		UISigma.toast(hud, "Tas: %s, %s, P3K x%d" % [str(p.senjata_utama).get_file(), str(p.senjata_kedua).get_file(), hud.jumlah_medis()])


func waktu_habis() -> void:
	if _selesai:
		return
	_selesai = true
	_tampil_hasil(false)

func _kill() -> int:
	for k in ["kill", "_skor"]:
		var v = arena.get(k)
		if v != null:
			return int(v)
	return 0

func _tumbang() -> int:
	var v = arena.get("mati_count")
	return int(v) if v != null else 0

func tanya_keluar() -> void:
	if is_instance_valid(_jendela) or is_instance_valid(_keluar_ui):
		return
	if arena.get("mode_duel") == true or not get_tree().get_nodes_in_group("keluar_sigma").is_empty():
		return
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_keluar_ui = KeluarSigma.buka(_akar, "Warning", "kamu yakin ingin keluar dari pertandingan?", func(): SesiSigma.ke_scene(get_tree(), SesiSigma.lobi()))
	_keluar_ui.tree_exited.connect(func(): _keluar_ui = null)

func _tampil_hasil(menang: bool) -> void:
	if is_instance_valid(_jendela):
		_jendela.queue_free()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var latihan := arena.get("kill") == null
	UISigma.suara("SFX_UI_Match_End_Screen_Victory" if menang else ("SFX_UI_Match_End_Screen_In" if latihan else "SFX_UI_Match_End_Screen_Defeat"))
	var rank := int(arena.get("peringkat")) if arena.get("peringkat") != null and arena.get("fight_out") != true else 0
	var judul := "Menang!" if menang else ("Latihan" if latihan else "Pertandingan")
	if rank > 0:
		judul = "VIVA!" if rank == 1 else "Peringkat #%d" % rank
	var j := UISigma.jendela(judul, Vector2(520, 360))
	_jendela = j.akar
	_akar.add_child(_jendela)


	if _selesai or arena.get("selesai") == true:
		var x := _jendela.find_child("Tutup", true, false)
		if x:
			x.visible = false
	var isi: VBoxContainer = j.isi
	var kill := _kill()
	var emas := kill * (5 if latihan else 25) + (0 if latihan else 50) + (300 if menang else 0) + (maxi(0, 50 - rank) * 4 if rank > 0 else 0)
	var exp := kill * (4 if latihan else 12) + (10 if latihan else 30) + (100 if menang else 0)
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 40)
	isi.add_child(g)
	var baris_hasil := [["Target jatuh" if latihan else "Kill", str(kill)], ["Tumbang", str(_tumbang())], ["Emas", "+" + str(emas)], ["EXP", "+" + str(exp)]]
	if rank > 0:
		baris_hasil.push_front(["Peringkat", "#%d / %d" % [rank, int(arena.get("total_pemain"))]])
	for baris in baris_hasil:
		g.add_child(UISigma.label(baris[0], 22, UISigma.ABU))
		var v := UISigma.label(baris[1], 26, UISigma.KUNING)
		g.add_child(v)
	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	isi.add_child(sp)
	var hb := HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_theme_constant_override("separation", 20)
	isi.add_child(hb)
	if not menang and arena.get("selesai") != true:
		var lanjut := UISigma.tombol("LANJUT", "SG_UI_Btn_01_Big", Vector2(172, 52))
		lanjut.pressed.connect(func(): UISigma.tutup_jendela(_jendela))
		hb.add_child(lanjut)
	var keluar := UISigma.tombol("KE LOBI", "SG_UI_Btn_02_Big", Vector2(172, 52))
	keluar.pressed.connect(func(): _keluar(kill, emas, exp, menang))
	hb.add_child(keluar)

var _t_mulai := Time.get_ticks_msec()

## Fight Out: hadiah seperti video (menang 8 eliminasi -> emas x104, EXP x80), EXP hero +30/+20,
## lalu langsung ke lobi; lobi menampilkan SELAMAT / naik level (HasilFO).
func _keluar_fo(menang: bool) -> void:
	var kill := _kill()
	var emas := 40 + 3 * kill + (40 if menang else 0)
	var exp := 40 + (40 if menang else 0)
	var d := SesiSigma.d
	var nama_hero := ""
	for h in KarakterSigma.DATA:
		if str(h[3]) == str(d.get("outfit", "")) and str(h[2]) == str(d.get("gender", "")):
			nama_hero = str(h[0])
			break
	if nama_hero == "":
		nama_hero = str(KarakterSigma.DATA[0][0])
	if not (d.get("hero_exp") is Dictionary):
		d.hero_exp = {}
	var lama := int(d.hero_exp.get(nama_hero, 0))
	var baru := lama + (30 if menang else 20)
	d.hero_exp[nama_hero] = baru
	_keluar(kill, emas, exp, menang, {"mode": "fo", "hero": nama_hero, "hero_lv": 1 + baru / 200, "hero_exp": baru % 200,
		"hero_naik": baru / 200 > lama / 200})

func _keluar(kill: int, emas: int, exp: int, menang: bool, tambahan := {}) -> void:
	var d := SesiSigma.d
	if SesiSigma.boost_aktif("emas"):
		emas *= 2
	if SesiSigma.boost_aktif("exp"):
		exp *= 2
	d.emas = int(d.emas) + emas
	d.token = int(d.get("token", 0)) + (0 if arena.get("kill") == null else 10)
	d.total_main = int(d.total_main) + 1
	d.total_menit = int(d.get("total_menit", 0)) + int(round((Time.get_ticks_msec() - _t_mulai) / 60000.0))
	d.total_kill = int(d.total_kill) + kill
	d.total_tumbang = int(d.total_tumbang) + _tumbang()
	d.kill_terbaik = maxi(int(d.kill_terbaik), kill)
	var naik := SesiSigma.tambah_exp(exp)
	PassSigma.tambah_exp(exp)
	d.hasil = {"kill": kill, "emas": emas, "exp": exp, "naik": naik, "menang": menang}
	d.hasil.merge(tambahan, true)
	var pvp := arena.get("kill") != null
	var riw: Array = d.get("riwayat", [])
	var mode: String = ("duel" if arena.get("mode_duel") == true else "pvp") if pvp else "pve"
	if arena.get("fight_out") == true:
		mode = "fo"
	var menit := maxi(1, int(round((Time.get_ticks_msec() - _t_mulai) / 60000.0)))
	var rek := {"mode": mode, "kill": kill, "emas": emas, "menang": menang, "tumbang": _tumbang(), "menit": menit,
		"tgl": Time.get_datetime_string_from_system(false, true).left(16)}
	var fo = arena.get("_fo")
	if fo != null and fo.stat.has(arena.pemain):
		rek.assist = int(fo.stat[arena.pemain].assist)
		rek.dmg = int(fo.stat[arena.pemain].dmg)
		rek.skor = [int(fo.skor[fo._tim(arena.pemain)]), int(fo.skor[1 - fo._tim(arena.pemain)])]
		rek.peta = fo.nama_peta()
		rek.mvp = fo.mvp(fo._tim(arena.pemain) if menang else 1 - fo._tim(arena.pemain)) == arena.pemain
		rek.unix = int(Time.get_unix_time_from_system())
		rek.hero = FightOut.potret(arena.pemain).replace("SG_Portrait_ingame_", "SG_Icon_Character_Item_")
		rek.tim = []
		rek.lawan = []
		for a in fo._semua():
			(rek.tim if fo._tim(a) == fo._tim(arena.pemain) else rek.lawan).append(FightOut.potret(a))
		rek.saya = rek.tim.find(FightOut.potret(arena.pemain))
	riw.push_front(rek)
	d.riwayat = riw.slice(0, 20)

	if pvp:
		if not (d.get("stat_mode") is Dictionary):
			d.stat_mode = {}
		var st: Dictionary = d.stat_mode.get(mode, {"main": 0, "menang": 0, "kill": 0, "tumbang": 0, "terbaik": 0, "menit": 0})
		st.main = int(st.main) + 1
		st.menang = int(st.menang) + (1 if menang else 0)
		st.kill = int(st.kill) + kill
		st.tumbang = int(st.tumbang) + _tumbang()
		st.terbaik = maxi(int(st.terbaik), kill)
		st.menit = int(st.menit) + menit
		st.dmg = int(st.get("dmg", 0)) + int(rek.get("dmg", 0))
		st.assist = int(st.get("assist", 0)) + int(rek.get("assist", 0))
		d.stat_mode[mode] = st

	d.skor_kehormatan = clampi(int(d.get("skor_kehormatan", 100)) + (1 if menang else (-1 if pvp else 0)), 0, 100)
	SesiSigma.simpan()
	SesiSigma.ke_scene(get_tree(), SesiSigma.lobi())
