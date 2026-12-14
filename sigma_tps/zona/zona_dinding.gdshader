shader_type spatial;
// Dinding Electric Zone: tirai biru transparan dengan panel-panel bercahaya
// (pola asli VFX_HD_Electric_SP kanal merah) yang berdenyut dan bergerak naik.
// Dipasang pada silinder tanpa tutup.
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled;

uniform sampler2D pola : hint_default_black, filter_linear_mipmap, repeat_enable;
uniform vec4 warna : source_color = vec4(0.05, 0.32, 1.0, 1.0);
uniform vec4 warna_garis : source_color = vec4(0.55, 0.85, 1.0, 1.0);
uniform float keliling = 6000.0;   // keliling lingkaran (m), diatur dari skrip
uniform float tinggi = 320.0;
uniform float ukuran_panel = 12.0;

void fragment() {
	vec2 uv = vec2(UV.x * keliling, UV.y * tinggi) / ukuran_panel;
	uv.y -= TIME * 0.35;
	float panel = texture(pola, uv).r;
	float denyut = 0.6 + 0.4 * sin(TIME * 2.5 + uv.y * 0.8 + uv.x * 0.15);
	// h = 0 di tanah, 1 di puncak (dicek di render: UV.y silinder = 0 di bawah)
	float h = UV.y;
	float pudar = 1.0 - smoothstep(0.1, 0.9, h);
	// garis terang di dekat tanah seperti batas zona asli
	float dasar = 1.0 - smoothstep(0.0, 0.012, h);
	ALBEDO = mix(warna.rgb, warna_garis.rgb, clamp(panel * denyut + dasar, 0.0, 1.0));
	ALPHA = clamp((0.28 + panel * 0.45 * denyut + dasar * 0.4) * pudar, 0.0, 0.85);
}
