extends Node3D
class_name PanggungLobi





const K := "res://sigma_karakter/"
const S := "res://sigma_senjata/"

var SK = null

const TITIK_PODIUM := Vector2(512, 418)
const UKURAN_LATAR := Vector2(1024, 512)

var model: Node3D
var ap: AnimationPlayer
var cam: Camera3D
var geser_layar := 0.0
var _geser_now := 0.0
var _yaw := 0.0
var _yaw_target := 0.0
var _anim_lobi := ""
var _anim_pamer := ""
var _gender := ""
var _kunci_baju := "-"
var _latar := {}
var _latar_biru: TextureRect
var _latar_toko: TextureRect
var _latar_armory: TextureRect
var _mode_latar := "lobi"

const TITIK_PODIUM_TOKO := Vector2(287, 436)
var _objek: Node3D
var _objek_akar: Node3D


const KEDALAMAN := {"Lobby_ShowBG_Sky": 1.0, "Lobby_ShowBG_OutsideL2_A": 0.8, "Lobby_ShowBG_OutsideL1_A": 0.6,
	"Lobby_ShowBG_Inside_A": 0.28, "Lobby_ShowBG_InsideStand_A": 0.18}
const GYRO_PX := 26.0



const RASIO_LATAR := 1.6
const LEBAR_RUANG := 1.14
const PODIUM_SKALA := 0.71
const PODIUM_ATAS := 0.142
var _gyro := Vector2.ZERO
var _gyro_dasar := Vector2.INF

func _ready() -> void:

	var cl := CanvasLayer.new()
	cl.layer = -1
	add_child(cl)
	_latar_biru = TextureRect.new()
	var gt := GradientTexture2D.new()
	gt.gradient = Gradient.new()
	gt.gradient.set_color(0, Color(0.13, 0.55, 0.95))
	gt.gradient.set_color(1, Color(0.45, 0.93, 1.0))
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.45)
	gt.fill_to = Vector2(1.1, 1.1)
	gt.gradient.reverse()
	_latar_biru.texture = gt
	_latar_biru.set_anchors_preset(Control.PRESET_FULL_RECT)
	_latar_biru.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_latar_biru.visible = false
	cl.add_child(_latar_biru)
	_latar_toko = UISigma.latar(UISigma.dir() + "bg/SG_UI_Mall_BG01.jpg")
	_latar_toko.visible = false
	cl.add_child(_latar_toko)
	_latar_armory = UISigma.latar(UISigma.dir() + "bg/WeaponSkinLobbyBG.jpg")
	_latar_armory.visible = false
	cl.add_child(_latar_armory)

	for n in ["Lobby_ShowBG_Sky", "Lobby_ShowBG_OutsideL2_A", "Lobby_ShowBG_OutsideL1_A", "Lobby_ShowBG_Inside_A", "Lobby_ShowBG_InsideStand_A"]:
		var t := UISigma.latar(UISigma.dir() + "bg/" + n + ".png")
		t.stretch_mode = TextureRect.STRETCH_SCALE
		t.set_anchors_preset(Control.PRESET_TOP_LEFT)
		cl.add_child(t)
		_latar[n] = t
	var env := Environment.new()
	env.background_mode = Environment.BG_CANVAS
	env.background_canvas_max_layer = -1
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.78, 0.82, 0.95)
	env.ambient_light_energy = 0.75
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-30, -35, 0)
	sun.light_energy = 1.15
	add_child(sun)
	var isi := DirectionalLight3D.new()
	isi.rotation_degrees = Vector3(-20, 160, 0)
	isi.light_energy = 0.5
	isi.light_color = Color(0.6, 0.85, 1.0)
	add_child(isi)
	if _siap_sk() and SK.has_method("atur_matahari"):
		SK.atur_matahari(sun.global_basis.z if sun.is_inside_tree() else sun.basis.z, Color.WHITE)
	cam = Camera3D.new()
	cam.fov = 30
	cam.position = Vector3(0, 0.55, 2.55)
	add_child(cam)
	cam.look_at(Vector3(0, 0.5, 0))
	cam.current = true
	if SesiSigma.grafis_berat_layak():
		_buat_bayangan()
	_objek_akar = Node3D.new()
	add_child(_objek_akar)


func set_latar(mode: String) -> void:
	_mode_latar = mode
	_latar_biru.visible = mode == "karakter"
	if _latar_toko:
		_latar_toko.visible = mode == "toko"
	if _latar_armory:
		_latar_armory.visible = mode == "armory"
	for n in _latar:
		_latar[n].visible = mode == "lobi"

func _siap_sk() -> bool:
	if SK == null:
		if not ResourceLoader.exists(K + "scripts/sigma_karakter.gd"):
			push_warning("Paket sigma_karakter tidak ditemukan di res://sigma_karakter/ — karakter lobi tidak ditampilkan")
			return false
		SK = load(K + "scripts/sigma_karakter.gd")
	return true



func tampil(gender: String, outfit: String, pakaian := {}) -> void:
	if not _siap_sk():
		return
	var kunci := outfit + str(pakaian)
	if gender == _gender and kunci == _kunci_baju and model:
		return
	var g := gender.to_lower()
	if gender != _gender or model == null:
		if model:
			model.queue_free()
		model = load(K + g + "/" + gender + "_Character.glb").instantiate()
		add_child(model)
		SK.muat_animasi(model, load(K + g + "/animations/" + gender + "_Anim_Social.glb"), "Social")
		var pe := K + g + "/animations/" + gender + "_Anim_Emote.glb"
		if ResourceLoader.exists(pe):
			SK.muat_animasi(model, load(pe), "Emote")
		ap = SK.anim_player(model)
		if not ap.animation_finished.is_connected(_emote_selesai):
			ap.animation_finished.connect(_emote_selesai)
		_anim_lobi = ""
		_anim_pamer = ""
		for a in ap.get_animation_list():
			if a.ends_with("Lobby"):
				_anim_lobi = a
			elif a.to_lower().ends_with("show_rifle_idle"):
				_anim_pamer = a
		for a in [_anim_lobi, _anim_pamer]:
			if a != "":
				ap.get_animation(a).loop_mode = Animation.LOOP_LINEAR
		_kunci_baju = "-"
	if kunci != _kunci_baju:
		var pk := {}
		for b in ["Head", "Hair", "Top", "Bottom", "Shoe", "Accessory"]:
			pk[b] = pakaian.get(b, outfit if outfit != "" else "Base")
		_pakai_baju(gender, pk)
	_gender = gender
	_kunci_baju = kunci
	pose_lobi()

	model.scale = Vector3.ONE * 0.9
	create_tween().tween_property(model, "scale", Vector3.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)






const EMOTE := [
	["halo", "SG_Icon_Emote_Hello", "Halo", "Male_Summary_Win_Special_Changuo", "Female_Summary_Win_Special_Changuo"],
	["joget", "SG_Icon_Emote_FunkyChicken", "Joget Pesta", "Male_PartyDance", "Female_PartyDance"],
	["tari", "SG_Icon_Emote_Bhangra", "Tarian", "CastingShow_Male_2", "CastingShow_Female_Dance"],
	["menang", "SG_Icon_Emote_Max", "Menang!", "Male_Summary_Win_Special_Fist", "Female_Summary_Win_Special_Fist"],
	["kecewa", "SG_Icon_Emote_DustOff", "Kecewa", "Male_Summary_Lose_Special_Fist", "Female_Summary_Lose_Special_Fist"],
	["gaya", "SG_Icon_Emote_DAB", "Gaya", "CastingShow_Male_1", "CastingShow_Female_1"],
]
var _emote := ""

func _cari_anim(nama: String) -> String:
	for a in ap.get_animation_list():
		if a == nama or a.ends_with("/" + nama):
			return a
	return ""


func emote(kode: String) -> void:
	if model == null or ap == null:
		return
	for e in EMOTE:
		if e[0] == kode:
			var a := _cari_anim(e[3] if _gender == "Male" else e[4])
			if a == "":
				return
			SK.lepas_senjata(model)
			ap.get_animation(a).loop_mode = Animation.LOOP_NONE
			_emote = a
			ap.play(a, 0.2)
			UISigma.suara("SFX_UI_Common_Enter", -6.0)
			return

func _emote_selesai(nama: StringName) -> void:
	if _emote != "" and str(nama) == _emote:
		_emote = ""
		pose_lobi()


func titik_layar() -> Vector2:
	var cam := get_viewport().get_camera_3d()
	if cam == null or model == null:
		return get_viewport().get_visible_rect().size * 0.5
	return cam.unproject_position(model.global_position + Vector3(0, 0.55, 0))

func pose_lobi() -> void:
	if model == null:
		return
	SK.lepas_senjata(model)
	if _anim_lobi != "":
		ap.play(_anim_lobi, 0.25)


func pose_senjata(path: String) -> void:
	if model == null:
		return
	var p := S + "held/" + path + ".glb"
	if path == "" or not ResourceLoader.exists(p):
		pose_lobi()
		return
	SK.pegang(model, load(p))
	if _anim_pamer != "":
		ap.play(_anim_pamer, 0.25)



func tampil_objek(path: String, ukuran := 0.7, tinggi := 0.25, samping := false) -> void:
	sembunyi_objek()
	_objek_akar.rotation = Vector3.ZERO
	if model:
		model.visible = false
	if not ResourceLoader.exists(path):
		return
	_objek = load(path).instantiate()
	var pivot := Node3D.new()
	_objek_akar.add_child(pivot)
	pivot.add_child(_objek)
	var bb := _aabb(_objek)

	if bb.size.y > maxf(bb.size.x, bb.size.z) * 1.4 and bb.size.y > 1.0:
		_objek.rotation.x = PI * 0.5
		bb = _aabb(_objek)
	if samping:
		if bb.size.z > bb.size.x:
			_objek.rotation.y += PI * 0.5
			bb = _aabb(_objek)
		if bb.size.y < bb.size.z * 0.8:
			_objek.rotate(Vector3.RIGHT, PI * 0.5)
			bb = _aabb(_objek)
	var sisi := maxf(bb.size.x, maxf(bb.size.y, bb.size.z))
	var sk := ukuran / maxf(sisi, 0.0001)
	_objek.scale *= sk
	bb = _aabb(_objek)
	_objek.position -= bb.get_center() - _objek_akar.global_position
	_objek.position.y += bb.size.y * 0.5 + tinggi
	pivot.scale = Vector3.ONE * 0.85
	create_tween().tween_property(pivot, "scale", Vector3.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func sembunyi_objek() -> void:
	for c in _objek_akar.get_children():
		c.queue_free()
	_objek = null
	if model:
		model.visible = true

static func _aabb(n: Node) -> AABB:
	var a := AABB()
	var pertama := true
	for m in n.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if mi.mesh == null:
			continue
		var b: AABB = mi.global_transform * mi.get_aabb()
		a = b if pertama else a.merge(b)
		pertama = false
	return a

func putar(dx: float) -> void:
	_yaw_target += dx * 0.012

func _titik_podium() -> Vector3:
	var vp := get_viewport().get_visible_rect().size
	var s := maxf(vp.x / UKURAN_LATAR.x, vp.y / UKURAN_LATAR.y)
	var off := (vp - UKURAN_LATAR * s) * 0.5
	var st := _rect_latar("Lobby_ShowBG_InsideStand_A", vp)
	var titik := st.position + TITIK_PODIUM / UKURAN_LATAR * st.size + _gyro * GYRO_PX * float(KEDALAMAN["Lobby_ShowBG_InsideStand_A"])
	if _mode_latar == "toko":
		titik = off + TITIK_PODIUM_TOKO * s
	var o := cam.project_ray_origin(titik)
	var n := cam.project_ray_normal(titik)
	if absf(n.y) < 0.0001:
		return Vector3.ZERO
	var pos := o + n * (-o.y / n.y)

	var lebar_dunia := 2.0 * absf(cam.global_position.z - pos.z) * tan(deg_to_rad(cam.fov) * 0.5) * vp.x / vp.y
	pos.x += _geser_now * lebar_dunia
	return pos

func _process(delta: float) -> void:
	_update_gyro(delta)
	_yaw = lerpf(_yaw, _yaw_target, minf(1.0, delta * 10.0))
	_geser_now = lerpf(_geser_now, geser_layar, minf(1.0, delta * 8.0))
	var pos := _titik_podium()
	if model:
		model.rotation.y = _yaw
		model.position = pos
	_perbarui_pantulan(pos)
	_objek_akar.position = pos
	if _objek_akar.get_child_count() > 0:
		_objek_akar.rotation.y = _yaw + Time.get_ticks_msec() * 0.0004



func _pakai_baju(gender: String, pk: Dictionary) -> void:
	var dir := K + gender.to_lower() + "/outfits/" + gender + "_Outfit_"
	var hilang := []
	for b in pk:
		var o := str(pk[b])
		if o != "" and o != "Base" and not ResourceLoader.exists(dir + o + ".glb") and not hilang.has(o):
			hilang.append(o)
	if SK.has_method("pakai_pakaian"):
		SK.pakai_pakaian(model, gender, pk)
	else:
		hilang.append("(sigma_karakter/scripts/sigma_karakter.gd versi lama)")
		for b in ["Top", "Bottom", "Shoe"]:
			if ResourceLoader.exists(dir + str(pk[b]) + ".glb"):
				SK.pasang_bagian(model, load(dir + str(pk[b]) + ".glb"), b)
	var lama := model.get_node_or_null("PeringatanBaju")
	if lama:
		lama.free()
	if not hilang.is_empty():
		var l := Label3D.new()
		l.name = "PeringatanBaju"
		l.text = "File belum ada:\n" + "\n".join(hilang.map(func(o): return o if o.begins_with("(") else gender + "_Outfit_" + o + ".glb"))
		l.font_size = 26
		l.outline_size = 8
		l.modulate = Color(1, 0.85, 0.2)
		l.pixel_size = 0.0025
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.no_depth_test = true
		l.position.y = 1.25
		model.add_child(l)
		push_warning("Pakaian hilang: " + str(hilang))


func _update_gyro(delta: float) -> void:
	var tujuan := Vector2.ZERO
	var g := Input.get_gravity()
	if g.length() < 1.0:
		g = Input.get_accelerometer()
	if int(SesiSigma.atur("gyro_lobi", 1)) == 1 and g.length() > 1.0:

		var miring := Vector2(g.y * signf(g.x), g.z) / 9.8 if absf(g.x) > absf(g.y) else Vector2(g.x, g.z) / 9.8
		if _gyro_dasar == Vector2.INF:
			_gyro_dasar = miring
		_gyro_dasar = _gyro_dasar.lerp(miring, minf(1.0, delta * 0.25))
		tujuan = ((miring - _gyro_dasar) / 0.3).limit_length(1.0)
	_gyro = _gyro.lerp(tujuan, minf(1.0, delta * 6.0))
	var vp := get_viewport().get_visible_rect().size
	for n in _latar:
		var t: Control = _latar[n]
		var rc := _rect_latar(n, vp)
		t.position = rc.position + _gyro * GYRO_PX * float(KEDALAMAN.get(n, 0.0))
		t.size = rc.size


func _rect_latar(n: String, vp: Vector2) -> Rect2:
	var w := vp.x * LEBAR_RUANG
	var h := w / RASIO_LATAR
	var ruang := Rect2((vp.x - w) * 0.5, (vp.y - h) * 0.5, w, h)
	if n != "Lobby_ShowBG_InsideStand_A":
		return ruang
	var ws := w * PODIUM_SKALA
	return Rect2((vp.x - ws) * 0.5, ruang.position.y + h * PODIUM_ATAS, ws, h * PODIUM_SKALA)




const LAYER_PANTUL := 2
const KUAT_PANTUL := 0.6
const PANJANG_PANTUL := 0.12
var _bayangan: Node
var _cam_pantul: Camera3D
var _gbr_pantul: TextureRect
var _t_layer := 0

func _buat_bayangan() -> void:
	var sv := SubViewport.new()
	sv.transparent_bg = true
	sv.msaa_3d = Viewport.MSAA_DISABLED
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(sv)
	_bayangan = sv
	_cam_pantul = Camera3D.new()
	_cam_pantul.cull_mask = 1 << (LAYER_PANTUL - 1)
	sv.add_child(_cam_pantul)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.78, 0.82, 0.95)
	env.ambient_light_energy = 0.75
	we.environment = env
	sv.add_child(we)
	_cam_pantul.environment = env
	_gbr_pantul = TextureRect.new()
	_gbr_pantul.texture = sv.get_texture()
	_gbr_pantul.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_gbr_pantul.stretch_mode = TextureRect.STRETCH_SCALE
	_gbr_pantul.flip_v = true
	_gbr_pantul.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = "shader_type canvas_item;\nuniform float garis = 0.8;\nuniform float kuat = 0.45;\nuniform float panjang = 0.09;\nvoid fragment() {\n\tvec4 c = texture(TEXTURE, UV);\n\tfloat d = SCREEN_UV.y - garis;\n\tfloat a = d < 0.0 ? 0.0 : kuat * clamp(1.0 - d / panjang, 0.0, 1.0);\n\tCOLOR = vec4(c.rgb, c.a * a);\n}"









	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("kuat", KUAT_PANTUL)
	m.set_shader_parameter("panjang", PANJANG_PANTUL)
	_gbr_pantul.material = m
	var cl := CanvasLayer.new()
	cl.layer = -1
	add_child(cl)
	cl.add_child(_gbr_pantul)


func _layer_model() -> void:
	for v in model.find_children("*", "VisualInstance3D", true, false):
		(v as VisualInstance3D).layers |= 1 << (LAYER_PANTUL - 1)

func _perbarui_pantulan(pos: Vector3) -> void:
	if _cam_pantul == null:
		return
	var tampil := model != null and model.visible
	_gbr_pantul.visible = tampil
	if not tampil:
		return
	_t_layer -= 1
	if _t_layer <= 0:
		_t_layer = 30
		_layer_model()
	var vp := get_viewport().get_visible_rect().size
	(_bayangan as SubViewport).size = Vector2i(maxi(int(vp.x * 0.5), 2), maxi(int(vp.y * 0.5), 2))
	_gbr_pantul.position = Vector2.ZERO
	_gbr_pantul.size = vp

	var t := cam.global_transform
	var h := pos.y
	var o := t.origin
	var R := Basis(Vector3(1, 0, 0), Vector3(0, -1, 0), Vector3(0, 0, 1))
	var b := R * t.basis * Basis(Vector3(1, 0, 0), Vector3(0, -1, 0), Vector3(0, 0, 1))
	_cam_pantul.global_transform = Transform3D(b, Vector3(o.x, 2.0 * h - o.y, o.z))
	_cam_pantul.fov = cam.fov
	_cam_pantul.near = cam.near
	_cam_pantul.far = cam.far
	var kaki := cam.unproject_position(pos)
	(_gbr_pantul.material as ShaderMaterial).set_shader_parameter("garis", kaki.y / vp.y)
