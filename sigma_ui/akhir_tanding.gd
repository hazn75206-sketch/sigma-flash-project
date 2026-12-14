extends CanvasLayer
class_name AkhirTanding
## Layar akhir Fight Out, urutan seperti game asli:
## 1) UIHudMatchEndShowTime  : pita VIVA!/KALAH + tombol KEMBALI (hitung mundur)
## 2) UIHudMatchResultMVPShow : MVP 3D (anim Summary_Mvp) + info Eliminasi/Assist/Damage, "Tap untuk melanjutkan"
## 3) UIHudTeamBattleMatchResult: 4 anggota tim 3D di latar lobi + kartu statistik, BAGIKAN / LANJUT (hitung mundur)
## Setelah LANJUT -> selesai.emit() (HudArenaSigma lalu menampilkan jendela hadiah).

signal selesai

const K := "res://sigma_karakter/"
const KUNING_VIVA := Color(0.992, 0.898, 0.263)
const DEKOR_VIVA := Color(0.988, 0.965, 0.376)
const COKLAT := Color(0.447, 0.333, 0.302)
const ABU_KALAH := Color(0.827, 0.843, 0.929)
const HIJAU_TEPI := Color(0.373, 0.973, 0.549)
const KUNING_NAMA := Color(0.992, 0.965, 0.0)
const KUNING_JUDUL := Color(0.984, 0.898, 0.157)
const TEKS_KARTU := Color(0.192, 0.247, 0.322)
const WAKTU_KEMBALI := 6
const WAKTU_LANJUT := 20

var arena
var fo: FightOut
var menang := false
var _akar: Control
var _isi: Control
var _vp: SubViewport
var _wadah_vp: SubViewportContainer
var _tahap := 0
var _hitung := 0
var _lbl_hitung: Label

static func buat(a, m: bool) -> AkhirTanding:
	var t := AkhirTanding.new()
	t.arena = a
	t.fo = a.get("_fo")
	t.menang = m
	return t

func _ready() -> void:
	layer = 30
	_akar = Control.new()
	_akar.set_anchors_preset(Control.PRESET_FULL_RECT)
	_akar.theme = UISigma.tema()
	_akar.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_akar)
	_tahap_viva()



func _bersihkan() -> void:
	for c in _akar.get_children():
		c.queue_free()
	_vp = null
	_lbl_hitung = null

func _hitung_mundur(n: int, teks: String, aksi: Callable) -> void:
	_hitung = n
	var tahap := _tahap
	while _hitung > 0 and is_inside_tree() and tahap == _tahap:
		if _lbl_hitung:
			_lbl_hitung.text = teks % _hitung
		await get_tree().create_timer(1.0).timeout
		_hitung -= 1
	if is_inside_tree() and tahap == _tahap:
		aksi.call()


func _tahap_viva() -> void:
	_tahap = 1
	_bersihkan()
	var kabut := TextureRect.new()
	var gt := GradientTexture2D.new()
	gt.gradient = Gradient.new()
	gt.gradient.set_color(0, Color(1, 1, 1, 0.05))
	gt.gradient.set_color(1, Color(1, 1, 1, 0.75))
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.55)
	gt.fill_to = Vector2(1.05, 1.05)
	kabut.texture = gt
	kabut.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	kabut.set_anchors_preset(Control.PRESET_FULL_RECT)
	kabut.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_akar.add_child(kabut)
	_isi = NguiSigma.akar(_akar, 0.5, "Viva")
	var pita := NguiSigma.wadah(_isi, "Pita")
	var warna := KUNING_VIVA if menang else ABU_KALAH
	NguiSigma.sp(pita, "SG_UI_CS_Whiteline", 15, -3, 1362, 150, warna)
	for s in [-1, 1]:
		var dk := NguiSigma.sp(pita, "SG_UI_CS_Whiteline_1", 15 + (516 if s > 0 else -528), -1, 100, 144, DEKOR_VIVA if menang else Color(0.92, 0.93, 0.98))
		if s > 0 and dk is TextureRect:
			(dk as TextureRect).flip_h = true
	NguiSigma.teks(pita, "VIVA!" if menang else "KALAH", 13, -12, 866, 100, COKLAT, 4)
	# ScoreContainer (UIHudMatchEndShowTime): "4 VS 0" di atas pita
	var tp: int = fo._tim(arena.pemain) if fo else 0
	var sk: Array = fo.skor if fo else [0, 0]
	var skor := NguiSigma.wadah(_isi, "Skor")
	NguiSigma.sp(skor, "SG_UI_BG_TeamBattle_Title_bg_L", -29, 145, 308, 41, Color.WHITE, 2)
	NguiSigma.ikon(skor, "SG_ingame_CS_eagle_1", -161, 123, 40, 34)
	NguiSigma.teks(skor, str(sk[tp]), -70, 124, 40, 34, Color.WHITE, 4, 2)
	NguiSigma.sp(skor, "UI_BG_TeamBattle_vs", 1, 132, 54, 40)
	NguiSigma.sp(skor, "SG_UI_BG_TeamBattle_Title_bg_R", 28, 145, 308, 41, Color.WHITE, 0)
	NguiSigma.teks(skor, str(sk[1 - tp]), 67, 124, 40, 34, Color.WHITE, 4, 2)
	NguiSigma.ikon(skor, "SG_ingame_CS_wolf_1", 166, 124, 44, 38)
	pita.scale = Vector2(1.0, 0.0)
	pita.position.y = 0
	var tw := pita.create_tween()
	tw.tween_property(pita, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	NguiSigma.sp(_isi, "SG_UI_Btn_02_Mid_Normal", 30, -202, 172, 54)
	_lbl_hitung = NguiSigma.teks(_isi, "KEMBALI", 30, -202, 160, 18, Color(0.06, 0.29, 0.13))
	NguiSigma.sentuh(_isi, 30, -202, 180, 60, _tahap_mvp)
	UISigma.suara("SFX_UI_Match_End_Screen_Victory" if menang else "SFX_UI_Match_End_Screen_Defeat")
	_hitung_mundur(WAKTU_KEMBALI, "KEMBALI (%ds)", _tahap_mvp)



func _buat_vp(latar: Control) -> void:
	if latar.get_parent() == null:
		_akar.add_child(latar)
	_wadah_vp = SubViewportContainer.new()
	_wadah_vp.stretch = true
	_wadah_vp.set_anchors_preset(Control.PRESET_FULL_RECT)
	_wadah_vp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_akar.add_child(_wadah_vp)
	_vp = SubViewport.new()
	_vp.own_world_3d = true
	_vp.transparent_bg = true
	_vp.msaa_3d = Viewport.MSAA_2X
	_wadah_vp.add_child(_vp)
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
	var isi := DirectionalLight3D.new()
	isi.rotation_degrees = Vector3(-20, 160, 0)
	isi.light_energy = 0.5
	isi.light_color = Color(0.6, 0.85, 1.0)
	_vp.add_child(isi)

func _kamera(pos: Vector3, lihat: Vector3, fov := 30.0) -> void:
	var cam := Camera3D.new()
	cam.fov = fov
	_vp.add_child(cam)
	cam.position = pos
	cam.look_at(lihat)
	cam.current = true

## Model karakter (baju sama seperti di pertandingan) yang memutar animasi Social/<nama>.
func _model(u, anim: Array, x: float, yaw := 0.0) -> Node3D:
	var g: String = u.gender
	var m: Node3D = load(K + g.to_lower() + "/" + g + "_Character.glb").instantiate()
	_vp.add_child(m)
	m.position = Vector3(x, 0, 0)
	m.rotation.y = yaw
	var pk := {}
	for b in SesiSigma.BAGIAN_BAJU:
		pk[b] = u.pakaian.get(b, u.outfit if u.outfit != "" else "Base")
	SigmaKarakter.pakai_pakaian(m, g, pk)
	SigmaKarakter.muat_animasi(m, load(K + g.to_lower() + "/animations/" + g + "_Anim_Social.glb"), "Social")
	var ap := SigmaKarakter.anim_player(m)
	var daftar := []
	for nama in anim:
		for a in ap.get_animation_list():
			if str(a).ends_with(g + "_" + nama):
				daftar.append(a)
				break
	if not daftar.is_empty():
		ap.play(daftar[0])
		if daftar.size() > 1:
			ap.get_animation(daftar[1]).loop_mode = Animation.LOOP_LINEAR
			ap.queue(daftar[1])
		else:
			ap.get_animation(daftar[0]).loop_mode = Animation.LOOP_LINEAR
	return m

func _nama(u) -> String:
	if u == arena.pemain:
		var n := str(SesiSigma.d.get("nama", ""))
		return n if n != "" else "Pemain"
	return str(u.get("nama_tampil"))

func _stat(u) -> Dictionary:
	return fo.stat.get(u, {"kill": 0, "assist": 0, "dmg": 0}) if fo else {"kill": 0, "assist": 0, "dmg": 0}

func _pemenang() -> int:
	var tp: int = fo._tim(arena.pemain) if fo else 0
	return tp if menang else 1 - tp



func _tahap_mvp() -> void:
	if _tahap >= 2:
		return
	_tahap = 2
	_bersihkan()
	var mvp = fo.mvp(_pemenang()) if fo else arena.pemain
	if mvp == null:
		mvp = arena.pemain
	var langit := NguiSigma.gradien(_akar, 0, 0, 10, 10, Color(0.24, 0.55, 0.85), Color(0.36, 0.8, 0.82), Vector2(0, 1), 0)
	langit.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_buat_vp(langit)
	_kamera(Vector3(0.12, 0.8, 1.25), Vector3(0.12, 0.76, 0), 32.0)
	# anim MVP pria di data rusak (tulang tidak cocok) -> pakai pose menang
	var anim_mvp := ["Summary_Mvp_Special01", "Summary_Mvp_Idle01"] if mvp.gender == "Female" else ["Summary_Win_Special_Changuo"]
	_model(mvp, anim_mvp, 0.0, 0.2)
	UISigma.suara("SFX_UI_Match_End_Screen_Victory")

	_isi = NguiSigma.akar(_akar, 0.5, "Mvp")
	for s in [1, -1]:
		NguiSigma.sp(_isi, "SG_UI_White", 0, 410 * s, 3000, 100, Color.WHITE)
		NguiSigma.sp(_isi, "SG_UI_White", 0, 358 * s, 3000, 6, HIJAU_TEPI)
	var kanan := NguiSigma.akar(_akar, 1.0, "Info")
	var st := _stat(mvp)
	NguiSigma.sp(kanan, "SG_UI_White", -40, 90, 330, 230, Color(0.08, 0.1, 0.18, 0.78), 5)
	NguiSigma.sp(kanan, "SG_UI_White", -40, 196, 330, 4, HIJAU_TEPI, 5)
	NguiSigma.ikon(kanan, "UI_HudMatch_Icon_MVP", -330, 160, 64, 40)
	NguiSigma.teks(kanan, _nama(mvp), -290, 160, 240, 24, KUNING_NAMA, 3, 2)
	var baris := [["Eliminasi", st.kill], ["Assist", st.assist], ["Damage", st.dmg]]
	for i in baris.size():
		var y := 100.0 - 46.0 * i
		NguiSigma.teks(kanan, baris[i][0], -350, y, 160, 20, Color.WHITE, 3, 2)
		NguiSigma.teks(kanan, str(baris[i][1]), -60, y, 120, 22, Color.WHITE, 5, 2)
	NguiSigma.teks(_isi, "Tap untuk melanjutkan", 140, -300, 400, 16, Color(1, 1, 1, 0.85), 4, 2)
	NguiSigma.sentuh(_isi, 0, 0, 4000, 1000, _tahap_tim)
	_hitung_mundur(7, "%d", _tahap_tim)



func _tahap_tim() -> void:
	if _tahap >= 3:
		return
	_tahap = 3
	_bersihkan()
	var latar := Control.new()
	latar.set_anchors_preset(Control.PRESET_FULL_RECT)
	latar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# acuan video: latar luar lobi (papan ALLSTAR, piala) yang diburamkan, tanpa bingkai kaca lobi
	var buram := ShaderMaterial.new()
	buram.shader = Shader.new()
	buram.shader.code = "shader_type canvas_item;\nvoid fragment() {\n\tvec2 p = TEXTURE_PIXEL_SIZE * 3.0;\n\tvec4 c = vec4(0.0);\n\tfor (int x = -2; x <= 2; x++) { for (int y = -2; y <= 2; y++) { c += texture(TEXTURE, UV + vec2(float(x), float(y)) * p); } }\n\tCOLOR = c / 25.0;\n}"
	for n in ["Lobby_ShowBG_Sky", "Lobby_ShowBG_OutsideL2_A", "Lobby_ShowBG_OutsideL1_A"]:
		var t := UISigma.latar(UISigma.dir() + "bg/" + n + ".png")
		t.material = buram
		t.set_anchors_preset(Control.PRESET_FULL_RECT)
		t.anchor_left = -0.12
		t.anchor_right = 1.12
		t.anchor_top = -0.08
		t.anchor_bottom = 1.08
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		latar.add_child(t)
	_buat_vp(latar)
	_kamera(Vector3(0, 0.86, 1.95), Vector3(0, 0.74, 0), 30.0)

	# anggota tim pemain, MVP/pemain di posisi ke-3 seperti game asli
	var tp: int = fo._tim(arena.pemain) if fo else 0
	var tim := []
	if fo:
		for a in fo._semua():
			if fo._tim(a) == tp:
				tim.append(a)
	else:
		tim = [arena.pemain]
	var mvp = fo.mvp(_pemenang()) if fo else null
	var utama = mvp if tim.has(mvp) else arena.pemain
	tim.erase(utama)
	tim.insert(mini(2, tim.size()), utama)
	var xs := [-0.66, -0.22, 0.22, 0.66]
	var anim_menang := [["Summary_Win_Special_Fist"], ["Summary_Win_Special_Changuo"], ["Summary_Win_Special_Gun"], ["Summary_Win_Special_Fist"]]
	var anim_kalah := [["Summary_Lose_Special_Fist"], ["Summary_Lose_Special_Changuo"], ["Summary_Lose_Special_Gun"], ["Summary_Lose_Special_Fist"]]
	_isi = NguiSigma.akar(_akar, 0.5, "Tim")
	var kx := [-492.0, -167.0, 158.0, 483.0]
	for i in mini(4, tim.size()):
		var u = tim[i]
		_model(u, (anim_menang if menang else anim_kalah)[i], xs[i], 0.0)
		_kartu(u, kx[i], -179, u == arena.pemain, u == mvp)

	# sudut kiri: mode & peta
	var kiri := NguiSigma.akar(_akar, 0.0, "Kiri")
	NguiSigma.sp(kiri, "SG_UI_White", 0, 375, 540, 92, Color(0.97, 0.98, 0.99, 0.96), 0)
	NguiSigma.sp(kiri, "SG_UI_Bg_MatchResult_01", 40, 375, 484, 66, Color(0.635, 0.898, 0.792), 0)
	NguiSigma.teks(kiri, "FIGHT OUT", 40, 340, 400, 24, Color(0.259, 0.255, 0.322), 3)
	NguiSigma.teks(kiri, (fo.nama_peta() if fo else "").to_upper(), 42, 312, 300, 14, Color(0.384, 0.898, 0.525), 3)
	# judul
	NguiSigma.teks(_isi, "MENANG" if menang else "KALAH", 0, 305, 400, 60, KUNING_JUDUL if menang else ABU_KALAH, 4, 4)
	NguiSigma.teks(_isi, "VIVA !" if menang else "COBA LAGI !", 0, 262, 300, 18, Color.WHITE, 4, 2)
	# bawah: garis hijau + tombol
	NguiSigma.sp(_isi, "SG_UI_White", 0, -365, 3000, 40, Color(0.97, 0.98, 0.99, 0.92))
	NguiSigma.sp(_isi, "SG_UI_White", 0, -343, 3000, 4, HIJAU_TEPI)
	var kanan := NguiSigma.akar(_akar, 1.0, "Tombol")
	NguiSigma.sp(kanan, "SG_UI_Btn_01_Mid_Normal", -320, -326, 170, 48)
	NguiSigma.ikon(kanan, "UI_BG_TeamBattle_icon_camera", -380, -326, 28, 22)
	NguiSigma.teks(kanan, "BAGIKAN", -306, -326, 120, 18, Color.WHITE, 4, 2)
	NguiSigma.sentuh(kanan, -320, -326, 176, 54, _bagikan)
	NguiSigma.sp(kanan, "SG_UI_Btn_02_Mid_Normal", -128, -326, 172, 50)
	_lbl_hitung = NguiSigma.teks(kanan, "LANJUT", -128, -326, 160, 18, Color(0.06, 0.29, 0.13))
	NguiSigma.sentuh(kanan, -128, -326, 178, 56, _lanjut)
	_hitung_mundur(WAKTU_LANJUT, "%d   LANJUT", _lanjut)

## Kartu statistik (UIMatchResultProfileInfo): 192x102, kepala Self/Teammate.
func _kartu(u, x: float, y: float, diri: bool, adalah_mvp: bool) -> void:
	var st := _stat(u)
	NguiSigma.sp(_isi, "SG_UI_White", x, y, 192, 102, Color(0.843, 0.847, 0.867, 0.95))
	NguiSigma.sp(_isi, "SG_UI_Bg_ProfileInfo_Self" if diri else "SG_UI_Bg_ProfileInfo_Teammate", x, y + 37, 192, 28)
	if adalah_mvp:
		NguiSigma.ikon(_isi, "UI_HudMatch_Icon_MVP", x - 110, y + 37, 44, 28)
	NguiSigma.teks(_isi, _nama(u), x - 86, y + 37, 170, 15, Color.WHITE, 3, 2)
	var baris := [["ELIMINASI", st.kill], ["ASSIST", st.assist], ["DMG", st.dmg]]
	for i in baris.size():
		var yy := y + 12 - 20.0 * i
		NguiSigma.teks(_isi, baris[i][0], x - 86, yy, 100, 12, TEKS_KARTU, 3)
		NguiSigma.teks(_isi, str(baris[i][1]), x + 86, yy, 80, 12, TEKS_KARTU, 5)

func _bagikan() -> void:
	var img := get_viewport().get_texture().get_image()
	var dir := OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
	var nama := "Sigma_FightOut_%d.png" % Time.get_unix_time_from_system()
	if dir != "" and img.save_png(dir.path_join(nama)) == OK:
		UISigma.toast(_akar, "Tangkapan layar disimpan: " + nama)
	elif img.save_png("user://" + nama) == OK:
		UISigma.toast(_akar, "Tangkapan layar disimpan di data game")
	else:
		UISigma.toast(_akar, "Gagal menyimpan tangkapan layar")

func _lanjut() -> void:
	if _tahap == 3:
		_tahap_skor()
		return
	if _tahap >= 5:
		return
	_tahap = 5
	selesai.emit()
	queue_free()

## 4) Papan skor (DetailInfoUI pada UIHudTeamBattleMatchResult + UIHudTeamBattleMatchResultItem):
## dua tim 4 baris (MVP, avatar, nama, K/D/A, DMG, potret hero, tambah teman / suka), tombol DETAIL,
## suka/teman/lapor, hadiah, BAGIKAN, "25 LOBI". Latar & model tim tetap di belakang seperti video.
const SKALA_TABEL := 0.886

func _tahap_skor() -> void:
	_tahap = 4
	for n in ["Tim", "Tombol"]:
		var c := _akar.get_node_or_null(n)
		if c:
			c.queue_free()
	var redup := ColorRect.new()
	redup.color = Color(0.05, 0.07, 0.16, 0.45)
	redup.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	redup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_akar.add_child(redup)
	_isi = NguiSigma.akar(_akar, 0.5, "Skor")
	NguiSigma.teks(_isi, "MENANG" if menang else "KALAH", 0, 305, 400, 60, KUNING_JUDUL if menang else ABU_KALAH, 4, 4)
	NguiSigma.teks(_isi, "VIVA !" if menang else "CLOSE, BUT NO CIGAR!", 0, 262, 400, 18, Color.WHITE, 4, 2)
	var tb := NguiSigma.wadah(_isi, "Tabel")
	tb.scale = Vector2(SKALA_TABEL, SKALA_TABEL)
	tb.position.y = -10.0
	var tp: int = fo._tim(arena.pemain) if fo else 0
	var sk: Array = fo.skor if fo else [0, 0]
	var nama_tim: Array = FightOut.NAMA_TIM
	# kepala tim
	NguiSigma.sp(tb, "SG_UI_BG_TeamBattle_Title_bg_L", -31, 170, 584, 41, Color.WHITE, 2)
	NguiSigma.teks(tb, str(sk[tp]), -70, 150, 40, 30, Color.WHITE, 4, 2)
	NguiSigma.ikon(tb, "SG_ingame_CS_eagle_1", -146, 151, 43, 41)
	NguiSigma.teks(tb, nama_tim[tp], -172, 150, 313, 17, Color.WHITE, 5, 2)
	NguiSigma.sp(tb, "UI_BG_TeamBattle_vs", 2, 158, 54, 40)
	NguiSigma.sp(tb, "SG_UI_BG_TeamBattle_Title_bg_R", 31, 170, 584, 41, Color.WHITE, 0)
	NguiSigma.teks(tb, str(sk[1 - tp]), 67, 150, 40, 30, Color.WHITE, 4, 2)
	NguiSigma.ikon(tb, "SG_ingame_CS_wolf_1", 138, 150, 43, 41)
	NguiSigma.teks(tb, nama_tim[1 - tp], 163, 150, 313, 17, Color.WHITE, 3, 2)
	var tim := [[], []]
	if fo:
		for a in fo._semua():
			tim[0 if fo._tim(a) == tp else 1].append(a)
	else:
		tim[0] = [arena.pemain]
	var mvp_menang = fo.mvp(_pemenang()) if fo else null
	var mvp_kalah = fo.mvp(1 - _pemenang()) if fo else null
	for k in 2:
		var x0 := -621.0 if k == 0 else 1.0
		NguiSigma.sp(tb, "SG_UI_White", x0 + 309, 112, 611, 26, Color(0.133, 0.188, 0.298) if k == 0 else Color(0.149, 0.188, 0.302))
		NguiSigma.teks(tb, "NAMA", x0 + 61, 112, 80, 13, Color(0.792, 0.773, 0.773), 3, 2)
		NguiSigma.teks(tb, "K/D/A", x0 + 352, 112, 80, 13, Color(0.792, 0.773, 0.773), 4, 2)
		NguiSigma.teks(tb, "DMG", x0 + 416, 112, 80, 13, Color(0.792, 0.773, 0.773), 4, 2)
		var urut: Array = tim[k].duplicate()
		urut.sort_custom(func(a, b): return int(_stat(a).kill) * 100000 + int(_stat(a).dmg) > int(_stat(b).kill) * 100000 + int(_stat(b).dmg))
		for i in mini(4, urut.size()):
			_baris_skor(tb, urut[i], x0, 92.0 - 67.0 * i, k == 0, urut[i] == (mvp_menang if (k == 0) == menang else mvp_kalah))
	# bawah
	var ki := NguiSigma.akar(_akar, 0.0, "TombolKiri")
	NguiSigma.sp(ki, "SG_UI_Btn_01_Mid_Normal", 140, -326, 50, 50)
	NguiSigma.ikon(ki, "UI_BG_TeamBattle_icon_file", 140, -325, 24, 28)
	NguiSigma.sp(ki, "SG_UI_Btn_01_Mid_Normal", 260, -326, 170, 50)
	NguiSigma.ikon(ki, "UI_Result_Data_icon", 199, -324, 26, 24)
	NguiSigma.teks(ki, "DETAIL", 280, -326, 120, 18, Color(0.188, 0.239, 0.314), 4)
	NguiSigma.sentuh(ki, 260, -326, 176, 56, func(): UISigma.toast(_akar, "Detail pertandingan"))
	var ka := NguiSigma.akar(_akar, 1.0, "TombolKanan")
	NguiSigma.sp(ka, "SG_UI_White", -686, -326, 240, 44, Color(0.106, 0.114, 0.2))
	NguiSigma.sp(ka, "SG_UI_Btn_Tap01", -766, -324, 90, 52)
	NguiSigma.ikon(ka, "UI_icon_like", -766, -324, 28, 28, Color(0.188, 0.247, 0.325))
	NguiSigma.ikon(ka, "UI_Icon_Friend", -682, -324, 28, 28, Color(0.541, 0.549, 0.635))
	NguiSigma.ikon(ka, "UI_icon_Warning_red", -605, -324, 30, 28)
	NguiSigma.sp(ka, "SG_UI_Btn_01_Mid_Normal", -522, -326, 50, 50)
	NguiSigma.ikon(ka, "SG_UI_Icon_DailyRewards", -522, -326, 28, 26)
	NguiSigma.sp(ka, "SG_UI_Btn_01_Mid_Normal", -340, -326, 170, 48)
	NguiSigma.ikon(ka, "UI_BG_TeamBattle_icon_camera", -402, -324, 26, 24, Color(0.188, 0.247, 0.325))
	NguiSigma.teks(ka, "BAGIKAN", -326, -326, 120, 18, Color(0.188, 0.247, 0.325), 4)
	NguiSigma.sentuh(ka, -340, -326, 176, 54, _bagikan)
	NguiSigma.sp(ka, "SG_UI_Btn_02_Mid_Normal", -155, -326, 172, 50)
	_lbl_hitung = NguiSigma.teks(ka, "LOBI", -155, -326, 160, 18, Color(0.176, 0.227, 0.322))
	NguiSigma.sentuh(ka, -155, -326, 178, 56, _lanjut)
	_hitung_mundur(25, "%d    LOBI", _lanjut)

func _baris_skor(tb: Control, u, x0: float, y: float, kawan: bool, adalah_mvp: bool) -> void:
	var st := _stat(u)
	NguiSigma.sp(tb, "UI_BG_TeamBattle_Shelf_bg" if u == arena.pemain else "UI_BG_TeamBattle_player_bg", x0 + 312, y - 31, 614, 62)
	if adalah_mvp:
		NguiSigma.ikon(tb, "UI_HudMatch_Icon_MVP" if kawan == menang else "UI_HudMatch_Icon_MVP_01", x0 + 28, y - 14, 56, 35)
	NguiSigma.sp(tb, "SG_Icon_Callsign_Basebg_Default", x0 + 226, y - 30, 220, 60)
	var av := NguiSigma.ikon(tb, FightOut.avatar(u), x0 + 88, y - 30, 56, 56)
	av.modulate = Color.WHITE
	NguiSigma.teks(tb, _nama(u), x0 + 188, y - 31, 150, 15, Color.WHITE, 4, 2)
	NguiSigma.teks(tb, "%d/%d/%d" % [int(st.kill), int(st.get("mati", 0)), int(st.assist)], x0 + 397, y - 30, 90, 16, Color(0.212, 0.208, 0.278), 4)
	NguiSigma.teks(tb, str(int(st.dmg)), x0 + 470, y - 30, 80, 16, Color(0.212, 0.208, 0.278), 4)
	NguiSigma.sp(tb, "SG_UI_hreo_bg01" if kawan else "SG_UI_hreo_bg02", x0 + 543, y - 30, 52, 52)
	NguiSigma.ikon(tb, FightOut.potret(u), x0 + 543, y - 30, 44, 44)
	if u != arena.pemain:
		NguiSigma.ikon(tb, "UI_Icon_Friend" if kawan else "UI_icon_like", x0 + 592, y - 31, 28, 28, Color(0.216, 0.212, 0.278) if kawan else Color(0.58, 0.58, 0.624))
