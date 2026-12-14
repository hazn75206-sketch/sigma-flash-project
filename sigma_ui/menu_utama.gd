extends Control





var _ketuk: Label
var _siap := false

func _ready() -> void:
	SesiSigma.atur_layar(get_tree())
	SesiSigma.muat()
	KoneksiSigma.pasang(get_tree())
	UISigma.pasang_suara_klik(get_tree())
	PengaturanSigma.terapkan_suara()
	UISigma.musik("SG_BGM_Lobby_02")
	_ketuk = get_node_or_null("%Ketuk")
	#_splash = get_node_or_null("%Splash")
	if _ketuk:
		var tw := create_tween().set_loops()
		tw.tween_property(_ketuk, "modulate:a", 0.35, 0.8)
		tw.tween_property(_ketuk, "modulate:a", 1.0, 0.8)
	if _ketuk and not SesiSigma.perbaikan_sekarang().is_empty():
		_ketuk.text = "SERVER SEDANG DALAM PERBAIKAN"
		_ketuk.add_theme_color_override("font_color", Color(1.0, 0.82, 0.3))
	var nm := get_node_or_null("%NamaMasuk") as Label
	if nm:
		nm.visible = SesiSigma.d.nama != ""
		nm.text = SesiSigma.d.nama
	if SesiSigma.pesan != "":
		var p := SesiSigma.pesan
		SesiSigma.pesan = ""
		UISigma.toast(self, p, 4.0)

	# judul login diganti logo Sigma Flash
	var judul := get_node_or_null("Judul") as Control
	if judul:
		judul.visible = false
		var lg := TextureRect.new()
		lg.name = "LogoGame"
		lg.texture = UISigma.tex("Logo_SigmaFlash")
		lg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
		lg.position = Vector2(40, 34)
		lg.size = Vector2(540, 184)
		lg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(lg)
		move_child(lg, judul.get_index())
	var splash := get_node_or_null("Splash")
	if splash:
		splash.queue_free()
	_siapkan_tombol_keluar()
	_tutup_splash()

func _tutup_splash() -> void:
	_siap = true
	if str(SesiSigma.d.get("login", "")) == "":
		_tampil_login()
	else:
		_tampil_menu()

func _siapkan_tombol_keluar() -> void:
	var b := get_node_or_null("log_out") as Button
	if b == null:
		return
	b.text = "LOG OUT"
	b.icon = UISigma.tex("SG_ui_icon_guest")
	b.add_theme_font_override("font", load("res://sigma_ui/font/GFF-Latin-Bold.ttf"))
	b.add_theme_font_size_override("font_size", 20)
	var teks := Color(0.08, 0.08, 0.09)
	for st in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(st, teks)
	for c in ["icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_focus_color"]:
		b.add_theme_color_override(c, teks)
	b.add_theme_stylebox_override("normal", UISigma.kotak("SG_UI_White3", Color(0.92, 0.92, 0.93), Vector4(14, 6, 14, 6)))
	b.add_theme_stylebox_override("hover", UISigma.kotak("SG_UI_White3", Color.WHITE, Vector4(14, 6, 14, 6)))
	b.add_theme_stylebox_override("pressed", UISigma.kotak("SG_UI_White3", Color(0.85, 0.85, 0.86), Vector4(14, 6, 14, 6)))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_constant_override("h_separation", 8)
	b.pressed.connect(_keluar)
	UISigma.efek_tekan(b)
	b.visible = false

func _tampil_menu() -> void:
	if is_instance_valid(_login):
		_login.queue_free()
		_login = null
	var n := get_node_or_null("Nama")
	if n:
		n.queue_free()
	_siap = true
	if _ketuk:
		_ketuk.visible = true
	var nm := get_node_or_null("%NamaMasuk") as Label
	if nm:
		nm.visible = str(SesiSigma.d.get("nama", "")) != ""
		nm.text = str(SesiSigma.d.get("nama", ""))
	var b := get_node_or_null("log_out") as Button
	if b:
		b.visible = str(SesiSigma.d.get("login", "")) != ""

func _keluar() -> void:
	SesiSigma.reset()
	SesiSigma.muat_ulang()
	SesiSigma.d[SesiSigma.UPDATE_ID] = true
	SesiSigma.simpan()
	var srv = get_tree().root.get_node_or_null("ServerSigma")
	if srv != null and srv.has_method("keluar"):
		srv.call("keluar")
	var auth := "user://sigma_auth_flash_v2.cfg"
	if FileAccess.file_exists(auth):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(auth))
	_masuk_dimulai = false
	if is_instance_valid(_login):
		_login.queue_free()
		_login = null
	var b := get_node_or_null("log_out") as Button
	if b:
		b.visible = false
	_tampil_login()




var _login: Control
var _setuju := [true, true]

func _tampil_login() -> void:
	if is_instance_valid(_login):
		return
	var nb := get_node_or_null("log_out") as Button
	if nb:
		nb.visible = false
	if _ketuk:
		_ketuk.visible = false
	var nm := get_node_or_null("%NamaMasuk") as Control
	if nm:
		nm.visible = false
	_login = Control.new()
	_login.set_anchors_preset(Control.PRESET_FULL_RECT)
	_login.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_login)

	# satu baris tombol di tengah bawah: GUEST | FACEBOOK | GOOGLE, persetujuan di bawahnya (tata letak sesuai permintaan)
	var baris := HBoxContainer.new()
	baris.add_theme_constant_override("separation", 10)
	baris.alignment = BoxContainer.ALIGNMENT_CENTER
	baris.add_child(_tombol_login("GUEST", Color(0.13, 0.14, 0.18), Color.WHITE, "SG_ui_icon_guest", "guest", Vector2(176, 42), 16))
	baris.add_child(_tombol_login("FACEBOOK", Color(0.1, 0.4, 0.88), Color.WHITE, "SG_UI_icon_facebook", "fb", Vector2(176, 42), 16))
	baris.add_child(_tombol_login("GOOGLE", Color(0.95, 0.95, 0.97), Color(0.15, 0.15, 0.2), "", "google", Vector2(176, 42), 16))
	_taruh(baris, -138, Vector2(548, 42))
	_setuju[1] = true
	var cek := _centang(0, "Saya setuju dengan Syarat dan Ketentuan") as HBoxContainer
	cek.alignment = BoxContainer.ALIGNMENT_CENTER
	_taruh(cek, -86, Vector2(548, 22))
	var dk := Button.new()
	dk.flat = true
	dk.text = "Dukung kami supaya server tetap online: " + SesiSigma.LINK_DUKUNG
	dk.add_theme_font_size_override("font_size", 14)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		dk.add_theme_color_override(c, Color(1.0, 0.85, 0.3))
	dk.pressed.connect(func(): OS.shell_open(SesiSigma.LINK_DUKUNG))
	_taruh(dk, -50, Vector2(548, 22))
	dk.alignment = HORIZONTAL_ALIGNMENT_CENTER
	if SesiSigma.belum_rilis():
		_info_rilis.call_deferred()
	elif SesiSigma.perlu_update():
		_info_update.call_deferred()


func _taruh(c: Control, y_bawah: float, uk := Vector2.ZERO) -> void:
	_login.add_child(c)
	var u := uk if uk != Vector2.ZERO else c.get_combined_minimum_size()
	c.anchor_left = 0.5
	c.anchor_right = 0.5
	c.anchor_top = 1.0
	c.anchor_bottom = 1.0
	c.offset_left = -u.x * 0.5
	c.offset_right = u.x * 0.5
	c.offset_top = y_bawah
	c.offset_bottom = y_bawah + u.y

func _tombol_login(teks: String, latar: Color, warna: Color, ikon: String, jenis: String, uk := Vector2(260, 44), fs := 19) -> Button:
	var b := Button.new()
	b.custom_minimum_size = uk
	b.add_theme_font_size_override("font_size", fs)
	for st in ["normal", "hover", "pressed", "focus"]:
		var g := StyleBoxFlat.new()
		g.bg_color = latar.darkened(0.12) if st == "pressed" else latar
		g.set_corner_radius_all(2)
		g.border_color = latar.darkened(0.3)
		g.border_width_bottom = 3
		g.border_width_right = 2
		g.shadow_color = Color(0, 0, 0, 0.3)
		g.shadow_size = 3
		b.add_theme_stylebox_override(st, g)

	var isi := HBoxContainer.new()
	isi.alignment = BoxContainer.ALIGNMENT_CENTER
	isi.add_theme_constant_override("separation", 8)
	isi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	isi.set_anchors_preset(Control.PRESET_FULL_RECT)
	b.add_child(isi)
	var nama_ikon := ikon
	if jenis == "google":
		nama_ikon = "ikon_google"
	elif jenis == "x":
		nama_ikon = "ikon_x"
	if jenis == "lainnya":
		var tit := UISigma.label("•••", 11, latar, 0)
		var bulat := Panel.new()
		var gb := StyleBoxFlat.new()
		gb.bg_color = warna
		gb.set_corner_radius_all(10)
		bulat.add_theme_stylebox_override("panel", gb)
		bulat.custom_minimum_size = Vector2(20, 20)
		bulat.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		bulat.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bulat.add_child(tit)
		tit.position = Vector2(2, 1)
		isi.add_child(bulat)
	elif nama_ikon != "":
		var w := Color.WHITE if jenis == "fb" or nama_ikon.begins_with("ikon_") else warna
		var g2 := UISigma.gambar(nama_ikon, Vector2(22, 22), w)
		g2.mouse_filter = Control.MOUSE_FILTER_IGNORE
		g2.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		isi.add_child(g2)
	var l := UISigma.label(teks, fs, warna, 0)
	l.add_theme_constant_override("outline_size", 0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	isi.add_child(l)
	b.pressed.connect(func(): _pilih_login(jenis))
	UISigma.efek_tekan(b)
	return b

func _centang(i: int, teks: String) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	var b := Button.new()
	b.custom_minimum_size = Vector2(20, 20)
	for st in ["normal", "hover", "pressed", "focus"]:
		var g := StyleBoxFlat.new()
		g.bg_color = Color(0, 0, 0, 0.25)
		g.border_color = Color(1.0, 0.78, 0.2)
		g.set_border_width_all(2)
		g.set_corner_radius_all(2)
		b.add_theme_stylebox_override(st, g)
	b.text = "✓" if _setuju[i] else ""
	b.add_theme_font_size_override("font_size", 15)
	b.add_theme_color_override("font_color", Color(1.0, 0.78, 0.2))
	b.pressed.connect(func():
		_setuju[i] = not _setuju[i]
		b.text = "✓" if _setuju[i] else "")
	h.add_child(b)
	h.add_child(UISigma.label(teks, 13, Color.WHITE, 3))
	return h


func _jendela_lainnya() -> void:
	if get_node_or_null("Lainnya"):
		return
	var j := UISigma.jendela("Ubah Akun", Vector2(560, 230))
	j.akar.name = "Lainnya"
	add_child(j.akar)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	v.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	j.isi.add_child(v)
	v.add_child(_tombol_login("Sign in dengan Google", Color(0.95, 0.95, 0.97), Color(0.15, 0.15, 0.2), "", "google", Vector2(270, 44), 18))
	v.add_child(_tombol_login("Sign in dengan X", Color(0.95, 0.95, 0.97), Color(0.15, 0.15, 0.2), "", "x", Vector2(270, 44), 18))

func _pilih_login(jenis: String) -> void:
	if jenis == "lainnya":
		_jendela_lainnya()
		return
	if jenis != "guest":
		UISigma.toast(self, "Segera hadir! Saat ini hanya bisa masuk sebagai Guest")
		return
	if not (_setuju[0] and _setuju[1]):
		UISigma.toast(self, "Centang persetujuan Syarat dan Ketentuan dulu")
		return
	if SesiSigma.belum_rilis():
		_info_rilis()
		return
	if SesiSigma.perlu_update():
		_info_update()
		return
	if not SesiSigma.perbaikan_sekarang().is_empty():
		_info_perbaikan()
		return
	SesiSigma.d.login = "guest"
	SesiSigma.simpan()
	_login.queue_free()
	if SesiSigma.d.nama == "":
		_minta_nama()
	else:
		_tampil_menu()

var _t_ketuk := 0




func _kena_logout(e: InputEvent) -> bool:
	var lo := get_node_or_null("log_out") as Control
	if lo == null or not lo.visible:
		return false
	if e is InputEventKey and lo.has_focus():
		return true
	if e is InputEventMouseButton:
		return lo.get_global_rect().has_point((e as InputEventMouseButton).position)
	if e is InputEventScreenTouch:
		return lo.get_global_rect().has_point((e as InputEventScreenTouch).position)
	return false

func _input(e: InputEvent) -> void:
	var lepas: bool = (e is InputEventMouseButton or e is InputEventScreenTouch) and not e.pressed
	var tombol: bool = e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_ENTER, KEY_SPACE]
	if not (lepas or tombol):
		return
	if _kena_logout(e):
		return
	if get_node_or_null("Nama") or get_node_or_null("Perbaikan") or get_node_or_null("Rilis") or get_node_or_null("Update") or get_node_or_null("Lainnya") or _masuk_dimulai:
		return
	if is_instance_valid(_login) and _siap:
		return
	var sekarang := Time.get_ticks_msec()
	if sekarang - _t_ketuk < 400:
		return
	_t_ketuk = sekarang
	if SesiSigma.belum_rilis():
		_info_rilis()
		return
	if SesiSigma.perlu_update():
		_info_update()
		return
	if not SesiSigma.perbaikan_sekarang().is_empty():
		_info_perbaikan()
		return
	if SesiSigma.d.nama == "":
		_minta_nama()
	else:
		_masuk()


## Pengumuman sebelum login: tanggal game dibuka (hitung mundur) + ajakan dukungan Saweria.
var _lbl_mundur: Label
var _tap_rahasia := 0

func _info_rilis() -> void:
	if get_node_or_null("Rilis"):
		return
	var j := UISigma.jendela("Pengumuman", Vector2(660, 400))
	j.akar.name = "Rilis"
	add_child(j.akar)
	var l := UISigma.label("Sigma Flash akan dibuka pada\n" + SesiSigma.tanggal_rilis(), 24, Color.WHITE, 2)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	j.isi.add_child(l)
	_lbl_mundur = UISigma.label("", 22, UISigma.KUNING, 2)
	_lbl_mundur.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_mundur.mouse_filter = Control.MOUSE_FILTER_STOP
	_lbl_mundur.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed:
			_tap_rahasia += 1
			if _tap_rahasia >= 7:
				_tap_rahasia = 0
				_kode_pemilik())
	j.isi.add_child(_lbl_mundur)
	_segar_mundur()
	var w := UISigma.label("Dukung kami supaya server tetap online di\n" + SesiSigma.LINK_DUKUNG, 17, UISigma.ABU, 0)
	w.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	j.isi.add_child(w)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_theme_constant_override("separation", 16)
	var dukung := UISigma.tombol("DUKUNG KAMI", "SG_UI_Btn_01_Big", Vector2(190, 52))
	dukung.pressed.connect(func(): OS.shell_open(SesiSigma.LINK_DUKUNG))
	h.add_child(dukung)
	var ok := UISigma.tombol("OK", "SG_UI_Btn_02_Big", Vector2(172, 52))
	ok.pressed.connect(func(): UISigma.tutup_jendela(j.akar))
	h.add_child(ok)
	j.isi.add_child(h)

func _segar_mundur() -> void:
	if not is_instance_valid(_lbl_mundur):
		return
	var rilis := SesiSigma.tanggal_rilis()
	if rilis.length() <= 16:
		rilis += ":00"
	var t := Time.get_datetime_dict_from_datetime_string(rilis.replace(" ", "T"), false)
	var sisa := int(Time.get_unix_time_from_datetime_dict(t) - (Time.get_unix_time_from_system() + Time.get_time_zone_from_system().bias * 60))
	if sisa <= 0:
		_lbl_mundur.text = "Game sudah dibuka! Silakan masuk."
		return
	_lbl_mundur.text = "Dibuka dalam %02d:%02d:%02d" % [sisa / 3600, (sisa / 60) % 60, sisa % 60]
	get_tree().create_timer(1.0).timeout.connect(_segar_mundur)

func _kode_pemilik() -> void:
	var j := UISigma.jendela("Kode", Vector2(480, 240))
	add_child(j.akar)
	var inp := LineEdit.new()
	inp.secret = true
	inp.custom_minimum_size = Vector2(0, 50)
	j.isi.add_child(inp)
	var ok := UISigma.tombol("OK", "SG_UI_Btn_02_Big", Vector2(172, 52))
	ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ok.pressed.connect(func():
		var r := KodeRedeem.tukar(inp.text)
		UISigma.toast(self, "Akun pemilik aktif" if r.ok and SesiSigma.d.get("pemilik", false) else "Kode salah")
		UISigma.tutup_jendela(j.akar)
		if not SesiSigma.belum_rilis():
			var rl := get_node_or_null("Rilis")
			if rl:
				UISigma.tutup_jendela(rl))
	j.isi.add_child(ok)


## Pop-up pembaruan: tampilan unduhan data 100 MB (kecepatan naik-turun), lalu memasang, lalu selesai.
var _upd_bar: ProgressBar
var _upd_lbl: Label
var _upd_mb := 0.0
var _upd_tahap := 0     # 0 = tanya, 1 = unduh, 2 = pasang, 3 = selesai
var _upd_cepat := 2.5
var _upd_t := 0.0

func _info_update() -> void:
	if get_node_or_null("Update"):
		return
	var j := UISigma.jendela("Pembaruan", Vector2(640, 330))
	j.akar.name = "Update"
	add_child(j.akar)
	var x: Node = j.akar.find_child("*Tutup*", true, false)
	var l := UISigma.label("Versi baru Sigma Flash tersedia!\nPerbarui game sekarang untuk melanjutkan.", 21, Color.WHITE, 2)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	j.isi.add_child(l)
	_upd_lbl = UISigma.label("Ukuran unduhan: %.0f MB" % SesiSigma.update_mb(), 17, UISigma.ABU, 0)
	_upd_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	j.isi.add_child(_upd_lbl)
	_upd_bar = ProgressBar.new()
	_upd_bar.show_percentage = false
	_upd_bar.custom_minimum_size = Vector2(0, 16)
	_upd_bar.max_value = SesiSigma.update_mb()
	var jalur := StyleBoxFlat.new()
	jalur.bg_color = Color(0.1, 0.12, 0.25)
	jalur.set_corner_radius_all(6)
	var isi := StyleBoxFlat.new()
	isi.bg_color = Color(1.0, 0.85, 0.2)
	isi.set_corner_radius_all(6)
	_upd_bar.add_theme_stylebox_override("background", jalur)
	_upd_bar.add_theme_stylebox_override("fill", isi)
	_upd_bar.visible = false
	j.isi.add_child(_upd_bar)
	var ok := UISigma.tombol("PERBARUI", "SG_UI_Btn_02_Big", Vector2(190, 52))
	ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ok.pressed.connect(func():
		if _upd_tahap == 0:
			_upd_tahap = 1
			_upd_mb = 0.0
			ok.visible = false
			_upd_bar.visible = true
		elif _upd_tahap == 3:
			UISigma.tutup_jendela(j.akar))
	j.isi.add_child(ok)
	j.akar.set_meta("ok", ok)
	if x:
		x.visible = false

func _process(delta: float) -> void:
	if _upd_tahap == 0 or _upd_tahap == 3 or not is_instance_valid(_upd_bar):
		return
	_upd_t += delta
	if _upd_tahap == 1:
		if _upd_t > 0.6:
			_upd_t = 0.0
			_upd_cepat = clampf(_upd_cepat + randf_range(-0.6, 0.6), 1.2, 4.2)
		_upd_mb = minf(SesiSigma.update_mb(), _upd_mb + _upd_cepat * delta)
		_upd_bar.value = _upd_mb
		_upd_lbl.text = "Mengunduh data...  %.1f MB / %.0f MB  (%.1f MB/s)" % [_upd_mb, SesiSigma.update_mb(), _upd_cepat]
		if _upd_mb >= SesiSigma.update_mb():
			_upd_tahap = 2
			_upd_t = 0.0
	elif _upd_tahap == 2:
		_upd_bar.value = SesiSigma.update_mb()
		_upd_lbl.text = "Memasang data... %d%%" % int(clampf(_upd_t / 3.0, 0.0, 1.0) * 100.0)
		if _upd_t >= 3.0:
			_upd_tahap = 3
			SesiSigma.d[SesiSigma.UPDATE_ID] = true
			SesiSigma.simpan()
			_upd_lbl.text = "Pembaruan selesai! Selamat bermain."
			var w := get_node_or_null("Update")
			if w and w.has_meta("ok"):
				var ok: Button = w.get_meta("ok")
				ok.visible = true
				ok.text = "LANJUT"

func _info_perbaikan() -> void:
	if get_node_or_null("Perbaikan"):
		return
	var p := SesiSigma.perbaikan_sekarang()
	var j := UISigma.jendela("Pemberitahuan", Vector2(620, 290))
	j.akar.name = "Perbaikan"
	add_child(j.akar)
	var l := UISigma.label("Server sedang dalam perbaikan.\nSilakan coba lagi nanti.", 24, Color.WHITE, 2)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	j.isi.add_child(l)
	var kapan := "Selesai: belum ditentukan" if str(p.selesai) == "" else "%s  –  %s" % [str(p.mulai).right(5), str(p.selesai).right(5)]
	var w := UISigma.label("%s\n%s" % [p.ket, kapan], 17, UISigma.ABU, 0)
	w.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	j.isi.add_child(w)
	var ok := UISigma.tombol("OK", "SG_UI_Btn_02_Big", Vector2(172, 52))
	ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ok.pressed.connect(func(): UISigma.tutup_jendela(j.akar))
	j.isi.add_child(ok)

## Pembuatan nama pertama kali = prefab asli UICreateCharacter (RegisterPanel):
## SG_Register_Renamed 508x250, kolom nama SG_CheckNewbieVeteran_bg04 + dadu acak, "0/12", saran nama acak, tombol BUAT.
const MAKS_NAMA := 12

func _nama_acak() -> String:
	return ["Sigma", "Viva", "Spring", "Neo", "Ace", "Nova"].pick_random() + str(randi_range(10, 9999))

func _minta_nama() -> void:
	var akar := Control.new()
	akar.name = "Nama"
	akar.set_anchors_preset(Control.PRESET_FULL_RECT)
	akar.theme = UISigma.tema()
	akar.z_index = 50
	add_child(akar)
	if is_instance_valid(_login):
		_login.visible = false
	# latar ungu asli layar pembuatan nama (SG_Register_Bg01), menutup seluruh layar judul
	var bg := UISigma.latar(UISigma.dir() + "bg/SG_Register_Bg01.png")
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	akar.add_child(bg)
	var c := NguiSigma.akar(akar, 0.5, "RegisterPanel")
	c.position.y -= 14.0 * NguiSigma.K
	NguiSigma.sp(c, "SG_Register_Renamed", 0, 0, 508, 250)
	NguiSigma.sp(c, "SG_CheckNewbieVeteran_bg04", 20, 30, 256, 40)
	var inp := LineEdit.new()
	inp.max_length = MAKS_NAMA
	inp.alignment = HORIZONTAL_ALIGNMENT_CENTER
	inp.add_theme_font_size_override("font_size", 22)
	inp.add_theme_color_override("font_color", Color.WHITE)
	for st in ["normal", "focus", "read_only"]:
		inp.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	inp.position = NguiSigma.pos(4, 20, 30, 226, 40)
	inp.size = Vector2(226, 40)
	c.add_child(inp)
	NguiSigma.ikon(c, "SG_CheckNewbieVeteran_icon04", 160, 28, 50, 46)
	var batas := NguiSigma.teks(c, "0/%d" % MAKS_NAMA, 20, -12, 200, 18, Color(0.404, 0.533, 0.851), 4, 0)
	var salah := NguiSigma.teks(c, "", 20, -44, 300, 16, Color(1.0, 0.424, 0.424), 4, 0)
	var saran := NguiSigma.teks(c, "", 20, -84, 200, 18, Color.WHITE, 4, 2)
	NguiSigma.sp(c, "SG_CheckNewbieVeteran_Button", 165, -84, 78, 22)
	NguiSigma.teks(c, "PAKAI", 165, -84, 74, 13, Color.WHITE, 4, 1)
	NguiSigma.sp(c, "SG_UI_Btn_02_Big_Normal", 0, -200, 226, 60)
	NguiSigma.teks(c, "BUAT", 0, -200, 140, 26, Color(0.144, 0.236, 0.132), 4, 0)
	var segar := func():
		batas.text = "%d/%d" % [inp.text.length(), MAKS_NAMA]
		salah.text = ""
	inp.text_changed.connect(func(_t): segar.call())
	saran.text = _nama_acak()
	inp.text = _nama_acak()
	NguiSigma.sentuh(c, 160, 28, 56, 52, func():
		inp.text = _nama_acak()
		segar.call())
	NguiSigma.sentuh(c, 165, -84, 90, 40, func():
		inp.text = saran.text
		saran.text = _nama_acak()
		segar.call())
	NguiSigma.sentuh(c, 0, -200, 226, 60, func():
		var n := inp.text.strip_edges()
		if n.length() < 2:
			salah.text = "Nama minimal 2 karakter"
			return
		SesiSigma.d.nama = n
		SesiSigma.simpan()
		_tampil_menu())
	segar.call()

var _masuk_dimulai := false

func _masuk() -> void:
	if _masuk_dimulai:
		return
	_masuk_dimulai = true
	set_process_input(false)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ok := false
	if SesiSigma.d.nama != "":
		ok = await ServerSigma.masuk()
	if not is_inside_tree():
		return
	if SesiSigma.pesan != "":
		_masuk_dimulai = false
		set_process_input(true)
		mouse_filter = Control.MOUSE_FILTER_STOP
		return
	if not ok:
		_masuk_dimulai = false
		set_process_input(true)
		mouse_filter = Control.MOUSE_FILTER_STOP
		UISigma.toast(self, "Gagal masuk. Periksa koneksi lalu coba lagi.", 3.5)
		return
	if bool(SesiSigma.d.get("banned", false)):
		_masuk_dimulai = false
		set_process_input(true)
		mouse_filter = Control.MOUSE_FILTER_STOP
		UISigma.toast(self, "Akun diblokir oleh admin")
		return
	SesiSigma.ke_scene(get_tree(), SesiSigma.lobi())

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		get_tree().quit()
