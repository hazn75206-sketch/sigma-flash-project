extends RefCounted
class_name PersiapanArena

const KAR: = "res://sigma_karakter/"
const SEN: = "res://sigma_senjata/"
const PET: = "res://sigma_peta/"
const SUARA: = "res://sigma_suara/"
const FX: = "res://sigma_tps/efek/asli/"
const MAP_LATIHAN: = "res://assets/maps/BombMap03.glb"

static var laporan: Dictionary = {}

const PUSAT_KOTA: = {"kota_a": Vector3(-1290, 0, 95), "kota_b": Vector3(-150, 0, 600)}
const SETENGAH: = 141.0
const RADIUS_MULAI: = 84.0

const RAK: = ["primary/SCAR", "primary/AK47", "primary/M4A1", "primary/UMP45", "primary/MP40",
	"primary/M1014", "primary/M1887", "primary/SVD", "primary/AWM", "secondary/USP45", "secondary/Eagle"]
const RAK_MELEE: = ["melee/Katana", "melee/Machete", "melee/Sickle", "melee/Pan", "melee/Baseballbat"]
const PAKET_DUEL: = [
	["primary/M1887", "secondary/Eagle"], ["primary/M1014", "secondary/USP45"],
	["primary/MP40", "secondary/G18"], ["primary/UMP45", "secondary/USP45"],
	["primary/AK47", "secondary/Eagle"], ["primary/AWM", "secondary/G18"],
]
const ANIM: = ["Locomotion", "Combat", "CrouchCrawl", "DeathHit", "Rescue"]
const SUARA_UMUM: = [
	"SFX_Weapon_Empty", "SFX_Tools_Grenade_PinPull", "Weapon_Grenade_Clip",
	"SFX_Action_Pickup_Weapon", "SFX_Action_Pickup_Medicine", "SFX_Generate_FoamGrenade",
	"SFX_Crack_Icewall", "SFX_Broken_FoamGrenade", "SFX_UI_GlooDisplay_Equip",
	"SFX_Role_Male_Run_Concrete_0", "SFX_Role_Male_Landing_Concrete", "SFX_Ingame_WaitingCountDown",
	"SFX_Weapon_Bullet_HitSolid_01", "SFX_Weapon_Bullet_WhizBy_01", "ImpactFlesh_Normal06",
	"ImpactHead_Normal", "Weapon_Dummy_Hit", "SFX_Fist_Boxer_Whoosh",
	"SFX_Action_Equip_Helmet", "SFX_AirSupply_Falling", "SFX_AirSupply_Landing",
	"SFX_Flash_Explode", "SFX_Flash_Tinnitus", "SFX_Grenade_Fire_02", "SFX_Armor_Broken",
]

static func manifest(path: String, props: Dictionary) -> Array:
	var out: Array = []
	_tambah_ui(out)
	_tambah_fx(out)
	_tambah_suara(out)
	_tambah_karakter(out, "Male", "", true, 1.6)
	_tambah_karakter(out, "Female", "", true, 1.6)
	var gender: String = str(props.get("gender", "Male"))
	var outfit: String = str(props.get("outfit", ""))
	_tambah_karakter(out, gender, outfit, false, 2.0)
	if path.ends_with("arena_latihan.tscn"):
		_manifest_latihan(out, gender, outfit)
	elif path.ends_with("arena_bot.tscn"):
		_manifest_pvp(out, props)
	elif path.ends_with("arena_duel.tscn"):
		_manifest_duel(out)
	elif path.ends_with("pulau_tunggu.tscn"):
		_manifest_tunggu(out, props)
	return out

static func manifest_lobi(gender: String, outfit: String, senjata: String, pakaian: Dictionary) -> Array:
	var out: Array = []
	var g: = gender if gender != "" else "Male"
	var dasar: = KAR + g.to_lower() + "/"
	_tambah_ui(out)
	_tambah_karakter(out, g, outfit, false, 2.0)
	_tambah(out, dasar + "animations/" + g + "_Anim_Social.glb", 1.6)
	_tambah(out, dasar + "animations/" + g + "_Anim_Emote.glb", 1.0)
	for b in pakaian:
		var o: = str(pakaian[b])
		if o != "" and o != "Base":
			_tambah(out, dasar + "outfits/" + g + "_Outfit_" + o + ".glb", 0.9)
	if senjata != "":
		_tambah(out, SEN + "held/" + senjata + ".glb", 1.2)
	_suara(out, "SG_BGM_Lobby_01")
	_suara(out, "SG_BGM_Lobby_02")
	return out

static func manifest_boot() -> Array:
	SesiSigma.muat()
	var out: Array = []
	for p in ["res://sigma_ui/font/roboto-condensed.bold-italic.ttf",
			"res://sigma_ui/font/GFF-Latin-Bold.ttf",
			"res://sigma_ui/memuat/latar_titik.gdshader",
			"res://sigma_ui/memuat/panel_miring.gdshader",
			"res://sigma_ui/atlas/SG_UI_Common_Loading.png",
			"res://sigma_ui/atlas/SG_UI_Common_assets.png",
			"res://sigma_ui/bg/SG_start_bg.jpg"]:
		_tambah(out, p, 0.6)
	for n in ["SFX_UI_Click_Common_Default", "SFX_UI_Click_Common_Tab", "SFX_UI_Click_Common_Close", "SFX_UI_Click_Lobby_Login"]:
		_suara(out, n)
	_tambah_fx(out)
	var d: Dictionary = SesiSigma.d
	var gender: = str(d.get("gender", "Male"))
	var outfit: = str(d.get("outfit", ""))
	for it in manifest_lobi(gender, outfit, "", SesiSigma.pakaian()):
		_tambah(out, str(it.path), float(it.bobot))
	_tambah_senjata(out, str(d.get("senjata_utama", "")), 1.2)
	_tambah_senjata(out, str(d.get("senjata_kedua", "")), 0.9)
	_tambah(out, PET + "paradise_dasar.glb", 3.0)
	_tambah(out, PET + "vegetasi/vegetasi.glb", 1.6)
	_chunk_awal(out, str(d.get("kota", "kota_a")), false)
	_tambah(out, "res://sigma_tps/terjun/pulau_tunggu.glb", 3.0)
	_tambah(out, "res://sigma_tps/terjun/pesawat.glb", 0.8)
	_tambah(out, SesiSigma.menu(), 3.0)
	_tambah(out, SesiSigma.lobi(), 3.0)
	for it in out:
		var p: String = str(it.path)
		if p.ends_with(".ogg") or p.contains("/efek/") or p.contains("VFX_") \
			or p.begins_with("res://sigma_karakter/") or p.begins_with("res://sigma_senjata/") \
			or p.begins_with("res://sigma_peta/") or p.ends_with("pesawat.glb") \
			or p.ends_with("pulau_tunggu.glb"):
			it.opsional = true
	return out

static func _tambah(out: Array, path: String, bobot: = 1.0) -> void:
	if path == "" or not ResourceLoader.exists(path):
		return
	for it in out:
		if str(it.path) == path:
			it.bobot = maxf(float(it.bobot), bobot)
			return
	out.append({"path": path, "bobot": bobot})

static func laporan_teks() -> String:
	var wajib: PackedStringArray = laporan.get("wajib_gagal", PackedStringArray())
	var opsional: PackedStringArray = laporan.get("opsional_dilewati", PackedStringArray())
	if wajib.is_empty() and opsional.is_empty():
		return "Semua resource siap"
	var hasil: = PackedStringArray()
	if not wajib.is_empty():
		hasil.append("Wajib gagal: " + _gabung(wajib))
	if not opsional.is_empty():
		hasil.append("Opsional dilewati: " + _gabung(opsional))
	return _gabung(hasil, " | ")

static func _gabung(daftar: PackedStringArray, pemisah: = ", ") -> String:
	var s: = ""
	for x in daftar:
		s += (pemisah if s != "" else "") + str(x)
	return s

static func _tambah_ui(out: Array) -> void:
	_tambah(out, "res://sigma_ui/bg/minimap.png", 0.8)
	_tambah(out, "res://sigma_ui/atlas/SG_UI_Pack_Hud.png", 0.6)
	_tambah(out, "res://sigma_ui/atlas/SG_UI_Common_Icon.png", 0.6)

static func _tambah_fx(out: Array) -> void:
	for n in ["VFX_Gunfire001", "VFX_Gunfire008_Clamp", "FX_TEX_Trail_MG_001_A", "FX_TEX_Square_MG_001"]:
		_tambah(out, FX + n + ".png", 0.7)

static func _tambah_suara(out: Array) -> void:
	for n in SUARA_UMUM:
		_suara(out, n)
	for n in SuaraSigma.SUARA_TEMBAK.values():
		_suara(out, str(n))
	for paket in PAKET_DUEL:
		for sen in paket:
			_suara(out, "SFX_Weapon_" + sen.get_file() + "_ChangeClip")
			_suara(out, "Weapon_" + sen.get_file() + "_Reload")

static func _suara(out: Array, n: String) -> void:
	if n == "":
		return
	_tambah(out, SUARA + n + ".ogg", 0.25)

static func _tambah_karakter(out: Array, gender: String, outfit: String, dengan_anim: bool, bobot: float) -> void:
	var d: = KAR + gender.to_lower() + "/"
	_tambah(out, d + gender + "_Character.glb", bobot)
	if outfit != "":
		_tambah(out, d + "outfits/" + gender + "_Outfit_" + outfit + ".glb", bobot)
	if dengan_anim:
		for lib in ANIM:
			_tambah(out, d + "animations/" + gender + "_Anim_" + lib + ".glb", 1.4)

static func _tambah_senjata(out: Array, path: String, bobot: = 0.8) -> void:
	if path == "":
		return
	_tambah(out, SEN + "held/" + path + ".glb", bobot)
	_tambah(out, SEN + "back/" + path.get_file() + "_Back.glb", bobot * 0.6)
	var pickup: String = LootTPS.path_pickup(path.get_file())
	if pickup != "":
		_tambah(out, pickup, bobot * 0.7)

static func _tambah_kendaraan(out: Array) -> void:
	for n in KendaraanTPS.JENIS:
		_tambah(out, KendaraanTPS.DIR + str(n) + ".glb", 0.9)

static func _manifest_pvp(out: Array, props: Dictionary) -> void:
	_tambah(out, PET + "paradise_dasar.glb", 3.0)
	_tambah(out, PET + "vegetasi/vegetasi.glb", 1.6)
	_chunk_awal(out, str(props.get("kota", "kota_a")), bool(props.get("terjun", false)))
	_tambah_senjata(out, str(props.get("senjata_utama", "")), 1.2)
	_tambah_senjata(out, str(props.get("senjata_kedua", "")), 1.0)
	for sen in BotTPS.SENJATA_BOT:
		_tambah_senjata(out, str(sen), 0.5)
	_tambah(out, "res://sigma_tps/gloo/Granat_Pegang.glb", 0.5)
	_tambah(out, "res://sigma_tps/gloo/Pratinjau.glb", 0.5)

static func _chunk_awal(out: Array, kota: String, terjun: bool) -> void:
	var f: = FileAccess.open(PET + "potongan/info.json", FileAccess.READ)
	if f == null:
		_tambah(out, PET + "kawasan/" + kota + ".glb", 3.0)
		return
	var d = JSON.parse_string(f.get_as_text())
	if not d is Dictionary:
		return
	var daftar: Array = PUSAT_KOTA.keys() if terjun else [kota]
	for n in d:
		var c: Vector2 = Vector2(float(d[n][0]), float(d[n][1]))
		for k in daftar:
			var p: Vector3 = PUSAT_KOTA.get(k, Vector3.ZERO)
			if maxf(0.0, c.distance_to(Vector2(p.x, p.z)) - SETENGAH) < RADIUS_MULAI:
				_tambah(out, PET + "potongan/" + str(n) + ".glb", 2.2)
				break

static func _manifest_latihan(out: Array, _gender: String, _outfit: String) -> void:
	_tambah(out, MAP_LATIHAN, 4.0)
	for i in 4:
		_tambah(out, "res://assets/maps/lm/BombMap03_LM%d.png" % i, 0.8)
	_tambah(out, "res://assets/maps/BombMap03_minimap.png", 0.8)
	for sen in RAK + RAK_MELEE:
		_tambah_senjata(out, sen, 0.7)
	for g in ["Male", "Female"]:
		for o in ["", "Lemon", "Tshirt"]:
			_tambah_karakter(out, g, o, false, 0.7)
		_tambah(out, KAR + g.to_lower() + "/animations/" + g + "_Anim_DeathHit.glb", 0.9)
	for m in ["A", "B"]:
		_tambah(out, "res://sigma_tps/latihan/asli/Shooting_Target_%s.obj" % m, 0.6)
	_tambah_kendaraan(out)
	_tambah(out, "res://sigma_tps/latihan/asli/Zeppelin_02_LOD01.obj", 0.8)
	_suara(out, "SFX_UI_Training_TargetDown")

static func _manifest_duel(out: Array) -> void:
	for p in ["res://sigma_duel/duel_tanah.glb", "res://sigma_duel/duel_peta.glb", "res://assets/maps/Lone wolf/map.glb"]:
		_tambah(out, p, 3.0)
	for paket in PAKET_DUEL:
		for sen in paket:
			_tambah_senjata(out, sen, 0.8)

static func _manifest_tunggu(out: Array, props: Dictionary) -> void:
	_tambah(out, "res://sigma_tps/terjun/pulau_tunggu.glb", 3.0)
	_tambah_senjata(out, str(props.get("senjata_utama", "")), 0.7)
	_tambah_senjata(out, str(props.get("senjata_kedua", "")), 0.7)

static func muat(daftar: Array, progres: Callable) -> bool:
	laporan = {"wajib_gagal": PackedStringArray(), "opsional_dilewati": PackedStringArray()}
	var total: = 0.0
	for it in daftar:
		total += float(it.bobot)
	if total <= 0.0:
		progres.call(1.0, "Selesai")
		return true
	var tree: = Engine.get_main_loop() as SceneTree
	if tree == null:
		return false
	var aktif: = {}
	var indeks: = 0
	var selesai: = 0.0
	var mulai: = Time.get_ticks_msec()
	while indeks < daftar.size() or not aktif.is_empty():
		while indeks < daftar.size():
			var it: Dictionary = daftar[indeks]
			var p: String = str(it.path)
			var opsional: = bool(it.get("opsional", false))
			var e: = ResourceLoader.load_threaded_request(p, "", true)
			if e == OK:
				aktif[p] = it
			elif opsional:
				(laporan.opsional_dilewati as PackedStringArray).append(p)
				total = maxf(0.0, total - float(it.bobot))
				push_warning("Resource opsional dilewati: " + p)
			else:
				(laporan.wajib_gagal as PackedStringArray).append(p)
				push_error("Gagal meminta resource: " + p)
				return false
			indeks += 1
		for p in aktif.keys():
			var it: Dictionary = aktif[p]
			var opsional: = bool(it.get("opsional", false))
			var persen: = []
			var st: = ResourceLoader.load_threaded_get_status(p, persen)
			if st == ResourceLoader.THREAD_LOAD_LOADED:
				var r: Resource = ResourceLoader.load_threaded_get(p)
				if r == null:
					if opsional:
						(laporan.opsional_dilewati as PackedStringArray).append(p)
						total = maxf(0.0, total - float(it.bobot))
						push_warning("Resource opsional kosong: " + p)
					else:
						(laporan.wajib_gagal as PackedStringArray).append(p)
						push_error("Resource kosong: " + p)
						return false
				else:
					if p.ends_with(".ogg"):
						SuaraSigma.stream(p.get_file().trim_suffix(".ogg"))
					selesai += float(it.bobot)
			elif st == ResourceLoader.THREAD_LOAD_FAILED or st == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
				if opsional:
					(laporan.opsional_dilewati as PackedStringArray).append(p)
					total = maxf(0.0, total - float(it.bobot))
					push_warning("Resource opsional gagal: " + p)
				else:
					(laporan.wajib_gagal as PackedStringArray).append(p)
					push_error("Gagal memuat resource: " + p)
					return false
			aktif.erase(p)
		progres.call(clampf(selesai / maxf(total, 0.001), 0.0, 1.0), "Memuat resource")
		if Time.get_ticks_msec() - mulai > 180000:
			push_error("Timeout preload resource arena")
			return false
		if aktif.is_empty() and indeks >= daftar.size():
			break
		await tree.process_frame
	progres.call(1.0, "Resource siap")
	return true

static func pemanasan(path: String, props: Dictionary) -> void:
	var tree: = Engine.get_main_loop() as SceneTree
	if tree == null:
		return
	var vp: = SubViewport.new()
	vp.size = Vector2i(64, 64)
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	tree.root.add_child(vp)
	var cam: = Camera3D.new()
	cam.current = true
	cam.position = Vector3(0.0, 0.0, 4.0)
	vp.add_child(cam)
	var lampu: = OmniLight3D.new()
	lampu.position = Vector3(0.0, 0.0, 1.0)
	lampu.light_energy = 2.0
	vp.add_child(lampu)
	var senjata: Array = []
	if path.ends_with("arena_latihan.tscn"):
		senjata = RAK + RAK_MELEE
	elif path.ends_with("arena_duel.tscn"):
		for paket in PAKET_DUEL:
			senjata.append_array(paket)
	elif path.ends_with("arena_bot.tscn") or path.ends_with("pulau_tunggu.tscn"):
		senjata.append(str(props.get("senjata_utama", "")))
		senjata.append(str(props.get("senjata_kedua", "")))
		senjata.append_array(BotTPS.SENJATA_BOT)
	var dipole: = 0
	for s in senjata:
		if str(s) == "" or dipole >= 8:
			continue
		var p: String = SEN + "held/" + str(s) + ".glb"
		if not ResourceLoader.exists(p):
			continue
		var ps: PackedScene = load(p) as PackedScene
		if ps == null:
			continue
		var n: Node3D = ps.instantiate() as Node3D
		if n == null:
			continue
		n.scale = Vector3.ONE * 0.35
		n.rotation.y = dipole * 0.4
		vp.add_child(n)
		dipole += 1
	for tex in ["VFX_Gunfire001", "FX_TEX_Trail_MG_001_A"]:
		var mi: = MeshInstance3D.new()
		var q: = QuadMesh.new()
		q.size = Vector2(0.4, 0.4)
		mi.mesh = q
		mi.material_override = PrajuritTPS._mat_fx(tex)
		mi.position = Vector3(float(dipole) * 0.3 - 0.6, 0.0, 0.0)
		vp.add_child(mi)
		dipole += 1
	await tree.process_frame
	await RenderingServer.frame_post_draw
	vp.queue_free()
