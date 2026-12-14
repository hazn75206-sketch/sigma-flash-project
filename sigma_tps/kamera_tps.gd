extends Node3D
class_name KameraTPS



@export var target: Node3D
@export var tinggi: = 0.82 * 1.8
@export var jarak_normal: = 1.7 * 1.8
@export var jarak_bidik: = 1.1 * 1.8
@export var bahu: = 0.3 * 1.8
@export var fov_normal: = 62.0
@export var fov_bidik: = 45.0


const ATLAS_SCOPE: = "res://sigma_tps/scope/SG_UI_GunSight.png"
const SCOPE: = {
	"holo": [Rect2(1, 1, 254, 272), Vector2(126.5, 82.5), 63.0, 0.2], 
	"reddot": [Rect2(257, 1, 281, 348), Vector2(152.5, 160.0), 81.0, 0.25], 
	"2x": [Rect2(540, 1, 411, 366), Vector2(222.5, 178.2), 103.0, 0.3], 
	"4x": [Rect2(1, 351, 446, 375), Vector2(222.5, 187.1), 109.0, 0.34], 
	"8x": [Rect2(449, 369, 312, 375), Vector2(155.5, 185.2), 89.5, 0.36], 
}

var yaw: = 0.0
var pitch: = -0.2
var bidik: = false
var fov_scope: = 0.0
var scope: = ""
var scope_aktif: = false
var cam: Camera3D
var _pitch_node: Node3D
var _arm: SpringArm3D
var _lapis: CanvasLayer
var _gambar: TextureRect
var _titik: ColorRect
var _scope_tampil: = ""
var _sembunyi: = false
func _ready() -> void :
	top_level = true
	_pitch_node = Node3D.new()
	add_child(_pitch_node)
	_arm = SpringArm3D.new()
	_arm.spring_length = jarak_normal
	_arm.margin = 0.05
	var bola: = SphereShape3D.new()
	bola.radius = 0.08
	_arm.shape = bola
	_pitch_node.add_child(_arm)
	cam = Camera3D.new()
	cam.near = 0.03
	cam.fov = fov_normal
	_arm.add_child(cam)
	cam.current = true
	if target is CollisionObject3D:
		_arm.add_excluded_object((target as CollisionObject3D).get_rid())
	if target:
		global_position = target.global_position + Vector3(0, tinggi, 0)

func set_target(t: Node3D) -> void:
	if _arm:
		if target is CollisionObject3D:
			_arm.remove_excluded_object((target as CollisionObject3D).get_rid())
	target = t
	if _arm and target is CollisionObject3D:
		_arm.add_excluded_object((target as CollisionObject3D).get_rid())
	if target:
		global_position = target.global_position + Vector3(0, tinggi, 0)
		yaw = target.global_rotation.y + PI

func putar(d: Vector2) -> void :
	yaw -= d.x
	pitch = clampf(pitch - d.y, deg_to_rad(-70), deg_to_rad(50))


func depan_datar() -> Vector3:
	return Vector3(0, 0, -1).rotated(Vector3.UP, yaw)


func sinar_tengah() -> Array:
	return [cam.global_position, - cam.global_basis.z]

func reset_scope() -> void:
	bidik = false
	scope = ""
	fov_scope = 0.0
	_jeda_scope = 0.0
	_tunda_lepas = 0.0
	if scope_aktif:
		scope_aktif = false
		_tampil_scope(false)
	if _arm:
		_arm.spring_length = jarak_normal
		_arm.position.x = bahu
	if cam:
		cam.fov = fov_normal
	var m = target.get("model") if target else null
	if m is Node3D:
		(m as Node3D).visible = true
	_sembunyi = false
	_scope_tampil = ""

func _physics_process(delta: float) -> void :
	_jeda_scope = maxf(_jeda_scope - delta, 0.0)
	if _tunda_lepas > 0.0:
		_tunda_lepas -= delta
		if _tunda_lepas <= 0.0:
			_jeda_scope = _jeda_tunda
	var pakai_scope: = bidik and scope != "" and _jeda_scope <= 0.0
	if target:


		var tujuan: = target.global_position + Vector3(0, tinggi + (0.15 if pakai_scope else 0.0), 0)
		var p: = global_position
		p.x = tujuan.x
		p.z = tujuan.z
		p.y = lerpf(p.y, tujuan.y, minf(1.0, delta * 25.0))
		global_position = p
	rotation = Vector3(0, yaw, 0)
	_pitch_node.rotation = Vector3(pitch, 0, 0)
	var t: = minf(1.0, delta * (16.0 if pakai_scope else 10.0))
	var jarak: = 0.0 if pakai_scope else (jarak_bidik if bidik else jarak_normal)
	_arm.spring_length = lerpf(_arm.spring_length, jarak, t)
	_arm.position.x = lerpf(_arm.position.x, 0.0 if pakai_scope else bahu * (1.2 if bidik else 1.0), t)
	var f: = fov_normal
	if bidik:


		f = fov_scope if pakai_scope and fov_scope > 0.0 else fov_bidik
	cam.fov = lerpf(cam.fov, f, t)
	if not pakai_scope and scope_aktif == false and absf(cam.fov - f) > 8.0 and f > cam.fov:
		cam.fov = f

	var m = target.get("model") if target else null
	if m is Node3D:
		if pakai_scope and _arm.spring_length < jarak_bidik * 0.85 and not _sembunyi:
			(m as Node3D).visible = false
			_sembunyi = true
		elif not pakai_scope and not scope_aktif and _sembunyi:
			(m as Node3D).visible = true
			_sembunyi = false

	var aktif: = pakai_scope and _arm.spring_length < 0.25
	if aktif != scope_aktif or aktif and scope != _scope_tampil:
		if scope_aktif and not aktif:
			_arm.spring_length = maxf(_arm.spring_length, jarak_bidik)
		scope_aktif = aktif
		_tampil_scope(aktif)









var _hentak: = Vector2.ZERO
var _getar: = 0.0
var _lapis_off: = Vector2.ZERO
var _lapis_laju: = 10.0
var _jeda_scope: = 0.0
var _tunda_lepas: = 0.0
var _jeda_tunda: = 0.0
var _pos_gambar: = Vector2.ZERO
var _px_per_rad: = 600.0



func hentak(kuat: float, getar: float, lapis: = Vector2(0, 0.013), laju: = 8.0, jeda: = 0.0) -> void :
	var k: = 1.4 if scope_aktif else 1.0
	_hentak += Vector2(randf_range(-0.3, 0.3) * kuat, kuat) * deg_to_rad(1.0) * k
	_hentak.y = minf(_hentak.y, deg_to_rad(6.0))
	_getar = maxf(_getar, getar * k)
	if scope_aktif:
		_lapis_off = lapis + Vector2(randf_range(-0.002, 0.002), randf_range(-0.002, 0.002))
		_lapis_laju = laju
		if jeda > 0.0:
			_tunda_lepas = 0.35
			_jeda_tunda = jeda

func _process(delta: float) -> void :
	if cam == null:
		return
	_hentak *= exp(-11.0 * delta)
	_getar = move_toward(_getar, 0.0, delta * 5.0)
	_lapis_off *= exp( - _lapis_laju * delta)
	var g: = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * deg_to_rad(_getar)
	var o: = _hentak + g
	cam.rotation = Vector3(o.y, - o.x, 0.0)
	if scope_aktif and _gambar and _lapis and _lapis.visible:
		var layar: = get_viewport().get_visible_rect().size
		var geser: = _lapis_off * layar.y + Vector2(g.x, - g.y) * _px_per_rad * 0.3
		_gambar.position = _pos_gambar + geser
		if _titik:
			_titik.position = layar * 0.5 - _titik.size * 0.5 + geser

func _tampil_scope(nyala: bool) -> void :
	var m = target.get("model") if target else null
	if m is Node3D:
		(m as Node3D).visible = not nyala
		_sembunyi = nyala
	if not nyala:
		if _lapis:
			_lapis.visible = false
		return
	if _lapis == null:
		_lapis = CanvasLayer.new()
		_lapis.layer = -1
		add_child(_lapis)
		_gambar = TextureRect.new()
		_gambar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_gambar.stretch_mode = TextureRect.STRETCH_SCALE
		_gambar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_lapis.add_child(_gambar)
		_titik = ColorRect.new()
		_titik.color = Color(1.0, 0.15, 0.1)
		_titik.size = Vector2(5, 5)
		_titik.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_lapis.add_child(_titik)
		get_viewport().size_changed.connect( func(): if scope_aktif: _tampil_scope(true))
	_scope_tampil = scope
	var s: Array = SCOPE[scope]
	var at: = AtlasTexture.new()
	at.atlas = load(ATLAS_SCOPE)
	at.region = s[0]
	_gambar.texture = at
	var layar: = get_viewport().get_visible_rect().size
	var k: float = layar.y * float(s[3]) / float(s[2])
	_gambar.size = (s[0] as Rect2).size * k
	_gambar.position = layar * 0.5 - (s[1] as Vector2) * k
	_pos_gambar = _gambar.position
	if not _lapis.visible:
		_lapis_off = Vector2(-0.055, 0.03)
		_lapis_laju = 14.0
	_px_per_rad = layar.y / deg_to_rad(maxf(cam.fov, 1.0))

	_titik.visible = scope in ["holo", "reddot"]
	_titik.position = layar * 0.5 - _titik.size * 0.5
	_lapis.visible = true
