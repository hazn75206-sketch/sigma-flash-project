shader_type canvas_item;
// Latar oranye bertitik (layar memuat asli Sigma).
uniform vec4 warna_a : source_color = vec4(1.0, 0.62, 0.16, 1.0);
uniform vec4 warna_b : source_color = vec4(0.98, 0.5, 0.1, 1.0);
uniform vec4 warna_titik : source_color = vec4(1.0, 0.68, 0.26, 1.0);
uniform float jarak = 64.0;
uniform vec2 ukuran = vec2(1280.0, 720.0);

void fragment() {
	vec2 px = UV * ukuran;
	vec3 c = mix(warna_a.rgb, warna_b.rgb, UV.y * 0.8 + UV.x * 0.2);
	vec2 sel = px / jarak;
	vec2 g = fract(sel + vec2(0.5 * mod(floor(sel.y), 2.0), 0.0)) - 0.5;
	// titik makin besar ke arah kiri-atas
	float r = mix(0.1, 0.26, clamp(1.0 - (UV.x * 0.6 + UV.y * 0.4), 0.0, 1.0));
	float d = length(g) - r;
	c = mix(c, warna_titik.rgb, 1.0 - smoothstep(-0.02, 0.02, d));
	COLOR = vec4(c, 1.0);
}
