extends Node












const BIRU_TUA := Color(0.07, 0.09, 0.22, 0.9)

var panggung: PanggungLobi
var ui: Control
var jendela: LobiJendela
var _lbl := {}
var _mencari: Control
var _t_cari := 0.0
var _seret := false

func _n(nama: String) -> Node:
	return get_node_or_null("%" + nama)

func _ready() -> void:
	SesiSigma.atur_layar(get_tree())
	SesiSigma.muat()
	KoneksiSigma.pasang(get_tree())
	if SesiSigma.mode_dikunci(str(SesiSigma.d.mode)):
		SesiSigma.d.mode = "fo"
		SesiSigma.simpan()
	UISigma.pasang_suara_klik(get_tree())
	PengaturanSigma.terapkan_suara()
	UISigma.musik("SG_BGM_Lobby_01")
	panggung = PanggungLobi.new()
	add_child(panggung)
	move_child(panggung, 0)
	ui = $UI / Layar
	_tepi_aman()
	jendela = LobiJendela.new(self)
	for k in ["Nama", "Level", "Emas", "Token", "Berlian", "Timer", "ChatTeks", "ModeNama", "ModeDetail", "Mulai", "TitikHadiah", "PassLevel"]:
		_lbl[k] = _n(k)
	_sambung()
	for l in ui.find_children("*", "Label", true, false):
		if (l as Label).text.begins_with("SF1"):
			(l as Label).text = "SIGMAX\n  PASS"
	SlideSurvei.pasang(_n("Misi"))
	TemanSigma.mulai_undangan(self)
	segarkan()
	HudArenaSigma.terapkan_grafis(get_viewport())
	get_viewport().msaa_3d = Viewport.MSAA_4X if SesiSigma.grafis_berat_layak() else Viewport.MSAA_DISABLED
	if not SesiSigma.d.hasil.is_empty():
		jendela.hasil.call_deferred()
	else:
		LoginHarian.coba_tampil.call_deferred(self)
	var hilang := SesiSigma.paket_hilang()
	if not hilang.is_empty():
		UISigma.toast(ui, "Paket belum ada di res:// : " + ", ".join(hilang), 6.0)



const KUNCI_MENU := {
	"Misi": "misi",
	"Event": "event",
	"Toko": "toko",
	"Pass": "pass",
	"Surat": "surat",
	"Pengaturan": "pengaturan",
	"Chat": "chat",
	"Hero": "hero",
	"Senjata": "senjata",
	"Brankas": "brankas",
	"Papan": "papan",
}


func _gembok(b: Control) -> void:
	if b.get_node_or_null("Kunci") != null:
		return
	var g := UISigma.gambar("SG_UI_Icon_Lock", Vector2(16, 19))
	g.name = "Kunci"
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(g)
	g.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	g.position = Vector2(b.size.x - 14, -4)
	g.size = Vector2(16, 19)
	b.resized.connect(func(): g.position = Vector2(b.size.x - 14, -4))


func _segar_kunci() -> void:
	for k in KUNCI_MENU:
		var b := _n(k) as BaseButton
		if b == null:
			continue
		var g := b.get_node_or_null("Kunci")
		if g:
			(g as CanvasItem).visible = not SesiSigma.kunci_terbuka(str(KUNCI_MENU[k]))




const TEPI_KIRI_ATAS := 51.0
const TEPI_KIRI_BAWAH := 23.0
const TEPI_KANAN := 43.0
func _tepi_aman() -> void:
	for c in ui.get_children():
		if not (c is Control):
			continue
		var k := c as Control
		var kiri := k.anchor_left < 0.4 and k.anchor_right < 0.6
		var kanan := k.anchor_left > 0.4 and k.anchor_right > 0.6
		var geser := 0.0
		if kiri:
			geser = TEPI_KIRI_BAWAH if k.anchor_top > 0.5 else TEPI_KIRI_ATAS
		elif kanan:
			geser = -TEPI_KANAN
		k.offset_left += geser
		k.offset_right += geser

func _exit_tree() -> void:
	get_viewport().msaa_3d = Viewport.MSAA_DISABLED


func _sambung_topup() -> void:
	var pil := get_node_or_null("%PilBerlian") as Control
	if pil == null:
		pil = find_child("PilBerlian", true, false) as Control
	if pil == null:
		return
	var b := Button.new()
	b.flat = true
	for st in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	pil.add_child(b)
	b.position = Vector2(-4, -2)
	b.size = Vector2(124, 32)
	b.pressed.connect(func(): buka_halaman(TopUpSigma.new()))



const LEBAR_ISI_BATERAI := 15.0
var _isi_bat: TextureRect

func _isi_baterai() -> void:
	for c in find_child("KananAtas", true, false).get_children():
		if c is TextureRect and c.texture is AtlasTexture and (c.texture as AtlasTexture).region == Rect2(470, 102, 40, 23):
			_isi_bat = UISigma.gambar("SG_UI_Lobby_Electricity02", Vector2(22, 12))
			_isi_bat.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_isi_bat.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			_isi_bat.stretch_mode = TextureRect.STRETCH_SCALE
			_isi_bat.position = Vector2(5, 9)
			c.add_child(_isi_bat)
			_segar_baterai()
			var t := Timer.new()
			t.wait_time = 30.0
			t.autostart = true
			t.timeout.connect(_segar_baterai)
			add_child(t)
			return

func _segar_baterai() -> void:
	var lv := level_baterai()
	var p := 100.0 if lv < 0 else clampf(lv, 0.0, 100.0)
	_isi_bat.size = Vector2(maxf(2.0, LEBAR_ISI_BATERAI * p / 100.0), 10)
	_isi_bat.modulate = Color(1, 0.3, 0.25) if p <= 20.0 else Color(1, 0.82, 0.2)


static func level_baterai() -> int:
	if OS.get_name() != "Android" or not Engine.has_singleton("AndroidRuntime"):
		return -1
	var act = Engine.get_singleton("AndroidRuntime").getActivity()
	if act == null:
		return -1
	var bm = act.getSystemService("batterymanager")
	if bm == null:
		return -1
	return int(bm.getIntProperty(4))


func _sambung() -> void:
	_sambung_topup()
	_isi_baterai()
	var aksi := {
		"Banner": func(): ProfilLobi.buka(self),
		"Avatar": func(): ProfilLobi.buka(self),
		"Awan": func():
			SesiSigma.simpan()
			UISigma.toast(ui, "Data tersimpan di perangkat"),
		"Misi": func(): jendela.misi(),
		"Event": func(): buka_halaman(EventSigma.new()),
		"Toko": func(): jendela.toko(),
		"Pass": func(): buka_halaman(PassSigma.new()),
		"Teman": func(): TemanSigma.panel(self),
		"Surat": func(): jendela.surat(),
		"Pengaturan": func(): jendela.pengaturan(),
		"Hadiah": func(): jendela.harian(),
		"Chat": func(): jendela.chat(),
		"Hero": func(): buka_halaman(KarakterSigma.new()),
		"Senjata": func():
			UISigma.suara("SFX_UI_Page_Lobby_Weapon_Armory", -2.0)
			buka_halaman(ArmorySigma.new()),
		"Brankas": func(): buka_halaman(VaultSigma.new()),
		"Rank": func():
			if int(SesiSigma.d.level) >= 4:
				RankFO.buka(self)
			else:
				UISigma.toast(ui, "RANK terbuka di Level 4"),
		"Papan": func(): jendela.peringkat(),
		"Tim": func(): jendela.pertandingan(),
		"Mode": func(): jendela.mode(),
		"Mulai": _tekan_mulai,
	}
	for k in aksi:
		var b := _n(k) as BaseButton
		if b == null:
			push_warning("Lobi: node %" + k + " tidak ada di lobi.tscn")
			continue
		var kunci_ini := str(KUNCI_MENU.get(k, ""))
		var aksi_ini: Callable = aksi[k]
		b.pressed.connect(func():
			if kunci_ini != "" and not SesiSigma.kunci_terbuka(kunci_ini):
				UISigma.toast(ui, SesiSigma.PESAN_KUNCI)
				return
			aksi_ini.call())
		if kunci_ini != "":
			_gembok(b)
		if k != "Mulai":
			UISigma.efek_tekan(b)

	var srv = get_tree().root.get_node_or_null("ServerSigma")
	if srv != null and srv.has_signal("state_berubah"):
		if not srv.is_connected("state_berubah", Callable(self, "segarkan")):
			srv.connect("state_berubah", Callable(self, "segarkan"))

	var kursor := _n("Kursor") as CanvasItem
	if kursor:
		var tw := kursor.create_tween().set_loops()
		tw.tween_property(kursor, "modulate:a", 0.0, 0.5)
		tw.tween_property(kursor, "modulate:a", 1.0, 0.5)

	var teks := _n("TeksPengumuman") as Control
	if teks:
		var lebar_bar: float = (teks.get_parent() as Control).size.x
		var jalan := func():
			var lebar := teks.get_minimum_size().x
			var tw2 := teks.create_tween().set_loops()
			tw2.tween_property(teks, "position:x", -lebar, (lebar_bar + lebar) / 55.0).from(lebar_bar)
		jalan.call_deferred()

	var rank := _n("Rank") as Control
	if rank:
		var buka: bool = int(SesiSigma.d.level) >= 4
		for c in rank.get_children():
			if c.name == "Kunci":
				c.visible = not buka
			elif c is CanvasItem:
				c.modulate.a = 1.0 if buka else 0.4


func segarkan() -> void:
	_segar_kunci()
	var d := SesiSigma.d
	panggung.tampil(d.gender, d.outfit, SesiSigma.pakaian())
	var latar := _n("Latar") as TextureRect
	if latar:
		latar.texture = UISigma.tex(SesiSigma.banner())
	var av := _n("Avatar") as Button
	if av:
		_gaya_ulang(av, SesiSigma.avatar())
		UISigma.pasang_v(av, 16)
	_teks("Nama", d.nama if d.nama != "" else "Pemain")
	_teks("Level", "Lv. %d" % int(d.level))
	var bar := _n("BarExp") as ProgressBar
	if bar:
		bar.max_value = SesiSigma.exp_level()
		bar.value = int(d.exp)
	_teks("Emas", str(int(d.emas)))
	_teks("Token", str(int(d.get("token", 0))))
	_teks("Berlian", str(int(d.berlian)))
	PassSigma.cek_musim()
	_teks("PassLevel", str(PassSigma.level()))
	var ikon := _n("IkonMode") as TextureRect
	if d.mode == "fo":
		_teks("ModeNama", "FIGHT OUT")
		_teks("ModeDetail", "Pioneer Arena")
		if ikon: ikon.texture = UISigma.tex("SG_UI_Lobby_icon_4p")
	elif d.mode == "pvp":
		_teks("ModeNama", "CLASSIC")
		_teks("ModeDetail", "Paradise")
		if ikon: ikon.texture = UISigma.tex("SG_UI_Lobby_icon_4p")
	elif d.mode == "duel":
		_teks("ModeNama", "SOLO DUEL")
		var peta := "LONE WOLF" if str(d.get("peta_duel", "bounce_park")) == "lone_wolf" else "BOUNCE PARK"
		_teks("ModeDetail", peta + " " + str(d.get("duel_format", "1v1")).replace("v", " VS "))
		if ikon: ikon.texture = UISigma.tex("SG_UI_Lobby_icon_2p")
	else:
		_teks("ModeNama", "LATIHAN")
		_teks("ModeDetail", "Arena Latihan")
		if ikon: ikon.texture = UISigma.tex("SG_UI_Lobby_icon_1p")
	var sudah: bool = d.harian_tgl == Time.get_date_string_from_system()
	if _lbl.TitikHadiah:
		_lbl.TitikHadiah.visible = not sudah

func _teks(k: String, t: String) -> void:
	var l = _lbl.get(k)
	if l is Label:
		l.text = t


func chat_terakhir(t: String) -> void:
	_teks("ChatTeks", t)

## Strip chat lobi: tampilkan status perbaikan, tanpa pesan BOT.
var _t_chat := 0.0
var _chat_online: ChatOnline
func _process_chat(_delta: float) -> void:
	if not ChatSigma.AKTIF:
		if _t_chat >= 0.0:
			_t_chat = -1.0
			chat_terakhir(ChatSigma.TEKS_PERBAIKAN)
		return
	if ChatOnline.aktif():
		if _chat_online == null:
			_chat_online = ChatOnline.pasang(get_tree())
			_chat_online.pesan_masuk.connect(func(p): chat_terakhir(ChatSigma.ringkas(p)))

static func medali(level: int) -> String:
	var urut := []
	for t in [[1, 3], [2, 3], [3, 4], [4, 4], [5, 4]]:
		for i in t[1]:
			urut.append("SG_Icon_Rank_Medal_%d_%d_S" % [t[0], i + 1])
	urut.append("SG_Icon_Rank_Medal_6_S")
	urut.append("SG_Icon_Rank_Medal_8_S")
	return urut[clampi((level - 1) / 2, 0, urut.size() - 1)]





func _jangkar(c: Control, ax: float, ay: float, gx: float, gy: float) -> Control:
	if c.get_parent() == null:
		ui.add_child(c)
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


func buka_halaman(h: HalamanSigma) -> void:
	if SesiSigma.halaman_dikunci(h):
		UISigma.toast(ui, SesiSigma.PESAN_KUNCI)
		h.free()
		return
	if h is RuangKustom and not RuangKustom.terbuka:
		RuangKustom.minta_kode(self, h)
		return
	h.lobi = self
	if not h is ArmorySigma:
		UISigma.suara("SFX_UI_Page_Lobby_Vault" if h is VaultSigma else "SFX_UI_Common_Enter", -2.0)
	ui.add_child(h)

func _gaya_ulang(b: Button, sprite: String) -> void:
	var g := UISigma.kotak(sprite, Color.WHITE, Vector4.ZERO)
	b.add_theme_stylebox_override("normal", g)
	b.add_theme_stylebox_override("hover", g)
	b.add_theme_stylebox_override("pressed", UISigma.kotak(sprite, Color(0.85, 0.85, 0.85), Vector4.ZERO))



func _tekan_mulai() -> void:
	if is_instance_valid(_mencari):
		return
	if not SesiSigma.perbaikan_sekarang().is_empty():
		UISigma.toast(ui, "Server sedang dalam perbaikan. Silakan coba lagi nanti.", 3.0)
		return
	SesiSigma.simpan()
	UISigma.suara("SFX_UI_Button_Match")
	if SesiSigma.d.mode == "pve":
		_berangkat()
		return
	UISigma.suara("SFX_UI_Click_Lobby_MatchMaking", -2.0)


	var perkiraan := randi_range(10, 20)
	var p := Control.new()
	p.custom_minimum_size = Vector2(300, 78)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := Panel.new()
	bg.add_theme_stylebox_override("panel", UISigma.kotak("SG_UI_Lobby_Bg_Match", Color.WHITE, Vector4.ZERO))
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(bg)
	_teks_mulai("MENCARI LAWAN")
	var l := UISigma.label("ESTIMASI: 00:%02d" % perkiraan, 15, Color(0.06, 0.1, 0.25), 0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = Vector2(0, 6)
	l.size = Vector2(300, 22)
	p.add_child(l)
	var waktu := UISigma.label("00:00", 24, Color.WHITE, 3)
	waktu.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	waktu.position = Vector2(0, 26)
	waktu.size = Vector2(300, 30)
	p.add_child(waktu)
	var batal := UISigma.tombol_gambar("SG_UI_Lobby_Btn_Close", Vector2(30, 28))
	batal.position = Vector2(210, 30)
	batal.size = Vector2(30, 28)
	batal.modulate = Color(1, 0.35, 0.35)
	p.add_child(batal)
	_jangkar(p, 0.5, 0, 0, 0)
	_mencari = p
	_lbl.Mulai.disabled = true
	_t_cari = 0.0
	var lama := randf_range(3.0, 6.0)
	batal.pressed.connect(func():
		UISigma.suara("SFX_UI_ClickAction_Lobby_Match_Cancel")
		p.queue_free()
		_teks_mulai("MULAI")
		_lbl.Mulai.disabled = false)
	while is_instance_valid(p) and _t_cari < lama:
		await get_tree().process_frame
		_t_cari += get_process_delta_time()
		if is_instance_valid(p):
			waktu.text = "00:%02d" % int(_t_cari)
	if is_instance_valid(p):
		waktu.text = "MATCHED!"
		waktu.add_theme_color_override("font_color", UISigma.KUNING)
		batal.visible = false
		UISigma.suara("SFX_UI_Common_Enter")
		await get_tree().create_timer(0.6).timeout
		_berangkat()

func _teks_mulai(t: String) -> void:
	var b = _lbl.get("Mulai")
	if b == null:
		return
	if not (b as Button).has_meta("uk_asli"):
		(b as Button).set_meta("uk_asli", (b as Button).get_theme_font_size("font_size"))
	(b as Button).text = t
	var uk: int = int((b as Button).get_meta("uk_asli"))
	(b as Button).add_theme_font_size_override("font_size", uk if t == "MULAI" else int(uk * 0.62))

func _berangkat() -> void:
	var hilang := SesiSigma.paket_hilang()
	if not hilang.is_empty():
		UISigma.toast(ui, "Tidak bisa mulai, salin dulu: " + ", ".join(hilang), 4.0)
		_lbl.Mulai.disabled = false
		if is_instance_valid(_mencari):
			_mencari.queue_free()
		return
	var d := SesiSigma.d
	if d.mode == "fo":
		# seperti game asli: cocok -> layar pilih hero (UICSChangeHero) -> pemuatan FO -> pertandingan
		SesiSigma.buat_bot_fo()
		if is_instance_valid(_mencari):
			_mencari.queue_free()
		_lbl.Mulai.disabled = false
		_teks_mulai("MULAI")
		PilihHeroFO.buka(self)
		return
	SesiSigma.ke_scene(get_tree(), SesiSigma.path_arena(), SesiSigma.props_arena())



var _t_timer := 0.0

func _process(delta: float) -> void:
	_process_chat(delta)
	_t_timer -= delta
	if _t_timer <= 0.0:
		_t_timer = 30.0
		var t := Time.get_time_dict_from_system()
		var sisa := 24 * 60 - (int(t.hour) * 60 + int(t.minute))
		if _lbl.Timer: _lbl.Timer.text = "%dj %02dm" % [sisa / 60, sisa % 60]

var _tekan_pos := Vector2.ZERO
var _geser_total := 0.0
var _roda: Control

func _unhandled_input(e: InputEvent) -> void:

	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		_seret = e.pressed
		if e.pressed:
			_tekan_pos = e.position
			_geser_total = 0.0
		elif _geser_total < 12.0 and _halaman_terbuka() == false:
			var c := panggung.titik_layar()
			var d: Vector2 = e.position - c
			if absf(d.x) < 110.0 and d.y > -230.0 and d.y < 260.0:
				buka_roda_emote()
	elif e is InputEventMouseMotion and _seret:
		_geser_total += e.relative.length()
		panggung.putar(e.relative.x)

func _halaman_terbuka() -> bool:
	for c in ui.get_children():
		if c is HalamanSigma or (c is Control and c.name.begins_with("Control") and c.get_child_count() > 0 and c.get_child(0) is ColorRect):
			return true
	return is_instance_valid(_mencari)


func buka_roda_emote() -> void:
	if is_instance_valid(_roda):
		_roda.queue_free()
		return
	UISigma.suara("SFX_UI_Click_Common_Tab", -3.0)
	var r := Control.new()
	r.name = "RodaEmote"
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_STOP
	ui.add_child(r)
	_roda = r
	r.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed:
			r.queue_free())
	var layar := ui.get_viewport_rect().size
	var pusat := panggung.titik_layar()
	pusat.x = clampf(pusat.x, 170.0, layar.x - 170.0)
	pusat.y = clampf(pusat.y, 170.0, layar.y - 170.0)
	var akar := Control.new()
	akar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	akar.position = pusat
	r.add_child(akar)
	var bulat := UISigma.gambar("SG_UI_Emote_Transform_bg", Vector2(120, 120), Color(1, 1, 1, 0.85))
	bulat.position = Vector2(-60, -60)
	bulat.size = Vector2(120, 120)
	akar.add_child(bulat)
	var x := UISigma.label("EMOTE", 18, Color.WHITE, 3)
	x.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	x.position = Vector2(-60, -13)
	x.size = Vector2(120, 26)
	akar.add_child(x)
	var milik: Array = SesiSigma.d.get("emote_milik", ["halo", "menang", "kecewa"])
	var daftar: Array = PanggungLobi.EMOTE
	var n := daftar.size()
	var uk := Vector2(150, 100)
	for i in n:
		var e: Array = daftar[i]
		var sudut := -PI * 0.5 + TAU * float(i) / float(n)
		var arah := Vector2.from_angle(sudut)
		var b := Button.new()
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.size = uk
		b.pivot_offset = Vector2(uk.x * 0.5, uk.y)
		b.position = arah * 64.0 - b.pivot_offset
		b.rotation = sudut + PI * 0.5
		for st in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
		var seg := UISigma.gambar("SG_UI_Emote_bg2", uk, Color(1, 1, 1, 0.92))
		seg.stretch_mode = TextureRect.STRETCH_SCALE
		seg.size = uk
		seg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(seg)
		b.button_down.connect(func(): seg.modulate = Color(0.45, 0.85, 1.0))
		b.button_up.connect(func(): seg.modulate = Color.WHITE)
		akar.add_child(b)

		var ik := UISigma.gambar(e[1], Vector2(52, 72))
		ik.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ik.size = Vector2(52, 72)
		ik.position = arah * 118.0 - ik.size * 0.5
		ik.mouse_filter = Control.MOUSE_FILTER_IGNORE
		akar.add_child(ik)
		var kode: String = e[0]
		if not milik.has(kode):

			seg.modulate = Color(0.55, 0.55, 0.6)
			ik.modulate = Color(1, 1, 1, 0.3)
			var gb := UISigma.gambar("SG_UI_Icon_Lock", Vector2(18, 21))
			gb.position = arah * 118.0 + Vector2(10, 14)
			gb.size = Vector2(18, 21)
			gb.mouse_filter = Control.MOUSE_FILTER_IGNORE
			akar.add_child(gb)
			b.pressed.connect(func():
				r.queue_free()
				UISigma.toast(ui, "Emote ini bisa dibeli di TOKO > KOLEKSI"))
			continue
		b.pressed.connect(func():
			panggung.emote(kode)
			r.queue_free())
	r.scale = Vector2(0.6, 0.6)
	r.pivot_offset = pusat
	r.modulate.a = 0.0
	var tw := r.create_tween().set_parallel()
	tw.tween_property(r, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(r, "modulate:a", 1.0, 0.12)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		jendela.tanya_keluar()
