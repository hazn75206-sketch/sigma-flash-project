shader_type spatial;
render_mode cull_disabled;
// Skin gloo wall HALLOWEEN (buatan remake): es ungu berkilau + lukisan malam Halloween di sisi depan & belakang.
// Motif diproyeksikan dari posisi lokal model (tidak bergantung UV), batas model IceWall_Bunker asli.
uniform sampler2D es : source_color, filter_linear_mipmap;       // tekstur es asli (detail retakan)
uniform sampler2D motif : source_color, filter_linear_mipmap;    // halloween_motif.png
uniform vec4 ungu_gelap : source_color = vec4(0.16, 0.07, 0.34, 1.0);
uniform vec4 ungu_terang : source_color = vec4(0.68, 0.5, 1.0, 1.0);
uniform vec3 batas_min = vec3(-2.10, 0.0, -0.64);
uniform vec3 batas_ukuran = vec3(4.12, 2.49, 1.6);
varying vec3 lokal;
varying vec3 nlokal;

void vertex() {
	lokal = VERTEX;
	nlokal = NORMAL;
}

void fragment() {
	vec3 t = texture(es, UV).rgb;
	float l = dot(t, vec3(0.3, 0.55, 0.15));
	vec3 dasar = mix(ungu_gelap.rgb, ungu_terang.rgb, smoothstep(0.15, 0.95, l));
	// motif di sisi depan (+Z) & belakang (-Z), dibalik horizontal di belakang
	vec2 uv = vec2((lokal.x - batas_min.x) / batas_ukuran.x, 1.0 - (lokal.y - batas_min.y) / batas_ukuran.y);
	if (nlokal.z < 0.0) { uv.x = 1.0 - uv.x; }
	uv = (uv - 0.5) * vec2(1.04, 1.02) + 0.5;
	float sisi = smoothstep(0.2, 0.55, abs(nlokal.z));
	vec4 m = texture(motif, clamp(uv, 0.0, 1.0));
	float a = m.a * sisi * step(0.0, uv.x) * step(uv.x, 1.0);
	ALBEDO = mix(dasar, m.rgb, a);
	ROUGHNESS = mix(0.32, 0.8, a);
	SPECULAR = 0.6;
	// jendela, bulan & jalan sedikit bercahaya
	float kuning = a * smoothstep(0.5, 0.8, m.r) * smoothstep(0.4, 0.7, m.g);
	EMISSION = m.rgb * kuning * 0.6 + dasar * 0.08;
}
