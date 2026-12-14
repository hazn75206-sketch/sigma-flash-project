shader_type spatial;
// Kubah perisai skill (Kyle / Zero): setengah bola seperti Time Turner (Chrono) FF -
// tepi bercahaya (fresnel), kisi heksagon rata di seluruh kubah, cincin terang di tanah, kilat saat terkena.
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled;

uniform vec4 warna : source_color = vec4(0.25, 0.65, 1.0, 1.0);
uniform float kilat = 0.0;
uniform float jari = 3.0;
varying vec3 lokal;

float heks(vec2 p) {
	p *= vec2(1.0, 1.1547);
	p.x += mod(floor(p.y), 2.0) * 0.5;
	vec2 f = abs(fract(p) - 0.5);
	return max(f.x * 1.5 + f.y, f.y * 2.0);
}

void vertex() {
	lokal = VERTEX / jari;            // -1..1 (x,z), 0..1 (y)
}

void fragment() {
	float tepi = pow(1.0 - abs(dot(NORMAL, VIEW)), 2.5);
	// koordinat kisi dari sudut bola (bukan UV) -> heksagon sama besar, tidak memanjang
	float lon = atan(lokal.z, lokal.x) / 6.2832;
	float lat = asin(clamp(lokal.y, 0.0, 1.0)) / 1.5708;
	float kisi = smoothstep(0.88, 0.96, heks(vec2(lon * 40.0, lat * 11.0)));
	float alir = 0.5 + 0.5 * sin(lat * 18.0 - TIME * 2.5);
	float dasar = smoothstep(0.045, 0.0, lokal.y);          // cincin terang di kaki kubah
	ALBEDO = mix(warna.rgb, vec3(1.0), tepi * 0.35 + kilat * 0.4 + dasar * 0.5);
	ALPHA = clamp(0.07 + tepi * 0.5 + kisi * (0.2 + 0.12 * alir) * (1.0 - lat * 0.35) + dasar * 0.4 + kilat * 0.3, 0.0, 0.9);
}
