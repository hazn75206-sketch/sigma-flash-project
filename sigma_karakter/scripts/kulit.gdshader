shader_type spatial;
// Lapisan kulit di bawah baju hero (lengan, leher, perut). Ukurannya SAMA dengan badan asli (tidak diciutkan),
// tapi kedalamannya didorong sedikit menjauhi kamera supaya baju selalu menang dan kulit tidak menembus baju.
// Pencahayaan sama dengan avatar_gamma.gdshader (rumus shader avatar asli, ruang gamma + ACES).
render_mode unshaded, cull_back;

uniform vec4 warna = vec4(0.75, 0.51, 0.45, 1.0);       // warna kulit (gamma, dari tekstur kepala)
uniform float dorong = 0.012;   // dalam satuan model (tinggi karakter ~1)
uniform vec3 arah_matahari = vec3(0.4, 0.7, 0.6);
uniform vec3 warna_matahari = vec3(0.507, 0.474, 0.434);  // AvatarLight asli
uniform float balik = 0.75;
uniform vec4 ambient_karakter = vec4(0.784, 0.784, 0.784, 0.851);

varying vec3 cahaya;

void vertex() {
	vec3 n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 v = normalize(CAMERA_POSITION_WORLD - p);
	vec3 d = normalize(vec3(v.x, normalize(arah_matahari).y, v.z));
	cahaya = clamp(1.0 + (dot(n, d) - 1.0) * balik, 0.0, 1.0) * warna_matahari;
	float skala = length(MODEL_MATRIX[0].xyz);
	vec4 vv = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	vv.xyz += normalize(vv.xyz) * dorong * skala;
	POSITION = PROJECTION_MATRIX * vv;
}

void fragment() {
	vec3 g = warna.rgb * cahaya + warna.rgb * ambient_karakter.rgb * ambient_karakter.a;
	vec3 x = g * g;
	x = (x * (2.51 * x + 0.03)) / (x * (2.43 * x + 0.59) + 0.14);
	vec3 kx = sqrt(clamp(x, vec3(0.0), vec3(1.0)));
	ALBEDO = OUTPUT_IS_SRGB ? kx : pow(kx, vec3(2.2));
}
