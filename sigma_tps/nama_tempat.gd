extends CanvasLayer
class_name NamaTempat





const TEMPAT: = [
	["Dockyard", 0.398, 0.117], ["Range", 0.268, 0.196], ["East Bank", 0.581, 0.203], ["Tomb", 0.21, 0.284], 
	["Grange", 0.429, 0.273], ["Farm", 0.707, 0.289], ["Bason", 0.311, 0.332], ["Villa", 0.819, 0.364], 
	["Viewpoint", 0.128, 0.374], ["Hatala Strip", 0.42, 0.432], ["Hilltop", 0.609, 0.507], ["Horn Town", 0.904, 0.519], 
	["Garage", 0.183, 0.563], ["Bell Tower", 0.356, 0.564], ["Old Town", 0.707, 0.609], ["River Mouth", 0.43, 0.677], 
	["Seashore Village", 0.146, 0.737], ["Poselok", 0.57, 0.744], ["Branca", 0.849, 0.809], ["Juno Electric", 0.518, 0.837], 
]

const PUSAT: = Vector2(-532.0, 27.3)
const LEBAR: = 1739.0
const TINGGI: = 6.0

var arena: Node
var _label: = []

static func titik(u: float, v: float) -> Vector3:
	return Vector3(PUSAT.x - (u - 0.5) * LEBAR, TINGGI, PUSAT.y - (v - 0.55) * LEBAR)

func _ready() -> void :
	layer = 3
	for t in TEMPAT:
		var l: = Label.new()
		l.text = t[0]
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.add_theme_font_override("font", UISigma.font())
		l.add_theme_color_override("font_color", Color.WHITE)
		l.add_theme_color_override("font_outline_color", Color(0.05, 0.08, 0.12, 0.8))
		l.add_theme_constant_override("outline_size", 6)
		l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.45))
		l.add_theme_constant_override("shadow_offset_x", 2)
		l.add_theme_constant_override("shadow_offset_y", 3)
		l.visible = false
		add_child(l)
		_label.append([l, titik(t[1], t[2])])

func _process(_d: float) -> void :
	var udara: = arena != null and is_instance_valid(arena) and str(arena.get("fase")) in ["pesawat", "terjun", "parasut"]
	var cam: = get_viewport().get_camera_3d()
	for it in _label:
		var l: Label = it[0]
		var p: Vector3 = it[1]
		if not udara or cam == null or cam.is_position_behind(p):
			l.visible = false
			continue
		var d: = cam.global_position.distance_to(p)

		var a: = clampf((d - 60.0) / 60.0, 0.0, 1.0) * clampf((1700.0 - d) / 300.0, 0.0, 1.0)
		l.visible = a > 0.02
		if not l.visible:
			continue
		l.modulate.a = a
		l.add_theme_font_size_override("font_size", int(clampf(58.0 - d / 25.0, 20.0, 48.0)))
		l.size = l.get_minimum_size()
		l.position = cam.unproject_position(p) - l.size * 0.5
