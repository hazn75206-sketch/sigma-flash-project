extends RefCounted
class_name SuaraSigma








const DIR: = "res://sigma_suara/"
const MAKS_3D: = 28

static var _cache: = {}
static var _musik: AudioStreamPlayer
static var _musik_nama: = ""
static var _aktif_3d: = 0
static var _terakhir: = {}



static func ada(n: String) -> bool:
	return n != "" and (_cache.has(n) or ResourceLoader.exists(DIR + n + ".ogg"))

static func stream(n: String, ulang: = false) -> AudioStream:
	var k: = n + ("@loop" if ulang else "")
	if _cache.has(k):
		return _cache[k]
	if not ResourceLoader.exists(DIR + n + ".ogg"):
		_cache[k] = null
		return null
	var s: AudioStream = load(DIR + n + ".ogg")
	if ulang and s is AudioStreamOggVorbis:
		s = s.duplicate()
		(s as AudioStreamOggVorbis).loop = true
	_cache[k] = s
	return s


static func acak(awalan: String, jumlah: int) -> String:
	return awalan + str(randi_range(1, jumlah))

static func bus(nama: String) -> String:
	if AudioServer.get_bus_index(nama) == -1:
		AudioServer.add_bus()
		var i: = AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, nama)
		AudioServer.set_bus_send(i, "Master")
	return nama


static func atur_volume(musik_v: float, efek_v: float, streak_v: float) -> void :
	for it in [["Musik", musik_v], ["Efek", efek_v], ["Streak", streak_v]]:
		var i: = AudioServer.get_bus_index(bus(it[0]))
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(float(it[1]) * 1.6, 0.0001)))
		AudioServer.set_bus_mute(i, float(it[1]) <= 0.0)

static func _akar() -> Node:
	var t: = Engine.get_main_loop() as SceneTree
	return t.root if t else null


static func _boleh(n: String, jeda: float) -> bool:
	var now: = Time.get_ticks_msec() / 1000.0
	if now - float(_terakhir.get(n, -99.0)) < jeda:
		return false
	_terakhir[n] = now
	return true



static func main(n: String, vol_db: = 0.0, nama_bus: = "Efek", jeda: = 0.03) -> AudioStreamPlayer:
	var s: = stream(n)
	var akar: = _akar()
	if s == null or akar == null or not _boleh(n, jeda):
		return null
	var p: = AudioStreamPlayer.new()
	p.stream = s
	p.volume_db = vol_db
	p.bus = bus(nama_bus)
	akar.add_child(p)
	p.play()
	p.finished.connect(p.queue_free)
	return p

static func main_3d(di, n: String, vol_db: = 0.0, jarak: = 45.0, jeda: = 0.02) -> AudioStreamPlayer3D:
	var s: = stream(n)
	var akar: = _akar()
	if s == null or akar == null or _aktif_3d >= MAKS_3D or not _boleh(n + str(di), jeda):
		return null
	var pos: Vector3 = di.global_position if di is Node3D else di
	var p: = AudioStreamPlayer3D.new()
	p.stream = s
	p.volume_db = vol_db
	p.max_distance = jarak
	p.unit_size = 6.0
	p.pitch_scale = randf_range(0.95, 1.05)
	p.bus = bus("Efek")
	akar.add_child(p)
	p.global_position = pos
	p.play()
	_aktif_3d += 1
	p.finished.connect( func():
		_aktif_3d -= 1
		p.queue_free())
	return p


static func loop(induk: Node, n: String, vol_db: = 0.0, jarak: = 300.0, dua_d: = false) -> Node:
	var s: = stream(n, true)
	if s == null or induk == null:
		return null
	var p: Node
	if induk is Node3D and not dua_d:
		var p3: = AudioStreamPlayer3D.new()
		p3.max_distance = jarak
		p3.unit_size = 20.0
		p3.stream = s
		p3.volume_db = vol_db
		p3.bus = bus("Efek")
		p = p3
	else:
		var p2: = AudioStreamPlayer.new()
		p2.stream = s
		p2.volume_db = vol_db
		p2.bus = bus("Efek")
		p = p2
	induk.add_child(p)
	p.play()
	return p

static func musik(n: String, vol_db: = -4.0) -> void :
	var akar: = _akar()
	if akar == null or n == _musik_nama:
		return
	_musik_nama = n
	if is_instance_valid(_musik):
		var lama: = _musik
		lama.create_tween().tween_property(lama, "volume_db", -40.0, 0.8).finished.connect(lama.queue_free)
		_musik = null
	var s: = stream(n, true)
	if s == null:
		return
	_musik = AudioStreamPlayer.new()
	_musik.stream = s
	_musik.bus = bus("Musik")
	_musik.volume_db = -40.0
	akar.add_child.call_deferred(_musik)
	_musik.ready.connect( func():
		_musik.play()
		_musik.create_tween().tween_property(_musik, "volume_db", vol_db, 1.0), CONNECT_ONE_SHOT)



const SUARA_TEMBAK: = {"SCAR": "SFX_Weapon_SCAR_Fire", "AK47": "SFX_Weapon_AKM_Fire", "M4A1": "Weapon_M4A1_Fire_04", 
	"UMP45": "Weapon_UMPG_Fire", "MP40": "Weapon_MP40_Fire", "M1014": "SFX_Weapon_M1014_Fire_new", "Groza": "Weapon_OC14Groza_Fire", 
	"GROZA": "Weapon_OC14Groza_Fire", "FAMAS": "Weapon_FAMAS_Fire", "USP45": "SFX_Weapon_USP_Fire", "AWM": "SFX_Weapon_AWM_Fire", 
	"Kar98k": "Weapon_Kar98k_Fire", "MP5": "Weapon_MP5_Fire", "AN94": "Weapon_AN94_Fire", "AUG": "AUG_Gun_Fire", 
	"M249": "Weapon_M249_Fire", "M60": "Weapon_M60_Fire", "P90": "Weapon_P90_Fire", "SKS": "Weapon_SKS_Fire", "SVD": "Weapon_SVD_Fire", 
	"VSS": "SFX_Weapon_VSS_Fire", "XM8": "Weapon_XM8_Fire", "UZI": "Weapon_UZI_Fire", "Vector": "Weapon_vector_Fire", 
	"M14": "SFX_Weapon_M14_Fire", "G18": "SFX_Weapon_G18_Fire", "EAGLE": "SFX_Weapon_EAGLE_Fire", "Eagle": "SFX_Weapon_EAGLE_Fire", 
	"Mac10": "SFX_Weapon_MAC10_Fire", "Thompson": "Tommy_Gun_Fire", "SPAS12": "Weapon_Spas12_Fire", "MAG7": "Weapon_MAG7_Fire_01", 
	"M1873": "Weapon_M1873_Fire", "M24": "Weapon_M24_Fire", "M21A5": "Weapon_M21A5_Fire", "M500": "Weapon_M500_Fire", 
	"FAL": "Weapon_PARAFAL_Fire", "M1917": "Weapon_M1917_Fire", "Kord": "Weapon_Kord_Fire", "BM94": "Weapon_BM94_Fire", 
	"M79": "Weapon_M79_Fire", "MGL140": "Weapon_MGL140_Fire", "AR15": "Weapon_AR15_Fire_01", "MINI": "Weapon_MINI14_Fire", 
	"TecGun": "Weapon_TEC_DC9_Fire_01", "Doggun": "SFX_Weapon_Doggun_Fire", "Sickle": "SFX_Weapon_Sickle_Fire"}
const ALIAS: = {"AK47": ["AK", "AKM"], "Groza": ["OC14Groza"], "GROZA": ["OC14Groza"], "Kar98k": ["98K", "Kar98k"], "AUG": ["Aug"], 
	"UMP45": ["UMP"], "USP45": ["USP"], "MINI": ["MINI14"], "TecGun": ["TEC_DC9"], "Eagle": ["EAGLE"]}
const SMG: = ["UMP45", "MP40", "MP5", "UZI", "P90", "Vector", "Thompson", "Mac10", "PP19"]
const SNIPER: = ["AWM", "M24", "Kar98k", "SVD", "VSS", "M21A5", "M1917"]
const SHOTGUN: = ["M1014", "SPAS12", "MAG7", "M1887", "BM94", "CG15", "M500"]

static func _jenis(nama: String, sekunder: bool) -> String:
	if sekunder:
		return "pistol"
	if nama in SNIPER:
		return "sniper"
	if nama in SHOTGUN:
		return "shotgun"
	if nama in SMG:
		return "smg"
	return "rifle"

static func suara_tembak(nama: String, sekunder: = false) -> String:
	if SUARA_TEMBAK.has(nama) and ada(SUARA_TEMBAK[nama]):
		return SUARA_TEMBAK[nama]
	match _jenis(nama, sekunder):
		"pistol": return acak("SFX_Handgun_Fire_0", 3)
		"sniper": return acak("SFX_Sniper_Fire_0", 3)
		"shotgun": return acak("SFX_Shotgun_Fire_0", 3)
		"smg": return acak("SFX_SMG_Shot_0", 3)
	return acak("SFX_Rifle_Fire_0", 3)


static func suara_reload(nama: String, sekunder: = false) -> Array:
	var calon: Array = [nama]
	calon.append_array(ALIAS.get(nama, []))
	for n in calon:
		if ada("Weapon_%s_Reload" % n):
			return [[0.15, "Weapon_%s_Reload" % n]]
		if ada("SFX_Weapon_%s_ChangeClip" % n):
			return [[0.15, "SFX_Weapon_%s_ChangeClip" % n]]
		for p in [["ClipOut", "ClipIn"], ["CLIPOUT", "CLIPIN"], ["MagOut", "MagIn"], ["Mag_out", "Mag_in"], ["Clipout", "Clipin"]]:
			var a: = "Weapon_%s_%s" % [n, p[0]]
			if not ada(a):
				a = "SFX_Weapon_%s_%s" % [n, p[0]]
			if ada(a):
				return [[0.2, a], [0.9, a.replace(p[0], p[1])]]
	if ada("%s_Gun_Clip_Out" % nama):
		return [[0.2, "%s_Gun_Clip_Out" % nama], [0.9, "%s_Gun_Clip_In" % nama]]
	match _jenis(nama, sekunder):
		"pistol": return [[0.15, "SFX_Weapon_USP_ChangeClip"]]
		"sniper": return [[0.15, "SFX_Weapon_AWM_ChangeClip"]]
		"shotgun": return [[0.15, "Weapon_M1014_Reload"]]
		"smg": return [[0.15, "SFX_Weapon_UMP_ChangeClip"]]
	return [[0.15, "SFX_Weapon_SCAR_ChangeClip"]]


static func suara_kokang(nama: String) -> String:
	for n in [nama] + ALIAS.get(nama, []):
		for c in ["SFX_Weapon_%s_Bolt" % n, "Weapon_%s_bolt" % n]:
			if ada(c):
				return c
	return ""
