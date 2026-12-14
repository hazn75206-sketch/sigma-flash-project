// Tiruan shader avatar asli "BRMobile/Avatar/Cloth" (material AvatarCommonCloth / AvatarHair),
// dibaca dari kode GLSL di assets.zip (globalgamemanagers.assets):
//   arah cahaya = (arah ke kamera di bidang datar, tinggi matahari)  -> karakter selalu diterangi dari depan
//   L     = clamp(1 + (N.arah - 1) * _ReverseLightStrength)          (0.75)
//   warna = tekstur * (L * warna_matahari + _CustomCharacterAmbinet.rgb * .a)   (0.784 * 0.851; rambut .a = 0.5)
//   lalu kurva ACES di dalam shader: x = warna^2, aces(x), sqrt  -> terang tapi tidak "gosong"
// Semua dihitung di ruang GAMMA seperti game asli. Bayangan tidak dipakai (shader asli juga tidak).
// Varian alpha dibuat oleh SigmaKarakter (baris @ALFA).
shader_type spatial;
render_mode unshaded, cull_back;

uniform sampler2D tekstur : hint_default_white, filter_linear_mipmap;   // nilai gamma mentah
uniform vec4 warna = vec4(1.0);                          // _TintColor
uniform vec3 arah_matahari = vec3(0.4, 0.7, 0.6);        // arah KE matahari (dunia), diatur SigmaKarakter.atur_matahari
uniform vec3 warna_matahari = vec3(0.507, 0.474, 0.434);  // _LightColor0 = AvatarLight asli (0.78, 0.729, 0.667) x 0.65
uniform float balik = 0.75;                              // _ReverseLightStrength
uniform vec4 ambient_karakter = vec4(0.784, 0.784, 0.784, 0.851);   // _CustomCharacterAmbinet
uniform float ambang_alpha = 0.5;                        // _Cutoff

varying vec3 cahaya;

void vertex() {
	vec3 n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 v = normalize(CAMERA_POSITION_WORLD - p);
	vec3 d = normalize(vec3(v.x, normalize(arah_matahari).y, v.z));
	float l = clamp(1.0 + (dot(n, d) - 1.0) * balik, 0.0, 1.0);
	cahaya = l * warna_matahari;
}

void fragment() {
	vec4 t = texture(tekstur, UV) * warna;
	vec3 g = t.rgb * cahaya + t.rgb * ambient_karakter.rgb * ambient_karakter.a;
	vec3 x = g * g;
	x = (x * (2.51 * x + 0.03)) / (x * (2.43 * x + 0.59) + 0.14);
	g = sqrt(clamp(x, vec3(0.0), vec3(1.0)));
	ALBEDO = OUTPUT_IS_SRGB ? g : pow(g, vec3(2.2));
	// @ALFA
}
