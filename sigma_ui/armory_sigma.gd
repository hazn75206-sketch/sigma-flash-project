extends HalamanSigma
class_name ArmorySigma






const KATEGORI: = [
	["Rifle", [
		["M4A1", "SG_Icon_Slot_M4A1", "primary/M4A1", "M4A1 expends AR ammo. A classic all-rounder. Can be upgraded to the M4A1-X with M4 Chip."], 
		["AK47", "SG_Icon_Slot_AK", "primary/AK47", "AK47 expends AR ammo. Probably the rifle that took the most human lives."], 
		["M14", "SG_Icon_Slot_M14", "primary/M14", "M14 expends AR Ammo. Single-shots only but capable of high damage."], 
		["SCAR", "SG_Icon_Slot_Scar", "primary/SCAR", "SCAR expends AR ammo. Weapon favored by the US Special Forces."], 
		["GROZA", "SG_Icon_slot_GROZA", "primary/Groza", "Groza expends AR ammo. Only available in airdrops."], 
		["XM8", "SG_Icon_Slot_XM8", "primary/XM8", "XM8 uses AR ammo and is a new generation lightweight assault rifle."], 
		["AUG", "SG_Icon_Slot_AUG", "", "AUG expends AR ammo. A bullpup rifle with built-in scope, accurate at mid range."], 
		["AR15", "SG_Icon_slot_AR15", "primary/AR15", "AR15 expends AR ammo. Light, precise and easy to control."], 
		["G36", "SG_Icon_slot_G36", "primary/G36", "G36 expends AR Ammo. It supports two firing modes and is therefore a well-rounded weapon for many kinds of battles."], 
	]], 
	["Marksman Rifle", [
		["SVD", "SG_Icon_slot_SVD", "primary/SVD", "A Marksman Rifle, the SVD expends AR Ammo and is suitable for long-range combat. Only found in airdrops."], 
		["VSS", "SG_Icon_Slot_VSS", "primary/VSS", "VSS expends SMG ammo. Silencer and scope included."], 
	]], 
	["Machine Gun", [
		["M249", "SG_Icon_slot_M249", "primary/Machinegun", "M249 expends AR Ammo. Comes with bipods, high ammo capacity and firing rate, best used when in squat or prone positions."], 
		["M60", "SG_Icon_Slot_M60", "primary/M60", "M60 expends AR Ammo. A Light Machine Gun with large ammo capacity, best used in squat and prone positions."], 
	]], 
	["SMG", [
		["MP5", "SG_Icon_Slot_MP5", "primary/MP5", "MP5 expends SMG ammo. Good for short and mid ranges."], 
		["P90", "SG_Icon_Slot_P90", "primary/P90", "P90, uses SMG ammo, powerful in close ranged combat"], 
		["UMP", "SG_Icon_Slot_UMP", "primary/UMP45", "UMP expends SMG ammo. Easy to control, its light weight allows user to move faster."], 
		["UZI", "SG_Icon_Slot_UZI", "secondary/UZI", "SMG with insane rate of fire. The insane firing rate means that the user runs out of ammo quickly."], 
		["Vector", "SG_Icon_Slot_Vector", "primary/Vector", "Vector expends SMG ammo. Extremely high firing rate at close range."], 
		["PP19", "SG_Icon_slot_PP19", "primary/PP19", "PP19 expends SMG ammo. A large helical magazine keeps the fight going."], 
	]], 
	["Shotgun", [
		["M1887", "SG_Icon_Slot_M1887", "primary/M1887", "M1887 expends SG ammo. A lever-action shotgun with devastating damage up close."], 
		["SPAS12", "SG_Icon_Slot_SPAS12", "primary/SPAS12", "SPAS12 expends SG ammo. Powerful pump-action shotgun for close quarters."], 
		["BM94", "SG_Icon_Slot_BM94", "primary/BM94", "BM94 expends SG ammo. Long range shotgun with a pre-attached scope."], 
	]], 
	["Sniper", [
		["AWM", "SG_Icon_Slot_AWM", "primary/AWM", "AWM expends AWM ammo. A powerful weapon loved by snipers."], 
	]], 
	["Pistol", [
		["USP", "SG_Icon_slot_USP", "secondary/USP45", "USP expends HG ammo. A small pistol suitable for self defence."], 
		["G18", "SG_Icon_Slot_G18", "secondary/G18", "G18 expends HG Ammo. A tiny yet powerful 3-shot-burst weapon."], 
		["M500", "SG_Icon_Slot_M500", "secondary/M500", "M500 expends HG ammo. A heavy revolver with a scope, each shot hits hard."], 
	]], 
	["Melee", [
		["Pan", "SG_Icon_Slot_Changuo", "melee/Pan", "A rusty pan engraved with the letters S.Q. Believed to be the initials of its previous owner."], 
		["Bat", "SG_Icon_Slot_Baseballbat", "melee/Baseballbat", "You can hit your enemy with it or use it as a protection for your back."], 
		["Katana", "SG_Icon_slot_Katana", "melee/Katana", "A melee weapon that can block bullets when it is on your back or when you are holding it."], 
		["Knife", "SG_Icon_Slot_ThrowingKnife", "throwable/ThrowingKnife", "This knife looks really familiar..."], 
	]], 
	["Others", [
		["M79", "SG_Icon_Slot_M79", "secondary/M79", "M79, a grenade launcher that expends 40mmSR, capable of large area damage and only found in airdrops."], 
		["Treatment Gun", "SG_Icon_slot_TREATMENTGUN", "secondary/TreatmentGun", "Heals teammates and yourself instead of dealing damage."], 
		["Charge Buster", "SG_Icon_ChargeShot_Render", "primary/ChargeShot", "A high-tech weapon that expends energy when firing. Continuous firing will cause overheating."], 
	]], 
]

var _kat: = 0
var _pilih: = 0
var _tombol_kat: = []
var _daftar: VBoxContainer
var _nama: Label
var _ket: Label
var _pakai: Button
var _skin: HBoxContainer
var _zoom: = false

const UNGU: = Color(0.88, 0.45, 0.98)

func _init() -> void :
	judul = "ARMORY"

func _ready() -> void :
	super._ready()
	lobi.panggung.set_latar("armory")
	lobi.panggung.geser_layar = 0.06
	buat_atas()
	_buat_kategori()
	_buat_daftar()
	_buat_info()
	_buat_kanan()
	_buat_skin()

	var pakai: String = SesiSigma.d.senjata_utama
	for k in KATEGORI.size():
		for i in KATEGORI[k][1].size():
			if KATEGORI[k][1][i][2] == pakai:
				_kat = k
				_pilih = i
	tampil_kategori(_kat, _pilih)

func tutup() -> void :
	lobi.panggung.sembunyi_objek()
	lobi.panggung.pose_lobi()
	super.tutup()



func _buat_kategori() -> void :
	var gul: = ScrollContainer.new()
	gul.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	gul.custom_minimum_size = Vector2(150, 430)
	gul.scroll_deadzone = 8
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	gul.add_child(v)
	for k in KATEGORI.size():
		var b: = Button.new()
		b.text = "  " + KATEGORI[k][0]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(146, 44)
		b.mouse_filter = Control.MOUSE_FILTER_PASS
		b.add_theme_font_size_override("font_size", 15)
		var t: = k
		b.pressed.connect( func(): tampil_kategori(t, 0))
		UISigma.efek_tekan(b)
		v.add_child(b)
		_tombol_kat.append(b)
	jangkar(gul, 0, 0, 12, 60)

func _buat_daftar() -> void :
	var gul: = ScrollContainer.new()
	gul.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	gul.custom_minimum_size = Vector2(84, 486)
	gul.scroll_deadzone = 8
	_daftar = VBoxContainer.new()
	_daftar.add_theme_constant_override("separation", 6)
	gul.add_child(_daftar)
	jangkar(gul, 0, 0, 166, 56)


func _buat_info() -> void :
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_nama = UISigma.label("", 30, UNGU, 4)
	_nama.add_theme_color_override("font_outline_color", Color(0.2, 0.08, 0.35))
	v.add_child(_nama)
	_ket = UISigma.label("", 13, Color.WHITE, 2)
	_ket.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_ket.custom_minimum_size = Vector2(220, 0)
	v.add_child(_ket)
	jangkar(v, 0, 0, 262, 58)

	var miring: = FontVariation.new()
	miring.base_font = _nama.get_theme_font("font")
	miring.variation_embolden = 0.6
	miring.variation_transform = Transform2D(Vector2(1, 0), Vector2(-0.22, 1), Vector2.ZERO)
	_nama.add_theme_font_override("font", miring)


func _buat_kanan() -> void :
	var h: = HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	for it in [["SG_UI_Icon_search", true], ["SG_Icon_Slot_M4A1", false]]:
		var b: = Button.new()
		b.custom_minimum_size = Vector2(46, 46)
		var bulat: = StyleBoxFlat.new()
		bulat.bg_color = Color(0.1, 0.35, 0.45, 0.85)
		bulat.border_color = Color(1, 1, 1, 0.9)
		bulat.set_border_width_all(2)
		bulat.set_corner_radius_all(23)
		for st in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(st, bulat)
		var uk: = Vector2(28, 28) if it[1] else Vector2(36, 22)
		var ik: = UISigma.gambar(it[0] if UISigma.ada(it[0]) else "SG_UI_Icon_search", uk)
		ik.position = (Vector2(46, 46) - uk) * 0.5
		ik.size = uk
		ik.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(ik)
		var zoom: bool = it[1]
		b.pressed.connect( func():
			_zoom = zoom
			_tampil_3d())
		UISigma.efek_tekan(b)
		h.add_child(b)
	jangkar(h, 1, 1, -64, -180)
	_pakai = UISigma.tombol("PAKAI", "SG_UI_Btn_02_Big", Vector2(150, 44), 20)
	_pakai.pressed.connect(_pasang)
	jangkar(_pakai, 1, 1, -60, -118)


func _buat_skin() -> void :
	var p: = kotak(Color(0.05, 0.1, 0.25, 0.55), Vector2(720, 92))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	jangkar(p, 1, 1, -40, -10)
	_skin = HBoxContainer.new()
	_skin.add_theme_constant_override("separation", 10)
	_skin.position = Vector2(12, 8)
	p.add_child(_skin)



func tampil_kategori(k: int, pilih: int) -> void :
	_kat = k
	for j in _tombol_kat.size():
		var b: Button = _tombol_kat[j]
		gaya(b, "SG_UI_White3", Color(0.3, 0.88, 0.85) if j == k else Color(0.1, 0.12, 0.33, 0.95), Vector4(10, 2, 6, 2))
		for c in ["font_color", "font_hover_color", "font_pressed_color"]:
			b.add_theme_color_override(c, Color.WHITE)
	pilih_senjata(pilih)

func pilih_senjata(i: int) -> void :
	var daftar: Array = KATEGORI[_kat][1]
	_pilih = clampi(i, 0, daftar.size() - 1)
	for c in _daftar.get_children():
		c.queue_free()
	for n in daftar.size():
		_daftar.add_child(_kartu(daftar[n], n == _pilih, n))
	var w: Array = daftar[_pilih]
	_nama.text = str(w[0]).to_upper()
	_ket.text = w[3]
	_segarkan_pakai()
	_isi_skin(w)
	_tampil_3d()


func _slot(path: String) -> String:
	if path.begins_with("primary/"):
		return "senjata_utama"
	if path.begins_with("secondary/"):
		return "senjata_kedua"
	return ""

func _segarkan_pakai() -> void :
	var path: String = KATEGORI[_kat][1][_pilih][2]
	var slot: = _slot(path)
	_pakai.visible = slot != ""
	if slot == "":
		return
	var dipakai: = str(SesiSigma.d.get(slot, "")) == path
	_pakai.text = "DIPAKAI" if dipakai else "PAKAI"
	_pakai.disabled = dipakai
	_pakai.modulate = Color(0.75, 0.75, 0.78) if dipakai else Color.WHITE

func _pasang() -> void :
	var path: String = KATEGORI[_kat][1][_pilih][2]
	var slot: = _slot(path)
	if slot == "":
		return
	SesiSigma.d[slot] = path
	SesiSigma.simpan()
	UISigma.toast(lobi.ui, KATEGORI[_kat][1][_pilih][0] + " dipakai")
	pilih_senjata(_pilih)


func _isi_skin(w: Array) -> void :
	for c in _skin.get_children():
		c.queue_free()
	var slot: = _slot(w[2])
	var dipakai: bool = slot != "" and str(SesiSigma.d.get(slot, "")) == w[2]
	var k: = Panel.new()
	k.custom_minimum_size = Vector2(140, 76)
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(0.45, 0.2, 0.75)
	sb.border_color = Color(1.0, 0.85, 0.2)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(3)
	k.add_theme_stylebox_override("panel", sb)
	var g: = UISigma.gambar(w[1], Vector2(110, 60))
	g.position = Vector2(15, 8)
	g.size = Vector2(110, 60)
	k.add_child(g)
	_di_label(k, "Default", Vector2(6, 54))
	if dipakai:
		var cek: = UISigma.label("✓", 16, Color(1.0, 0.85, 0.2), 2)
		cek.position = Vector2(120, 52)
		k.add_child(cek)
	_skin.add_child(k)

func _di_label(induk: Control, t: String, pos: Vector2) -> void :
	var l: = UISigma.label(t, 10, Color.WHITE, 2)
	l.position = pos
	induk.add_child(l)


func _tampil_3d() -> void :
	var path: String = KATEGORI[_kat][1][_pilih][2]
	var pg = lobi.panggung
	if _zoom and path != "":
		pg.tampil_objek("res://sigma_senjata/held/" + path + ".glb", 0.8, 0.6, true)
	else:
		pg.sembunyi_objek()
		pg.pose_senjata(path)



func _kartu(w: Array, dipilih: bool, idx: int) -> Button:
	var b: = Button.new()
	b.custom_minimum_size = Vector2(78, 82)
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	var st: = StyleBoxTexture.new()
	st.texture = UISigma.tex("BG_UI_WeaponSkin_ItemBG")
	for s2 in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(s2, st)
	var l: = UISigma.label(w[0], 10, Color(0.2, 0.22, 0.35), 0)
	l.position = Vector2(5, 2)
	b.add_child(l)
	var g: = UISigma.gambar(w[1], Vector2(66, 56))
	g.position = Vector2(6, 18)
	g.size = Vector2(66, 56)
	g.rotation_degrees = -28.0
	g.pivot_offset = Vector2(33, 28)
	b.add_child(g)
	var jml: = UISigma.label("1", 11, Color(0.15, 0.17, 0.25), 0)
	jml.position = Vector2(66, 64)
	b.add_child(jml)
	if dipilih:
		var r: = ReferenceRect.new()
		r.border_color = Color(1.0, 0.82, 0.2)
		r.border_width = 3
		r.editor_only = false
		r.size = Vector2(78, 82)
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(r)
	b.pressed.connect( func(): pilih_senjata(idx))
	UISigma.efek_tekan(b)
	return b
