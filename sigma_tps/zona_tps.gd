extends Node3D
class_name ZonaTPS






signal berubah(pesan: String)

const DIR: = "res://sigma_tps/zona/"
const PUSAT_PULAU: = Vector2(-532, 114)

const TAHAP: = [[50.0, 35.0, 420.0, 4], [40.0, 30.0, 220.0, 8], [35.0, 25.0, 110.0, 12], [30.0, 20.0, 50.0, 18], [25.0, 15.0, 8.0, 28]]

@export var jari_awal: = 950.0
@export var pusat_akhir: = Vector3.ZERO

var tahap: = -1
var menyusut: = false
var selesai: = false
var sisa: = 0.0
var pusat: = Vector2.ZERO
var jari: = 0.0
var pusat_baru: = Vector2.ZERO
var jari_baru: = 0.0
var kerusakan: = 1

var _pusat_lama: = Vector2.ZERO
var _jari_lama: = 0.0
var _dinding: MeshInstance3D
var _mat: ShaderMaterial
var _t_rusak: = 0.0
var _S: GDScript = PrajuritTPS._S

func _ready() -> void :
	pusat = PUSAT_PULAU.lerp(Vector2(pusat_akhir.x, pusat_akhir.z), 0.2)
	jari = jari_awal
	var m: = CylinderMesh.new()
	m.top_radius = 1.0
	m.bottom_radius = 1.0
	m.height = 1.0
	m.radial_segments = 96
	m.rings = 1
	m.cap_top = false
	m.cap_bottom = false
	_mat = ShaderMaterial.new()
	_mat.shader = load(DIR + "zona_dinding.gdshader")
	_mat.set_shader_parameter("pola", load(DIR + "VFX_HD_Electric_SP.png"))
	m.material = _mat
	_dinding = MeshInstance3D.new()
	_dinding.mesh = m
	_dinding.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_dinding.extra_cull_margin = 2000.0
	add_child(_dinding)
	_tahap_berikut()


func di_dalam(p: Vector3) -> bool:
	return Vector2(p.x, p.z).distance_to(pusat) <= jari

func _tahap_berikut() -> void :
	tahap += 1
	if tahap >= TAHAP.size():
		selesai = true
		sisa = 0.0
		berubah.emit("selesai")
		return
	var t: Array = TAHAP[tahap]
	menyusut = false
	sisa = t[0]
	kerusakan = int(t[3])
	jari_baru = float(t[2])

	var tuju: = Vector2(pusat_akhir.x, pusat_akhir.z) + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * jari_baru * 0.4
	var maks: = maxf(jari - jari_baru, 0.0)
	var d: = tuju - pusat
	if d.length() > maks:
		d = d.normalized() * maks
	pusat_baru = pusat + d
	if _S:
		_S.main("SFX_Shrink_MessageBox", 0.0)
	berubah.emit("umumkan")

func _process(delta: float) -> void :
	if not selesai:
		sisa -= delta
		if not menyusut and sisa <= 0.0:
			menyusut = true
			_pusat_lama = pusat
			_jari_lama = jari
			sisa = TAHAP[tahap][1]
			if _S:
				_S.main("SFX_AMB_Alarm_Shrink", -4.0)
			berubah.emit("menyusut")
		elif menyusut:
			var k: = 1.0 - clampf(sisa / float(TAHAP[tahap][1]), 0.0, 1.0)
			pusat = _pusat_lama.lerp(pusat_baru, k)
			jari = lerpf(_jari_lama, jari_baru, k)
			if sisa <= 0.0:
				_tahap_berikut()
	_dinding.position = Vector3(pusat.x, 100.0, pusat.y)
	_dinding.scale = Vector3(maxf(jari, 0.5), 320.0, maxf(jari, 0.5))
	_mat.set_shader_parameter("keliling", TAU * jari)

	_t_rusak -= delta
	if _t_rusak <= 0.0:
		_t_rusak = 1.0
		for p in get_tree().get_nodes_in_group("prajurit"):
			var pr: = p as PrajuritTPS
			if pr and pr.hidup and ( not pr.dikendalikan or pr.kendaraan != null) and not di_dalam(pr.global_position):
				pr.kena_zona(kerusakan)


func teks() -> String:
	if selesai:
		return "Safe Zone has closed"
	var mm: = int(maxf(sisa, 0.0)) / 60
	var ss: = int(maxf(sisa, 0.0)) % 60
	if menyusut:
		return "Safe Zone is shrinking %02d:%02d" % [mm, ss]
	return "Safe Zone will shrink in %02d:%02d" % [mm, ss]
