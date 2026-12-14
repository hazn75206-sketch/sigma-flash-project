extends Node
class_name LoadingFO
## Layar pemuatan Fight Out = prefab asli UILoading + UILoadingPlayerInfo:
## latar FF_fakeloading_img (1500x750), 4 kartu regu (UIGrid sel 288x420), nama biru di SG_UI_cs_bgt,
## karakter, panel info SG_UI_cs_bg_1, bar SG_Loading_White_02 + SG_Loading_Yellow, tulisan "Loading...", logo kanan atas.
## Karakter digambar 3D (gambar SG_UI_Character_<hero> asli diunduh dari CDN, tidak ada di data).

const K := "res://sigma_karakter/"
const BIRU_NAMA := Color(0.0, 0.635, 0.953)
const TEKS_INFO := Color(0.241, 0.241, 0.3)
const ORANYE := Color(0.9, 0.528, 0.225)
const SEL := 288.0

var pemuat: PemuatSigma
var _isi: Control
var _isian: Control
var _vp: SubViewport
var _cam: Camera3D
var _model := []
var _regu := []

static func pasang(p: PemuatSigma, akar: Control) -> LoadingFO:
	var l := LoadingFO.new()
	l.pemuat = p
	p.add_child(l)
	l._bangun(akar)
	return l

func _bangun(akar: Control) -> void:
	for c in akar.get_children():
		(c as CanvasItem).visible = false
	var bg := UISigma.latar(UISigma.dir() + "bg/FF_fakeloading_img.png")
	akar.add_child(bg)
	_isi = NguiSigma.akar(akar, 0.5, "UILoading")
	var lapis_belakang := NguiSigma.wadah(_isi, "Kartu")
	# regu: pemain + 3 BOT teman yang sama dengan yang masuk pertandingan
	var d := SesiSigma.d
	_regu = [{"nama": str(d.nama) if str(d.nama) != "" else "Pemain", "gender": d.gender, "outfit": d.outfit, "pakaian": SesiSigma.pakaian(),
		"level": int(d.level), "kill": int(d.total_kill)}]
	for b in SesiSigma.bot_fo.get("teman", []):
		var t: Dictionary = b.duplicate()
		t.level = randi_range(3, 30)
		t.kill = randi_range(20, 900)
		_regu.append(t)
	for i in _regu.size():
		NguiSigma.sp(lapis_belakang, "SG_UI_cs_bg", _x(i), 47, 280, 432)
	# lapisan 3D di antara latar kartu dan panel info
	var wadah := SubViewportContainer.new()
	wadah.stretch = true
	wadah.set_anchors_preset(Control.PRESET_FULL_RECT)
	wadah.mouse_filter = Control.MOUSE_FILTER_IGNORE
	akar.add_child(wadah)
	_vp = SubViewport.new()
	_vp.own_world_3d = true
	_vp.transparent_bg = true
	wadah.add_child(_vp)
	_cahaya()
	_isian = NguiSigma.akar(akar, 0.5, "Info")
	_isian.scale = _isi.scale
	for i in _regu.size():
		var u: Dictionary = _regu[i]
		var x := _x(i)
		NguiSigma.sp(_isian, "SG_UI_cs_bgt", x - 5, 236, 250, 36)
		NguiSigma.teks(_isian, str(u.nama), x - 5, 237, 230, 20, BIRU_NAMA, 4, 0)
		NguiSigma.sp(_isian, "SG_UI_cs_bg_1", x + 1, -161, 266, 124, Color.WHITE, 7)
		var baris := [["Level", str(u.level)], ["Eliminasi", str(u.kill)]]
		for r in baris.size():
			var y := -88.0 - 34.0 * r
			NguiSigma.teks(_isian, baris[r][0], x - 26, y, 180, 20, TEKS_INFO, 4, 0)
			NguiSigma.teks(_isian, baris[r][1], x + 120, y, 90, 20, ORANYE, 5, 0)
	# bar & tulisan
	NguiSigma.sp(_isian, "SG_Loading_White_02", 0, -343, 1032, 24, Color(0.412, 0.412, 0.412, 0.7))
	_isian.set_meta("bar", NguiSigma.sp(_isian, "SG_Loading_Yellow", -511, -343, 0, 12, Color.WHITE, 3))
	NguiSigma.sp(_isian, "SG_UI_White", -1, -314, 258, 38, Color(0, 0, 0, 0.71))
	NguiSigma.teks(_isian, "Loading...", -1, -314, 240, 20, Color.WHITE, 4, 0)
	var kanan := NguiSigma.akar(akar, 1.0, "Logo")
	NguiSigma.ikon(kanan, "Logo_SigmaFlash", -172, 375 - 62, 290, 99)
	NguiSigma.teks(kanan, "by Limited Studio", -172, 375 - 140, 260, 16, Color(1, 0.35, 0.35), 4, 2)
	NguiSigma.ikon(kanan, "SG_DTS_UI_LOGO1", -359, 375 - 52, 100, 123)
	_isi.get_viewport().size_changed.connect(_atur_model)
	_buat_model.call_deferred()

func _x(i: int) -> float:
	return (float(i) - (_regu.size() - 1) * 0.5) * SEL

func _cahaya() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.78, 0.82, 0.95)
	env.ambient_light_energy = 0.75
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var we := WorldEnvironment.new()
	we.environment = env
	_vp.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-30, -35, 0)
	sun.light_energy = 1.15
	_vp.add_child(sun)
	_cam = Camera3D.new()
	_cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	_cam.position = Vector3(0, 0, 10)
	_vp.add_child(_cam)
	_cam.current = true

func _buat_model() -> void:
	for u in _regu:
		var g: String = u.gender
		var m: Node3D = load(K + g.to_lower() + "/" + g + "_Character.glb").instantiate()
		_vp.add_child(m)
		var pk := {}
		for b in SesiSigma.BAGIAN_BAJU:
			pk[b] = u.pakaian.get(b, u.outfit if str(u.outfit) != "" else "Base")
		SigmaKarakter.pakai_pakaian(m, g, pk)
		SigmaKarakter.muat_animasi(m, load(K + g.to_lower() + "/animations/" + g + "_Anim_Social.glb"), "Social")
		var ap := SigmaKarakter.anim_player(m)
		for a in ap.get_animation_list():
			if str(a).ends_with("Lobby"):
				ap.get_animation(a).loop_mode = Animation.LOOP_LINEAR
				ap.play(a)
				break
		_model.append(m)
	_atur_model()

## Kamera ortogonal: 1 unit dunia = tinggi karakter (~1.1) dipetakan ke tinggi SpriteCharacter 386 px NGUI.
func _atur_model() -> void:
	if _model.is_empty() or not is_instance_valid(_isi):
		return
	var layar := _isi.get_viewport_rect().size
	var s := _isi.scale.x
	var px_per_m := 386.0 * s / 1.12
	_cam.size = layar.y / px_per_m
	for i in _model.size():
		# kaki di y NGUI -142 (bawah SpriteCharacter), pusat x kartu
		var px := Vector2(layar.x * 0.5 + _x(i) * s, layar.y * 0.5 + 142.0 * s)
		var w := Vector3((px.x - layar.x * 0.5) / px_per_m, -(px.y - layar.y * 0.5) / px_per_m, 0)
		(_model[i] as Node3D).position = w

func _process(_d: float) -> void:
	if not is_instance_valid(_isian):
		return
	var bar: Control = _isian.get_meta("bar")
	bar.size.x = 1022.0 * clampf(pemuat._bar.value / 100.0, 0.0, 1.0)
