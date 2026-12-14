shader_type canvas_item;

uniform float kilau_lebar : hint_range(0.02, 0.6) = 0.22;
uniform float kilau_kekuatan : hint_range(0.0, 1.5) = 0.85;
uniform float siklus_detik : hint_range(1.0, 12.0) = 3.5;
uniform float sapu_detik : hint_range(0.2, 3.0) = 0.8;
uniform float fase_awal : hint_range(0.0, 12.0) = 0.0;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);

	float t = mod(TIME + fase_awal, siklus_detik);
	float band = 0.0;
	if (t < sapu_detik) {
		float prog = t / sapu_detik;
		float pos = mix(-0.45, 1.45, prog);
		float d = (UV.x + (1.0 - UV.y)) * 0.5;
		band = smoothstep(kilau_lebar, 0.0, abs(d - pos));
	}

	vec3 col = tex.rgb + vec3(1.0) * band * kilau_kekuatan;
	COLOR = vec4(col, tex.a);
}
