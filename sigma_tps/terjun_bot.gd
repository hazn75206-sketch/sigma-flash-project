extends Node
class_name TerjunBot






signal mendarat(bot: BotTPS)

const DIR: = "res://sigma_tps/terjun/"
const TURUN_BEBAS: = 38.0
const LAJU_BEBAS: = 34.0
const TURUN_PARASUT: = 7.0
const LAJU_PARASUT: = 9.0
const TINGGI_BUKA: = 55.0

var bot: BotTPS
var pesawat: Node3D
var waktu_keluar: = 5.0
var tujuan: = Vector3.ZERO
var ikut: Node3D
var geser: = Vector3.ZERO
var boleh_jalan: Callable

var fase: = "pesawat"
var _t: = 0.0
var _tanah: = - INF
var _t_cek: = 0.0
var _parasut: Node3D
var _tag: Label
static var _lapisan: CanvasLayer
const NAMA_PENERJUN: = false
const WARNA_TEMAN: = Color(0.35, 0.8, 1.0)
const WARNA_MUSUH: = Color(1.0, 1.0, 1.0, 0.9)

func _ready() -> void :
	bot.dikendalikan = true
	bot.set_meta("terjun", true)
	bot.visible = false
	bot.velocity = Vector3.ZERO
	if bot._col:
		bot._col.disabled = true
	bot.muat_lib("VehicleParachute")
	for n in ["Parachute_Idle", "Parachute_F", "Parachute_SkyDivingMin", "Parachute_SkyDivingMax"]:
		var a: = bot.anim(n)
		if a != "":
			bot.ap.get_animation(a).loop_mode = Animation.LOOP_LINEAR


func keluar() -> void :
	if fase != "pesawat" or not is_instance_valid(bot):
		return
	fase = "terjun"
	var p: = pesawat.global_position if is_instance_valid(pesawat) else bot.global_position
	bot.global_position = p + Vector3(randf_range(-4, 4), -3.0, randf_range(-4, 4))
	bot.visible = true
	bot._main(bot.anim("Parachute_SkyDivingMin"), 0.2)
	if NAMA_PENERJUN:
		_buat_tag()



func _buat_tag() -> void :
	if not is_instance_valid(_lapisan):
		_lapisan = CanvasLayer.new()
		_lapisan.layer = 4
		bot.get_parent().add_child(_lapisan)
	_tag = Label.new()
	var teman: = bot.tim == 0
	_tag.text = bot.nama_tampil
	_tag.add_theme_color_override("font_color", WARNA_TEMAN if teman else WARNA_MUSUH)
	_tag.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	_tag.add_theme_constant_override("outline_size", 5)
	_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if UISigma.font():
		_tag.add_theme_font_override("font", UISigma.font())
	_lapisan.add_child(_tag)

func _perbarui_tag() -> void :
	if not is_instance_valid(_tag):
		return
	var cam: = bot.get_viewport().get_camera_3d()
	var titik: = bot.global_position + Vector3(0, 2.4 * PrajuritTPS.SKALA if fase == "parasut" else 1.4 * PrajuritTPS.SKALA, 0)
	if cam == null or cam.is_position_behind(titik):
		_tag.visible = false
		return
	var d: = cam.global_position.distance_to(titik)
	_tag.visible = d < 900.0
	var uk: = int(clampf(20.0 - d / 45.0, 11.0, 20.0))
	_tag.add_theme_font_size_override("font_size", uk)
	_tag.text = bot.nama_tampil + ("  %dm" % int(d) if bot.tim == 0 else "")
	_tag.size = _tag.get_minimum_size()
	_tag.position = cam.unproject_position(titik) - Vector2(_tag.size.x * 0.5, _tag.size.y)

func _physics_process(delta: float) -> void :
	if not is_instance_valid(bot) or not bot.hidup:
		if is_instance_valid(_tag):
			_tag.queue_free()
		queue_free()
		return
	_t += delta
	match fase:
		"pesawat":
			if is_instance_valid(pesawat):
				bot.global_position = pesawat.global_position
			if ikut == null and _t >= waktu_keluar:
				keluar()
			elif is_instance_valid(ikut) and is_instance_valid(pesawat) and ikut.global_position.y < pesawat.global_position.y - 12.0:
				keluar()
		"terjun", "parasut":
			_terbang(delta)
			_perbarui_tag()
		"tunggu":
			if boleh_jalan.is_valid() and boleh_jalan.call():
				_lepas()

func _terbang(delta: float) -> void :
	var target: = tujuan
	if is_instance_valid(ikut):
		target = ikut.global_position + geser
	var pos: = bot.global_position
	var datar: = Vector3(target.x - pos.x, 0, target.z - pos.z)
	var parasut: = fase == "parasut"
	var laju: = (LAJU_PARASUT if parasut else LAJU_BEBAS) * clampf(datar.length() / 30.0, 0.15, 1.0)
	if not parasut and _tanah > - INF:

		var sisa_waktu: = maxf(pos.y - _tanah - TINGGI_BUKA, 0.0) / TURUN_BEBAS + TINGGI_BUKA / TURUN_PARASUT * 0.5
		laju = clampf(datar.length() / maxf(sisa_waktu, 0.5), laju, 90.0)
	var gerak: = datar.normalized() * laju if datar.length() > 0.5 else Vector3.ZERO
	pos += gerak * delta
	pos.y -= (TURUN_PARASUT if parasut else TURUN_BEBAS) * delta
	if gerak.length() > 0.5:
		bot.rotation.y = lerp_angle(bot.rotation.y, atan2(gerak.x, gerak.z), minf(1.0, delta * 3.0))
	bot.global_position = pos

	_t_cek -= delta
	if _t_cek <= 0.0:
		_t_cek = 0.25
		_tanah = _cari_tanah(pos)
	var tinggi: = pos.y - _tanah
	if not parasut and tinggi < TINGGI_BUKA:
		_buka_parasut()
	elif parasut:
		bot._main(bot.anim("Parachute_F" if gerak.length() > 2.0 else "Parachute_Idle"), 0.3)
	if tinggi <= 0.2:
		bot.global_position.y = _tanah
		_mendarat()

func _cari_tanah(pos: Vector3) -> float:
	var ruang: = bot.get_world_3d().direct_space_state
	var q: = PhysicsRayQueryParameters3D.create(pos, pos - Vector3(0, 600, 0))
	q.exclude = [bot.get_rid()]
	var h: = ruang.intersect_ray(q)
	if not h.is_empty():
		return (h.position as Vector3).y
	var n: = NavigationServer3D.map_get_closest_point(bot.get_world_3d().navigation_map, pos)
	return n.y if n != Vector3.ZERO else TerjunTPS.LAUT

func _buka_parasut() -> void :
	fase = "parasut"
	if ResourceLoader.exists(DIR + "parasut.glb"):
		_parasut = load(DIR + "parasut.glb").instantiate()
		bot.add_child(_parasut)
		var ab: = AABB()
		var ada: = false
		for mi in _parasut.find_children("*", "MeshInstance3D", true, false):
			var b: AABB = bot.global_transform.affine_inverse() * mi.global_transform * mi.get_aabb()
			ab = b if not ada else ab.merge(b)
			ada = true
		if ada:
			var s: = 3.6 * PrajuritTPS.SKALA / maxf(maxf(ab.size.x, ab.size.z), 0.001)
			_parasut.scale *= s
			var c: = ab.get_center() * s
			_parasut.position += Vector3( - c.x, 0.85 * PrajuritTPS.SKALA - ab.position.y * s, - c.z)
	bot._main(bot.anim("Parachute_Open"), 0.12)

func _mendarat() -> void :
	if is_instance_valid(_parasut):
		var k: = _parasut
		var tw: = k.create_tween().set_parallel()
		tw.tween_property(k, "scale", Vector3(k.scale.x * 1.1, k.scale.y * 0.05, k.scale.z * 1.1), 0.5)
		tw.chain().tween_callback(k.queue_free)
		_parasut = null
	if is_instance_valid(_tag):
		_tag.queue_free()
	var a: = bot.anim("JumpLanding_Base")
	bot._main(a if a != "" else bot.anim("Jump_Land_Base"), 0.05)
	fase = "tunggu"
	if not boleh_jalan.is_valid() or boleh_jalan.call():
		get_tree().create_timer(0.5).timeout.connect(_lepas)

func _lepas() -> void :
	if fase == "darat" or not is_instance_valid(bot):
		return
	fase = "darat"
	bot.dikendalikan = false
	bot.remove_meta("terjun")
	if bot._col:
		bot._col.disabled = false
	bot.titik_aman = bot.global_position
	mendarat.emit(bot)
	queue_free()
