extends RefCounted
class_name TataLetak









const DIR := "res://sigma_ui/tata_letak/"
const LEWATI := ["script", "name", "owner", "unique_name_in_owner", "scene_file_path", "metadata/_edit_lock_",
	"multiplayer", "process_mode", "process_priority", "editor_description"]

static var _md5 := {}
static var _md5_dimuat := false



static func pasang(akar: Node, nama: String, tanpa_posisi := false) -> void:
	if not is_instance_valid(akar):
		return
	nama = _slug(nama)
	rapikan_nama(akar)
	if OS.get_environment("SIGMA_PANGGANG") == "1":
		panggang(akar, nama)
		return
	var p_edit := DIR + nama + ".tscn"
	var p_asli := DIR + nama + "_asli.tscn"
	if not ResourceLoader.exists(p_edit) or not ResourceLoader.exists(p_asli):
		return
	if not _diubah(p_edit, nama):
		return
	var edit: Node = (load(p_edit) as PackedScene).instantiate()
	var asli: Node = (load(p_asli) as PackedScene).instantiate()
	_terapkan(edit, asli, akar, tanpa_posisi)
	edit.free()
	asli.free()

static func _slug(s: String) -> String:
	var r := ""
	for ch in s.to_lower().strip_edges():
		r += ch if (ch >= "a" and ch <= "z") or (ch >= "0" and ch <= "9") else "_"
	while r.contains("__"):
		r = r.replace("__", "_")
	return r.trim_prefix("_").trim_suffix("_")


static func rapikan_nama(n: Node) -> void:
	for c in n.get_children():
		if str(c.name).contains("@"):
			c.name = c.get_class()
		rapikan_nama(c)

static func _diubah(p_edit: String, nama: String) -> bool:
	if not _md5_dimuat:
		_md5_dimuat = true
		var f := FileAccess.open(DIR + "md5.json", FileAccess.READ)
		if f:
			var d = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				_md5 = d
	return FileAccess.get_md5(p_edit) != str(_md5.get(nama, ""))

const POSISI := ["position", "scale", "size", "offset_left", "offset_top", "offset_right", "offset_bottom", "global_position"]

static func _terapkan(edit: Node, asli: Node, kode: Node, tanpa_posisi := false) -> void:

	for pr in edit.get_property_list():
		var n: String = pr.name
		if not (int(pr.usage) & PROPERTY_USAGE_STORAGE) or n in LEWATI or n.begins_with("metadata/") or (tanpa_posisi and n in POSISI):
			continue
		var v = edit.get(n)
		if _sama(v, asli.get(n)):
			continue
		if n in kode:
			kode.set(n, v)

	for c in asli.get_children():
		var ke := kode.get_node_or_null(NodePath(str(c.name)))
		if ke == null:
			continue
		var ce := edit.get_node_or_null(NodePath(str(c.name)))
		if ce == null:
			if ke is CanvasItem:
				(ke as CanvasItem).visible = false
			continue
		_terapkan(ce, c, ke, tanpa_posisi)

	for c in edit.get_children():
		if asli.get_node_or_null(NodePath(str(c.name))) == null and kode.get_node_or_null(NodePath(str(c.name))) == null:
			var baru := c.duplicate()
			kode.add_child(baru)
			var urut := c.get_index()
			if urut < kode.get_child_count():
				kode.move_child(baru, urut)

static func _sama(a, b, dalam := 0) -> bool:
	if typeof(a) != typeof(b):
		return false
	if a is Resource and b is Resource:
		if a == b:
			return true
		var pa: String = a.resource_path
		var pb: String = b.resource_path
		if pa != "" and not pa.contains("::") or pb != "" and not pb.contains("::"):
			return pa == pb
		if a.get_class() != b.get_class() or dalam > 3:
			return a.get_class() == b.get_class()
		for pr in a.get_property_list():
			if int(pr.usage) & PROPERTY_USAGE_STORAGE and pr.name != "resource_path" and pr.name != "resource_name":
				if not _sama(a.get(pr.name), b.get(pr.name), dalam + 1):
					return false
		return true
	if a is Object or b is Object:
		return a == b
	if a is float:
		return is_equal_approx(a, b)
	return a == b


static func panggang(akar: Node, nama: String) -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	var salin := akar.duplicate(0)
	if salin is Control and is_equal_approx(salin.anchor_right, 1.0) and is_equal_approx(salin.anchor_bottom, 1.0):
		salin.offset_left = 0; salin.offset_top = 0; salin.offset_right = 0; salin.offset_bottom = 0
	_pemilik(salin, salin)
	var ps := PackedScene.new()
	ps.pack(salin)
	ResourceSaver.save(ps, DIR + nama + ".tscn")
	ResourceSaver.save(ps, DIR + nama + "_asli.tscn")
	salin.free()
	var md := {}
	var f := FileAccess.open(DIR + "md5.json", FileAccess.READ)
	if f:
		var d = JSON.parse_string(f.get_as_text())
		if d is Dictionary:
			md = d
		f.close()
	md[nama] = FileAccess.get_md5(DIR + nama + ".tscn")
	f = FileAccess.open(DIR + "md5.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(md, "\t"))
	f.close()
	print("PANGGANG ", nama)

static func _pemilik(n: Node, p: Node) -> void:
	for c in n.get_children():
		c.owner = p
		_pemilik(c, p)
