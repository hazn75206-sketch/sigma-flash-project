// Tiruan shader "BRMobile/DiffuseColorSplatted" game asli (varian LIGHTMAP_ON, siang hari), dari kode GLSL asli:
//     dasar = campuran 3 tekstur (mask RGB)
//     lm    = lightmap * unity_Lightmap_HDR.x;  lum = dot(lm, (0.22, 0.707, 0.071))
//     warna = dasar * (0.6 + 0.4 * lum)
// Material tanah asli tidak ada di aset; lightmap_hdr = 1.0 dipilih karena hasilnya (~0.9x tekstur)
// cocok dengan warna daratan di gambar minimap asli (pengali 2.0 membuat tanah hampir putih).
// Dihitung di ruang GAMMA seperti game asli lalu diubah ke linear. Bayangan realtime hanya menggelapkan.
shader_type spatial;
render_mode diffuse_lambert, specular_disabled, ambient_light_disabled;

uniform sampler2D mask_map : hint_default_white, filter_linear;
uniform sampler2D splat1 : filter_linear_mipmap, repeat_enable;      // nilai gamma mentah
uniform sampler2D splat2 : filter_linear_mipmap, repeat_enable;
uniform sampler2D splat3 : filter_linear_mipmap, repeat_enable;
uniform sampler2D light_map : hint_default_white, filter_linear;
uniform float ukuran_ubin = 0.12;     // pengulangan tekstur per unit dunia
uniform float lightmap_hdr = 1.0;     // unity_Lightmap_HDR.x (lihat catatan di atas)
uniform float kuat_bayangan = 0.38;
uniform bool satu_tekstur = false;    // true = hanya splat1 (pasir)

varying vec3 posisi_dunia;

void vertex() {
	posisi_dunia = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 t = posisi_dunia.xz * ukuran_ubin;
	vec3 dasar;
	if (satu_tekstur) {
		dasar = texture(splat1, t).rgb;
	} else {
		vec3 m = texture(mask_map, UV).rgb;
		m /= max(m.r + m.g + m.b, 0.001);
		dasar = texture(splat1, t).rgb * m.r + texture(splat2, t).rgb * m.g + texture(splat3, t).rgb * m.b;
	}
	vec3 lm = texture(light_map, UV).rgb * lightmap_hdr;
	float lum = dot(lm, vec3(0.22, 0.707, 0.071));
	vec3 kd = dasar * (0.6 + 0.4 * lum);
	ALBEDO = OUTPUT_IS_SRGB ? kd : pow(kd, vec3(2.2));
	ROUGHNESS = 1.0;
}

void light() {
	float s = max(ATTENUATION, 1.0 - kuat_bayangan);   // bayangan tidak pernah lebih gelap dari scene asli
	DIFFUSE_LIGHT += vec3(OUTPUT_IS_SRGB ? s : pow(s, 2.2));
}
