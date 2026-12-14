extends CharacterBody3D
class_name PrajuritTPS





signal amunisi_berubah(isi: int, kapasitas: int, nama: String)
signal kena_target(mati: bool)

signal damage_diberikan(nilai: int, titik: Vector3, kepala: bool)
signal terluka(dmg: int, dari: Node)
signal mati(pembunuh: Node)
signal tumbang_mulai(pelaku: Node)
signal ditolong
signal obat_selesai
signal obat_batal

@export var tim := 0
@export var hp_maks := 200

@export var ep_maks := 200.0
var ep := 0.0
const EP_KE_HP := 4.0


const PENGALI_DMG := 2
@export var nama_tampil := ""

@export_enum("Male", "Female") var gender := "Male"
@export var outfit := ""
@export var pakaian := {}
@export var senjata_utama := "primary/SCAR"
@export var senjata_kedua := "secondary/USP45"
@export var senjata_jarak_dekat := ""
@export var kecepatan_jalan := 1.3
@export var kecepatan_lari := 2.8
@export var kecepatan_jongkok := 0.9
@export var kecepatan_tiarap := 0.45
@export var kekuatan_lompat := 3.3
@export var gravitasi := 9.8

@export var boleh_tumbang := false

const K := "res://sigma_karakter/"


const SKALA := 1.8

const PERCEPATAN := 70.0
const PENGEREMAN := 90.0
const LAJU_PUTAR := 22.0
const AMBANG_LARI := 0.45
const BLEND_MULAI := 0.06
const BLEND_GERAK := 0.12
const BLEND_BERHENTI := 0.1





const WAKTU_OBAT := 3.0
const PULIH_OBAT := 100
const DETIK_PULIH := 5.0
const LAJU_OBAT := 0.0

static var _S: GDScript = load("res://sigma_suara/suara_sigma.gd") if ResourceLoader.exists("res://sigma_suara/suara_sigma.gd") else null
const S := "res://sigma_senjata/"
const SNIPER := ["AWM", "M24", "Kar98k", "SVD", "VSS", "M21A5", "HealingSniper"]


const ANIM_FIST := {
	"Male": {"Stand_Idle": "Stand_Idle_Common_2", "Crouch_Idle": "Crouch_Idle_Common", "Crouch_F": "Male_Fist_Crouch_F", "Crouch_B": "Crouch_B_Common_2", "Crouch_L": "Crouch_L_Common_2", "Crouch_R": "Crouch_R_Common", "Crawl_Idle": "Crawl_Idle_Common_2", "Crawl_F": "Male_Fist_Crawl_F", "Jump_Up": "Jump_Up_Common", "Falling": "Male_Falling", "Jump_Land": "Jump_Land_Common_3", "JumpLanding": "JumpLanding_Common_3", "Walk_F": "Walk_F_Common", "Walk_B": "Walk_B_Common", "Walk_L": "Walk_L_Common", "Walk_R": "Walk_R_Common", "Run_F": "Male_Fist_Run_F", "Dash_Run_F": "Male_Fist_Dash_Run_F", "Crawl_To_Crouch": "Crawl_To_Crouch_Common", "Crawl_To_Stand": "Crawl_To_Stand_Common_3", "Crouch_To_Crawl": "Crouch_To_Crawl_Common", "Stand_To_Crawl": "Stand_To_Crawl_Common_3", "Run_To_Craw": "Run_To_Craw_Common_2"},
	"Female": {"Stand_Idle": "Stand_Idle_Common_2", "Crouch_Idle": "Crouch_Idle_Common_2", "Crouch_F": "Crouch_F_Common_3", "Crouch_B": "Crouch_B_Common", "Crouch_L": "Crouch_L_Common", "Crouch_R": "Crouch_R_Common", "Crawl_Idle": "Crawl_Idle_ZombieKnife", "Crawl_F": "Crawl_F_ZombieKnife", "Jump_Up": "Jump_Up_ZombieKnife", "Falling": "Female_FlyingLooping", "Jump_Land": "Jump_Land_ZombieKnife", "JumpLanding": "JumpLanding_Common", "Walk_F": "Walk_F_Common", "Walk_B": "Walk_B_Common", "Walk_L": "Walk_L_Common_2", "Walk_R": "Walk_R_Common_2", "Run_F": "Female_Run_F", "Dash_Run_F": "Female_Dash_Run_F", "Crawl_To_Crouch": "Crawl_To_Crouch_Common_3", "Crawl_To_Stand": "Crawl_To_Stand_Common", "Crouch_To_Crawl": "Crouch_To_Crawl_Common", "Stand_To_Crawl": "Stand_To_Crawl_Common", "Run_To_Craw": "Run_To_Craw_Common"},
}


const ANIM_MELEE := {
	"Katana": {
		"Male": {"Stand_Idle": "Stand_Idle_Common_3", "Crouch_Idle": "Crouch_Idle_Common_2", "Crawl_Idle": "Crawl_Idle_Common", "Crouch_F": "Male_Changuo_Crouch_F", "Crawl_F": "Male_Changuo_Crawl_F", "Run_F": "Run_F_Common_2", "Dash_Run_F": "Dash_Run_F_Katana", "Jump_Up": "Jump_Up_Common_3", "Falling": "Male_Falling", "Jump_Land": "Jump_Land_Common_2", "Fire": "Attack1_Sickle", "Attack2": "Attack2_Sickle", "Crouch_Fire": "Crouch_Attack1_Sickle", "Crouch_Attack2": "Crouch_Attack2_Sickle", "Change_Weapon": "Change_Weapon_Common_2", "Crouch_Change_Weapon": "Crouch_Change_Weapon_Common_2", "Crawl_Change_Weapon": "Crawl_Change_Weapon_Common"},
		"Female": {"Stand_Idle": "Stand_Idle_Common", "Crouch_Idle": "Crouch_Idle_Common_3", "Crawl_Idle": "Crawl_Idle_Common_2", "Crouch_F": "Crouch_F_Common", "Crawl_F": "Crawl_F_Common", "Run_F": "Run_F_Common_3", "Dash_Run_F": "Dash_Run_F_Katana", "Walk_F": "Walk_F_Common_3", "Jump_Up": "Jump_Up_Common_2", "Falling": "Falling_Common_2", "Jump_Land": "Jump_Land_Common", "Fire": "Attack1_Sickle", "Attack2": "Attack2_Sickle", "Crouch_Fire": "Crouch_Attack1_Sickle", "Crouch_Attack2": "Crouch_Attack2_Sickle", "Change_Weapon": "Change_Weapon_Common_2", "Crouch_Change_Weapon": "Crouch_Change_Weapon_Common", "Crawl_Change_Weapon": "Crawl_Change_Weapon_Common_2"},
	},
	"Machete": {
		"Male": {"Stand_Idle": "Stand_Idle_Common_3", "Crouch_Idle": "Crouch_Idle_Common_2", "Crawl_Idle": "Crawl_Idle_Common", "Crouch_F": "Male_Changuo_Crouch_F", "Crawl_F": "Male_Changuo_Crawl_F", "Run_F": "Run_F_Common_2", "Dash_Run_F": "Dash_Run_F_LightStick", "Jump_Up": "Jump_Up_Common_3", "Falling": "Male_Falling", "Jump_Land": "Jump_Land_Common_2", "Fire": "Attack1_Machete", "Attack2": "Attack2_Machete", "Crouch_Fire": "Crouch_Attack1_LightStick", "Crouch_Attack2": "Crouch_Attack2_LightStick", "Change_Weapon": "Change_Weapon_Common_2", "Crouch_Change_Weapon": "Crouch_Change_Weapon_Common_2", "Crawl_Change_Weapon": "Crawl_Change_Weapon_Common"},
		"Female": {"Stand_Idle": "Stand_Idle_Common", "Crouch_Idle": "Crouch_Idle_Common_3", "Crawl_Idle": "Crawl_Idle_Common_2", "Crouch_F": "Crouch_F_Common", "Crawl_F": "Crawl_F_Common", "Run_F": "Run_F_Common_3", "Dash_Run_F": "Dash_Run_F_Common_2", "Walk_F": "Walk_F_Common_3", "Jump_Up": "Jump_Up_Common_2", "Falling": "Falling_Common_2", "Jump_Land": "Jump_Land_Common", "Fire": "Attack1_Melee", "Attack2": "Attack2_Melee", "Crouch_Fire": "Crouch_Attack1_Common", "Crouch_Attack2": "Crouch_Attack2_Common_2", "Change_Weapon": "Change_Weapon_Common_2", "Crouch_Change_Weapon": "Crouch_Change_Weapon_Common", "Crawl_Change_Weapon": "Crawl_Change_Weapon_Common_2"},
	},
	"Sickle": {
		"Male": {"Stand_Idle": "Stand_Idle_Common_3", "Crouch_Idle": "Crouch_Idle_Common_2", "Crawl_Idle": "Crawl_Idle_Common", "Crouch_F": "Male_Changuo_Crouch_F", "Crawl_F": "Male_Changuo_Crawl_F", "Run_F": "Run_F_Common_2", "Dash_Run_F": "Dash_Run_F_Sickle", "Jump_Up": "Jump_Up_Common_3", "Falling": "Male_Falling", "Jump_Land": "Jump_Land_Common_2", "Fire": "Attack1_Sickle", "Attack2": "Attack2_Sickle", "Crouch_Fire": "Crouch_Attack1_Sickle", "Crouch_Attack2": "Crouch_Attack2_Sickle", "Change_Weapon": "Change_Weapon_Common_2", "Crouch_Change_Weapon": "Crouch_Change_Weapon_Common_2", "Crawl_Change_Weapon": "Crawl_Change_Weapon_Common"},
		"Female": {"Stand_Idle": "Stand_Idle_Common", "Crouch_Idle": "Crouch_Idle_Common_3", "Crawl_Idle": "Crawl_Idle_Common_2", "Crouch_F": "Crouch_F_Common", "Crawl_F": "Crawl_F_Common", "Run_F": "Run_F_Common_3", "Dash_Run_F": "Dash_Run_F_Sickle", "Walk_F": "Walk_F_Common_3", "Jump_Up": "Jump_Up_Common_2", "Falling": "Falling_Common_2", "Jump_Land": "Jump_Land_Common", "Fire": "Attack1_Sickle", "Attack2": "Attack2_Sickle", "Crouch_Fire": "Crouch_Attack1_Sickle", "Crouch_Attack2": "Crouch_Attack2_Sickle", "Change_Weapon": "Change_Weapon_Common_2", "Crouch_Change_Weapon": "Crouch_Change_Weapon_Common", "Crawl_Change_Weapon": "Crawl_Change_Weapon_Common_2"},
	},
	"Melee": {
		"Male": {"Stand_Idle": "Stand_Idle_Common_3", "Crouch_Idle": "Crouch_Idle_Common_2", "Crawl_Idle": "Crawl_Idle_Common", "Crouch_F": "Male_Changuo_Crouch_F", "Crawl_F": "Male_Changuo_Crawl_F", "Run_F": "Run_F_Common_2", "Dash_Run_F": "Dash_Run_F_LightStick", "Jump_Up": "Jump_Up_Common_3", "Falling": "Male_Falling", "Jump_Land": "Jump_Land_Common_2", "Fire": "Attack1_Melee", "Attack2": "Attack2_Melee", "Crouch_Fire": "Crouch_Attack1_Melee", "Crouch_Attack2": "Crouch_Attack2_Melee", "Change_Weapon": "Change_Weapon_Common_2", "Crouch_Change_Weapon": "Crouch_Change_Weapon_Common_2", "Crawl_Change_Weapon": "Crawl_Change_Weapon_Common"},
		"Female": {"Stand_Idle": "Stand_Idle_Common", "Crouch_Idle": "Crouch_Idle_Common_3", "Crawl_Idle": "Crawl_Idle_Common_2", "Crouch_F": "Crouch_F_Common", "Crawl_F": "Crawl_F_Melee", "Run_F": "Run_F_Common_3", "Dash_Run_F": "Dash_Run_F_Common_2", "Walk_F": "Walk_F_Common_3", "Jump_Up": "Jump_Up_Common_2", "Falling": "Falling_Common_2", "Jump_Land": "Jump_Land_Common", "Fire": "Attack1_Melee", "Attack2": "Attack2_Melee", "Crouch_Fire": "Crouch_Attack1_Common", "Crouch_Attack2": "Crouch_Attack2_Common_2", "Change_Weapon": "Change_Weapon_Common_2", "Crouch_Change_Weapon": "Crouch_Change_Weapon_Common", "Crawl_Change_Weapon": "Crawl_Change_Weapon_Common_2"},
	},
}

const MELEE := {
	"Katana": {"jeda": 0.55, "dmg": 48, "jarak": 2.0, "ctrl": "Katana", "suara": "Weapon_Katana_AttackHard", "kena": "Knife_Hit", "pasang": "SFX_Weapon_Blunt_Equip", "ikon": "SG_Icon_HUD_Katana"},
	"Machete": {"jeda": 0.48, "dmg": 42, "jarak": 1.7, "ctrl": "Machete", "suara": "SFX_Weapon_Kinfe_Whoosh", "kena": "Knife_Hit", "pasang": "SFX_Weapon_Blunt_Equip", "ikon": "SG_Icon_HUD_Machete"},
	"Sickle": {"jeda": 0.42, "dmg": 38, "jarak": 1.6, "ctrl": "Sickle", "suara": "SFX_Weapon_Sickle_Fire", "kena": "Knife_Hit", "pasang": "SFX_Weapon_Sickle_Bolt", "ikon": "SG_Icon_HUD_Sickle"},
	"Pan": {"jeda": 0.6, "dmg": 40, "jarak": 1.5, "ctrl": "Melee", "suara": "SFX_MeeleWeapon_Pan_Attack", "kena": "SFX_Weapon_Fist_Punch", "pasang": "SFX_Weapon_Blunt_Equip", "ikon": "SG_UI_btn_pan"},
	"Baseballbat": {"jeda": 0.6, "dmg": 42, "jarak": 1.8, "ctrl": "Melee", "suara": "Weapon_BaseballBat_Attack", "kena": "SFX_Weapon_Fist_Punch", "pasang": "Weapon_BaseballBat_Equip", "ikon": "SG_Icon_HUD_BASEBALLPOLE"},
}

const KECEPATAN_RELOAD := {"M1887": 1.0}
const SHOTGUN := ["M1014", "SPAS12", "MAG7", "M1887", "BM94", "CG15"]

const STAT_SHOTGUN := {
	"M1887": {"jeda": 0.62, "dmg": 17, "isi": 2, "jarak": 22.0, "peluru": 7, "sebar": 0.055},
	"MAG7": {"jeda": 0.5, "dmg": 10, "isi": 8, "jarak": 26.0, "peluru": 7, "sebar": 0.065},
	"SPAS12": {"jeda": 0.95, "dmg": 13, "isi": 5, "jarak": 25.0, "peluru": 7, "sebar": 0.06},
}

var model: Node3D
var ap: AnimationPlayer
var senjata_node: Node3D

var slot := 0
var jongkok := false
var tiarap := false
var _t_postur := 0.0
var bidik := false
var isi := [30, 12, 0]
var kapasitas := [30, 12, 0]
var cadangan := [-1, -1, -1]              ## peluru cadangan per slot (-1 = tak terbatas; Fight Out memakai cadangan terbatas)

var _anim := {}
var _jeda_tembak := 0.0
var _mode_tembak := 0.0
var _aksi := 0.0
var _reload := false
var _di_udara := false
var _mendarat := 0.0
var _efek_flash: Node3D

var hp := 200
var armor := 0.0
var armor_maks := 0.0
var helmet := 0.0
var helmet_maks := 0.0
var backpack := 0.0
var attachments := {}
var throwables := {}
var dmg_terakhir := 0
var hidup := true
var masuk_arah := Vector3.ZERO
var obat := 0.0
var _obat_awal := 0.0
var _pulih_sisa := 0.0
var _pulih_kumpul := 0.0
var _kotak_obat: Node3D
var masuk_tembak := false
var _col: CollisionShape3D
var titik_aman := Vector3.ZERO
var stat_tembak := 0
var stat_kena := 0
var kena_kepala := false

var cepat := false
var _pukulan := 0
var _t_langkah := 0.0
var _t_rintih := 0.0

var dikendalikan := false
var gloo := 0
var gloo_tak_terbatas := false
var gloo_skin := "Default"
var _jeda_gloo := 0.0
var mode_gloo := false
var _pratinjau_gloo: Node3D
var kendaraan: Node = null
var skill: SkillTPS
var tumbang := false
var menolong: PrajuritTPS = null
var _penolong: PrajuritTPS = null
var _darah := 0.0
var _pelaku_tumbang: Node
var _t_tolong := 0.0
const LAMA_TOLONG := 5.0



func _ready() -> void:
	add_to_group("prajurit")
	hp = hp_maks
	_col = CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.16 * SKALA
	cap.height = 0.95 * SKALA
	_col.shape = cap
	_col.position.y = 0.475 * SKALA
	add_child(_col)
	floor_snap_length = 0.3
	kecepatan_jalan *= SKALA
	kecepatan_lari *= SKALA
	kecepatan_jongkok *= SKALA
	kecepatan_tiarap *= SKALA
	kekuatan_lompat *= SKALA
	gravitasi *= SKALA

	model = load(K + gender.to_lower() + "/" + gender + "_Character.glb").instantiate()
	add_child(model)
	model.scale = Vector3.ONE * SKALA
	var pk := {}
	for b in ["Head", "Hair", "Top", "Bottom", "Shoe", "Accessory"]:
		pk[b] = pakaian.get(b, outfit if outfit != "" else "Base")
	SigmaKarakter.pakai_pakaian(model, gender, pk, true)
	ap = SigmaKarakter.anim_player(model)
	for lib in ["Locomotion", "Combat", "CrouchCrawl", "DeathHit", "Rescue"]:
		var pa: String = K + gender.to_lower() + "/animations/" + gender + "_Anim_" + lib + ".glb"
		if ResourceLoader.exists(pa):
			SigmaKarakter.muat_animasi(model, load(pa), lib)
	_daftar_anim()
	for n in _anim:
		if n.contains("Looping") or n.begins_with("NearDeath"):
			ap.get_animation(_anim[n]).loop_mode = Animation.LOOP_LINEAR
		if n.contains("Idle") or n.contains("Run_F") or n.begins_with("Walk_") or n.begins_with("Crouch_") or n.begins_with("Falling") or n.contains("Fist_Crouch_F"):

			if not n.contains("Reload") and not n.contains("Fire") and not n.contains("Change") and not n.contains("To_"):
				ap.get_animation(_anim[n]).loop_mode = Animation.LOOP_LINEAR

	_siapkan_lapisan()

	_efek_flash = _buat_flash()
	_pasang_slot(0, false)
	if SkillTPS.punya(outfit):
		skill = SkillTPS.new()
		skill.hero = outfit
		add_child(skill)
	_cek_musuh.call_deferred()


func _cek_musuh() -> void:
	if not is_inside_tree() or model == null:
		return
	var pu := get_tree().get_first_node_in_group("pemain_utama")
	var musuh: bool = pu != null and pu != self and pu.get("tim") != tim
	if musuh != bool(model.get_meta("ff_musuh", false)):
		SigmaKarakter.gaya_ff(model, musuh)


func _sfx(n: String, vol := 0.0, jarak := 45.0) -> void:
	if _S and n != "":
		_S.main_3d(self, n, vol + (3.0 if is_in_group("pemain_utama") else 0.0), jarak)

func _sfx_berurut(daftar: Array) -> void:
	for it in daftar:
		get_tree().create_timer(float(it[0])).timeout.connect(func():
			if is_instance_valid(self) and hidup and _reload:
				_sfx(it[1], -2.0, 25.0))

func _daftar_anim() -> void:
	for full in ap.get_animation_list():
		var pendek: String = full.get_slice("/", 1) if "/" in full else full
		if not _anim.has(pendek) or not "/" in full:
			_anim[pendek] = full


func muat_lib(lib: String) -> void:
	if ap.has_animation_library(lib):
		return
	var path := K + gender.to_lower() + "/animations/" + gender + "_Anim_" + lib + ".glb"
	if ResourceLoader.exists(path):
		SigmaKarakter.muat_animasi(model, load(path), lib)
		_daftar_anim()


func anim(nama: String) -> String:
	return _anim.get(nama, "")



func _path_slot(i: int) -> String:
	return [senjata_utama, senjata_kedua, senjata_jarak_dekat][i]

func nama_senjata() -> String:
	var p := _path_slot(slot)
	return "Tangan Kosong" if p == "" else p.get_file()

func _jenis() -> String:
	var p := _path_slot(slot)
	return "fist" if p == "" else p.get_slice("/", 0)


func _tangan() -> bool:
	if mode_gloo:
		return true
	var j := _jenis()
	return j == "fist" or j == "melee"

func _statistik() -> Dictionary:
	var n := nama_senjata()
	var hasil: Dictionary
	match _jenis():
		"melee":
			var m: Dictionary = MELEE.get(n, MELEE["Machete"])
			hasil = {"jeda": m.jeda, "dmg": m.dmg, "isi": 0, "jarak": m.jarak, "peluru": 1, "sebar": 0.0, "kena": m.kena}
		"fist":
			hasil = {"jeda": 0.42, "dmg": 15, "isi": 0, "jarak": 1.3, "peluru": 1, "sebar": 0.0}
		"secondary":
			if n == "UZI":
				hasil = {"jeda": 0.075, "dmg": 13, "isi": 25, "jarak": 40.0, "peluru": 1, "sebar": 0.03}
			elif n == "Eagle":
				hasil = {"jeda": 0.42, "dmg": 46, "isi": 7, "jarak": 70.0, "peluru": 1, "sebar": 0.008}
			else:
				hasil = {"jeda": 0.28, "dmg": 25, "isi": 12, "jarak": 60.0, "peluru": 1, "sebar": 0.01}
	if hasil.is_empty():
		if n in SNIPER:
			hasil = {"jeda": 1.1, "dmg": 90, "isi": 5, "jarak": 300.0, "peluru": 1, "sebar": 0.0}
		elif STAT_SHOTGUN.has(n):
			hasil = STAT_SHOTGUN[n].duplicate()
		elif n in SHOTGUN:
			hasil = {"jeda": 0.85, "dmg": 12, "isi": 6, "jarak": 25.0, "peluru": 7, "sebar": 0.06}
		else:
			hasil = {"jeda": 0.11, "dmg": 20, "isi": 30, "jarak": 120.0, "peluru": 1, "sebar": 0.012}
	if attachments.has("grip"):
		hasil["sebar"] = float(hasil.get("sebar", 0.0)) * 0.6
	if attachments.has("stock"):
		hasil["sebar"] = float(hasil.get("sebar", 0.0)) * 0.8
	if attachments.has("mag"):
		hasil["isi"] = int(hasil.get("isi", 0)) + 10
	return hasil

func ganti_senjata(ke := -1) -> void:
	if mode_gloo:
		gloo_mode(false)
		return
	if _reload:
		return
	var baru := (slot + 1) % 3 if ke < 0 else ke
	if baru == slot:
		return
	_pasang_slot(baru, true)


func ambil_senjata(path: String) -> void:
	var i := 1 if path.begins_with("secondary/") else (2 if path.begins_with("melee/") else 0)
	if i == 0:
		senjata_utama = path
	elif i == 1:
		senjata_kedua = path
	else:
		senjata_jarak_dekat = path
	isi[i] = 0
	_reload = false
	_pasang_slot(i, false)
	isi[i] = kapasitas[i]
	_main_aksi(_anim_ganti(), 0.45)
	amunisi_berubah.emit(isi[slot], kapasitas[slot], nama_senjata())

func ambil_armor(nilai: float) -> void:
	armor_maks = maxf(armor_maks, nilai)
	armor = minf(armor_maks, armor + nilai)
	if PrajuritTPS._S:
		PrajuritTPS._S.main("SFX_Action_Equip_Helmet", -3.0)

func ambil_helmet(nilai: float) -> void:
	helmet_maks = maxf(helmet_maks, nilai)
	helmet = minf(helmet_maks, helmet + nilai)
	if PrajuritTPS._S:
		PrajuritTPS._S.main("SFX_Action_Equip_Helmet", -3.0)

func ambil_backpack(nilai: float) -> void:
	backpack = maxf(backpack, nilai)
	if PrajuritTPS._S:
		PrajuritTPS._S.main("SFX_Action_Equip_Helmet", -3.0)

func pasang_attachment(nama: String) -> void:
	var k := nama.to_lower()
	if k.contains("scope"):
		attachments["scope"] = true
	elif k.contains("silencer") or k.contains("suppress") or k.contains("muzzle"):
		attachments["muzzle"] = true
	elif k.contains("foregrip") or k.contains("bipod") or k.contains("grip"):
		attachments["grip"] = true
	elif k.contains("stock"):
		attachments["stock"] = true
	elif k.contains("magazine") or k.contains("double") or k.contains("chain"):
		attachments["mag"] = true
	else:
		attachments[k] = true
	if PrajuritTPS._S:
		PrajuritTPS._S.main("SFX_Action_Equip_Helmet", -4.0)

func beri_throwable(nama: String, jumlah: int = 1) -> void:
	var k := nama.to_lower()
	throwables[k] = int(throwables.get(k, 0)) + maxi(1, jumlah)

func pakai_throwable(nama: String = "") -> bool:
	var k := nama.to_lower()
	if k == "":
		for key in throwables:
			if int(throwables[key]) > 0:
				k = str(key)
				break
	if k == "" or int(throwables.get(k, 0)) <= 0:
		return false
	throwables[k] = int(throwables[k]) - 1
	_main_aksi(_cari(["Fire_End_Grenade", "Fire_End_ThrowingKnife"]), 0.6)
	if k.contains("flash"):
		_pakai_flash(k)
	elif k.contains("landmine"):
		_pasang_ranjau()
	else:
		_lempar_ledakan(k)
	return true

func _pakai_flash(_k: String) -> void:
	if PrajuritTPS._S:
		PrajuritTPS._S.main_3d(self, "SFX_Flash_Explode", 4.0, 45.0)
		PrajuritTPS._S.main("SFX_Flash_Tinnitus", -2.0)
	var cahaya := OmniLight3D.new()
	cahaya.light_color = Color.WHITE
	cahaya.light_energy = 18.0
	cahaya.omni_range = 18.0
	add_child(cahaya)
	var tw := create_tween()
	tw.tween_property(cahaya, "light_energy", 0.0, 0.55)
	tw.tween_callback(cahaya.queue_free)

func _lempar_ledakan(k: String) -> void:
	var pos := global_position - global_basis.z * 8.0 + Vector3.UP * 0.6
	if PrajuritTPS._S:
		PrajuritTPS._S.main_3d(self, "SFX_Grenade_Fire_02", -2.0, 30.0)
	get_tree().create_timer(1.0).timeout.connect(func():
		if is_instance_valid(self):
			_ledakan_di(pos, 5.0, 25 if k.contains("water") else 80))

func _pasang_ranjau() -> void:
	var ranjau := Area3D.new()
	ranjau.add_to_group("ronde_sementara")
	ranjau.position = global_position
	ranjau.collision_layer = 0
	ranjau.collision_mask = 1
	var bentuk := SphereShape3D.new()
	bentuk.radius = 1.1
	var kol := CollisionShape3D.new()
	kol.shape = bentuk
	ranjau.add_child(kol)
	get_parent().add_child(ranjau)
	ranjau.body_entered.connect(func(b: Node3D):
		if b == self or not (b is PrajuritTPS) or (b as PrajuritTPS).tim == tim:
			return
		if is_instance_valid(ranjau):
			_ledakan_di(ranjau.global_position, 4.0, 100)
			ranjau.queue_free())

func _ledakan_di(pos: Vector3, jarak: float, dmg: int) -> void:
	if PrajuritTPS._S:
		PrajuritTPS._S.main_3d(pos, "Weapon_Grenade_Explode", 0.0, 60.0)
	for n in get_tree().get_nodes_in_group("prajurit"):
		if not (n is PrajuritTPS) or n == self:
			continue
		var p := n as PrajuritTPS
		if p.tim == tim or not p.hidup:
			continue
		if p.global_position.distance_to(pos) <= jarak:
			p.kena_ledakan(dmg, self)

func _pasang_slot(i: int, animasi: bool) -> void:
	if obat > 0.0:
		batal_obat()
	slot = i
	var p := _path_slot(slot)
	senjata_node = SigmaKarakter.pegang(model, load(S + "held/" + p + ".glb") if p != "" else null)
	if senjata_node and p == "melee/Katana":
		var sarung := senjata_node.find_child("Model (1)", true, false)
		if sarung:
			sarung.visible = false

	var back_path := S + "back/" + senjata_utama.get_file() + "_Back.glb"
	if slot != 0 and senjata_utama != "" and ResourceLoader.exists(back_path):
		SigmaKarakter.pegang(model, load(back_path), SigmaKarakter.SLOT_PUNGGUNG)
	else:
		SigmaKarakter.lepas_senjata(model, SigmaKarakter.SLOT_PUNGGUNG)
	# katana bersarung di punggung saat memegang senjata api (Fight Out)
	var sarung_path := S + "held/melee/Katana_Sheathed.glb"
	if senjata_jarak_dekat == "melee/Katana" and slot != 2 and ResourceLoader.exists(sarung_path):
		SigmaKarakter.pegang(model, load(sarung_path), SigmaKarakter.SLOT_PUNGGUNG_2)
	else:
		SigmaKarakter.lepas_senjata(model, SigmaKarakter.SLOT_PUNGGUNG_2)
	var st := _statistik()
	kapasitas[slot] = st.isi
	if isi[slot] > st.isi or isi[slot] == 0 and not animasi:
		isi[slot] = st.isi
	kamera_scope()
	if animasi and _S:
		var suara_ganti := ""
		if _bersenjata():
			suara_ganti = _S.suara_kokang(nama_senjata())
		elif MELEE.has(nama_senjata()) and _jenis() == "melee":
			suara_ganti = MELEE[nama_senjata()].pasang
		if suara_ganti != "":
			_sfx(suara_ganti, -4.0, 20.0)
	if animasi:
		_main_aksi(_anim_ganti(), 0.45)
	amunisi_berubah.emit(isi[slot], kapasitas[slot], nama_senjata())


func _anim_ganti() -> String:
	if _jenis() == "melee":
		return _fist("Crawl_Change_Weapon" if tiarap else ("Crouch_Change_Weapon" if jongkok else "Change_Weapon"))
	return _cari(["Crawl_Change_Weapon_Common"] if tiarap else (["Crouch_Change_Weapon_Common"] if jongkok else ["Change_Weapon_Common"]))

func kamera_scope() -> void:
	pass








var ap2: AnimationPlayer
var sk: Skeleton3D
var _lib_atas := AnimationLibrary.new()
var _tulang_atas := {}
var _atas_ikut := true
var _idx_spine := -1

func _siapkan_lapisan() -> void:
	sk = SigmaKarakter.skeleton(model)
	var akar := sk.find_bone("bone_Spine1")
	for i in sk.get_bone_count():
		var j := i
		while j != -1:
			if j == akar:
				_tulang_atas[sk.get_bone_name(i)] = true
				break
			j = sk.get_bone_parent(j)
	_idx_spine = akar
	ap2 = AnimationPlayer.new()
	ap2.name = "AnimAtas"
	model.add_child(ap2)
	ap2.root_node = ap2.get_path_to(ap.get_node(ap.root_node))
	ap2.add_animation_library("", _lib_atas)
	ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	ap2.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL


func _atas(nama: String) -> String:
	if nama == "":
		return ""
	var kunci := nama.replace("/", "__")
	if not _lib_atas.has_animation(kunci):
		var a: Animation = ap.get_animation(nama).duplicate()
		for t in range(a.get_track_count() - 1, -1, -1):
			var tulang := str(a.track_get_path(t)).get_slice(":", 1)
			if not _tulang_atas.has(tulang):
				a.remove_track(t)
		_lib_atas.add_animation(kunci, a)
	return kunci





func _atas_aditif(dasar: String, tambah: String) -> String:
	if dasar == "" or tambah == "":
		return _atas(dasar)
	var kunci := (dasar + "+" + tambah).replace("/", "__")
	if _lib_atas.has_animation(kunci):
		return kunci
	var ab: Animation = ap.get_animation(dasar)
	var aa: Animation = ap.get_animation(tambah)
	var out := Animation.new()
	out.length = aa.length
	out.loop_mode = Animation.LOOP_LINEAR
	var n := maxi(2, ceili(aa.length * 30.0) + 1)
	var panjang_dasar := maxf(ab.length, 0.001)
	var sudah := {}
	for t in aa.get_track_count():
		var tipe := aa.track_get_type(t)
		if tipe != Animation.TYPE_ROTATION_3D and tipe != Animation.TYPE_POSITION_3D:
			continue
		var path := aa.track_get_path(t)
		var tulang := str(path).get_slice(":", 1)
		var bi := sk.find_bone(tulang)
		if bi == -1 or not _tulang_atas.has(tulang):
			continue
		var tb := ab.find_track(path, tipe)
		var nt := out.add_track(tipe)
		out.track_set_path(nt, path)
		sudah[str(path) + str(tipe)] = true
		var rest := sk.get_bone_rest(bi)
		for k in n:
			var tm := minf(k / 30.0, aa.length)
			var td := fmod(tm, panjang_dasar)
			if tipe == Animation.TYPE_ROTATION_3D:
				var qb: Quaternion = ab.rotation_track_interpolate(tb, td) if tb != -1 else rest.basis.get_rotation_quaternion()
				var q0: Quaternion = aa.rotation_track_interpolate(t, 0.0)
				out.rotation_track_insert_key(nt, tm, (qb * (q0.inverse() * aa.rotation_track_interpolate(t, tm))).normalized())
			else:
				var pb: Vector3 = ab.position_track_interpolate(tb, td) if tb != -1 else rest.origin
				out.position_track_insert_key(nt, tm, pb + aa.position_track_interpolate(t, tm) - aa.position_track_interpolate(t, 0.0))

	for t in ab.get_track_count():
		var tipe := ab.track_get_type(t)
		var path := ab.track_get_path(t)
		if sudah.has(str(path) + str(tipe)) or not _tulang_atas.has(str(path).get_slice(":", 1)):
			continue
		if tipe == Animation.TYPE_ROTATION_3D:
			var nt := out.add_track(tipe)
			out.track_set_path(nt, path)
			for k in n:
				var tm := minf(k / 30.0, aa.length)
				out.rotation_track_insert_key(nt, tm, ab.rotation_track_interpolate(t, fmod(tm, panjang_dasar)))
	_lib_atas.add_animation(kunci, out)
	return kunci

func _cari(daftar: Array) -> String:
	for n in daftar:
		if _anim.has(n):
			return _anim[n]
	return ""


func _fist(state: String, cadangan: Array = []) -> String:
	var d: Dictionary = ANIM_FIST.get(gender, ANIM_FIST["Male"])
	if _jenis() == "melee":
		var m: Dictionary = MELEE.get(nama_senjata(), MELEE["Machete"])
		var tabel: Dictionary = ANIM_MELEE[m.ctrl].get(gender, ANIM_MELEE[m.ctrl]["Male"])
		var am := _cari([tabel.get(state, "")])
		if am != "":
			return am
	var a := _cari([d.get(state, "")] + cadangan)
	return a if a != "" else _cari([state + "_Common", state + "_Base"])

func _bersenjata() -> bool:
	return not _tangan()

func _anim_idle() -> String:
	if tiarap:
		return _cari(["Crawl_Idle_Common", "Crawl_Idle_Base"]) if _bersenjata() else _fist("Crawl_Idle")
	if jongkok:
		return _cari(["Crouch_Idle_Common", "Crouch_Idle_Base"]) if _bersenjata() else _fist("Crouch_Idle")
	match _jenis():
		"fist", "melee": return _fist("Stand_Idle", ["Fist_Idle", "Idle01"])
		"secondary": return _cari(["Handgun_Idle", "Rifle_Idle"])
	return _cari(["Shotgun_Idle" if nama_senjata() in SHOTGUN else "Rifle_Idle", "Rifle_Idle"])

func _anim_kaki(arah: String, lari: bool) -> String:
	if tiarap:

		if not _bersenjata():
			return _fist("Crawl_F", [gender + "_Fist_Crawl_F"])
		return _cari(["Crawl_F_Common", gender + "_M4A1_Crawl_F", "Crawl_F_AR", "Crawl_F_Base"])
	if jongkok:
		if not _bersenjata():
			return _fist("Crouch_" + arah, [gender + "_Fist_Crouch_F"])
		return _cari(["Crouch_" + arah + "_Common", "Crouch_" + arah + "_Base", "Crouch_F_Common"])
	if lari:
		if not _bersenjata():
			return _fist("Dash_Run_F" if cepat else "Run_F", [gender + "_Fist_Run_F"])

		var n := nama_senjata()
		if cepat:
			var khusus := "Dash_Run_F_SMG" if n in ["UMP45", "MP40", "MP5", "P90", "Thompson", "Mac10", "PP19", "UZI"] else ("Dash_Run_F_AWP" if n in SNIPER else ("Dash_Run_F_Vector_Diff" if n == "Vector" else ""))

			return _cari([khusus, "Dash_Run_F_Common", "Run_F_Common", gender + "_Fist_Run_F"])
		return _cari(["Run_F_Vector_Diff" if n == "Vector" else "", "Run_F_Common", gender + "_Fist_Run_F"])
	if not _bersenjata():
		return _fist("Walk_" + arah, ["Walk_F_Common"])
	if gender == "Female" and arah == "B":
		return _cari(["Walk_B_Common", "Walk_B_Base"])

	return _cari(["Walk_" + arah + "_Common", "Walk_" + arah + "_Base"])


func _anim_badan_atas(bergerak: bool, lari: bool) -> String:
	if tiarap:
		return ""
	if not _bersenjata():
		return ""
	if not is_on_floor():

		return _cari(["Shooting_Idle_Common"]) if bidik or _mode_tembak > 0.0 else _anim_idle()
	if bidik or _mode_tembak > 0.0:
		if jongkok:
			return _cari(["Crouch_Idle_Common"])
		if bergerak:


			return "+" + _cari(["Shooting_Idle_Common"]) + "|" + _cari(["Walk_F_Common", "Run_F_Common"])
		return _cari(["Shooting_Idle_Common"])
	if jongkok or not bergerak:
		return ""

	var n := nama_senjata()
	if lari and _jenis() == "primary" and not n in SHOTGUN and not n in SNIPER and n != "Vector":
		return ""

	return "+" + _anim_idle() + "|" + _cari(["Run_F_Common"] if lari else ["Walk_F_Common", "Run_F_Common"])

func _main(nama: String, blend := 0.15, speed := 1.0) -> void:
	if nama == "" or ap == null:
		return
	if ap.current_animation != nama:
		ap.play(nama, blend)
	ap.speed_scale = speed

func _main_atas(nama: String, blend := 0.15) -> void:
	if _aksi > 0.0:
		return
	if nama == "":
		_atas_ikut = true
		var k := _atas(ap.current_animation)
		if k != "" and ap2.current_animation != k:
			ap2.play(k, _blend_atas(k, blend))
		return
	_atas_ikut = false
	var k2 := _atas_aditif(nama.substr(1).get_slice("|", 0), nama.get_slice("|", 1)) if nama.begins_with("+") else _atas(nama)
	if ap2.current_animation != k2:
		ap2.play(k2, _blend_atas(k2, blend))


const BLEND_TURUN := 0.08
func _blend_atas(baru: String, blend: float) -> float:
	if "Shooting_Idle" in ap2.current_animation and not "Shooting_Idle" in baru and _aksi <= 0.0:
		return BLEND_TURUN
	return blend


func _main_aksi(nama: String, max_detik := 2.5, speed := 1.0) -> float:
	if nama == "":
		return 0.0
	_atas_ikut = false
	var k := _atas(nama)
	ap2.play(k, 0.08, speed)
	ap2.seek(0.0, true)
	_aksi = minf(ap2.get_animation(k).length / speed, max_detik)
	return _aksi

func _process(delta: float) -> void:
	if ap == null or ap2 == null:
		return
	ap.advance(delta)
	if _atas_ikut and _aksi <= 0.0:
		var k := _atas(ap.current_animation)
		if k != "":
			if ap2.current_animation != k:
				ap2.play(k, _blend_atas(k, 0.15))
			ap2.seek(ap.current_animation_position, false)
	elif _aksi <= 0.0 and "+" in ap2.current_animation and ap.current_animation_length > 0.0:

		var fase := ap.current_animation_position / ap.current_animation_length
		ap2.seek(fase * ap2.current_animation_length, false)
	ap2.advance(delta)

	if (bidik or _mode_tembak > 0.0) and _bersenjata() and _idx_spine >= 0 and not tiarap:
		var sudut := -_pitch_bidik() * 0.85
		var p := sk.get_bone_parent(_idx_spine)
		var gp := sk.get_bone_global_pose(_idx_spine)
		_ukur_laras(delta)
		var atas := (sk.global_basis.inverse() * Vector3.UP).normalized()
		gp.basis = Basis(atas, _koreksi_yaw) * Basis(Vector3.RIGHT, sudut) * gp.basis
		var lokal := sk.get_bone_global_pose(p).affine_inverse() * gp
		sk.set_bone_pose_rotation(_idx_spine, lokal.basis.get_rotation_quaternion())

		if is_instance_valid(senjata_node) and senjata_node.get_parent() is BoneAttachment3D:
			(senjata_node.get_parent() as BoneAttachment3D).on_skeleton_update()
		_koreksi_lepas = absf(_koreksi_yaw)
	elif _koreksi_yaw != 0.0:


		_koreksi_yaw = move_toward(_koreksi_yaw, 0.0, delta * maxf(_koreksi_lepas, 0.05) / BLEND_TURUN)
		if _idx_spine >= 0 and absf(_koreksi_yaw) > 0.001:
			var p2 := sk.get_bone_parent(_idx_spine)
			var gp2 := sk.get_bone_global_pose(_idx_spine)
			var atas2 := (sk.global_basis.inverse() * Vector3.UP).normalized()
			gp2.basis = Basis(atas2, _koreksi_yaw) * gp2.basis
			var lokal2 := sk.get_bone_global_pose(p2).affine_inverse() * gp2
			sk.set_bone_pose_rotation(_idx_spine, lokal2.basis.get_rotation_quaternion())




var _koreksi_yaw := 0.0
var _koreksi_lepas := 0.0
var _idx_tangan := -2
func _ukur_laras(delta: float) -> void:
	if not is_instance_valid(senjata_node) or _reload:
		return
	if _idx_tangan == -2:
		_idx_tangan = sk.find_bone(SigmaKarakter.SLOT_TANGAN)
	if _idx_tangan < 0:
		return

	var gp_tangan := sk.get_bone_global_pose(_idx_tangan)
	var sumbu: Vector3 = sk.global_basis * gp_tangan.basis * senjata_node.basis * Vector3.RIGHT
	var pangkal: Vector3 = sk.global_transform * gp_tangan.origin
	var mau: Vector3 = _titik_bidik_laras() - pangkal
	sumbu = sumbu.normalized()
	if absf(sumbu.y) > 0.6:
		return
	sumbu.y = 0.0
	mau.y = 0.0
	if sumbu.length_squared() < 1.0e-06 or mau.length_squared() < 0.0001:
		return
	var galat := clampf(sumbu.normalized().signed_angle_to(mau.normalized(), Vector3.UP), -0.9, 0.9)

	var maju := clampf(galat - _koreksi_yaw, -delta * 10.0, delta * 10.0)
	_koreksi_yaw = lerpf(_koreksi_yaw, _koreksi_yaw + maju, minf(1.0, delta * 12.0))



func _baca_input(_delta: float) -> void:
	pass

func _yaw_bidik() -> float:
	return rotation.y

func _pitch_bidik() -> float:
	return 0.0


func _sinar() -> Array:
	return [global_position + Vector3(0, 0.8 * SKALA, 0), global_basis.z]


func _titik_bidik_laras() -> Vector3:
	return global_position + Vector3(0, 0.8 * SKALA, 0) + global_basis.z * 30.0

func _lompat() -> void:
	if obat > 0.0:
		batal_obat()
	if is_on_floor() and not _reload and _t_postur <= 0.0:
		if tiarap:
			_ganti_postur(false, false)
			return
		if jongkok:
			jongkok = false
			return
		velocity.y = kekuatan_lompat
		_di_udara = true
		_sfx("SFX_Role_Jump", -4.0, 20.0)
		_main(_cari(["Jump_Up_Common"]) if _bersenjata() else _fist("Jump_Up"), 0.08)
		if _bersenjata() and _aksi <= 0.0:
			_main_atas(_anim_idle(), 0.05)

func _tag() -> String:
	return "Common" if _bersenjata() else "Base"

func _toggle_jongkok() -> void:
	if not is_on_floor() or _t_postur > 0.0:
		return
	_ganti_postur(not jongkok or tiarap, false)

func _toggle_tiarap() -> void:
	if not is_on_floor() or _t_postur > 0.0 or _reload:
		return
	_ganti_postur(false, not tiarap)


func _ganti_postur(ke_jongkok: bool, ke_tiarap: bool) -> void:
	var t := _tag()
	var nama := ""
	if ke_tiarap and not tiarap:
		nama = ("Crouch_To_Crawl_" if jongkok else "Stand_To_Crawl_") + t
	elif tiarap and not ke_tiarap:
		nama = ("Crawl_To_Crouch_" if ke_jongkok else "Crawl_To_Stand_") + t
	jongkok = ke_jongkok
	tiarap = ke_tiarap
	var cap := _col.shape as CapsuleShape3D
	cap.height = (0.42 if tiarap else (0.7 if jongkok else 0.95)) * SKALA
	_col.position.y = cap.height * 0.5
	var a := ""
	if nama != "":
		a = _cari([nama, nama.replace("_Common", "_Base")]) if _bersenjata() else _fist(nama.trim_suffix("_" + t))
	if a != "":
		_aksi = 0.0
		_atas_ikut = true
		ap.play(a, 0.1)
		_t_postur = ap.get_animation(a).length * 0.9



func _physics_process(delta: float) -> void:
	_mekar = maxf(0.0, _mekar - delta * 2.5)

	if ep > 0.0 and hidup and not tumbang and hp < hp_maks:
		_ep_sisa += minf(ep, EP_KE_HP * delta)
		ep = maxf(0.0, ep - EP_KE_HP * delta)
		if _ep_sisa >= 1.0:
			var n := int(_ep_sisa)
			_ep_sisa -= n
			hp = mini(hp_maks, hp + n)
	if _pulih_sisa > 0.0 and hidup and not tumbang:
		var n := minf(_pulih_sisa, PULIH_OBAT / DETIK_PULIH * delta)
		_pulih_sisa -= n
		_pulih_kumpul += n
		if _pulih_kumpul >= 1.0:
			hp = mini(hp_maks, hp + int(_pulih_kumpul))
			_pulih_kumpul = fmod(_pulih_kumpul, 1.0)
		if hp >= hp_maks:
			_pulih_sisa = 0.0
	if dikendalikan:
		return
	if not hidup:
		velocity.x = 0.0
		velocity.z = 0.0
		if not is_on_floor():
			velocity.y -= gravitasi * delta
		move_and_slide()
		return
	if tumbang:
		_proses_tumbang(delta)
		return
	if menolong:
		_proses_tolong(delta)
		return
	if is_on_floor():
		titik_aman = global_position
	elif global_position.y < titik_aman.y - 30.0:
		global_position = titik_aman + Vector3(0, 0.5, 0)
		velocity = Vector3.ZERO
	_baca_input(delta)
	if obat > 0.0:
		obat -= delta
		if obat <= 0.0:
			_selesai_obat()
	_jeda_tembak -= delta
	_mode_tembak -= delta
	_mendarat -= delta
	if _aksi > 0.0:
		_aksi -= delta
		if _aksi <= 0.0 and _reload:
			_reload = false
			if cadangan[slot] >= 0:
				var ambil := mini(kapasitas[slot] - isi[slot], cadangan[slot])
				isi[slot] += ambil
				cadangan[slot] -= ambil
			else:
				isi[slot] = kapasitas[slot]
			amunisi_berubah.emit(isi[slot], kapasitas[slot], nama_senjata())


	var arah := Vector3(masuk_arah.x, 0, masuk_arah.z)
	var kuat := minf(arah.length(), 1.0)


	if masuk_tembak and _bersenjata():
		_mode_tembak = maxf(_mode_tembak, 0.2)
	var menghadap_kamera := bidik or _mode_tembak > 0.0
	var lari := kuat > AMBANG_LARI and not menghadap_kamera and not jongkok and not tiarap
	var kec := kecepatan_tiarap if tiarap else (kecepatan_jongkok if jongkok else (kecepatan_lari if lari else kecepatan_jalan))
	if lari and cepat:
		kec *= 1.2
	if skill:
		kec *= skill.kali_cepat()
	_t_postur -= delta
	if _t_postur > 0.0:
		kec = 0.0
	if _reload:
		kec = minf(kec, kecepatan_jalan)
	if obat > 0.0:
		kec = minf(kec, kecepatan_jalan * LAJU_OBAT)
	var target_v := arah.normalized() * kec * minf(1.0, kuat * 2.0) if kuat > 0.1 else Vector3.ZERO


	var laju_ubah := PERCEPATAN if target_v.length_squared() > 0.01 else PENGEREMAN
	if not is_on_floor():
		laju_ubah *= 0.35
	velocity.x = move_toward(velocity.x, target_v.x, laju_ubah * delta)
	velocity.z = move_toward(velocity.z, target_v.z, laju_ubah * delta)
	if not is_on_floor():
		velocity.y -= gravitasi * delta
	move_and_slide()


	var yaw_tujuan := rotation.y
	if tiarap and kuat > 0.1:
		yaw_tujuan = atan2(arah.x, arah.z)
	elif menghadap_kamera:
		yaw_tujuan = _yaw_bidik()
	elif kuat > 0.1:
		yaw_tujuan = atan2(arah.x, arah.z)
	rotation.y = lerp_angle(rotation.y, yaw_tujuan, minf(1.0, delta * (24.0 if menghadap_kamera else LAJU_PUTAR)))


	if masuk_tembak:
		_coba_tembak()

	_animasi(kuat, arah, lari)

func _animasi(kuat: float, arah: Vector3, lari: bool) -> void:
	var bergerak := kuat > 0.1 and is_on_floor()
	if obat > 0.0:
		_animasi_obat(bergerak)
		return
	if not is_on_floor():
		if velocity.y < 0.0 and _mendarat <= 0.0:
			_main(_cari(["Falling_Common"]) if _bersenjata() else _fist("Falling", ["Falling_Common_2"]), 0.2)
		_main_atas(_anim_badan_atas(true, true))
		return
	if _di_udara:
		_di_udara = false
		_mendarat = 0.15
		_sfx("SFX_Role_Male_Landing_Concrete", -3.0, 20.0)
		_main(_cari(["Jump_Land_Common"]) if _bersenjata() else _fist("Jump_Land"), 0.05)
		if _bersenjata():
			_main_atas(_anim_idle())
		return
	if _mendarat > 0.0 or _t_postur > 0.0:
		return
	if bergerak:
		var lokal := arah.rotated(Vector3.UP, -rotation.y)
		var d := "F"
		if bidik or _mode_tembak > 0.0 or jongkok:
			if absf(lokal.x) > absf(lokal.z) * 1.2:
				d = "L" if lokal.x > 0.0 else "R"
			else:
				d = "F" if lokal.z > -0.05 else "B"

		if d != _arah_kaki and _arah_kaki != "" and (bidik or _mode_tembak > 0.0 or jongkok):
			var lama := _arah_kaki
			var kuat_lama := absf(lokal.x) if lama in ["L", "R"] else absf(lokal.z)
			var kuat_baru := absf(lokal.x) if d in ["L", "R"] else absf(lokal.z)
			if kuat_baru < kuat_lama * 1.35 and ((lama == "L") == (lokal.x > 0.0) or not lama in ["L", "R"]) and ((lama == "F") == (lokal.z > -0.05) or not lama in ["F", "B"]):
				d = lama
		_arah_kaki = d
		var kec := Vector2(velocity.x, velocity.z).length()
		_langkah(kec, lari)
		var klip := _anim_kaki(d, lari)

		var alami := _kec_alami(klip)
		var acuan := alami if alami > 0.0 else (kecepatan_tiarap if tiarap else (kecepatan_jongkok if jongkok else (kecepatan_lari if lari else kecepatan_jalan)))

		var dari_diam := not ap.current_animation.contains("Run") and not ap.current_animation.contains("Walk") and not ap.current_animation.contains("Crouch_") and not ap.current_animation.contains("Crawl_")

		_main(klip, BLEND_MULAI if dari_diam else BLEND_GERAK, clampf(kec / maxf(acuan, 0.1), 0.85, 1.75))
	else:
		_main(_anim_idle(), BLEND_BERHENTI)
	_main_atas(_anim_badan_atas(bergerak, lari))

var _arah_kaki := ""

const KEC_ALAMI := [["Fist_Dash_Run", 4.83], ["Dash_Run_F", 4.16], ["Fist_Run_F", 4.37], ["Run_F", 3.4],
	["Walk_F_Base", 1.59], ["Walk_B_Base", 1.51], ["Walk_L_Base", 1.43], ["Walk_R_Base", 1.56],
	["Walk_F", 2.77], ["Walk_B", 1.93], ["Walk_L", 1.6], ["Walk_R", 1.92],
	["Crouch_", 2.05], ["Crawl_", 0.95]]
func _kec_alami(klip: String) -> float:
	for k in KEC_ALAMI:
		if (k[0] as String) in klip:
			return float(k[1]) * SKALA / 1.8
	return 0.0


func _langkah(kec: float, lari: bool) -> void:
	if _S == null or kec < 0.3:
		return
	_t_langkah -= get_physics_process_delta_time()
	if _t_langkah > 0.0:
		return
	_t_langkah = 0.75 if tiarap else (0.5 if jongkok else (0.3 if lari else 0.42))
	var vol := -16.0 if tiarap else (-13.0 if jongkok else (-5.0 if lari else -9.0))
	_sfx(_S.acak("SFX_Role_Male_Run_Concrete_0", 4), vol, 22.0)



func _coba_tembak() -> void:
	if obat > 0.0:
		batal_obat()
	if _jeda_tembak > 0.0 or _reload:
		return
	if _bersenjata() and not (_jenis() in ["melee", "fist"]) and not bidik and _mode_tembak <= 0.0 and not tiarap:


		_mode_tembak = 0.2
		_jeda_tembak = 0.1
		return
	var st := _statistik()
	_jeda_tembak = st.jeda
	_mode_tembak = 0.2
	_mekar = minf(_mekar + 0.35, 1.5)
	if _jenis() == "melee":
		if tiarap:
			return

		_pukulan = (_pukulan + 1) % 2
		var kk := ("Crouch_Fire" if _pukulan == 0 else "Crouch_Attack2") if jongkok else ("Fire" if _pukulan == 0 else "Attack2")
		_main_aksi(_fist(kk), st.jeda + 0.15)
		var m: Dictionary = MELEE.get(nama_senjata(), MELEE["Machete"])
		_sfx(m.suara, -3.0, 18.0)
		get_tree().create_timer(0.16).timeout.connect(func():
			if is_instance_valid(self) and hidup:
				_tembak_sinar(st, true))
		return
	if _jenis() == "fist":
		if tiarap:
			return

		_pukulan = (_pukulan + 1) % 2
		var ke := str(_pukulan + 1)
		_main_aksi(_cari(["Crouch_Attack" + ke + "_Common", "Crouch_Attack1_Common"] if jongkok else ["Attack" + ke + "_Common", "Attack1_Common"]), 0.5)
		_sfx("SFX_Fist_Boxer_Whoosh", -4.0, 15.0)
		get_tree().create_timer(0.13).timeout.connect(func():
			if is_instance_valid(self) and hidup:
				_tembak_sinar(st, true))
		return
	if isi[slot] <= 0:
		_sfx("SFX_Weapon_Empty", -4.0, 10.0)
		_mulai_reload()
		return
	isi[slot] -= 1
	stat_tembak += 1
	amunisi_berubah.emit(isi[slot], kapasitas[slot], nama_senjata())
	var f := _cari(["Crawl_Fire_AWP", "Crawl_Fire_Common"] if tiarap and nama_senjata() in SNIPER else (["Crawl_Fire_Common"] if tiarap else (["Crouch_Fire_Common"] if jongkok else (["Fire_AWP", "Fire_Common"] if nama_senjata() in SNIPER else ["Fire_Common"]))))
	_main_aksi(f, minf(st.jeda, 0.35))
	_tampil_flash()
	if _S:
		var n := nama_senjata()
		_sfx(_S.suara_tembak(n, _jenis() == "secondary"), 0.0, 120.0)
		if n in SNIPER or n in ["M1887", "M500", "MAG7", "M1873"]:
			var kk: String = _S.suara_kokang(n) if n != "M1887" else "SFX_Weapon_M1014_Bolt"
			if kk != "":
				get_tree().create_timer(0.45).timeout.connect(func(): if is_instance_valid(self): _sfx(kk, -4.0, 20.0))
	for i in st.peluru:
		_tembak_sinar(st, false)
	var kam = get("kamera")
	if kam is KameraTPS:
		var nm := nama_senjata()

		if nm in SNIPER:
			var kokang := 1.2 if not nm in ["SVD", "VSS", "M21A5"] else 0.0
			(kam as KameraTPS).hentak(2.4, 0.6, Vector2(-0.06, -0.035), 18.0, kokang)
		elif nm in SHOTGUN:
			(kam as KameraTPS).hentak(2.0, 0.6, Vector2(0, 0.025), 9.0)
		elif _jenis() == "secondary":
			(kam as KameraTPS).hentak(1.1, 0.35, Vector2(0, 0.018), 9.0)
		elif nm in ["UMP45", "MP40", "MP5", "P90", "Mac10", "Thompson", "Vector", "PP19"]:
			(kam as KameraTPS).hentak(0.45, 0.2, Vector2(0, 0.01), 7.0)
		else:
			(kam as KameraTPS).hentak(0.7, 0.25, Vector2(0, 0.013), 6.0)
	if isi[slot] <= 0:

		var sl := slot
		get_tree().create_timer(maxf(st.jeda, 0.45)).timeout.connect(func():
			if is_instance_valid(self) and hidup and slot == sl and isi[slot] <= 0:
				_mulai_reload())




var _mekar := 0.0
var _ep_sisa := 0.0
func sebar_sekarang() -> float:
	var st := _statistik()
	if float(st.sebar) <= 0.0:
		return 0.0
	var k := 1.0 + _mekar
	if not is_on_floor():
		k += 1.5
	elif Vector2(velocity.x, velocity.z).length() > 0.5:
		k += 0.6
	if jongkok or tiarap:
		k *= 0.8
	return float(st.sebar) * k * (0.4 if bidik else 1.0) * _faktor_sebar()

var t_tembak := -100.0

func _tembak_sinar(st: Dictionary, jarak_dekat: bool) -> void:
	t_tembak = Time.get_ticks_msec() * 0.001
	var ray := _sinar()
	var dari: Vector3 = ray[0]
	var arah: Vector3 = ray[1]
	if st.sebar > 0.0:
		var s: float = sebar_sekarang()
		arah = (arah + Vector3(randf_range(-s, s), randf_range(-s, s), randf_range(-s, s))).normalized()
	if jarak_dekat:
		dari = global_position + Vector3(0, 0.6 * SKALA, 0)
		arah = global_basis.z
	var q := PhysicsRayQueryParameters3D.create(dari, dari + arah * float(st.jarak))
	q.exclude = [get_rid()] + (skill.rid_kecuali() if skill else [])
	var hasil := get_world_3d().direct_space_state.intersect_ray(q)
	var ujung: Vector3 = dari + arah * float(st.jarak)
	if hasil:
		ujung = hasil.position
		var c: Object = hasil.collider
		var kena_badan := false
		if c and c.has_method("kena_tembak") and not (c is PrajuritTPS and (c as PrajuritTPS).tim == tim):
			stat_kena += 1
			var tewas: bool = c.kena_tembak(int(st.dmg), ujung, self)
			var nd = c.get("dmg_terakhir")
			if nd != null and int(nd) > 0:
				damage_diberikan.emit(int(nd), ujung, bool(c.get("kena_kepala")))
			if skill:
				skill.saat_mengenai(c)
			kena_target.emit(tewas)
			kena_badan = c is PrajuritTPS
			if _S:
				if jarak_dekat:
					_S.main_3d(ujung, str(st.get("kena", "SFX_Weapon_Fist_Punch")), 0.0, 20.0)
				elif kena_badan:
					_S.main_3d(ujung, "ImpactHead_Normal" if (c as PrajuritTPS).kena_kepala else "ImpactFlesh_Normal06", 0.0, 30.0, 0.05)
				else:
					_S.main_3d(ujung, "Weapon_Dummy_Hit", -2.0, 30.0, 0.05)
		elif _S and not jarak_dekat:
			_S.main_3d(ujung, _S.acak("SFX_Weapon_Bullet_HitSolid_0", 3), -6.0, 25.0, 0.06)
		_efek_kena(ujung, hasil.normal)
	if _S and not jarak_dekat and not is_in_group("pemain_utama"):

		for pm in get_tree().get_nodes_in_group("pemain_utama"):
			var titik: Vector3 = Geometry3D.get_closest_point_to_segment((pm as Node3D).global_position + Vector3(0, 0.7 * SKALA, 0), dari, ujung)
			if titik.distance_to((pm as Node3D).global_position + Vector3(0, 0.7 * SKALA, 0)) < 1.6 * SKALA and not (hasil and hasil.collider == pm):
				_S.main(_S.acak("SFX_Weapon_Bullet_WhizBy_0", 3), -6.0, "Efek", 0.25)
	if not jarak_dekat:
		var laras := SigmaKarakter.ujung_laras(senjata_node) if is_instance_valid(senjata_node) else null
		var asal := laras.global_position if laras else global_position + Vector3(0, 0.6 * SKALA, 0)
		var kam = get("kamera")
		if kam is KameraTPS and (kam as KameraTPS).scope_aktif:


			var cb: Basis = (kam as KameraTPS).cam.global_basis
			asal = (kam as KameraTPS).cam.global_position - cb.z * 2.0 - cb.y * 0.35
		_efek_jejak(asal, ujung)

func _mulai_reload() -> void:
	if _reload or _tangan() or isi[slot] >= kapasitas[slot] or not is_on_floor() or cadangan[slot] == 0:
		return
	var n := nama_senjata()
	var pos := "Crawl" if tiarap else ("Crouch" if jongkok else "Stand")
	var cadangan := "USP45" if _jenis() == "secondary" else ("M1014" if n in SHOTGUN else ("AWM" if n in SNIPER else "SCAR"))
	var a := _cari([gender + "_" + pos + "_Reload_" + n, pos + "_Reload_" + n, gender + "_" + pos + "_Reload_" + cadangan, gender + "_Stand_Reload_" + cadangan, "Change_Clip"])
	_reload = true


	if _main_aksi(a, 2.4, KECEPATAN_RELOAD.get(n, 1.3)) <= 0.0:
		_aksi = 1.5
	if _S:
		_sfx_berurut(_S.suara_reload(n, _jenis() == "secondary"))



const FX := "res://sigma_tps/efek/asli/"
static var _fx_mat := {}


static func _mat_fx(tex: String, warna := Color.WHITE) -> StandardMaterial3D:
	var k := tex + str(warna)
	if _fx_mat.has(k):
		return _fx_mat[k]
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_texture = load(FX + tex + ".png")
	m.albedo_color = warna
	_fx_mat[k] = m
	return m


static func _silang(z0: float, z1: float, lebar: float, mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for sb in [Vector3.RIGHT, Vector3.UP]:
		var h: Vector3 = sb * lebar * 0.5
		var p := [Vector3(0, 0, z0) - h, Vector3(0, 0, z1) - h, Vector3(0, 0, z1) + h, Vector3(0, 0, z0) + h]
		var uv := [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]
		for i in [0, 1, 2, 0, 2, 3]:
			st.set_uv(uv[i])
			st.add_vertex(p[i])
	var m := st.commit()
	m.surface_set_material(0, mat)
	return m



func _buat_flash() -> Node3D:
	var n := Node3D.new()
	var api := MeshInstance3D.new()
	api.name = "Api"
	api.mesh = _silang(0.0, 0.38, 0.16, _mat_fx("VFX_Gunfire001"))
	api.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(api)
	var bintang := MeshInstance3D.new()
	bintang.name = "Bintang"
	var q := QuadMesh.new()
	q.size = Vector2(0.24, 0.24)
	var mb := _mat_fx("VFX_Gunfire008_Clamp").duplicate() as StandardMaterial3D
	mb.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	q.material = mb
	bintang.mesh = q
	bintang.position.z = 0.03
	bintang.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(bintang)
	var l := OmniLight3D.new()
	l.light_color = Color(1, 0.7, 0.3)
	l.light_energy = 2.5
	l.omni_range = 2.0
	n.add_child(l)
	n.visible = false
	return n

func _tampil_flash() -> void:
	if not is_instance_valid(senjata_node):
		return
	var laras := SigmaKarakter.ujung_laras(senjata_node)
	if laras == null:
		return
	if not is_instance_valid(_efek_flash):
		_efek_flash = _buat_flash()
	if _efek_flash.get_parent() != laras:
		if _efek_flash.get_parent():
			_efek_flash.get_parent().remove_child(_efek_flash)
		laras.add_child(_efek_flash)
	_efek_flash.visible = true
	_efek_flash.rotation.z = randf() * TAU
	var api := _efek_flash.get_node_or_null("Api") as Node3D
	if api:
		api.scale = Vector3.ONE * randf_range(0.8, 1.2)
	get_tree().create_timer(0.05).timeout.connect(func(): if is_instance_valid(_efek_flash): _efek_flash.visible = false)

const KEC_PELURU := 260.0
const PANJANG_JEJAK := 1.8
static var _mesh_jejak: ArrayMesh


func _efek_jejak(a: Vector3, b: Vector3) -> void:
	var pjg := a.distance_to(b)
	if pjg < 0.3:
		return
	if _mesh_jejak == null:
		_mesh_jejak = _silang(-0.5, 0.5, 0.05, _mat_fx("FX_TEX_Trail_MG_001_A"))
	var arah := (b - a) / pjg
	var L := minf(PANJANG_JEJAK, pjg * 0.5)
	var m := MeshInstance3D.new()
	m.mesh = _mesh_jejak
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.set_meta("jejak", a)
	get_parent().add_child(m)
	var awal := a + arah * (L * 0.5)
	var akhir := b - arah * (L * 0.5)
	m.global_position = awal
	m.look_at(b, Vector3.UP if absf(arah.y) < 0.99 else Vector3.RIGHT)
	m.scale = Vector3(1.0, 1.0, L)
	var durasi := maxf(awal.distance_to(akhir) / KEC_PELURU, 0.05)
	var tw := m.create_tween()
	tw.tween_property(m, "global_position", akhir, durasi)
	tw.tween_callback(m.queue_free)

var _mat_kena: StandardMaterial3D
func _efek_kena(p: Vector3, n: Vector3) -> void:
	if _mat_kena == null:
		_mat_kena = StandardMaterial3D.new()
		_mat_kena.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_mat_kena.albedo_color = Color(1.0, 0.6, 0.2)
	var m := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.025
	s.height = 0.05
	s.radial_segments = 6
	s.rings = 3
	s.material = _mat_kena
	m.mesh = s
	get_parent().add_child(m)
	m.global_position = p + n * 0.01
	get_tree().create_timer(0.12).timeout.connect(m.queue_free)




func titik_kepala() -> Vector3:
	if sk:
		var i := sk.find_bone("bone_Head")
		if i >= 0:
			return sk.global_transform * (sk.get_bone_global_pose(i).origin) + Vector3(0, 0.06 * SKALA, 0)
	return global_position + Vector3(0, (0.3 if tiarap else (0.62 if jongkok else 0.88)) * SKALA, 0)


func _faktor_sebar() -> float:
	return 1.0


func pasang_gloo(t = null) -> bool:
	var now := Time.get_ticks_msec() / 1000.0
	if not hidup or tumbang or dikendalikan or menolong or now < _jeda_gloo or (gloo <= 0 and not gloo_tak_terbatas):
		return false
	_jeda_gloo = now + 0.9
	if not gloo_tak_terbatas:
		gloo -= 1
	_main_aksi(_cari(["Crouch_Fire_End_Grenade" if jongkok else "Fire_End_Grenade", "Fire_End_Grenade"]), 0.5)
	_sfx("SFX_Tools_Grenade_PinPull", -2.0, 20.0)
	get_tree().create_timer(0.22).timeout.connect(func():
		if is_instance_valid(self) and hidup:
			GlooTPS.pasang(self, gloo_skin, t))
	return true



func gloo_mode(nyala: bool) -> void:
	if nyala == mode_gloo:
		return
	if nyala and (not hidup or tumbang or dikendalikan or menolong or (gloo <= 0 and not gloo_tak_terbatas)):
		return
	mode_gloo = nyala
	if nyala:

		if has_method("set_kontrol"):
			gloo_skin = str(SesiSigma.d.get("gloo_skin", gloo_skin))
		bidik = false
		if _reload:
			_reload = false
		var p := "res://sigma_tps/gloo/Granat_Pegang.glb"
		senjata_node = SigmaKarakter.pegang(model, load(p) if ResourceLoader.exists(p) else null)
		_sfx("Weapon_Grenade_Clip", -4.0, 15.0)
		_pratinjau_gloo = GlooTPS.buat_pratinjau(gloo_skin)
		get_parent().add_child(_pratinjau_gloo)
		_pratinjau_gloo.global_transform = GlooTPS.titik_pasang(self)
	else:
		if is_instance_valid(_pratinjau_gloo):
			_pratinjau_gloo.queue_free()
		_pratinjau_gloo = null
		_pasang_slot(slot, false)


func lempar_gloo() -> void:
	if not mode_gloo or not is_instance_valid(_pratinjau_gloo):
		return
	var t := _pratinjau_gloo.global_transform
	if pasang_gloo(t) and int(SesiSigma.atur("auto_gloo", 0)) == 1:
		get_tree().create_timer(0.3).timeout.connect(func():
			if is_instance_valid(self):
				gloo_mode(false))

func _perbarui_pratinjau_gloo() -> void:
	if mode_gloo and is_instance_valid(_pratinjau_gloo):
		var t := GlooTPS.titik_pasang(self)
		_pratinjau_gloo.global_transform = _pratinjau_gloo.global_transform.interpolate_with(t, 0.5)
		if dikendalikan or tumbang or not hidup:
			gloo_mode(false)


func _serap_armor(dmg: int, kepala: bool) -> int:
	if dmg <= 0:
		return 0
	var sisa := float(dmg)
	if helmet > 0.0 and kepala:
		var pakai := minf(helmet, sisa * 0.45)
		helmet -= pakai
		sisa -= pakai
		if helmet <= 0.0 and armor > 0.0:
			var pakai2 := minf(armor, sisa * 0.4)
			armor -= pakai2
			sisa -= pakai2
	elif armor > 0.0:
		var pakai := minf(armor, sisa * 0.4)
		armor -= pakai
		sisa -= pakai
	return maxi(1, ceili(sisa))

func kena_tembak(dmg: int, titik: Vector3, penembak: Node) -> bool:
	if not hidup:
		return false
	kena_kepala = titik.distance_to(titik_kepala()) < 0.2 * SKALA or (not jongkok and not tiarap and not tumbang and titik.y - global_position.y > 0.78 * SKALA)
	dmg *= PENGALI_DMG
	if kena_kepala:
		dmg *= 2
	if skill:
		dmg = skill.ubah_dmg(dmg, kena_kepala, penembak)
	dmg = _serap_armor(dmg, kena_kepala)
	dmg_terakhir = dmg
	if tumbang:
		return _luka_tumbang(dmg, penembak)
	hp = maxi(0, hp - dmg)
	terluka.emit(dmg, penembak)
	var now := Time.get_ticks_msec() / 1000.0
	if now - _t_rintih > 1.4 and (hp == 0 or randf() < 0.45):
		_t_rintih = now
		_sfx("SFX_Role_%s_Injured_%s_0%d" % [gender, "Serious" if hp < hp_maks * 0.4 else "Slight", randi_range(1, 3)], -2.0, 30.0)
	if hp == 0:
		if _bisa_tumbang():
			_mulai_tumbang(penembak)
			return false
		_tewas(penembak)
		return true
	if _aksi <= 0.0 and menolong == null:
		_main_aksi(_cari(["Crawl_Hit_Common"] if tiarap else (["Crouch_Hit_Common"] if jongkok else ["Hit_Common", "Hit_Base"])), 0.3)
	return false


func kena_ledakan(dmg: int, pelaku: Node) -> bool:
	if not hidup:
		return false
	if skill:
		dmg = skill.ubah_dmg(dmg, false, pelaku)
	if tumbang:
		return _luka_tumbang(dmg, pelaku)
	dmg *= PENGALI_DMG
	dmg = _serap_armor(dmg, false)
	hp = maxi(0, hp - dmg)
	terluka.emit(dmg, pelaku)
	if hp == 0:
		if _bisa_tumbang():
			_mulai_tumbang(pelaku)
			return false
		_tewas(pelaku)
		return true
	return false


func kena_zona(dmg: int) -> void:
	if not hidup:
		return
	if tumbang:
		_luka_tumbang(dmg * 3, null)
		return
	hp = maxi(0, hp - dmg)
	terluka.emit(dmg, null)
	if hp == 0:
		_tewas(null)

func _tewas(pembunuh: Node) -> void:
	if obat > 0.0:
		batal_obat()
	_pulih_sisa = 0.0
	if menolong:
		batal_tolong()
	tumbang = false
	_penolong = null
	hidup = false
	masuk_tembak = false
	_reload = false
	_aksi = 0.0
	set_deferred("collision_layer", 0)
	SigmaKarakter.lepas_senjata(self.model)
	var d := _cari(["Crawl_Dead_" + _tag(), "Crawl_Dead_Base"]) if tiarap else _cari(nama_anim_mati(self, pembunuh, gender, kena_kepala) + [gender + "_Death_Front", "Dead_F_Base"])
	if d != "":
		ap.play(d, 0.1)
		_atas_ikut = true
	SigmaKarakter.efek_hantu(model)
	mati.emit(pembunuh)



static func nama_anim_mati(korban: Node3D, pembunuh: Node, gender_: String, kepala: bool) -> Array:
	var sisi := "Front"
	if pembunuh is Node3D and is_instance_valid(pembunuh):
		var ke: Vector3 = (pembunuh as Node3D).global_position - korban.global_position
		ke.y = 0.0
		if ke.length() > 0.01:
			var lokal := korban.global_basis.inverse() * ke.normalized()
			if absf(lokal.z) >= absf(lokal.x):
				sisi = "Front" if lokal.z > 0.0 else "Back"
			else:
				sisi = "Left" if lokal.x > 0.0 else "Right"
	var out := []
	if kepala:
		out.append(gender_ + "_Death_Head_" + sisi)
	out.append(gender_ + "_Death_" + sisi)
	return out



static var _mat_mati: StandardMaterial3D
static func efek_mati(induk: Node, pos: Vector3) -> void:
	if induk == null or not induk.is_inside_tree():
		return
	if _mat_mati == null:
		_mat_mati = StandardMaterial3D.new()
		_mat_mati.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_mat_mati.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_mat_mati.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		_mat_mati.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		_mat_mati.vertex_color_use_as_albedo = true
		_mat_mati.albedo_texture = load("res://sigma_tps/efek/asli/FX_TEX_Square_MG_001.png")
		_mat_mati.particles_anim_h_frames = 2
		_mat_mati.particles_anim_v_frames = 2
		_mat_mati.particles_anim_loop = false
		_mat_mati.cull_mode = BaseMaterial3D.CULL_DISABLED
	var p := CPUParticles3D.new()
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	q.material = _mat_mati
	p.mesh = q
	p.amount = 14
	p.one_shot = true
	p.explosiveness = 1.0
	p.lifetime = 1.2
	p.lifetime_randomness = 0.55
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.45 * SKALA
	p.direction = Vector3.UP
	p.spread = 70.0
	p.gravity = Vector3(0, 1.5, 0)
	p.initial_velocity_min = 1.0
	p.initial_velocity_max = 3.0
	p.damping_min = 1.5
	p.damping_max = 3.0
	p.scale_amount_min = 0.12 * SKALA
	p.scale_amount_max = 0.3 * SKALA
	p.anim_offset_max = 1.0
	var g := Gradient.new()
	g.set_color(0, Color(0.145, 0.659, 0.83))
	g.set_color(1, Color(0.392, 0.621, 1.0))
	p.color_initial_ramp = g
	var ga := Gradient.new()
	ga.set_color(0, Color(1, 1, 1, 0))
	ga.set_color(1, Color(1, 1, 1, 0))
	ga.add_point(0.4, Color(1, 1, 1, 1))
	p.color_ramp = ga
	induk.add_child(p)
	p.global_position = pos
	p.emitting = true
	p.get_tree().create_timer(2.0).timeout.connect(p.queue_free)


func bangkit(pos: Vector3) -> void:
	SigmaKarakter.pulihkan_hantu(model)
	global_position = pos
	titik_aman = pos
	velocity = Vector3.ZERO
	hp = hp_maks
	armor = 0.0
	armor_maks = 0.0
	helmet = 0.0
	helmet_maks = 0.0
	backpack = 0.0
	attachments.clear()
	throwables.clear()
	hidup = true
	tumbang = false
	menolong = null
	_penolong = null
	jongkok = false
	tiarap = false
	_t_postur = 0.0
	(_col.shape as CapsuleShape3D).height = 0.95 * SKALA
	_col.position.y = 0.475 * SKALA
	set_deferred("collision_layer", 1)
	isi = [999, 999, 0]
	_pasang_slot(0, false)
	_main(_anim_idle(), 0.0)




func _ada_teman_berdiri() -> bool:
	for n in get_tree().get_nodes_in_group("prajurit"):
		var t := n as PrajuritTPS
		if t and t != self and t.tim == tim and t.hidup and not t.tumbang:
			return true
	return false

func _bisa_tumbang() -> bool:
	return boleh_tumbang and not tumbang and _ada_teman_berdiri()

func _mulai_tumbang(pelaku: Node) -> void:
	if obat > 0.0:
		batal_obat()
	_pulih_sisa = 0.0
	if menolong:
		batal_tolong()
	tumbang = true
	_pelaku_tumbang = pelaku
	_darah = float(hp_maks)
	hp = hp_maks
	masuk_tembak = false
	bidik = false
	_reload = false
	_aksi = 0.0
	jongkok = false
	tiarap = false
	_t_postur = 0.0
	(_col.shape as CapsuleShape3D).height = 0.42 * SKALA
	_col.position.y = 0.21 * SKALA
	SigmaKarakter.lepas_senjata(model)
	SigmaKarakter.lepas_senjata(model, SigmaKarakter.SLOT_PUNGGUNG)
	_atas_ikut = true
	var a := _cari(["Stand_To_NearDead", "Run_to_NearDead"])
	if a != "":
		ap.play(a, 0.1)
		_t_postur = ap.get_animation(a).length * 0.9
	_sfx("UI_Hint_Killing_KnockDownAssist", -4.0, 30.0)
	tumbang_mulai.emit(pelaku)

func _luka_tumbang(dmg: int, pelaku: Node) -> bool:
	_darah -= dmg
	hp = maxi(0, ceili(_darah))
	terluka.emit(dmg, pelaku)
	if _darah <= 0.0:
		_tewas(pelaku if pelaku else _pelaku_tumbang)
		return true
	return false

func _proses_tumbang(delta: float) -> void:

	_darah -= delta * (3.0 if _ada_teman_berdiri() else 25.0) * PENGALI_DMG
	hp = maxi(0, ceili(_darah))
	if _darah <= 0.0:
		_tewas(_pelaku_tumbang)
		return
	_t_postur -= delta
	var kec := 0.0
	var arah := Vector3.ZERO
	if _penolong == null:
		_baca_input(delta)
		arah = Vector3(masuk_arah.x, 0, masuk_arah.z)
		if arah.length() > 0.1 and _t_postur <= 0.0:
			kec = 0.38
			rotation.y = lerp_angle(rotation.y, atan2(arah.x, arah.z), minf(1.0, delta * 6.0))
	masuk_tembak = false
	var v := arah.normalized() * kec
	velocity.x = v.x
	velocity.z = v.z
	if not is_on_floor():
		velocity.y -= gravitasi * delta
	move_and_slide()
	if _t_postur > 0.0:
		return
	if _penolong:
		_main(_cari([gender + "_rescueA_Looping", "NearDeathIdle"]), 0.25)
	else:
		_main(_cari(["NearDeathMove"] if kec > 0.0 else ["NearDeathIdle"]), 0.2)


func teman_tumbang_dekat(r := 1.8) -> PrajuritTPS:
	for n in get_tree().get_nodes_in_group("prajurit"):
		var t := n as PrajuritTPS
		if t and t != self and t.tim == tim and t.tumbang and t._penolong == null and global_position.distance_to(t.global_position) <= r:
			return t
	return null


func mulai_tolong(t: PrajuritTPS) -> bool:
	if t == null or not t.tumbang or t._penolong != null or tumbang or not hidup or menolong:
		return false
	if global_position.distance_to(t.global_position) > 2.2:
		return false
	menolong = t
	t._penolong = self
	_t_tolong = 0.0
	masuk_tembak = false
	_reload = false
	_aksi = 0.0
	var d := t.global_position - global_position
	rotation.y = atan2(d.x, d.z)
	t.rotation.y = atan2(-d.x, -d.z)
	_atas_ikut = true
	var a := _cari([gender + "_rescueB", "Stand_Self_Rescue_Start"])
	if a != "":
		ap.play(a, 0.15)
	var b := t._cari([t.gender + "_rescueA", "NearDeathIdle"])
	if b != "":
		t.ap.play(b, 0.15)
		t._t_postur = t.ap.get_animation(b).length * 0.95
	return true

func batal_tolong() -> void:
	if menolong and is_instance_valid(menolong):
		menolong._penolong = null
	menolong = null
	_main(_anim_idle(), 0.2)


func kemajuan_tolong() -> float:
	return clampf(_t_tolong / LAMA_TOLONG, 0.0, 1.0)

func _proses_tolong(delta: float) -> void:
	if not is_instance_valid(menolong) or not menolong.tumbang or not menolong.hidup:
		batal_tolong()
		return
	if is_in_group("pemain_utama"):
		_baca_input(delta)
		if masuk_arah.length() > 0.4:
			batal_tolong()
			return
	velocity.x = 0.0
	velocity.z = 0.0
	if not is_on_floor():
		velocity.y -= gravitasi * delta
	move_and_slide()
	_t_tolong += delta
	if ap.current_animation.ends_with("rescueB") and not ap.is_playing() or ap.current_animation.ends_with("rescueB") and ap.current_animation_position >= ap.current_animation_length - 0.05:
		_main(_cari([gender + "_rescueB_Looping", "Stand_Self_Rescue_Looping"]), 0.1)
	if _t_tolong >= LAMA_TOLONG:
		var t := menolong
		menolong = null
		t._dibangkitkan()
		_main(_anim_idle(), 0.25)

func _dibangkitkan() -> void:
	tumbang = false
	_penolong = null
	hp = int(hp_maks * 0.3)
	(_col.shape as CapsuleShape3D).height = 0.95 * SKALA
	_col.position.y = 0.475 * SKALA
	_pasang_slot(slot, false)
	_main(_anim_idle(), 0.3)
	_sfx("Revive_Done", 0.0, 30.0)
	ditolong.emit()




func mulai_obat() -> bool:
	if obat > 0.0 or not hidup or tumbang or menolong or _reload or not is_on_floor() or _t_postur > 0.0:
		return false
	obat = WAKTU_OBAT
	_obat_awal = 0.0
	masuk_tembak = false
	bidik = false
	_mode_tembak = 0.0
	if is_instance_valid(senjata_node):
		senjata_node.visible = false
	_pegang_kotak(true)
	_sfx("SFX_Item_Use_Medical_Strength", -6.0, 15.0)
	return true

func batal_obat() -> void:
	if obat <= 0.0:
		return
	obat = 0.0
	_pegang_kotak(false)
	if is_instance_valid(senjata_node):
		senjata_node.visible = true
	_main(_anim_idle(), 0.15)
	obat_batal.emit()

func _selesai_obat() -> void:
	obat = 0.0
	_pegang_kotak(false)
	if is_instance_valid(senjata_node):
		senjata_node.visible = true
	var akhir := _cari([("Crawl" if tiarap else ("Crouch" if jongkok else "Stand")) + "_Self_Rescue_End"])
	if akhir != "":
		ap.get_animation(akhir).loop_mode = Animation.LOOP_NONE
		_main(akhir, 0.1)
		_t_postur = maxf(_t_postur, ap.get_animation(akhir).length * 0.8)
	_pulih_sisa += PULIH_OBAT
	obat_selesai.emit()


func _pegang_kotak(on: bool) -> void:
	if is_instance_valid(_kotak_obat):
		_kotak_obat.queue_free()
		_kotak_obat = null
	if not on or model == null:
		return
	var p := LootTPS.path_pickup("FAK_1")
	if p == "" or not ResourceLoader.exists(p):
		return
	var sk := SigmaKarakter.skeleton(model)
	if sk == null:
		return
	var ba := BoneAttachment3D.new()
	ba.name = "Slot_P3K"
	ba.bone_name = SigmaKarakter.SLOT_TANGAN
	sk.add_child(ba)
	var k: Node3D = load(p).instantiate()
	ba.add_child(k)

	var aabb := _aabb_model(k)
	var besar := maxf(aabb.size.x, maxf(aabb.size.y, aabb.size.z))
	k.scale = Vector3.ONE * (0.15 / besar if besar > 0.0 else 0.3)
	k.position = -aabb.get_center() * k.scale.x + Vector3(0.04, 0.0, 0.0)
	_kotak_obat = ba


func _animasi_obat(_bergerak: bool) -> void:
	_obat_awal += get_physics_process_delta_time()
	_main_atas("")
	var postur := "Crawl" if tiarap else ("Crouch" if jongkok else "Stand")
	var mulai := _cari([postur + "_Self_Rescue_Start"])
	var panjang := ap.get_animation(mulai).length if mulai != "" else 0.0
	var klip := mulai if _obat_awal < panjang - 0.05 else _cari([postur + "_Self_Rescue_Looping"])
	_main(klip if klip != "" else _anim_idle(), 0.12)

func _aabb_model(n: Node3D) -> AABB:
	var hasil := AABB()
	var ada := false
	for m in n.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		var b := n.global_transform.affine_inverse() * mi.global_transform * mi.get_aabb() if mi.is_inside_tree() else mi.transform * mi.get_aabb()
		hasil = b if not ada else hasil.merge(b)
		ada = true
	return hasil
