// Tiruan shader peta asli "BRMobile/DiffuseColorGroup" (siang hari), dibaca dari kode GLSL di assets.zip:
//     warna = tekstur * (ambient + max(N.L, 0.35) * bayangan)
// Game asli memakai ruang warna GAMMA, jadi hitungan dilakukan pada nilai gamma lalu diubah ke linear
// untuk Godot. Hasilnya sisi gelap tetap terang (min 0.35) dan sisi kena matahari cerah seperti aslinya.
// Varian cull & alpha dibuat dari file ini oleh PetaSigma (baris berpenanda @...).
shader_type spatial;
render_mode cull_back, diffuse_lambert, specular_disabled, ambient_light_disabled;

uniform sampler2D tekstur : hint_default_white, filter_linear_mipmap, repeat_enable;   // nilai gamma mentah
uniform vec4 warna = vec4(1.0);                    // _Color (gamma)
uniform vec3 uv_skala = vec3(1.0);
uniform vec3 uv_geser = vec3(0.0);
uniform float ambient = 0.528;                     // RenderSettings ambient PVP (gamma)
uniform float kuat_bayangan = 0.38;                // kekuatan bayangan matahari scene asli
uniform float ambang_alpha = 0.4;

void fragment() {
	vec4 t = texture(tekstur, UV * uv_skala.xy + uv_geser.xy) * warna;
	ALBEDO = OUTPUT_IS_SRGB ? t.rgb : pow(t.rgb, vec3(2.2));
	// @ALFA
}

void light() {
	float w = max(dot(NORMAL, LIGHT), 0.35);
	float s = max(ATTENUATION, 1.0 - kuat_bayangan);   // bayangan tidak pernah lebih gelap dari scene asli
	vec3 g = vec3(ambient) + w * s * LIGHT_COLOR / PI;
	DIFFUSE_LIGHT += OUTPUT_IS_SRGB ? g : pow(g, vec3(2.2));
}
