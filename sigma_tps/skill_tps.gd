extends Node
class_name SkillTPS







const DIR: = "res://sigma_tps/skill/"
const DATA: = {
	"Kyle": {"nama": "Safeguard", "ikon": "SG_UI_Icon_Skill_SD", "hud": "SG_UI_Icon_Skill_Hud_SD", "cd": 40.0, 
		"ket": "Membuat perisai berjari-jari 3 m yang tidak bisa ditembus serangan selama 6 detik.", 
		"pasif": "Strong Will", "ket_pasif": "Kerusakan dari musuh berkurang 10% (kecuali di kepala)."}, 
	"Zero": {"nama": "Sub-Zero", "ikon": "SG_UI_Icon_Skill_ChangeShield", "hud": "SG_UI_Icon_Skill_Hud_ChangeShield", "cd": 45.0, 
		"ket": "Memanggil perisai magnet (300 HP, 8 detik) yang mendorong musuh keluar dari jangkauannya.", 
		"pasif": "Aerodynamics", "ket_pasif": "Tidak menerima kerusakan maupun guncangan saat jatuh dari ketinggian (termasuk terjun payung)."}, 
	"Smash": {"nama": "Terminal Velocity", "ikon": "SG_UI_Icon_Skill_BusterBall", "hud": "SG_UI_Icon_Skill_Hud_BusterBall", "cd": 30.0, 
		"ket": "Melempar bola yang meledak saat mengenai musuh dan memberi 40-80 kerusakan.", 
		"pasif": "Warlord", "ket_pasif": "Musuh yang terkena serangan ditandai selama 3 detik."}, 
	"Hotline": {"nama": "Stimulant", "ikon": "SG_ui_icon_skill_Excitant", "hud": "SG_ui_icon_skill_Hud_Excitant", "cd": 30.0, 
		"ket": "Mengorbankan 10 HP untuk menambah kecepatan gerak 30% selama 6 detik.", 
		"pasif": "Hypermetabolism", "ket_pasif": "5 detik setelah lepas dari pertempuran, pulih 3 HP per detik selama 8 detik."}, 
	"Tutu": {"nama": "Smoke Expert", "ikon": "SG_UI_Icon_Skill_SkillSmoke", "hud": "SG_UI_Icon_Skill_Hud_SkillSmoke", "cd": 35.0, 
		"ket": "Melempar granat asap yang membentuk kabut berjari-jari 5 m selama 10 detik.", 
		"pasif": "Quick Pace", "ket_pasif": "Kecepatan gerak +15% selama 2 detik saat terkena serangan."}, 
	"Tanya": {"nama": "Cluster Strike", "ikon": "SG_UI_Icon_Skill_CBU", "hud": "SG_UI_Icon_Skill_Hud_CBU", "cd": 40.0, 
		"ket": "Melempar bom tandan: 12 kerusakan tiap 0,5 detik dalam radius 4 m selama 4 detik.", 
		"pasif": "Ordnance Specialist", "ket_pasif": "Bom dilempar lebih jauh, cepat, dan akurat."}, 
	"Aegis": {"nama": "Rush Shield", "ikon": "SG_UI_Icon_Skill_SD", "hud": "SG_UI_Icon_Skill_Hud_SD", "cd": 35.0, 
		"ket": "Membentuk perisai di depan selama 5 detik yang menahan kerusakan. Tekan SKILL lagi untuk menerjang ke depan dan memberi 40 kerusakan saat menabrak.", 
		"pasif": "Iron Back", "ket_pasif": "Saat diserang dari belakang, kerusakan dari arah itu berkurang 30%."}, 
}
const TAMENG_DETIK: = 5.0
const TERJANG_DMG: = 40
const IRON_BACK: = 0.3

signal dipakai

var hero: = ""
var sisa: = 3.0
var p: PrajuritTPS
var _cepat: = 0.0
var _kali: = 1.0
var _t_aman: = 0.0
var _t_pulih: = 0.0
var _pulih_sisa: = 0.0
var _tameng: Tameng
var _terjang: = 0.0
var _arah_terjang: = Vector3.ZERO
var _kena_terjang: = []

static func punya(h: String) -> bool:
	return DATA.has(h)

func _ready() -> void :
	p = get_parent() as PrajuritTPS
	p.terluka.connect(_on_terluka)

func siap() -> bool:
	return sisa <= 0.0 and p.hidup and not p.tumbang and p.menolong == null


func kali_cepat() -> float:
	return _kali if _cepat > 0.0 else 1.0


func ubah_dmg(dmg: int, kepala: bool, dari: Node = null) -> int:
	if hero == "Kyle" and not kepala:
		return maxi(1, roundi(dmg * 0.9))
	if hero == "Aegis" and is_instance_valid(dari) and dari is Node3D:
		var ke: Vector3 = (dari as Node3D).global_position - p.global_position
		ke.y = 0.0
		if ke.length() > 0.1 and ke.normalized().dot(p.global_basis.z) < -0.3:
			return maxi(1, roundi(dmg * (1.0 - IRON_BACK)))
	return dmg


func tameng_aktif() -> bool:
	return is_instance_valid(_tameng)


func rid_kecuali() -> Array:
	return [_tameng.get_rid()] if is_instance_valid(_tameng) else []


func saat_mengenai(target: Object) -> void :
	if hero == "Smash" and target is PrajuritTPS and (target as PrajuritTPS).hidup:
		_tandai(target)

func _on_terluka(_dmg: int, _dari: Node) -> void :
	_t_aman = 0.0
	_pulih_sisa = 0.0
	if hero == "Tutu" and (_cepat <= 0.0 or _kali < 1.15):
		_cepat = 2.0
		_kali = 1.15
		_suara("SFX_Skill_Hit_Speedup", -6.0)

func _physics_process(delta: float) -> void :
	if sisa > 0.0:
		sisa -= delta
	_cepat -= delta
	if _terjang > 0.0:
		_terjang -= delta
		if p.hidup and not p.tumbang:
			p.move_and_collide(_arah_terjang * 14.0 * delta)
			var depan: = p.global_position + _arah_terjang * 0.7 * PrajuritTPS.SKALA + Vector3(0, 0.5, 0)
			for m in musuh_dalam(p, depan, 1.1):
				if not _kena_terjang.has(m):
					_kena_terjang.append(m)
					suara_di(m.global_position, "BountyHunter_Shield_Hit")
					m.kena_ledakan(TERJANG_DMG, p)
					if m.hidup:
						m.global_position += _arah_terjang * 1.5
	if hero == "Hotline" and p.hidup and not p.tumbang:
		_t_aman += delta
		if _t_aman >= 5.0 and _t_aman - delta < 5.0:
			_pulih_sisa = 8.0
		if _pulih_sisa > 0.0 and p.hp < p.hp_maks:
			_pulih_sisa -= delta
			_t_pulih += delta * 3.0
			if _t_pulih >= 1.0:
				p.hp = mini(p.hp_maks, p.hp + int(_t_pulih))
				_t_pulih = fmod(_t_pulih, 1.0)


func pakai() -> bool:
	if hero == "Aegis" and is_instance_valid(_tameng):
		if not p.hidup or p.tumbang:
			return false
		_mulai_terjang()
		dipakai.emit()
		return true
	if not siap():
		return false
	sisa = float(DATA[hero].cd)
	var r: Array = p._sinar()
	var arah: Vector3 = (r[1] as Vector3).normalized()
	match hero:
		"Kyle":
			_pasang(Perisai.new(p, 3.0, 6.0, Color(0.25, 0.65, 1.0), 0, false), p.global_position)
			_suara("SFX_Skill_Shield")
		"Zero":
			_pasang(Perisai.new(p, 3.5, 8.0, Color(0.65, 0.35, 1.0), 300, true), p.global_position)
			_suara("SFX_Skill_LiquidWall")
		"Smash":
			_lempar("bola.glb", 1.5, r, 26.0, 0.0, func(pos: Vector3): _ledakan_bola(pos), true)
		"Tanya":
			_lempar("bom_cbu.glb", 7.0, r, 30.0, 1.0, func(pos: Vector3): _pasang(ZonaBom.new(p), pos), false)
		"Tutu":
			_lempar("granat_asap.glb", 5.0, r, 24.0, 1.0, func(pos: Vector3): _pasang(Asap.new(), pos), false)
		"Hotline":
			p.hp = maxi(1, p.hp - 10)
			_cepat = 6.0
			_kali = 1.3
			_suara("SFX_Skill_Speedup_Start")
			_jejak_cepat()
		"Aegis":
			sisa = 0.0
			_tameng = Tameng.new(self, TAMENG_DETIK)
			p.add_child(_tameng)
			_suara("SFX_Skill_Shield")
	dipakai.emit()
	return true



func _dunia() -> Node:
	return p.get_parent()

func _pasang(n: Node3D, pos: Vector3) -> void :
	var d: = _dunia()
	n.position = (d as Node3D).to_local(pos) if d is Node3D else pos
	d.add_child(n)

func _suara(n: String, vol: = 0.0) -> void :
	if PrajuritTPS._S:
		PrajuritTPS._S.main_3d(p.global_position, n, vol, 35.0)

static func suara_di(pos: Vector3, n: String, vol: = 0.0) -> void :
	if PrajuritTPS._S:
		PrajuritTPS._S.main_3d(pos, n, vol, 45.0)


func _lempar(model: String, skala: float, sinar: Array, jarak_maks: float, lengkung: float, saat_jatuh: Callable, kena_musuh: bool) -> void :
	p._main_aksi(p._cari(["Fire_End_Grenade", "Fire_End_ThrowingKnife"]), 0.6)
	_suara("SFX_Grenade_Fire_01", -2.0)
	var dari: Vector3 = sinar[0]
	var arah: Vector3 = (sinar[1] as Vector3).normalized()
	var datar: = Vector3(arah.x, 0, arah.z).normalized()
	var mulai: = p.global_position + Vector3(0, 0.95 * PrajuritTPS.SKALA, 0) + datar * 0.4 * PrajuritTPS.SKALA

	var q: = PhysicsRayQueryParameters3D.create(dari, dari + arah * jarak_maks)
	q.exclude = [p.get_rid()]
	var h: = p.get_world_3d().direct_space_state.intersect_ray(q)
	var tujuan: Vector3 = h.position if h else dari + arah * jarak_maks
	var l: = Lemparan.new()
	l.pelempar = p
	l.model = load(DIR + model)
	l.skala = skala
	if lengkung <= 0.0:
		l.gravitasi = 0.0
		l.kecepatan = (tujuan - mulai).normalized() * 28.0
	else:
		var t: = clampf(mulai.distance_to(tujuan) / 14.0, 0.45, 1.5)
		l.gravitasi = 9.8
		l.kecepatan = (tujuan - mulai) / t + Vector3(0, 0.5 * 9.8 * t, 0)
	l.saat_jatuh = saat_jatuh
	l.meledak_kena_musuh = kena_musuh
	_dunia().add_child(l)
	l.global_position = mulai

func _ledakan_bola(pos: Vector3) -> void :
	suara_di(pos, "SFX_Skill_BusterBall_Explode")
	Efek.ledakan(_dunia(), pos, Color(1.0, 0.55, 0.15), 3.0)
	for m in musuh_dalam(p, pos, 3.0):
		var d: float = (m.global_position + Vector3(0, 0.5, 0)).distance_to(pos)
		m.kena_ledakan(roundi(lerpf(80.0, 40.0, clampf(d / 3.0, 0.0, 1.0))), p)


static func musuh_dalam(pelaku: PrajuritTPS, pos: Vector3, r: float) -> Array:
	var out: = []
	for n in pelaku.get_tree().get_nodes_in_group("prajurit"):
		var m: = n as PrajuritTPS
		if m and m.hidup and m.tim != pelaku.tim and (m.global_position + Vector3(0, 0.5, 0)).distance_to(pos) <= r:
			out.append(m)
	return out

func _tandai(t: PrajuritTPS) -> void :
	var lama: = t.get_node_or_null("TandaWarlord")
	if lama:
		lama.set_meta("sisa", 3.0)
		return
	var l: = Label3D.new()
	l.name = "TandaWarlord"
	l.text = "▼"
	l.font_size = 64
	l.modulate = Color(1, 0.2, 0.15)
	l.outline_size = 10
	l.no_depth_test = true
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.fixed_size = true
	l.pixel_size = 0.0009
	l.position.y = 1.25 * PrajuritTPS.SKALA
	l.set_meta("sisa", 3.0)
	t.add_child(l)
	var tm: = Timer.new()
	tm.wait_time = 0.25
	tm.autostart = true
	l.add_child(tm)
	tm.timeout.connect( func():
		l.set_meta("sisa", float(l.get_meta("sisa")) - 0.25)
		if float(l.get_meta("sisa")) <= 0.0 or not t.hidup:
			l.queue_free())

func _jejak_cepat() -> void :
	var c: = CPUParticles3D.new()
	c.amount = 24
	c.lifetime = 0.5
	c.local_coords = false
	var q: = QuadMesh.new()
	q.size = Vector2(0.12, 0.12)
	var m: = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.3, 1.0, 0.8, 0.8)
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	var gt: = GradientTexture2D.new()
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(0.5, 0.0)
	var gg: = Gradient.new()
	gg.offsets = PackedFloat32Array([0.0, 1.0])
	gg.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	gt.gradient = gg
	m.albedo_texture = gt
	c.mesh = q
	c.material_override = m
	c.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	c.emission_sphere_radius = 0.3
	c.gravity = Vector3.ZERO
	c.scale_amount_min = 0.5
	c.position.y = 0.6
	p.add_child(c)
	p.get_tree().create_timer(6.0).timeout.connect( func(): if is_instance_valid(c): c.queue_free())


func _mulai_terjang() -> void :
	var z: = p.global_basis.z
	_arah_terjang = Vector3(z.x, 0, z.z).normalized()
	_terjang = 0.35
	_kena_terjang.clear()
	_suara("SFX_Skill_Speedup_Start")
	if is_instance_valid(_tameng):
		_tameng.hilang()


func tameng_selesai() -> void :
	_tameng = null
	sisa = float(DATA[hero].cd)





class Tameng extends StaticBody3D:
	const LEBAR_SUDUT: = 1.9
	const JARAK: = 0.85
	const TINGGI: = 1.75
	var skill: SkillTPS
	var lama: = 5.0
	var _mat: ShaderMaterial
	var _mesh: MeshInstance3D
	var _kilat: = 0.0
	var _selesai: = false

	func _init(s: SkillTPS, durasi: float) -> void :
		skill = s
		lama = durasi

	func _ready() -> void :
		collision_layer = 1 << 7
		collision_mask = 0
		var c: = CollisionShape3D.new()
		var b: = BoxShape3D.new()
		b.size = Vector3(1.5, TINGGI, 0.25)
		c.shape = b
		c.position = Vector3(0, TINGGI * 0.5, JARAK)
		add_child(c)
		var st: = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var n: = 16
		for i in n:
			var a0: = - LEBAR_SUDUT * 0.5 + LEBAR_SUDUT * float(i) / n
			var a1: = - LEBAR_SUDUT * 0.5 + LEBAR_SUDUT * float(i + 1) / n
			var p0: = Vector3(sin(a0), 0, cos(a0)) * JARAK
			var p1: = Vector3(sin(a1), 0, cos(a1)) * JARAK
			var n0: = p0.normalized()
			var n1: = p1.normalized()
			var t: = Vector3(0, TINGGI, 0)
			for v in [[p0, n0], [p1, n1], [p1 + t, n1], [p0, n0], [p1 + t, n1], [p0 + t, n0]]:
				st.set_normal(v[1])
				st.add_vertex(v[0])
		_mesh = MeshInstance3D.new()
		_mesh.mesh = st.commit()
		_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_mat = ShaderMaterial.new()
		_mat.shader = load(SkillTPS.DIR + "perisai.gdshader")
		_mat.set_shader_parameter("warna", Color(0.3, 1.0, 0.55))
		_mat.set_shader_parameter("jari", TINGGI)
		_mesh.material_override = _mat
		add_child(_mesh)
		_mesh.scale = Vector3(0.05, 1, 0.05)
		create_tween().tween_property(_mesh, "scale", Vector3.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	func kena_tembak(_dmg: int, titik: Vector3, _penembak: Node) -> bool:
		_kilat = 1.0
		SkillTPS.suara_di(titik, "BountyHunter_Shield_Hit", -8.0)
		return false

	func _physics_process(delta: float) -> void :
		lama -= delta
		_kilat = maxf(0.0, _kilat - delta * 4.0)
		_mat.set_shader_parameter("kilat", _kilat)
		var pm: PrajuritTPS = skill.p if is_instance_valid(skill) else null
		if lama <= 0.0 or pm == null or not pm.hidup or pm.tumbang:
			hilang()

	func hilang() -> void :
		if _selesai:
			return
		_selesai = true
		set_physics_process(false)
		collision_layer = 0
		if is_instance_valid(skill):
			skill.tameng_selesai()
		var t: = create_tween()
		t.tween_property(_mesh, "scale", Vector3(0.05, 1, 0.05), 0.15)
		t.tween_callback(queue_free)


class Lemparan extends Node3D:
	var pelempar: PrajuritTPS
	var model: PackedScene
	var skala: = 1.0
	var kecepatan: = Vector3.ZERO
	var gravitasi: = 9.0
	var saat_jatuh: Callable
	var meledak_kena_musuh: = false
	var _umur: = 0.0

	func _ready() -> void :
		var m: Node3D = model.instantiate()
		m.scale = Vector3.ONE * skala
		add_child(m)

	func _physics_process(delta: float) -> void :
		_umur += delta
		var lama: = global_position
		kecepatan.y -= gravitasi * delta
		var baru: = lama + kecepatan * delta
		rotate_x(delta * 9.0)
		var q: = PhysicsRayQueryParameters3D.create(lama, baru)
		if is_instance_valid(pelempar):
			q.exclude = [pelempar.get_rid()]
		var h: = get_world_3d().direct_space_state.intersect_ray(q)
		if meledak_kena_musuh and is_instance_valid(pelempar):
			for m in SkillTPS.musuh_dalam(pelempar, baru, 0.9):
				_selesai(baru)
				return
		if h:
			_selesai(h.position + h.normal * 0.05)
			return
		global_position = baru
		if _umur > 4.0:
			_selesai(baru)

	func _selesai(pos: Vector3) -> void :
		set_physics_process(false)
		if saat_jatuh.is_valid():
			saat_jatuh.call(pos)
		queue_free()


class Perisai extends StaticBody3D:
	var pemilik: PrajuritTPS
	var jari: = 3.0
	var lama: = 6.0
	var warna: = Color.WHITE
	var hp: = 0
	var dorong: = false
	var _mat: ShaderMaterial
	var _mesh: MeshInstance3D
	var _kilat: = 0.0

	func _init(p: PrajuritTPS, r: float, durasi: float, w: Color, nyawa: int, dorong_musuh: bool) -> void :
		pemilik = p
		jari = r
		lama = durasi
		warna = w
		hp = nyawa
		dorong = dorong_musuh

	func _ready() -> void :
		collision_layer = 1 << 7
		collision_mask = 0
		var c: = CollisionShape3D.new()
		var s: = SphereShape3D.new()
		s.radius = jari
		c.shape = s
		add_child(c)
		_mesh = MeshInstance3D.new()
		var sm: = SphereMesh.new()
		sm.radius = jari
		sm.height = jari
		sm.is_hemisphere = true
		sm.radial_segments = 48
		sm.rings = 16
		_mesh.mesh = sm
		_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_mat = ShaderMaterial.new()
		_mat.shader = load(SkillTPS.DIR + "perisai.gdshader")
		_mat.set_shader_parameter("warna", warna)
		_mat.set_shader_parameter("jari", jari)
		_mesh.material_override = _mat
		add_child(_mesh)
		_mesh.scale = Vector3.ONE * 0.05
		create_tween().tween_property(_mesh, "scale", Vector3.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		add_to_group("perisai_skill")


	func kena_tembak(dmg: int, titik: Vector3, _penembak: Node) -> bool:
		_kilat = 1.0
		SkillTPS.suara_di(titik, "BountyHunter_Shield_Hit", -8.0)
		if hp > 0:
			hp -= dmg
			if hp <= 0:
				SkillTPS.suara_di(global_position, "BountyHunter_Shield_Broken")
				_hilang()
				return true
		return false

	func _physics_process(delta: float) -> void :
		lama -= delta
		_kilat = maxf(0.0, _kilat - delta * 4.0)
		_mat.set_shader_parameter("kilat", _kilat)
		if lama <= 0.0:
			_hilang()
			return
		if dorong and is_instance_valid(pemilik):
			for n in get_tree().get_nodes_in_group("prajurit"):
				var m: = n as PrajuritTPS
				if m == null or not m.hidup or m.tim == pemilik.tim:
					continue
				var d: = m.global_position - global_position
				d.y = 0.0
				if d.length() < jari + 0.3:
					var keluar: = d.normalized() if d.length() > 0.05 else Vector3.FORWARD
					m.global_position += keluar * 6.0 * delta

	func _hilang() -> void :
		set_physics_process(false)
		collision_layer = 0
		var t: = create_tween()
		t.tween_property(_mesh, "scale", Vector3.ONE * 0.05, 0.2)
		t.tween_callback(queue_free)


class Asap extends Node3D:
	const JARI: = 5.0
	var _p: CPUParticles3D

	func _ready() -> void :
		add_to_group("asap")
		set_meta("jari", JARI)
		SkillTPS.suara_di(global_position, "SFX_Skill_Smoke_Start")
		_p = CPUParticles3D.new()
		_p.amount = 46
		_p.lifetime = 4.0
		_p.preprocess = 0.0
		var q: = QuadMesh.new()
		q.size = Vector2(3.4, 3.4)
		var m: = StandardMaterial3D.new()
		m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_texture = load(SkillTPS.DIR + "VFX_Smoke004_Clamp.png")
		m.albedo_color = Color(0.84, 0.87, 0.9, 0.0)


		var tm: = create_tween()
		tm.tween_property(m, "albedo_color:a", 0.85, 0.8)
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_p.mesh = q
		_p.material_override = m
		_p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		_p.emission_sphere_radius = JARI * 0.75
		_p.gravity = Vector3(0, 0.15, 0)
		_p.initial_velocity_min = 0.1
		_p.initial_velocity_max = 0.4
		_p.angle_min = -180.0
		_p.angle_max = 180.0
		_p.scale_amount_min = 0.8
		_p.scale_amount_max = 1.5
		_p.position.y = 1.2
		_p.local_coords = true
		add_child(_p)
		get_tree().create_timer(10.0).timeout.connect( func():
			remove_from_group("asap")
			var tk: = create_tween()
			tk.tween_property(m, "albedo_color:a", 0.0, 2.0)
			tk.tween_callback(queue_free))


	static func menghalangi(tree: SceneTree, a: Vector3, b: Vector3) -> bool:
		for n in tree.get_nodes_in_group("asap"):
			var c: Vector3 = (n as Node3D).global_position + Vector3(0, 1.2, 0)
			var r: float = n.get_meta("jari", 5.0)
			if a.distance_to(c) < r or b.distance_to(c) < r * 0.9:
				return true
			if not Geometry3D.segment_intersects_sphere(a, b, c, r * 0.9).is_empty():
				return true
		return false


class ZonaBom extends Node3D:
	const JARI: = 4.0
	var pemilik: PrajuritTPS
	var _t: = 0.0
	var _sisa: = 4.0

	func _init(p: PrajuritTPS) -> void :
		pemilik = p

	func _ready() -> void :
		var cincin: = MeshInstance3D.new()
		var cm: = CylinderMesh.new()
		cm.top_radius = JARI
		cm.bottom_radius = JARI
		cm.height = 0.04
		cm.radial_segments = 40
		var m: = StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color = Color(1.0, 0.25, 0.1, 0.25)
		cm.material = m
		cincin.mesh = cm
		cincin.position.y = 0.05
		add_child(cincin)
		SkillTPS.suara_di(global_position, "SFX_Skill_StormBomb")

	func _physics_process(delta: float) -> void :
		_sisa -= delta
		_t -= delta
		if _t <= 0.0:
			_t = 0.5
			for i in 2:
				var titik: = global_position + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized() * randf() * JARI
				Efek.ledakan(get_parent(), titik + Vector3(0, 0.3, 0), Color(1.0, 0.5, 0.15), 1.2)
			SkillTPS.suara_di(global_position, "Weapon_Grenade_Explode", -8.0)
			if is_instance_valid(pemilik):
				for mm in SkillTPS.musuh_dalam(pemilik, global_position + Vector3(0, 0.5, 0), JARI):
					mm.kena_ledakan(12, pemilik)
		if _sisa <= 0.0:
			queue_free()


class Efek:
	static func ledakan(induk: Node, pos: Vector3, w: Color, r: float) -> void :
		var kilat: = MeshInstance3D.new()
		var s: = SphereMesh.new()
		s.radius = r * 0.5
		s.height = r
		var m: = StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.albedo_color = w
		s.material = m
		kilat.mesh = s
		kilat.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		kilat.position = (induk as Node3D).to_local(pos) if induk is Node3D else pos
		induk.add_child(kilat)
		kilat.scale = Vector3.ONE * 0.2
		var t: = kilat.create_tween()
		t.set_parallel()
		t.tween_property(kilat, "scale", Vector3.ONE, 0.18)
		t.tween_property(m, "albedo_color:a", 0.0, 0.35)
		t.chain().tween_callback(kilat.queue_free)
		var c: = CPUParticles3D.new()
		c.one_shot = true
		c.amount = 10
		c.lifetime = 0.9
		c.explosiveness = 0.95
		var q: = QuadMesh.new()
		q.size = Vector2(r * 0.6, r * 0.6)
		var sm: = StandardMaterial3D.new()
		sm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		sm.albedo_texture = load(SkillTPS.DIR + "VFX_Smoke003.png")
		sm.albedo_color = Color(1.0, 0.72, 0.4, 0.9)
		sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		c.mesh = q
		c.material_override = sm
		c.direction = Vector3.UP
		c.spread = 70.0
		c.initial_velocity_min = r * 0.8
		c.initial_velocity_max = r * 1.6
		c.gravity = Vector3(0, -1.0, 0)
		c.damping_min = 2.0
		c.damping_max = 3.0
		var tp: = c.create_tween()
		tp.tween_property(sm, "albedo_color", Color(0.5, 0.48, 0.46, 0.0), c.lifetime)
		c.emitting = false
		c.position = (induk as Node3D).to_local(pos) if induk is Node3D else pos
		induk.add_child(c)
		c.restart()
		c.finished.connect(c.queue_free)
