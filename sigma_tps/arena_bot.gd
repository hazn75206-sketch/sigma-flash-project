extends Node3D


signal kill_pemain(korban: String, kepala: bool, beruntun: int, tangan: bool)

signal pertandingan_selesai(menang: bool, peringkat: int)

const Spectator = preload("res://sigma_tps/spectator_sigma.gd")



@export_enum("Male", "Female") var gender := "Male"
@export var outfit := ""
@export var pakaian := {}
@export var senjata_utama := "primary/SCAR"
@export var senjata_kedua := "secondary/USP45"
@export var jumlah_musuh := 5
@export var jumlah_teman := 1
@export var target_kill := 20
@export_range(0.0, 1.0) var akurasi_bot := 0.5
@export var waktu_bangkit := 4.0
@export_enum("kota_a", "kota_b") var kota := "kota_a"
@export var ukuran_area := 120.0


@export var terjun := false
@export var fight_out := false
@export var nama_bot := {}                 ## {"teman": [...], "musuh": [...]} dari layar pra-tanding (Fight Out)
var _fo: FightOut
var peta_mini := {}                      ## minimap peta kecil (Fight Out): {tex, pusat, lebar, v0, zoom}



@export var total_pemain := 50
@export var maks_bot_aktif := 7
var sisa_hidup := 1
var peringkat := 0
var selesai := false
var _tonton: Node
var _target_tonton: PrajuritTPS
var _virtual := []
var _t_virtual := 0.0
var _t_bala := 0.0
var _no_bot := 0

const PUSAT_KOTA := {"kota_a": Vector3(-1290, 0, 95), "kota_b": Vector3(-150, 0, 600)}
const NAMA_KOTA := {"kota_a": "Horn Town", "kota_b": "Range"}
var pusat_area := Vector3.ZERO

var peta                                ## PetaSigma (kota) atau PetaDuel (Fight Out: Bounce Park)
var nav: NavigationRegion3D
var pemain: PemainTPS
var kontrol: KontrolSentuh
var bots: Array[BotTPS] = []
var kill := 0
var mati_count := 0
var _siap := false
var _hud := {}
var fase := "darat"
var rute := []
var pesawat: Node3D
var zona: ZonaTPS
var _env: Environment
const PUSAT_PULAU := Vector3(-532, 0, 114)

func _ready() -> void:
	pusat_area = PUSAT_KOTA[kota]
	if fight_out:
		target_kill = 9999
		ukuran_area = 84.0
		pusat_area = Vector3.ZERO              # Fight Out di peta PvP asli (RiverTown / "Bounce Park")
	if terjun:
		target_kill = 9999
		maks_bot_aktif = clampi(jumlah_musuh, 3, 10)
		jumlah_teman = mini(jumlah_teman, 3)
	_buat_lingkungan()
	_buat_hud()
	if fight_out:
		peta_mini = {"tex": "res://sigma_duel/minimap_duel.png", "pusat": Vector2.ZERO, "lebar": 80.0, "v0": 0.5, "zoom": 46.0}
		peta = PetaDuel.new()
		peta.nama_peta = "bounce_park"
		peta.add_to_group("navmesh")
		add_child(peta)
	else:
		peta = PetaSigma.new()
		peta.kawasan = [kota]
		peta.add_to_group("navmesh")
		add_child(peta)
		for k in (PUSAT_KOTA.keys() if terjun else [kota]):
			peta.muat_sekitar(PUSAT_KOTA[k], ukuran_area * 0.7, true)
	_papan_limited()
	_info("Membangun navigasi BOT...")
	await get_tree().physics_frame
	await get_tree().physics_frame
	_bake_navigasi()



## Papan "LIMITED STUDIO" melayang di atas tengah peta (selalu menghadap pemain), tanda pembuat game.
func _papan_limited() -> void:
	var t := load("res://sigma_ui/bg/Splash_Limited.png") as Texture2D
	if t == null:
		return
	var sp := Sprite3D.new()
	sp.name = "PapanLimited"
	sp.texture = t
	sp.pixel_size = 0.009 if fight_out else 0.014
	sp.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	sp.shaded = false
	sp.double_sided = true
	sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sp)
	sp.global_position = pusat_area + Vector3(0, 16.0 if fight_out else 28.0, 0)

func _buat_lingkungan() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.3, 0.52, 0.85)
	sm.sky_horizon_color = Color(0.72, 0.8, 0.9)

	sm.ground_horizon_color = Color(0.62, 0.78, 0.88)
	sm.ground_bottom_color = Color(0.2, 0.45, 0.62)
	sky.sky_material = sm
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.65, 0.7)
	env.ambient_light_energy = 0.6
	env.fog_enabled = true
	env.fog_light_color = Color(0.72, 0.8, 0.9)
	env.fog_density = 0.001
	env.fog_sky_affect = 0.25
	_env = env
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 35, 0)
	sun.shadow_enabled = true
	CahayaSigma.terapkan(env, sun, "kota")
	sun.directional_shadow_max_distance = 40.0
	add_child(sun)

func _bake_navigasi() -> void:
	nav = _buat_nav(pusat_area, kota)
	var m := get_world_3d().navigation_map
	NavigationServer3D.map_set_cell_size(m, nav.navigation_mesh.cell_size)
	NavigationServer3D.map_set_cell_height(m, nav.navigation_mesh.cell_height)
	nav.bake_finished.connect(_mulai, CONNECT_ONE_SHOT)
	nav.bake_navigation_mesh(true)

var _nav_siap := {}


func _buat_nav(pusat: Vector3, nama: String) -> NavigationRegion3D:
	var r := NavigationRegion3D.new()
	var nm := NavigationMesh.new()
	nm.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	nm.geometry_source_geometry_mode = NavigationMesh.SOURCE_GEOMETRY_GROUPS_WITH_CHILDREN
	nm.geometry_source_group_name = "navmesh"
	nm.cell_size = 0.25
	nm.cell_height = 0.1
	nm.agent_height = 1.0 * PrajuritTPS.SKALA
	nm.agent_radius = 0.3
	nm.agent_max_climb = 0.5
	nm.agent_max_slope = 40.0
	var h := ukuran_area * 0.5
	nm.filter_baking_aabb = AABB(pusat + Vector3(-h, -15, -h), Vector3(ukuran_area, 50, ukuran_area))
	r.navigation_mesh = nm
	add_child(r)
	r.bake_finished.connect(func(): _nav_siap[nama] = true, CONNECT_ONE_SHOT)
	return r

func titik_spawn(jauh_dari: Vector3 = Vector3.INF, min_jarak := 25.0) -> Vector3:
	var m := get_world_3d().navigation_map
	var h := ukuran_area * 0.45
	var p := pusat_area
	for i in 40:
		var c := pusat_area + Vector3(randf_range(-h, h), 0, randf_range(-h, h))
		var n := NavigationServer3D.map_get_closest_point(m, c + Vector3(0, 30, 0))
		if n == Vector3.ZERO or n.distance_to(c) > 6.0:
			continue
		if zona and i < 30 and not zona.di_dalam(n):
			continue
		p = n
		if jauh_dari == Vector3.INF or p.distance_to(jauh_dari) >= min_jarak:
			break
	if p == pusat_area:

		var q := PhysicsRayQueryParameters3D.create(p + Vector3(0, 200, 0), p - Vector3(0, 50, 0))
		var hit := get_world_3d().direct_space_state.intersect_ray(q)
		if hit:
			p = hit.position
	return p + Vector3(0, 0.3, 0)



func _mulai() -> void:
	await _tunggu_navigasi()
	pemain = PemainTPS.new()
	pemain.gender = gender
	pemain.outfit = outfit
	pemain.pakaian = pakaian
	pemain.senjata_utama = ""
	pemain.senjata_kedua = ""
	pemain.tim = 0
	pemain.boleh_tumbang = true
	pemain.nama_tampil = str(SesiSigma.d.nama) if fight_out and str(SesiSigma.d.get("nama", "")) != "" else "Kamu"
	pemain.gloo = 0 if terjun else 5
	pemain.position = titik_spawn()
	add_child(pemain)
	peta.fokus = pemain
	kontrol = KontrolSentuh.new()
	add_child(kontrol)
	pemain.set_kontrol(kontrol)
	pemain.amunisi_berubah.connect(_on_amunisi)
	pemain.kena_target.connect(_on_kena)
	pemain.terluka.connect(func(_d, _dari): _kilat_merah(); _update_hp())
	pemain.mati.connect(_on_pemain_mati)
	pemain.tumbang_mulai.connect(_on_tumbang.bind(pemain))
	pemain.ditolong.connect(func(): _info("Kamu ditolong! Bangkit lagi"); get_tree().create_timer(1.5).timeout.connect(func(): if _hud.info.text.begins_with("Kamu ditolong"): _info("")))
	_on_amunisi(pemain.isi[0], pemain.kapasitas[0], pemain.nama_senjata())
	_info("")
	_update_hp()
	_update_skor()
	if terjun:
		_mulai_terjun()
		return
	_buat_bot(pemain.position)
	if fight_out:
		pemain.gloo = 0
		for b in bots:
			b.gloo = 0
		_fo = FightOut.new()
		_fo.arena = self
		add_child(_fo)
		_siap = true
		return
	KendaraanTPS.tebar(self, pemain.position, 2, 8.0, 30.0)
	KendaraanTPS.tebar(self, pusat_area, 4, 15.0, ukuran_area * 0.45)
	_siap = true
	_mulai_zona()

func _tunggu_navigasi() -> void:
	var m := get_world_3d().navigation_map
	for i in 30:
		await get_tree().physics_frame
		if NavigationServer3D.map_get_closest_point(m, pusat_area) != Vector3.ZERO:
			break

func _area() -> AABB:
	return AABB(pusat_area - Vector3(ukuran_area, 10, ukuran_area) * 0.45, Vector3(ukuran_area * 0.9, 20, ukuran_area * 0.9))


func _nama_acak() -> String:
	return ["Sigma", "Player", "Pro", "Viva", "Ace", "Neo"].pick_random() + str(randi_range(100, 9999))

func _buat_bot(dekat: Vector3) -> void:
	if terjun:
		_buat_peserta_br(dekat)
		return
	var nm: Array = nama_bot.get("musuh", [])
	var nt: Array = nama_bot.get("teman", [])
	for i in jumlah_musuh + jumlah_teman:
		var musuh := i < jumlah_musuh
		var k := i if musuh else i - jumlah_musuh
		var daftar: Array = nm if musuh else nt
		var info: Dictionary = daftar[k] if k < daftar.size() else {"nama": ("Musuh " if musuh else "Teman ") + str(i + 1)}
		_bot_baru(1 if musuh else 0, str(info.nama), dekat, info)


func _buat_peserta_br(dekat: Vector3) -> void:
	var regu := jumlah_teman + 1
	var musuh := total_pemain - regu
	for i in jumlah_teman:
		_bot_baru(0, "Teman " + str(i + 2), dekat)
	for i in musuh:
		var tim := 1 + i / regu
		if i < maks_bot_aktif:
			_bot_baru(tim, _nama_acak(), dekat)
		else:
			_virtual.append({"nama": _nama_acak(), "tim": tim})
	_hitung_hidup()

func _bot_baru(tim_bot: int, nama: String, dekat: Vector3, rupa := {}) -> BotTPS:
	var b := BotTPS.new()
	b.tim = tim_bot
	b.gender = str(rupa.get("gender", ["Male", "Female"].pick_random()))
	b.outfit = str(rupa.get("outfit", Array(SigmaKarakter.daftar_outfit(b.gender)).pick_random()))
	b.akurasi = akurasi_bot
	b.boleh_tumbang = true
	b.area_patroli = _area()
	if zona:
		_on_zona_bot(b)
	b.nama_tampil = nama
	if rupa.has("hero"):
		b.set_meta("hero", str(rupa.hero))
	b.position = titik_spawn(dekat, 35.0) if b.tim != 0 else _titik_dekat(dekat, 4.0, 9.0)
	if terjun and b.tim != 0:
		b.senjata_utama = BotTPS.SENJATA_BOT.pick_random()
	b.gloo = randi_range(1, 3) if not terjun else randi_range(0, 2)
	add_child(b)
	_label_nama(b)
	b.mati.connect(_on_bot_mati.bind(b))
	b.tumbang_mulai.connect(_on_tumbang.bind(b))
	bots.append(b)
	return b


func _titik_dekat(p: Vector3, r1: float, r2: float) -> Vector3:
	var m := get_world_3d().navigation_map
	for i in 12:
		var c := p + Vector3(randf_range(r1, r2), 0, 0).rotated(Vector3.UP, randf() * TAU)
		var n := NavigationServer3D.map_get_closest_point(m, c)
		if n != Vector3.ZERO and n.distance_to(c) < 3.0:
			return n + Vector3(0, 0.3, 0)
	return titik_spawn()



func _mulai_terjun() -> void:
	set_meta("zona_muncul", Time.get_unix_time_from_system() + 90.0)
	pemain.medkit = 0
	pemain._pasang_slot(2, false)
	var arah := Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU)
	var tengah := pusat_area.lerp(PUSAT_PULAU, 0.3)
	rute = [tengah - arah * 650.0, tengah + arah * 650.0]
	var t := TerjunTPS.new()
	t.pemain = pemain
	t.kontrol = kontrol
	t.dari = rute[0]
	t.ke = rute[1]
	t.fase_berubah.connect(_on_fase)
	t.mendarat.connect(_on_mendarat)
	add_child(t)
	pesawat = t.pesawat
	_siapkan_penerjun(t)
	var nt := NamaTempat.new()
	nt.arena = self
	add_child(nt)

	for k in PUSAT_KOTA:
		if k != kota:
			_buat_nav(PUSAT_KOTA[k], k).bake_navigation_mesh(true)

func _on_fase(f: String) -> void:
	fase = f

	_env.fog_density = 0.001 if f == "darat" else 0.00015

func _on_mendarat(pos: Vector3) -> void:
	var di_laut := pos.y < TerjunTPS.LAUT + 0.5
	var dekat := kota
	var jarak := INF
	for k in PUSAT_KOTA:
		var c: Vector3 = PUSAT_KOTA[k]
		var d := Vector2(pos.x, pos.z).distance_to(Vector2(c.x, c.z))
		if d < jarak:
			dekat = k
			jarak = d
	pusat_area = PUSAT_KOTA[dekat]
	while not _nav_siap.has(dekat):
		await get_tree().process_frame
	await _tunggu_navigasi()
	var dalam := jarak < ukuran_area * 0.6
	if di_laut:

		pos = titik_spawn()
		pemain.global_position = pos
		pemain.titik_aman = pos
		dalam = true
	_tebar_loot(pos)
	KendaraanTPS.tebar(self, pos, 3, 10.0, 60.0)
	KendaraanTPS.tebar(self, pusat_area, 5, 15.0, ukuran_area * 0.5)
	_atur_penerjun(pos)
	if not dalam:
		_info("Pertempuran di " + NAMA_KOTA[dekat])
		get_tree().create_timer(4.0).timeout.connect(func(): if _hud.info.text.begins_with("Pertempuran"): _info(""))
	_siap = true
	_mulai_zona()



var _penerjun := []
func _siapkan_penerjun(t: TerjunTPS) -> void:
	var regu := jumlah_teman + 1
	var musuh := total_pemain - regu
	var tim_bot: Array[BotTPS] = []
	for i in jumlah_teman:
		var b := _bot_baru(0, "Teman " + str(i + 2), pemain.position)
		var tb := _penerjun_baru(b)
		tb.ikut = pemain
		tb.geser = Vector3(randf_range(6.0, 12.0), 0, 0).rotated(Vector3.UP, randf() * TAU)
		tim_bot.append(b)
	t.fase_berubah.connect(func(f: String):
		if f == "terjun":
			for i in _penerjun.size():
				var tb2: TerjunBot = _penerjun[i]
				if is_instance_valid(tb2) and tb2.ikut != null:
					get_tree().create_timer(0.25 + i * 0.35).timeout.connect(func(): if is_instance_valid(tb2): tb2.keluar()))
	var kota_list := PUSAT_KOTA.keys()
	for i in musuh:
		var tim := 1 + i / regu
		if i >= maks_bot_aktif:
			_virtual.append({"nama": _nama_acak(), "tim": tim})
			continue
		var b := _bot_baru(tim, _nama_acak(), pemain.position)
		var tb := _penerjun_baru(b)
		tb.waktu_keluar = randf_range(TerjunTPS.LAMA_INTRO + 1.0, TerjunTPS.LAMA_INTRO + 14.0)
		var k: String = kota_list[i % kota_list.size()]
		tb.tujuan = PUSAT_KOTA[k] + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * ukuran_area * 0.35
		b.set_meta("tujuan", tb.tujuan)
	_hitung_hidup()

func _penerjun_baru(b: BotTPS) -> TerjunBot:
	var tb := TerjunBot.new()
	tb.bot = b
	tb.pesawat = pesawat
	tb.boleh_jalan = func(): return _siap
	tb.mendarat.connect(func(bb: BotTPS):
		bb.area_patroli = _area()

		if bb.tim == 0 and pemain and bb.global_position.distance_to(pemain.global_position) > 60.0:
			bb.global_position = _titik_dekat(pemain.global_position, 4.0, 9.0))
	add_child(tb)
	_penerjun.append(tb)
	return tb



func _atur_penerjun(pos: Vector3) -> void:
	for b in bots.duplicate():
		if not is_instance_valid(b) or not b.hidup:
			continue
		b.area_patroli = _area()
		if b.tim == 0:

			if not b.dikendalikan and b.global_position.distance_to(pos) > 60.0:
				b.global_position = _titik_dekat(pemain.global_position, 4.0, 9.0)
			continue
		var tuju: Vector3 = b.get_meta("tujuan", b.global_position)
		if Vector2(tuju.x, tuju.z).distance_to(Vector2(pos.x, pos.z)) > ukuran_area * 0.9:
			_virtual.append({"nama": b.nama_tampil, "tim": b.tim})
			bots.erase(b)
			b.queue_free()
	_hitung_hidup()


func _lantai_dekat(p: Vector3, r1: float, r2: float) -> Vector3:
	var ruang := get_world_3d().direct_space_state
	for i in 8:
		var c := p + Vector3(randf_range(r1, r2), 0, 0).rotated(Vector3.UP, randf() * TAU)
		var q := PhysicsRayQueryParameters3D.create(c + Vector3(0, 2.5, 0), c - Vector3(0, 12, 0))
		q.exclude = [pemain.get_rid()]
		var h := ruang.intersect_ray(q)
		if h and h.normal.y > 0.7:
			return h.position + Vector3(0, 0.3, 0)
	return p + Vector3(0, 0.3, 0)


func _tebar_loot(pos: Vector3) -> void:
	var acak: Array = BotTPS.SENJATA_BOT.duplicate()
	acak.shuffle()
	var dekat: Array = [acak.pop_back(), "secondary/USP45"]
	for i in dekat.size():
		_taruh_loot("senjata", dekat[i], _lantai_dekat(pos, 2.5, 5.0))
	_taruh_loot("medkit", "", _lantai_dekat(pos, 3.0, 7.0))
	_taruh_loot("gloo", "3", _lantai_dekat(pos, 3.0, 7.0))
	for i in 4:
		_taruh_loot("gloo", "2", titik_spawn())
	for i in 5:
		_taruh_loot("senjata", acak[i], titik_spawn())
	_taruh_loot("senjata", "secondary/USP45", titik_spawn())

	var dekat_melee: Array = PrajuritTPS.MELEE.keys()
	dekat_melee.shuffle()
	_taruh_loot("senjata", "melee/" + dekat_melee[0], _lantai_dekat(pos, 3.0, 6.0))
	for i in 2:
		_taruh_loot("senjata", "melee/" + dekat_melee[i + 1], titik_spawn())
	for i in 2:
		_taruh_loot("medkit", "", titik_spawn())
	_taruh_loot("ep", "", _lantai_dekat(pos, 3.0, 7.0))
	for i in 2:
		_taruh_loot("ep", "", titik_spawn())
	_taruh_loot("armor", "", _lantai_dekat(pos, 3.0, 7.0))
	_taruh_loot("helmet", "", titik_spawn())
	_taruh_loot("backpack", "", titik_spawn())
	_taruh_loot("attachment", "Scope_2", _lantai_dekat(pos, 3.0, 7.0))
	_taruh_loot("attachment", "Foregrip_1", titik_spawn())
	_taruh_loot("throwable", "Flash", _lantai_dekat(pos, 3.0, 7.0))
	_taruh_loot("throwable", "Grenade", titik_spawn())
	_taruh_loot("throwable", "Landmine", titik_spawn())
	get_tree().create_timer(45.0).timeout.connect(func():
		if is_instance_valid(self) and not selesai and terjun:
			_pasang_airdrop())

func _pasang_airdrop() -> void:
	var a := AirdropTPS.new()
	a.position = pusat_area + Vector3(randf_range(-25.0, 25.0), 0.0, randf_range(-25.0, 25.0))
	add_child(a)
	_info("Airdrop masuk!")

func _taruh_loot(jenis: String, isi: String, p: Vector3) -> void:
	var l := LootTPS.new()
	l.jenis = jenis
	l.isi = isi
	l.position = p - Vector3(0, 0.3, 0)
	l.diambil.connect(func(_o, teks: String):
		_info(teks + " diambil")
		get_tree().create_timer(1.5).timeout.connect(func(): if _hud.info.text.ends_with(" diambil"): _info("")))
	add_child(l)

func _label_nama(b: BotTPS) -> void:
	var l := Label3D.new()
	l.text = b.nama_tampil
	l.position.y = 1.12 * PrajuritTPS.SKALA
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.font_size = 32
	l.pixel_size = 0.004
	l.outline_size = 8
	l.modulate = Color(1, 0.35, 0.3) if b.tim != 0 else Color(0.4, 0.75, 1)
	l.no_depth_test = b.tim == 0
	b.add_child(l)



func _nama(n: Node) -> String:
	return (n as PrajuritTPS).nama_tampil if n is PrajuritTPS else "Zona"

func _on_bot_mati(pembunuh: Node, b: BotTPS) -> void:
	_feed(_nama(pembunuh) + "  ➜  " + b.nama_tampil)
	if pembunuh == pemain:
		kill += 1
		_update_skor()
		_suara_kill(b.kena_kepala)
		kill_pemain.emit(b.nama_tampil, b.kena_kepala, _streak, not pemain._bersenjata())
		if kill >= target_kill:
			_info("MENANG! %d kill" % kill)
	if _fo:
		_fo.on_mati(b, pembunuh)
		return
	if terjun:

		_hitung_hidup()
		_cek_akhir_tonton()
		get_tree().create_timer(8.0).timeout.connect(func():
			if is_instance_valid(b) and not b.hidup:
				bots.erase(b)
				b.queue_free())
		return
	get_tree().create_timer(waktu_bangkit).timeout.connect(func():
		if is_instance_valid(b) and is_instance_valid(pemain):
			b.musuh = null
			b.status = "patroli"
			b.bangkit(titik_spawn(pemain.global_position, 25.0)))



func _mulai_zona() -> void:
	if zona:
		return
	if has_meta("zona_muncul"):
		var tunggu := float(get_meta("zona_muncul")) - Time.get_unix_time_from_system()
		if tunggu > 0.0:
			await get_tree().create_timer(tunggu).timeout
		if zona or not is_inside_tree():
			return
	zona = ZonaTPS.new()
	zona.pusat_akhir = pusat_area
	zona.berubah.connect(_on_zona)
	add_child(zona)


func _on_zona(pesan: String) -> void:
	if pesan == "selesai":
		if terjun:

			while not _virtual.is_empty():
				_feed("Zona  ➜  " + _virtual.pop_back().nama)
			_hitung_hidup()
			_cek_akhir_tonton()
		return
	var c := zona.pusat_baru
	var r := zona.jari_baru
	var h := ukuran_area * 0.45
	var nav_kotak := AABB(pusat_area - Vector3(h, 10, h), Vector3(h * 2, 20, h * 2))
	var kotak := AABB(Vector3(c.x - r, pusat_area.y - 10, c.y - r), Vector3(r * 2, 20, r * 2)).intersection(nav_kotak)
	if kotak.size.x < 4.0 or kotak.size.z < 4.0:
		kotak = AABB(Vector3(c.x - 3, pusat_area.y - 10, c.y - 3), Vector3(6, 20, 6))
	for b in bots:
		if is_instance_valid(b):
			b.area_patroli = kotak
			if b.status == "patroli" and Vector2(b.global_position.x, b.global_position.z).distance_to(c) > r:
				b._set_tujuan(b._titik_acak())
	_area_zona = kotak

var _area_zona := AABB()

func _on_zona_bot(b: BotTPS) -> void:
	if _area_zona.size.x > 0.0:
		b.area_patroli = _area_zona

var _t_streak := -99.0
var _streak := 0


func _suara_kill(kepala: bool) -> void:
	var S: GDScript = PrajuritTPS._S
	if S == null:
		return
	var now := Time.get_ticks_msec() / 1000.0
	_streak = _streak + 1 if now - _t_streak < 6.0 else 1
	_t_streak = now
	var n: String = ["SFX_UI_KillEnemy", "SFX_UI_DoubleKill", "SFX_UI_TripleKill", "SFX_UI_QuataryKill", "SFX_UI_PentaKill"][mini(_streak, 5) - 1]
	S.main(n, 0.0, "Streak")
	if kepala:
		S.main("SFX_UI_Headshot", -2.0, "Streak")


func _on_tumbang(pelaku: Node, korban: PrajuritTPS) -> void:
	_feed(_nama(pelaku) + "  ✖  " + korban.nama_tampil + " (tumbang)")
	if korban == pemain:
		_info("Kamu tumbang! Merangkaklah ke teman, tunggu ditolong")
	elif pelaku == pemain:
		_info(korban.nama_tampil + " tumbang!")
		get_tree().create_timer(1.5).timeout.connect(func(): if _hud.info.text.ends_with("tumbang!"): _info(""))
	elif korban.tim == pemain.tim:
		_info(korban.nama_tampil + " tumbang! Tolong dia (tombol TOLONG)")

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

func _cek_akhir_tonton() -> void:
	if not terjun or selesai or pemain == null or not is_instance_valid(pemain) or pemain.hidup:
		return
	var bot_hidup := 0
	for b in bots:
		if is_instance_valid(b) and b.hidup:
			bot_hidup += 1
	if bot_hidup == 0:
		_akhiri(false)
		return
	if bot_hidup + _virtual.size() <= 1:
		_akhiri(false)

func _on_pemain_mati(pembunuh: Node) -> void:
	mati_count += 1
	_feed(_nama(pembunuh) + "  ➜  Kamu")
	_update_skor()
	if _fo:
		_info("Kamu tereliminasi. Tunggu ronde berikutnya")
		_fo.on_mati(pemain, pembunuh)
		return
	if terjun:

		_hitung_hidup()
		peringkat = sisa_hidup + 1
		_info("Kamu tereliminasi. Peringkat #%d — menonton sisa pemain" % peringkat)
		_mulai_tonton()
		_cek_akhir_tonton()
		return
	_mulai_tonton()
	var sisa := waktu_bangkit
	while sisa > 0.0:
		_info("Kamu tereliminasi. Muncul lagi dalam %d..." % ceili(sisa))
		await get_tree().create_timer(1.0).timeout
		sisa -= 1.0
	if selesai or not is_instance_valid(pemain):
		return
	_info("")
	_hentikan_tonton()
	pemain.bangkit(titik_spawn())
	_update_hp()



func _buat_hud() -> void:
	var hud := CanvasLayer.new()
	hud.layer = 5
	add_child(hud)
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(root)
	var merah := ColorRect.new()
	merah.set_anchors_preset(Control.PRESET_FULL_RECT)
	merah.color = Color(1, 0, 0, 0)
	merah.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(merah)
	_hud.merah = merah
	var ch := Control.new()
	ch.set_anchors_preset(Control.PRESET_CENTER)
	ch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(ch)
	for r in [Rect2(-12, -1, 8, 2), Rect2(4, -1, 8, 2), Rect2(-1, -12, 2, 8), Rect2(-1, 4, 2, 8), Rect2(-1, -1, 2, 2)]:
		var c := ColorRect.new()
		c.position = r.position
		c.size = r.size
		c.color = Color(1, 1, 1, 0.9)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ch.add_child(c)
	var hm := Label.new()
	hm.text = "✕"
	hm.add_theme_font_size_override("font_size", 26)
	hm.position = Vector2(-9, -19)
	hm.visible = false
	ch.add_child(hm)
	_hud.hitmarker = hm

	var hp := ProgressBar.new()
	hp.position = Vector2(14, 34)
	hp.size = Vector2(220, 18)
	hp.max_value = 100
	hp.show_percentage = false
	var isi := StyleBoxFlat.new()
	isi.bg_color = Color(0.3, 0.9, 0.4)
	hp.add_theme_stylebox_override("fill", isi)
	root.add_child(hp)
	_hud.hp = hp
	_hud.hp_isi = isi
	_hud.amunisi = _label(root, 30, Control.PRESET_CENTER_BOTTOM, Vector2(0, -24))
	_hud.senjata = _label(root, 16, Control.PRESET_CENTER_BOTTOM, Vector2(0, -62))
	_hud.skor = _label(root, 20, Control.PRESET_CENTER_TOP, Vector2(0, 12))
	_hud.info = _label(root, 26, Control.PRESET_CENTER, Vector2(0, -90))
	_hud.feed = _label(root, 15, Control.PRESET_TOP_RIGHT, Vector2(-14, 60))
	_hud.feed.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hud.feed.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_hud.fps = _label(root, 12, Control.PRESET_TOP_LEFT, Vector2(14, 10))
	_hud.feed_list = []

func _label(root: Control, ukuran: int, preset: int, geser: Vector2) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", ukuran)
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.75))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(l)
	l.set_anchors_and_offsets_preset(preset, Control.PRESET_MODE_MINSIZE)
	l.grow_horizontal = Control.GROW_DIRECTION_BOTH
	l.position += geser
	return l

func _info(t: String) -> void:
	_hud.info.text = t

func _feed(t: String) -> void:
	_hud.feed_list.append(t)
	if _hud.feed_list.size() > 4:
		_hud.feed_list.pop_front()
	_hud.feed.text = "\n".join(_hud.feed_list)

func _update_hp() -> void:
	if pemain:
		_hud.hp.max_value = pemain.hp_maks
		_hud.hp.value = pemain.hp
		var p := float(pemain.hp) / pemain.hp_maks
		_hud.hp_isi.bg_color = Color(1.0 - p, 0.3 + p * 0.6, 0.3)

func _update_skor() -> void:
	_hud.skor.text = "" if fight_out else "Kill %d / %d    Tumbang %d" % [kill, target_kill, mati_count]

func _kilat_merah() -> void:
	var r: ColorRect = _hud.merah
	r.color.a = 0.35
	create_tween().tween_property(r, "color:a", 0.0, 0.4)

func _on_amunisi(isi: int, kapasitas: int, nama: String) -> void:
	_hud.amunisi.text = "%d / %d" % [isi, kapasitas] if kapasitas > 0 else "—"
	_hud.amunisi.modulate = Color(1, 0.4, 0.4) if kapasitas > 0 and isi <= kapasitas / 4 else Color.WHITE
	_hud.senjata.text = nama

func _on_kena(tewas: bool) -> void:
	var hm: Label = _hud.hitmarker
	hm.visible = true
	hm.modulate = Color(1, 0.2, 0.2) if tewas else Color.WHITE
	get_tree().create_timer(0.12).timeout.connect(func(): hm.visible = false)

func _process(_d: float) -> void:
	if _hud.has("fps"):
		_hud.fps.text = "FPS %d" % Engine.get_frames_per_second()




func _hitung_hidup() -> void:
	var n := 1 if pemain and pemain.hidup else 0
	for b in bots:
		if is_instance_valid(b) and b.hidup:
			n += 1
	sisa_hidup = n + _virtual.size()
	if terjun and _siap and not selesai and pemain and pemain.hidup:
		var musuh := _virtual.size()
		for b in bots:
			if is_instance_valid(b) and b.hidup and b.tim != pemain.tim:
				musuh += 1
		if musuh == 0:
			peringkat = 1
			_akhiri(true)

func _akhiri(menang: bool) -> void:
	if selesai:
		return
	selesai = true
	_hentikan_tonton()
	_info("VIVA! Juara #1" if menang else "Kamu tereliminasi. Peringkat #%d" % peringkat)
	get_tree().create_timer(2.5).timeout.connect(func(): pertandingan_selesai.emit(menang, peringkat))

func _physics_process(delta: float) -> void:
	if not terjun or not _siap or selesai:
		return

	_t_virtual -= delta
	if _t_virtual <= 0.0:
		_t_virtual = randf_range(2.5, 5.0)
		var tahap: int = zona.tahap if zona else 0
		var jumlah := 0
		for v in _virtual:
			if randf() < 0.035 * (1.0 + tahap * 0.8):
				jumlah += 1
		var sisa_min := 1 if pemain == null or not pemain.hidup else 2
		for i in mini(jumlah, maxi(0, _virtual.size() - sisa_min)):
			var korban: Dictionary = _virtual.pop_at(randi() % _virtual.size())
			var pelaku := "Zona"
			if zona == null or not zona.menyusut or randf() < 0.7:
				var lain := _virtual.filter(func(v): return v.tim != korban.tim)
				if not lain.is_empty():
					pelaku = lain.pick_random().nama
			_feed(pelaku + "  ➜  " + korban.nama)
		if jumlah > 0:
			_hitung_hidup()
			_cek_akhir_tonton()

	_t_bala -= delta
	if _t_bala <= 0.0:
		_t_bala = randf_range(6.0, 12.0)
		var aktif := 0
		for b in bots:
			if is_instance_valid(b) and b.hidup and b.tim != 0:
				aktif += 1
		if aktif < maks_bot_aktif and not _virtual.is_empty():
			var v: Dictionary = _virtual.pop_back()
			_bot_baru(v.tim, v.nama, pemain.global_position)
