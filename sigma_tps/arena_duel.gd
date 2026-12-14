extends Node3D
class_name ArenaDuel







signal kill_pemain(korban: String, kepala: bool, beruntun: int, tangan: bool)
signal pertandingan_selesai(menang: bool, peringkat: int)
signal ronde_berubah(status: String)

const Spectator = preload("res://sigma_tps/spectator_sigma.gd")

@export_enum("Male", "Female") var gender: = "Male"
@export var outfit: = ""
@export var pakaian: = {}
@export var senjata_utama: = ""
@export var senjata_kedua: = ""
@export_enum("1v1", "2v2") var format: = "1v1"
@export var peta_nama := "bounce_park"
@export_range(0.0, 1.0) var akurasi_bot: = 0.5

const TARGET: = 5
const LAMA_RONDE: = 90.0
const LAMA_HITUNG: = 5.0
const LAMA_PILIH: = 8.0
const HP_DUEL: = 200

const PAKET: = [
	["primary/M1887", "secondary/Eagle", "M1887 + Desert Eagle"], 
	["primary/M1014", "secondary/USP45", "M1014 + USP"], 
	["primary/MP40", "secondary/G18", "MP40 + G18"], 
	["primary/UMP45", "secondary/USP45", "UMP + USP"], 
	["primary/AK47", "secondary/Eagle", "AK + Desert Eagle"], 
	["primary/AWM", "secondary/G18", "AWM + G18"], 
]

var mode_duel: = true
var fase: = "darat"
var peta: PetaDuel
var nav: NavigationRegion3D
var pemain: PemainTPS
var kontrol: KontrolSentuh
var bots: Array[BotTPS] = []
var kill: = 0
var mati_count: = 0
var peringkat: = 0
var selesai: = false
var skor: = [0, 0]
var ronde: = 0
var status: = "siap"
var sisa_waktu: = 0.0
var paket: = 0
var pemilih: = 0
var pemenang_ronde: = -1
var alasan_ronde: = ""
var _hud: = {}
var _t_buru: = 0.0
var _antrean: Array[PrajuritTPS] = []
var _giliran: = 0
var _pemilih_skrg: PrajuritTPS
var _tonton: Node
var _target_tonton: PrajuritTPS

static var _S: GDScript = load("res://sigma_suara/suara_sigma.gd") if ResourceLoader.exists("res://sigma_suara/suara_sigma.gd") else null

func _ready() -> void :
	_buat_lingkungan()
	_buat_hud_dasar()
	peta = PetaDuel.new()
	peta.nama_peta = peta_nama
	peta.add_to_group("navmesh")
	add_child(peta)
	if _S:
		_S.musik("BGM_Ingame_Training")
	await get_tree().physics_frame
	await get_tree().physics_frame
	nav = NavigationRegion3D.new()
	var nm: = NavigationMesh.new()
	nm.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	nm.geometry_source_geometry_mode = NavigationMesh.SOURCE_GEOMETRY_GROUPS_WITH_CHILDREN
	nm.geometry_source_group_name = "navmesh"
	nm.cell_size = 0.25
	nm.cell_height = 0.1
	nm.agent_height = 1.0 * PrajuritTPS.SKALA
	nm.agent_radius = 0.3
	nm.agent_max_climb = 0.5
	nm.agent_max_slope = 40.0
	nm.filter_baking_aabb = peta.nav_aabb if peta.nav_aabb.size != Vector3.ZERO else AABB(Vector3(-22, -3, -40), Vector3(44, 9, 80))
	nav.navigation_mesh = nm
	add_child(nav)
	var m: = get_world_3d().navigation_map
	NavigationServer3D.map_set_cell_size(m, nm.cell_size)
	NavigationServer3D.map_set_cell_height(m, nm.cell_height)
	nav.bake_finished.connect(_mulai, CONNECT_ONE_SHOT)
	nav.bake_navigation_mesh(true)

func _buat_lingkungan() -> void :
	var env: = Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky: = Sky.new()
	var sm: = ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.3, 0.52, 0.85)
	sm.sky_horizon_color = Color(0.72, 0.8, 0.9)
	sm.ground_horizon_color = Color(0.72, 0.8, 0.9)
	sm.ground_bottom_color = Color(0.45, 0.5, 0.55)
	sky.sky_material = sm
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.7, 0.72, 0.78)
	env.ambient_light_energy = 0.75
	var we: = WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun: = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, 35, 0)
	sun.shadow_enabled = true
	CahayaSigma.terapkan(env, sun, "kota")
	sun.directional_shadow_max_distance = 45.0
	add_child(sun)



func _mulai() -> void :
	for i in 30:
		await get_tree().physics_frame
		if NavigationServer3D.map_get_closest_point(get_world_3d().navigation_map, Vector3.ZERO) != Vector3.ZERO:
			break
	peta.buat_penghalang()
	pemain = PemainTPS.new()
	pemain.gender = gender
	pemain.outfit = outfit
	pemain.pakaian = pakaian
	pemain.senjata_utama = ""
	pemain.senjata_kedua = ""
	pemain.tim = 0
	pemain.hp_maks = HP_DUEL
	pemain.nama_tampil = "Kamu"
	pemain.position = peta.titik_tim(0, 0)
	add_child(pemain)
	kontrol = KontrolSentuh.new()
	add_child(kontrol)
	pemain.set_kontrol(kontrol)
	pemain.amunisi_berubah.connect( func(i, k, n): _hud.amunisi.text = "%d / %d" % [i, k] if k > 0 else "—";_hud.senjata.text = n)
	pemain.kena_target.connect( func(_t): pass)
	pemain.mati.connect(_on_mati.bind(pemain))
	var n_tim: = 2 if format == "2v2" else 1
	if n_tim == 2:
		_bot_baru(0, "Teman", 1)
	for i in n_tim:
		_bot_baru(1, _nama_acak(), i)
	_susun_antrean()
	_ronde_baru()

func _nama_acak() -> String:
	return ["Sigma", "Player", "Pro", "Viva", "Ace", "Neo"].pick_random() + str(randi_range(100, 9999))

func _bot_baru(tim_bot: int, nama: String, ke: int) -> BotTPS:
	var b: = BotTPS.new()
	b.tim = tim_bot
	b.gender = ["Male", "Female"].pick_random()
	b.outfit = Array(SigmaKarakter.daftar_outfit(b.gender)).pick_random()
	b.akurasi = akurasi_bot
	b.hp_maks = HP_DUEL
	b.nama_tampil = nama
	b.jarak_lihat = 60.0
	b.area_patroli = peta.area_patroli if peta.area_patroli.size != Vector3.ZERO else AABB(Vector3(-18, -2, -28), Vector3(36, 6, 56))
	b.position = peta.titik_tim(tim_bot, ke)
	b.senjata_utama = PAKET[0][0]
	add_child(b)
	var l: = Label3D.new()
	l.text = nama
	l.position.y = 1.12 * PrajuritTPS.SKALA
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.font_size = 32
	l.pixel_size = 0.004
	l.outline_size = 8
	l.modulate = Color(1, 0.35, 0.3) if tim_bot != 0 else Color(0.4, 0.75, 1)
	l.no_depth_test = tim_bot == 0
	b.add_child(l)
	b.mati.connect(_on_mati.bind(b))
	bots.append(b)
	return b

func peserta() -> Array:
	var a: Array = [pemain]
	a.append_array(bots)
	return a.filter( func(p): return is_instance_valid(p))

func _susun_antrean() -> void:
	_antrean.clear()
	var tim: Array = [[], []]
	for p in peserta():
		tim[p.tim].append(p)
	if tim[0].is_empty() or tim[1].is_empty():
		return
	var mulai: int = randi() % 2
	if format == "1v1":
		var a: PrajuritTPS = tim[mulai][0]
		var b: PrajuritTPS = tim[1 - mulai][0]
		_antrean.append(a)
		_antrean.append(a)
		_antrean.append(b)
		_antrean.append(b)
	else:
		for t in [mulai, 1 - mulai]:
			for p in tim[t]:
				_antrean.append(p as PrajuritTPS)
	_giliran = 0

func info_pemilih() -> String:
	if _pemilih_skrg == null:
		return "Pemilih"
	if _pemilih_skrg == pemain:
		return "Kamu memilih"
	return str(_pemilih_skrg.nama_tampil) + " memilih"

func _hidup(tim: int) -> int:
	var n: = 0
	for p in peserta():
		if p.tim == tim and p.hidup:
			n += 1
	return n

func _total_hp(tim: int) -> int:
	var n: = 0
	for p in peserta():
		if p.tim == tim and p.hidup:
			n += int(p.hp)
	return n



func _ronde_baru() -> void :
	_hentikan_tonton()
	ronde += 1
	pemenang_ronde = -1
	alasan_ronde = ""
	var lone := peta_nama == "lone_wolf"
	if lone:
		if _antrean.is_empty():
			_susun_antrean()
		if _antrean.is_empty():
			paket = randi() % PAKET.size()
			_mulai_hitung()
			return
		_pemilih_skrg = _antrean[_giliran % _antrean.size()]
		_giliran += 1
		pemilih = _pemilih_skrg.tim
	else:
		pemilih = ((ronde - 1) / 2) % 2
	var ke: = [0, 0]
	for p in peserta():
		p.bangkit(peta.titik_tim(p.tim, ke[p.tim]))
		ke[p.tim] += 1
		p.hp = HP_DUEL
		p.gloo = 2
		if "medkit" in p:
			p.medkit = 2
		var yaw: = peta.yaw_tim(p.tim)
		p.rotation.y = yaw + PI
		if p is BotTPS:
			(p as BotTPS).musuh = null
			(p as BotTPS).status = "patroli"
	if pemain.kamera:
		pemain.kamera.yaw = peta.yaw_tim(0)
		pemain.kamera.pitch = -0.08
	peta.tutup_markas(true)
	if lone:
		if _pemilih_skrg == pemain:
			_set_status("pilih", LAMA_PILIH)
			return
		paket = randi() % PAKET.size()
		_mulai_hitung()
		return
	if (ronde - 1) % 2 == 0:

		if pemilih == 0:
			_set_status("pilih", LAMA_PILIH)
			return
		paket = randi() % PAKET.size()
	_mulai_hitung()


func pilih_paket(i: int) -> void :
	if status != "pilih":
		return
	paket = clampi(i, 0, PAKET.size() - 1)
	_mulai_hitung()

func _mulai_hitung() -> void :
	for p in peserta():
		p.senjata_utama = ""
		p.senjata_kedua = ""
		p.ambil_senjata(PAKET[paket][1])
		p.ambil_senjata(PAKET[paket][0])
	if _S:
		var akhir: bool = skor[0] == TARGET - 1 and skor[1] == TARGET - 1
		var poin: bool = skor[0] == TARGET - 1 or skor[1] == TARGET - 1
		_S.main("SFX_UI_Mode_1v1_Round_LoneWolf_LastRound" if akhir else ("SFX_UI_Mode_1v1_Round_MatchPoint" if poin else "SFX_UI_Mode_1v1_Round_Base"), 0.0, "Efek", 0.0)
	_set_status("hitung", LAMA_HITUNG)

func _set_status(s: String, waktu: float) -> void :
	status = s
	sisa_waktu = waktu
	ronde_berubah.emit(s)

func _physics_process(delta: float) -> void :
	if status in ["siap", "selesai"]:
		return
	sisa_waktu -= delta
	match status:
		"pilih":
			if sisa_waktu <= 0.0:
				pilih_paket(randi() % PAKET.size())
		"hitung":
			if sisa_waktu <= 0.0:
				peta.tutup_markas(false)
				if _S:
					_S.main("SFX_UI_CS_NewRound", 0.0, "Efek", 0.0)
				_set_status("main", LAMA_RONDE)
		"main":
			_buru(delta)
			if _hidup(1) == 0:
				_akhir_ronde(0, "Lawan tereliminasi")
			elif _hidup(0) == 0:
				_akhir_ronde(1, "Timmu tereliminasi")
			elif sisa_waktu <= 0.0:
				var a: = _total_hp(0)
				var b: = _total_hp(1)
				if a == b:
					_akhir_ronde(-1, "Waktu habis - HP sama, ronde diulang")
				else:
					_akhir_ronde(0 if a > b else 1, "Waktu habis - HP %s lebih banyak" % ("timmu" if a > b else "lawan"))
		"hasil":
			if sisa_waktu <= 0.0:
				if skor[0] >= TARGET or skor[1] >= TARGET:
					_selesai()
				else:
					if pemenang_ronde == -1:
						ronde -= 1
						if peta_nama == "lone_wolf" and _giliran > 0:
							_giliran -= 1
					_ronde_baru()


func _buru(delta: float) -> void :
	_t_buru -= delta
	if _t_buru > 0.0:
		return
	_t_buru = 1.5
	for b in bots:
		if not is_instance_valid(b) or not b.hidup or b.status in ["serang", "berlindung"]:
			continue
		var target: PrajuritTPS = null
		var jarak: = INF
		for p in peserta():
			if p.tim != b.tim and p.hidup and b.global_position.distance_to(p.global_position) < jarak:
				jarak = b.global_position.distance_to(p.global_position)
				target = p
		if target:
			var tebak: = target.global_position + Vector3(randf_range(-3, 3), 0, randf_range(-3, 3))
			b._pos_terakhir = tebak
			b._t_hilang = 0.0
			b.status = "kejar"
			b._set_tujuan(NavigationServer3D.map_get_closest_point(get_world_3d().navigation_map, tebak))

func _akhir_ronde(menang: int, alasan: String) -> void :
	pemenang_ronde = menang
	alasan_ronde = alasan
	if menang >= 0:
		skor[menang] += 1
	if _S:
		if menang == 0:
			_S.main("SFX_UI_Mode_1v1_Round_Point_L", 0.0, "Efek", 0.0)
		elif menang == 1:
			_S.main("SFX_UI_Mode_1v1_Round_Point_R", 0.0, "Efek", 0.0)
	for p in peserta():
		if p.hidup:
			p.masuk_tembak = false
	_set_status("hasil", 4.0)

func _selesai() -> void :
	selesai = true
	_hentikan_tonton()
	var menang: bool = skor[0] > skor[1]
	peringkat = 0
	_set_status("selesai", 0.0)
	if _S:
		_S.main("SFX_UI_CS_Victory" if menang else "SFX_UI_Match_End_Screen_Defeat", 0.0, "Efek", 0.0)
		_S.musik("MUS_BGM_Winning" if menang else "MUS_BGM_Lose")
	get_tree().create_timer(4.0).timeout.connect( func(): pertandingan_selesai.emit(menang, 0))

func _mulai_tonton() -> void:
	if selesai or pemain == null or not is_instance_valid(pemain):
		return
	if _tonton == null:
		_tonton = Spectator.new()
		_tonton.name = "Tonton"
		add_child(_tonton)
	_tonton.mulai(self, pemain)

func _hentikan_tonton() -> void:
	if is_instance_valid(_tonton) and _tonton.has_method("berhenti"):
		_tonton.berhenti()

func _on_mati(pembunuh: Node, korban: PrajuritTPS) -> void :
	if korban == pemain:
		mati_count += 1
		if _hidup(pemain.tim) > 0:
			_mulai_tonton()
	elif pembunuh == pemain:
		kill += 1
		kill_pemain.emit(korban.nama_tampil, korban.kena_kepala, 1, not pemain._bersenjata())
		if _S:
			_S.main("SFX_UI_Headshot" if korban.kena_kepala else "SFX_UI_KillEnemy", 0.0, "Streak")
	var n1: = (pembunuh as PrajuritTPS).nama_tampil if pembunuh is PrajuritTPS else "?"
	_hud.feed.text = n1 + "  ➜  " + korban.nama_tampil


func teks_waktu() -> String:
	var s: = maxi(0, ceili(sisa_waktu))
	return "%02d:%02d" % [s / 60, s % 60]



func _buat_hud_dasar() -> void :
	var hud: = CanvasLayer.new()
	hud.layer = 5
	add_child(hud)
	var root: = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(root)
	for k in ["amunisi", "senjata", "feed"]:
		var l: = Label.new()
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(l)
		_hud[k] = l
	_hud.amunisi.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_hud.senjata.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_hud.senjata.position.y -= 30
	_hud.feed.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_hud.feed.position += Vector2(-260, 70)

	add_child(DuelHudSigma.new())
