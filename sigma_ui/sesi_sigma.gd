extends RefCounted
class_name SesiSigma



const FILE := "user://sigma_sesi_v2.cfg"
const CADANGAN := "/storage/emulated/0/data-sigmaflash-v2.json"


const UID_AKUN := "11111111"

static var pesan := ""
static func lobi() -> String:
	return UISigma.dir() + "lobi.tscn"

static func menu() -> String:
	return UISigma.dir() + "menu_utama.tscn"

static func grafis_berat_layak() -> bool:
	var nama := RenderingServer.get_video_adapter_name().to_lower()
	for kata in ["powervr", "ge8320", "mali-400", "mali-t", "adreno (tm) 4", "adreno (tm) 5", "videocore"]:
		if nama.contains(kata):
			return false
	if int(d.get("kualitas", 1)) <= 0:
		return false
	return true


static func paket_hilang() -> PackedStringArray:
	var out := PackedStringArray()
	for p in ["res://sigma_karakter/scripts/sigma_karakter.gd", "res://sigma_senjata", "res://sigma_tps/arena_bot.tscn", "res://sigma_peta"]:
		if not (ResourceLoader.exists(p) or DirAccess.dir_exists_absolute(p)):
			out.append(p.trim_prefix("res://").get_slice("/", 0))
	return out
const ARENA_PVP := "res://sigma_tps/arena_bot.tscn"
const ARENA_LATIHAN := "res://sigma_tps/arena_latihan.tscn"
const PULAU_TUNGGU := "res://sigma_tps/pulau_tunggu.tscn"
const ARENA_DUEL := "res://sigma_tps/arena_duel.tscn"


const HARGA_OUTFIT := {"Tshirt": 800, "Lemon": 1500, "Musicmale": 2500,
	"Cyber": 1800, "Thief": 1800, "Walker": 1800, "Wolf": 2500, "Aegis": 2800, "FireDragon": 3200,
	"Kyle": 3000, "Zero": 3000, "Smash": 3000, "Hotline": 2200,
	"Cat": 2500, "MiniSkirt": 1800, "Saturn": 2200, "Tanya": 2200, "Tutu": 3000}




const SET_PAKAIAN := {
	"Male": {
		"Base": ["Rhythm", "SG_Icon_avatar_male_music_top", "SG_Icon_avatar_male_music_top", "SG_Icon_avatar_male_music_bottom", "SG_Icon_avatar_male_music_shoes", "Music is my essence.", {}],
		"Tshirt": ["Sigma", "SG_Icon_avatar_top_new", "SG_Icon_avatar_top_new", "SG_Icon_avatar_bottom_new", "SG_Icon_avatar_shoes_new", "Sigma! Battle in Style!", {}],
		"Lemon": ["VR Lemon", "SG_Icon_avatar_male_vr_top", "SG_Icon_avatar_male_vr_top", "SG_Icon_avatar_male_vr_bottom", "SG_Icon_avatar_male_vr_shoes", "Masa depan ada di genggamanmu.", {}],
		"Musicmale": ["DJ Musik", "SG_Icon_avatar_Music_M", "SG_Icon_avatar_Music_M", "SG_Icon_avatar_Music_M", "SG_Icon_avatar_Music_M", "Dentuman bass mengiringi setiap tembakan.", {}],
		"Kyle": ["KYLE", "SG_Icon_avatar_Kyle", "SG_Icon_avatar_top_Kyle", "SG_Icon_avatar_bottom_Kyle", "SG_Icon_avatar_shoes_Kyle", "Penjaga berperisai yang selalu melindungi timnya.", {}],
		"Zero": ["ZERO", "SG_Icon_avatar_Zero", "SG_Icon_avatar_top_Zero", "SG_Icon_avatar_bottom_Zero", "SG_Icon_avatar_shoes_Zero", "Pemburu misterius berjubah dari dimensi lain.", {}],
		"Smash": ["REK", "SG_Icon_avatar_Smash", "SG_Icon_avatar_top_Smash", "SG_Icon_avatar_bottom_Smash", "SG_Icon_avatar_shoes_Smash", "Set American Football: \"No offense, but rampage is the name of my game.\"", {}],
		"Hotline": ["HOTLINE", "SG_Icon_avatar_Hotline", "SG_Icon_avatar_Hotline", "SG_Icon_avatar_Hotline", "SG_Icon_avatar_Hotline", "Gaya rambut & wajah Hotline.", {}],
		"Aegis": ["AEGIS", "SG_Icon_avatar_Aegis", "SG_Icon_avatar_top_Aegis", "SG_Icon_avatar_bottom_Aegis", "SG_Icon_avatar_shoes_Aegis", "Set Cyber Phantom: perpaduan sempurna antara fesyen, teknologi, dan misteri.", {}],
		"Cyber": ["Cyber", "SG_Icon_avatar_Cyber", "SG_Icon_avatar_top_Cyber", "SG_Icon_avatar_bottom_Cyber", "SG_Icon_avatar_shoes_Cyber", "Rambut perak & celana cyber.", {}],
		"FireDragon": ["Fire Dragon", "SG_Icon_avatar_firedragon_M", "SG_Icon_avatar_firedragon_M", "SG_Icon_avatar_firedragon_M", "SG_Icon_avatar_firedragon_M", "Zirah naga api yang membara.", {}],
		"Thief": ["Thief", "SG_Icon_avatar_Thief", "SG_Icon_avatar_Thief", "SG_Icon_avatar_Thief", "SG_Icon_avatar_Thief", "Pencuri gurun yang lincah.", {}],
		"Walker": ["Walker", "SG_Icon_avatar_Walker", "SG_Icon_avatar_male_vr_top", "SG_Icon_avatar_Walker", "SG_Icon_avatar_Walker", "Penjelajah kota dengan kacamata ski.", {"Top": "Lemon"}],
		"Wolf": ["Wolf", "SG_UI_Vault_Icon_Suit", "SG_UI_Vault_Icon_Jacket", "SG_UI_Vault_Icon_Bottoms", "SG_UI_Vault_Icon_Shoe", "Topeng serigala biru yang buas.", {}],
	},
	"Female": {
		"Base": ["Street", "SG_Icon_avatar_female_street_top", "SG_Icon_avatar_female_street_top", "SG_Icon_avatar_female_street_bottom", "SG_Icon_avatar_female_street_shoes", "Gaya jalanan, semangat juara.", {}],
		"Tshirt": ["Sigma", "SG_Icon_avatar_top_new", "SG_Icon_avatar_top_new", "SG_Icon_avatar_bottom_new", "SG_Icon_avatar_shoes_new", "Sigma! Battle in Style!", {}],
		"Lemon": ["Lemon", "SG_Icon_avatar_Lemon", "SG_Icon_avatar_Lemon", "SG_Icon_avatar_Lemon", "SG_Icon_avatar_Lemon", "Segar dan penuh energi.", {}],
		"Tutu": ["PHANTA", "SG_Icon_avatar_Tutu", "SG_Icon_avatar_top_Tutu", "SG_Icon_avatar_bottom_Tutu", "SG_Icon_avatar_shoes_Tutu", "Set Graffiti Artist: seni grafiti bukan hanya untuk jalanan, tunjukkan di arena!", {}],
		"Tanya": ["FURY", "SG_Icon_avatar_Tanya", "SG_Icon_avatar_Tanya", "SG_Icon_avatar_Tanya", "SG_Icon_avatar_Tanya", "Set Student on Fire: api! ledakan! lebih banyak api!", {}],
		"Cat": ["Cat", "SG_Icon_avatar_cat_F", "SG_Icon_avatar_cat_F", "SG_Icon_avatar_cat_F", "SG_Icon_avatar_cat_F", "Telinga & ekor kucing yang menggemaskan.", {}],
		"MiniSkirt": ["Mini Skirt", "SG_Icon_avatar_Miniskirt_F", "SG_Icon_avatar_Miniskirt_F", "SG_Icon_avatar_Miniskirt_F", "SG_Icon_avatar_Miniskirt_F", "Rok mini & sepatu bot merah muda.", {}],
		"Saturn": ["Saturn", "SG_UI_Vault_Icon_Face", "SG_UI_Vault_Icon_Face", "SG_UI_Vault_Icon_Face", "SG_UI_Vault_Icon_Face", "Rambut panjang biru dari planet Saturnus.", {}],
	},
}
const BAGIAN_BAJU := ["Head", "Hair", "Top", "Bottom", "Shoe", "Accessory"]


static func set_pakaian(g: String, o: String) -> Array:
	var t: Dictionary = SET_PAKAIAN.get(g, SET_PAKAIAN.Male)
	return t.get(o if o != "" else "Base", t.Base)

static var d := {}
static var _dimuat := false

static func bawaan() -> Dictionary:
	return {
		"nama": "", "pemilik": false, "upd_20261205": false, "gender": "Male", "outfit": "", "milik": ["Base"],
		"senjata_utama": "primary/SCAR", "senjata_kedua": "secondary/USP45",
		"mode": "fo", "duel_format": "1v1", "peta_duel": "bounce_park", "kota": "kota_a", "jumlah_musuh": 5, "jumlah_teman": 1, "akurasi_bot": 0.5,
		"emas": 1200, "token": 0, "berlian": 60, "level": 1, "exp": 0,
		"total_kill": 0, "total_main": 0, "total_tumbang": 0, "kill_terbaik": 0,
		"misi_ambil": [], "harian_tgl": "", "sensitivitas": 1.0, "kualitas": 1,
		"uid": "", "id_pemain": 0, "negara": "Indonesia", "suka": 0, "gaya_tempur": [], "gaya_sosial": [],
		"login": "", "topup": {},
		"aktif": 3, "online": 2, "bahasa": "Indonesia", "jk": 0, "rank_tampil": 1, "mode_suka": 0,
		"title": "", "bio": {},
		"tanda_tangan": "Sigmax! Bertempur dengan gaya!", "riwayat": [], "skor_kehormatan": 100, "stat_mode": {}, "kode_dipakai": [],
		"atur": {}, "pakaian": {}, "avatar": "SG_Icon_Avatar_Normal",
		"banner": "SG_Icon_Callsign_Basebg_Default", "tas_lv": 3, "kendaraan": "Roadster",
		"hasil": {},
		"surat_baca": [], "surat_hapus": [], "laporan": [],
		"emote_milik": ["halo", "menang", "kecewa"], "skin_milik": [], "item": {}, "boost": {},
		"event_mulai": "", "event_login": [], "event_ambil": [], "cekin_mulai": "", "cekin_ambil": [],
		"avatar_milik": [], "total_menit": 0, "gloo_skin": "Default", "gloo_milik": [],
		"pass_mulai": "", "pass_exp": 0, "pass_ambil": [], "pass_misi": [], "pass_dasar": {}, "login_popup": "",
		"unlocks": {}, "admin_rev": 0, "banned": false, "verifikasi": false,
	}

static var pengaturan := {}

static func atur_pengaturan(j) -> void:
	if j is Dictionary:
		pengaturan = (j as Dictionary).duplicate(true)
	else:
		pengaturan = {}

static func bawaan_unlock(kunci: String) -> bool:
	var u = pengaturan.get("unlocks_bawaan", {})
	if u is Dictionary and (u as Dictionary).has(kunci):
		return bool(u[kunci])
	return bool(ServerConfig.UNLOCK_BAWAAN.get(kunci, true))

static func kunci_terbuka(kunci: String) -> bool:
	var u = d.get("unlocks", {})
	if u is Dictionary and (u as Dictionary).has(kunci):
		return bool(u[kunci])
	return bawaan_unlock(kunci)

static func dev() -> bool:
	if bool(d.get("pemilik", false)):
		return true
	return kunci_terbuka("dev")

static func muat() -> void:
	if _dimuat:
		return
	_dimuat = true
	d = bawaan()
	var c := ConfigFile.new()
	if c.load(FILE) == OK and c.has_section("pemain"):
		for k in d:
			if c.has_section_key("pemain", k):
				d[k] = c.get_value("pemain", k)
	else:
		_muat_cadangan()
	d.hasil = {}
	if not (d.get("unlocks") is Dictionary):
		d.unlocks = {}
	if str(d.uid) == "" or str(d.uid) == UID_AKUN:
		var r := RandomNumberGenerator.new()
		r.randomize()
		d.uid = str(r.randi_range(20000000, 99999999))
		simpan()
	if mode_dikunci(str(d.get("mode", ""))):
		d.mode = "fo"
	if str(d.get("tanda_tangan", "")) == "Sigma! Battle in Style!":
		d.tanda_tangan = "Sigmax! Bertempur dengan gaya!"




const PERBAIKAN := [
	["2026-11-23 00:00", "2026-11-25 19:00", "Perbaikan server 23-25 November 2026"],
]


## Tanggal game dibuka untuk umum (jam HP). Sebelum itu login ditahan, kecuali akun pemilik.
const TANGGAL_RILIS := "2026-12-05 07:00"
const LINK_DUKUNG := "https://saweria.co/LimitedStudio"
static func tanggal_rilis() -> String:
	var r := str(pengaturan.get("rilis", "")).strip_edges()
	return r if r != "" else TANGGAL_RILIS

static func belum_rilis() -> bool:
	if dev():
		return false
	return Time.get_datetime_string_from_system(false, true).left(16) < tanggal_rilis()

static func update_mb() -> float:
	var up = pengaturan.get("update", {})
	if up is Dictionary:
		var mb := float((up as Dictionary).get("mb", UPDATE_MB))
		return mb if mb > 0.0 else UPDATE_MB
	return UPDATE_MB

## Pembaruan data (tampilan unduhan) yang muncul mulai waktu ini, sekali per HP.
const UPDATE_MULAI := "2026-12-05 06:00"
const UPDATE_ID := "upd_20261205"
const UPDATE_MB := 100.0
static func perlu_update() -> bool:
	if belum_rilis() or bool(d.get(UPDATE_ID, false)):
		return false
	var kini := Time.get_datetime_string_from_system(false, true).left(16)
	var up = pengaturan.get("update", {})
	if up is Dictionary and (up as Dictionary).has("aktif"):
		if not bool((up as Dictionary).get("aktif", true)):
			return false
		var mulai := str((up as Dictionary).get("mulai", "")).strip_edges()
		return kini >= (mulai if mulai != "" else UPDATE_MULAI)
	return kini >= UPDATE_MULAI

static func perbaikan_sekarang() -> Dictionary:
	if dev():
		return {}
	var pb = pengaturan.get("perbaikan", {})
	if pb is Dictionary and (pb as Dictionary).has("aktif"):
		if bool((pb as Dictionary).get("aktif", false)):
			return {
				"mulai": str((pb as Dictionary).get("mulai", "")),
				"selesai": str((pb as Dictionary).get("selesai", "")),
				"ket": str((pb as Dictionary).get("ket", "Server sedang dalam perbaikan")),
			}
		return {}
	var kini := Time.get_datetime_string_from_system(false, true).left(16)
	for j in PERBAIKAN:
		if kini >= str(j[0]) and (str(j[1]) == "" or kini <= str(j[1])):
			return {"mulai": j[0], "selesai": j[1], "ket": j[2]}
	return {}

static func terverifikasi() -> bool:
	return bool(d.get("verifikasi", false))


static func boost_aktif(jenis: String) -> bool:
	var b: Dictionary = d.get("boost", {})
	return float(b.get(jenis, 0.0)) > Time.get_unix_time_from_system()

static func tambah_boost(jenis: String, detik: float) -> void:
	if not (d.get("boost") is Dictionary):
		d.boost = {}
	var mulai := maxf(float(d.boost.get(jenis, 0.0)), Time.get_unix_time_from_system())
	d.boost[jenis] = mulai + detik


static func atur(k: String, bawaan = null):
	muat()
	var a: Dictionary = d.get("atur", {})
	return a.get(k, bawaan)

static func atur_set(k: String, v) -> void:
	if not d.has("atur") or not (d.atur is Dictionary):
		d.atur = {}
	d.atur[k] = v

static func atur_hapus(k: String) -> void:
	if d.has("atur"):
		d.atur.erase(k)



static func pakaian(g := "") -> Dictionary:
	muat()
	if g == "":
		g = d.gender
	var semua: Dictionary = d.get("pakaian", {})
	var p: Dictionary = semua.get(g, {})
	var dasar: String = d.outfit if d.outfit != "" and g == d.gender else "Base"
	var ganti: Dictionary = set_pakaian(g, dasar)[6]
	var hasil := {}
	for b in BAGIAN_BAJU:
		hasil[b] = p.get(b, ganti.get(b, dasar))

	if p.has("Hair") and not p.has("Head"):
		hasil["Head"] = p.Hair
	return hasil

static func pakai_bagian(g: String, bagian: String, outfit: String) -> void:
	if not (d.get("pakaian") is Dictionary):
		d.pakaian = {}
	var p: Dictionary = d.pakaian.get(g, {})
	p[bagian] = outfit
	d.pakaian[g] = p


static func avatar() -> String:
	muat()
	var a := str(d.get("avatar", ""))
	return a if UISigma.ada(a) else "SG_Icon_Avatar_Normal"

static func banner() -> String:
	muat()
	var b := str(d.get("banner", ""))
	return b if UISigma.ada(b) and not b.ends_with("_Default") else "SG_UI_Chat_Horn_FG_01"

## Gelembung chat (Callsign Mini) sesuai title/callsign yang dipakai; banner lain = gelembung standar.
static func callsign_mini(b := "") -> String:
	if b == "":
		muat()
		b = str(d.get("banner", ""))
	var m := b.replace("SG_Icon_Callsign_", "SG_Icon_Callsign_Min_")
	return m if m != b and UISigma.ada(m) else "SG_Icon_callsign_briefbg_Default"

## Semua gerbang fitur dibaca dari unlock server; default dari ServerConfig / config/pengaturan.
const PESAN_KUNCI := "Fitur ini sedang dikunci oleh Limited Studio"
static func mode_dikunci(m: String) -> bool:
	if dev():
		return false
	match m:
		"fo":
			return not kunci_terbuka("fo")
		"duel", "lone_wolf":
			return not kunci_terbuka("lone_wolf")
		"pve", "training":
			return not kunci_terbuka("training")
		"pvp":
			return not kunci_terbuka("pvp")
		"tdm":
			return not kunci_terbuka("tdm")
		"fo_rank":
			return not kunci_terbuka("fo_rank")
	return false

static func halaman_dikunci(h) -> bool:
	var kunci := ""
	if h is KarakterSigma:
		kunci = "hero"
	elif h is TokoSigma:
		kunci = "toko"
	elif h is EventSigma:
		kunci = "event"
	elif h is PassSigma:
		kunci = "pass"
	elif h is ArmorySigma:
		kunci = "senjata"
	elif h is VaultSigma:
		kunci = "brankas"
	elif h is SuratSigma:
		kunci = "surat"
	if kunci != "":
		return not kunci_terbuka(kunci)
	return false

static func muat_ulang() -> void:
	_dimuat = false
	muat()

static func _muat_cadangan() -> void:
	for path in [CADANGAN, CADANGAN + ".tmp"]:
		if not FileAccess.file_exists(path):
			continue
		var f := FileAccess.open(path, FileAccess.READ)
		if f == null:
			continue
		var teks := f.get_as_text()
		f.close()
		var j = JSON.parse_string(teks)
		if not (j is Dictionary):
			continue
		var p = (j as Dictionary).get("pemain", null)
		if not (p is Dictionary):
			continue
		for k in (p as Dictionary):
			var v = (p as Dictionary)[k]
			if d.has(k):
				d[k] = v
		return

static func simpan() -> void:
	simpan_lokal()
	var tree := Engine.get_main_loop() as SceneTree
	if tree != null:
		var srv = tree.root.get_node_or_null("ServerSigma")
		if srv != null and srv.has_method("tandai_berubah"):
			srv.call("tandai_berubah")

static func simpan_lokal() -> void:
	var c := ConfigFile.new()
	for k in d:
		if k != "hasil":
			c.set_value("pemain", k, d[k])
	c.save(FILE)
	var tree := Engine.get_main_loop() as SceneTree
	if tree != null:
		var srv = tree.root.get_node_or_null("ServerSigma")
		if srv != null and srv.has_method("tandai_cadangan"):
			srv.call("tandai_cadangan")

static func hapus_lokal() -> void:
	for path in [ProjectSettings.globalize_path(FILE), CADANGAN, CADANGAN + ".tmp"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	d = bawaan()
	_dimuat = false

static func reset() -> void:
	d = bawaan()
	simpan()

static func exp_level() -> int:
	return 100 + (int(d.level) - 1) * 50


static func tambah_exp(n: int) -> int:
	var naik := 0
	d.exp = int(d.exp) + n
	while int(d.exp) >= exp_level():
		d.exp = int(d.exp) - exp_level()
		d.level = int(d.level) + 1
		naik += 1
	return naik



const TINGGI_UI := 600


static func atur_layar(tree: SceneTree) -> void:
	var w := tree.root
	tree.quit_on_go_back = false
	w.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	w.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	w.content_scale_size = Vector2i(roundi(TINGGI_UI * 16.0 / 9.0), TINGGI_UI)
	if OS.has_feature("mobile"):
		DisplayServer.screen_set_orientation(DisplayServer.SCREEN_SENSOR_LANDSCAPE)
		# layar penuh (immersive): status bar HP tidak menutupi tab/HUD
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


static func ke_scene(tree: SceneTree, path: String, props := {}) -> void:
	var p := PemuatSigma.new()
	tree.root.add_child(p)
	p.mulai(path, props)


## Nama pemain BOT Fight Out: dibuat sekali di layar pra-tanding, dipakai sama persis di dalam match.
static var bot_fo := {}
const NAMA_LAWAN := ["SYNO", "Ryuu_77", "KaiZen", "Mochi", "Draven", "NekoXD", "Bayu_ID", "Senja", "Ghost88", "LuluChan",
	"Arkan", "Rexx", "Kirana", "ZeroTwo", "Vexo", "Nobu", "Tirta", "Lynx", "Aero", "Juno"]

static func buat_bot_fo() -> Dictionary:
	var teman: Array = TemanSigma.DAFTAR.map(func(t): return t[0])
	teman.shuffle()
	var lawan: Array = NAMA_LAWAN.duplicate()
	lawan.shuffle()
	var rupa := func(n: String) -> Dictionary:
		var g: String = ["Male", "Female"].pick_random()
		return {"nama": n, "gender": g, "outfit": Array(SigmaKarakter.daftar_outfit(g)).pick_random(), "pakaian": {}}
	bot_fo = {"teman": teman.slice(0, 3).map(rupa), "musuh": lawan.slice(0, 4).map(rupa)}
	return bot_fo

static func props_arena() -> Dictionary:

	var p := {"gender": d.gender, "outfit": d.outfit, "pakaian": pakaian(), "senjata_utama": "", "senjata_kedua": ""}
	if d.mode == "fo" or d.mode == "fo_rank":
		if bot_fo.is_empty():
			buat_bot_fo()
		p.merge({"kota": d.kota, "jumlah_musuh": 4, "jumlah_teman": 3, "akurasi_bot": d.akurasi_bot, "fight_out": true, "nama_bot": bot_fo})
	elif d.mode == "tdm":
		p.merge({"kota": d.kota, "jumlah_musuh": 4, "jumlah_teman": 3, "akurasi_bot": d.akurasi_bot})
	elif d.mode == "pvp":
		p.merge({"kota": d.kota, "jumlah_musuh": d.jumlah_musuh, "jumlah_teman": d.jumlah_teman, "akurasi_bot": d.akurasi_bot})
	elif d.mode == "duel":
		p.merge({"format": str(d.get("duel_format", "1v1")), "akurasi_bot": d.akurasi_bot, "peta_nama": str(d.get("peta_duel", "bounce_park"))})
	return p

static func path_arena() -> String:
	if d.mode == "duel":
		return ARENA_DUEL
	if d.mode == "fo" or d.mode == "fo_rank" or d.mode == "tdm":
		return ARENA_PVP
	if d.mode == "pvp":
		return PULAU_TUNGGU if ResourceLoader.exists(PULAU_TUNGGU) else ARENA_PVP
	return ARENA_LATIHAN
