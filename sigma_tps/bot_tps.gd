extends PrajuritTPS
class_name BotTPS



@export var jarak_lihat := 40.0
@export var sudut_lihat := 150.0
@export var akurasi := 0.55
@export var waktu_reaksi := 0.55
@export var area_patroli := AABB(Vector3(-20, -5, -20), Vector3(40, 20, 40))

const SENJATA_BOT := ["primary/SCAR", "primary/AK47", "primary/M4A1", "primary/UMP45", "primary/MP40", "primary/M1014", "primary/M1887", "primary/Groza", "primary/FAMAS"]

var agent: NavigationAgent3D
var musuh: PrajuritTPS
var status := "patroli"
var _pos_terakhir := Vector3.ZERO
var _t_pikir := 0.0
var _t_reaksi := 0.0
var _t_hilang := 0.0
var _peluru_burst := 0
var _t_jeda_burst := 0.0
var _arah_strafe := 1.0
var _t_strafe := 0.0
var _tujuan := Vector3.ZERO
var _punya_tujuan := false
var _t_macet := 0.0

func _ready() -> void:
	if senjata_utama == "primary/SCAR":
		senjata_utama = SENJATA_BOT.pick_random()
	super._ready()
	agent = NavigationAgent3D.new()
	agent.path_desired_distance = 0.5
	agent.target_desired_distance = 0.8
	agent.radius = 0.2 * SKALA
	agent.height = 1.0 * SKALA
	agent.max_speed = kecepatan_lari
	add_child(agent)
	terluka.connect(_on_terluka)
	_t_pikir = randf() * 0.3



func _mata() -> Vector3:
	return global_position + Vector3(0, 0.82 * SKALA, 0)

func _bisa_lihat(m: PrajuritTPS, cek_sudut := true) -> bool:
	if m == null or not m.hidup:
		return false
	var target := m.global_position + Vector3(0, 0.6 * SKALA, 0)
	var d := target - _mata()
	if d.length() > jarak_lihat:
		return false
	if cek_sudut:
		var depan := global_basis.z
		var datar := Vector3(d.x, 0, d.z).normalized()
		if rad_to_deg(depan.angle_to(datar)) > sudut_lihat * 0.5:
			return false
	if SkillTPS.Asap.menghalangi(get_tree(), _mata(), target):
		return false
	var q := PhysicsRayQueryParameters3D.create(_mata(), target)
	q.exclude = [get_rid()] + (skill.rid_kecuali() if skill else [])
	var h := get_world_3d().direct_space_state.intersect_ray(q)
	return h.is_empty() or h.collider == m

func _cari_musuh() -> PrajuritTPS:
	var terbaik: PrajuritTPS = null
	var jarak := INF
	for n in get_tree().get_nodes_in_group("prajurit"):
		var p := n as PrajuritTPS
		if p == null or p == self or p.tim == tim or not p.hidup or p.tumbang or not p.visible or p.has_meta("terjun"):
			continue
		var dd := global_position.distance_to(p.global_position)
		if dd < jarak and _bisa_lihat(p):
			jarak = dd
			terbaik = p
	return terbaik

func _on_terluka(_dmg: int, dari: Node) -> void:

	if dari is PrajuritTPS and (dari as PrajuritTPS).hidup:
		_pos_terakhir = (dari as PrajuritTPS).global_position
		if musuh == null:
			musuh = dari
			status = "kejar"

	if gloo > 0 and dari is Node3D and hp < hp_maks * 0.7 and randf() < 0.35:
		var ke: Vector3 = (dari as Node3D).global_position - global_position
		ke.y = 0.0
		if ke.length() > 3.0:
			rotation.y = atan2(ke.x, ke.z)
			pasang_gloo()
	if hp < hp_maks * 0.35 and status != "berlindung" and randf() < 0.6:
		_mulai_berlindung()



func _pikir() -> void:
	var lihat := _cari_musuh()
	if menolong:
		if lihat and global_position.distance_to(lihat.global_position) < 15.0:
			batal_tolong()
		else:
			return
	if tumbang:
		status = "patroli"
		return
	_pikir_skill(lihat)

	if lihat == null and status in ["patroli", "kejar", "tolong"]:
		var t := teman_tumbang_dekat(40.0)
		if t:
			if global_position.distance_to(t.global_position) < 1.6:
				mulai_tolong(t)
				return
			status = "tolong"
			_set_tujuan(t.global_position)
			return
		elif status == "tolong":
			status = "patroli"
	if lihat:
		if musuh != lihat or status in ["patroli", "kejar"]:
			_t_reaksi = waktu_reaksi * randf_range(0.7, 1.4)
		musuh = lihat
		_pos_terakhir = lihat.global_position
		_t_hilang = 0.0
		if status != "berlindung":
			status = "serang"
	elif status == "serang":
		status = "kejar"
		_set_tujuan(_pos_terakhir)
	if status == "kejar":
		_t_hilang += 0.25
		if _t_hilang > 8.0 or (agent.is_navigation_finished() and _punya_tujuan):
			status = "patroli"
			musuh = null
			_punya_tujuan = false
	if status == "berlindung" and agent.is_navigation_finished():
		if isi[slot] < kapasitas[slot]:
			_mulai_reload()
		if not _reload:
			status = "serang" if lihat else "patroli"
	if status == "patroli" and (not _punya_tujuan or agent.is_navigation_finished()):
		_set_tujuan(_titik_acak())

	if status != "serang" and isi[slot] < kapasitas[slot] * 0.5 and _bersenjata():
		_mulai_reload()

func _set_tujuan(p: Vector3) -> void:
	_tujuan = p
	_punya_tujuan = true
	agent.target_position = p

func _titik_acak() -> Vector3:
	var p := area_patroli.position + Vector3(randf() * area_patroli.size.x, 0, randf() * area_patroli.size.z)
	var peta := get_world_3d().navigation_map
	return NavigationServer3D.map_get_closest_point(peta, p)

func _mulai_berlindung() -> void:
	if musuh == null:
		return
	var peta := get_world_3d().navigation_map
	var mata_musuh := musuh.global_position + Vector3(0, 0.8 * SKALA, 0)
	for i in 10:
		var c := global_position + Vector3(randf_range(-9, 9), 0, randf_range(-9, 9))
		c = NavigationServer3D.map_get_closest_point(peta, c)
		var q := PhysicsRayQueryParameters3D.create(mata_musuh, c + Vector3(0, 0.5 * SKALA, 0))
		q.exclude = [musuh.get_rid(), get_rid()]
		if not get_world_3d().direct_space_state.intersect_ray(q).is_empty():
			status = "berlindung"
			jongkok = false
			_set_tujuan(c)
			return



func _baca_input(delta: float) -> void:
	_t_pikir -= delta
	if _t_pikir <= 0.0:
		_t_pikir = 0.22 + randf() * 0.08
		_pikir()
	masuk_tembak = false
	bidik = false
	var gerak := Vector3.ZERO
	match status:
		"patroli", "kejar", "berlindung", "tolong":
			gerak = _arah_navigasi()
			if status == "patroli":
				gerak *= 0.55
		"serang":
			bidik = true
			var jarak := global_position.distance_to(musuh.global_position) if musuh else 0.0
			_t_strafe -= delta
			if _t_strafe <= 0.0:
				_t_strafe = randf_range(0.6, 1.6)
				_arah_strafe = [-1.0, 1.0, 0.0].pick_random()
			var ke_musuh := (musuh.global_position - global_position) if musuh else Vector3.FORWARD
			ke_musuh.y = 0
			var samping := ke_musuh.normalized().cross(Vector3.UP) * _arah_strafe
			gerak = samping * 0.6
			if jarak > jarak_lihat * 0.6:
				gerak += ke_musuh.normalized() * 0.5
			elif jarak < 4.0:
				gerak -= ke_musuh.normalized() * 0.4
			_t_reaksi -= delta
			_t_jeda_burst -= delta
			if _t_reaksi <= 0.0 and _t_jeda_burst <= 0.0 and musuh and musuh.hidup:
				masuk_tembak = true
				if _jeda_tembak <= 0.0:
					_peluru_burst += 1
					if _peluru_burst >= randi_range(3, 7):
						_peluru_burst = 0
						_t_jeda_burst = randf_range(0.3, 0.9)

	if gerak.length() > 0.3 and is_on_floor() and Vector2(velocity.x, velocity.z).length() < 0.15:
		_t_macet += delta
		if _t_macet > 0.8:
			_t_macet = 0.0
			_lompat()
			if status == "patroli":
				_set_tujuan(_titik_acak())
	else:
		_t_macet = 0.0
	masuk_arah = gerak.limit_length(1.0)

func _arah_navigasi() -> Vector3:
	if not _punya_tujuan or agent.is_navigation_finished():
		return Vector3.ZERO
	var nxt := agent.get_next_path_position()
	var d := nxt - global_position
	d.y = 0
	return d.normalized() if d.length() > 0.05 else Vector3.ZERO



func _target_titik() -> Vector3:
	if musuh == null:
		return _mata() + global_basis.z
	return musuh.global_position + Vector3(0, randf_range(0.45, 0.85), 0)

func _titik_bidik_laras() -> Vector3:
	if is_instance_valid(musuh):
		return musuh.global_position + Vector3(0, 0.65, 0)
	return super._titik_bidik_laras()

func _yaw_bidik() -> float:
	var d := _target_titik() - global_position
	return atan2(d.x, d.z)

func _pitch_bidik() -> float:
	var d := _target_titik() - _mata()
	return atan2(d.y, Vector2(d.x, d.z).length())

func _sinar() -> Array:
	var asal := _mata()
	var d := (_target_titik() - asal)
	var jarak := d.length()

	var gerak_musuh := Vector2(musuh.velocity.x, musuh.velocity.z).length() if musuh else 0.0
	var galat := (1.0 - akurasi) * (0.03 + jarak * 0.004 + gerak_musuh * 0.02)
	var arah := (d.normalized() + Vector3(randf_range(-galat, galat), randf_range(-galat, galat) * 0.6, randf_range(-galat, galat))).normalized()
	return [asal, arah]


func _pikir_skill(lihat: PrajuritTPS) -> void:
	if skill and lihat and skill.hero == "Aegis" and skill.tameng_aktif():

		if global_position.distance_to(lihat.global_position) < 7.0 and randf() < 0.25:
			skill.pakai()
		return
	if skill == null or not skill.siap() or lihat == null:
		return
	var d := global_position.distance_to(lihat.global_position)
	match skill.hero:
		"Kyle", "Zero":
			if hp < hp_maks * 0.6 or randf() < 0.05:
				skill.pakai()
		"Hotline":
			if hp > 30 and randf() < 0.08:
				skill.pakai()
		"Smash", "Tanya":
			if d < 22.0 and randf() < 0.12:
				skill.pakai()
		"Tutu":
			if hp < hp_maks * 0.5 and randf() < 0.3:
				skill.pakai()
		"Aegis":
			if hp < hp_maks * 0.7 or randf() < 0.05:
				skill.pakai()
