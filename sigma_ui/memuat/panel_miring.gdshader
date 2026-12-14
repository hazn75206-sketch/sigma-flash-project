shader_type canvas_item;
// Panel jajaran genjang (layar memuat asli Sigma): gambar dipotong miring + bingkai putih.
uniform vec4 wilayah = vec4(0.0, 0.0, 1.0, 1.0);   // potongan gambar sumber (x, y, w, h) dalam UV
uniform float miring = 0.2;                        // geser tepi atas ke kanan (bagian dari lebar)
uniform vec2 ukuran = vec2(400.0, 500.0);          // ukuran panel di layar (px)
uniform float tebal = 5.0;                         // tebal bingkai putih (px)
uniform float sudut = 14.0;                        // jari-jari sudut membulat (px)

float kotak_bulat(vec2 p, vec2 b, float r) {
	vec2 q = abs(p) - b + r;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

void fragment() {
	vec2 px = UV * ukuran;
	// luruskan jajaran genjang: geser x sesuai tinggi (atas = geser penuh)
	float geser = miring * ukuran.x * (1.0 - UV.y);
	float lebar = ukuran.x * (1.0 - miring);
	vec2 p = vec2(px.x - geser, px.y) - vec2(lebar, ukuran.y) * 0.5;
	float d = kotak_bulat(p, vec2(lebar, ukuran.y) * 0.5, sudut);
	float aa = max(fwidth(d), 0.8);
	float isi = 1.0 - smoothstep(-aa, 0.0, d);
	float bingkai = smoothstep(-tebal - aa, -tebal, d);
	vec4 g = texture(TEXTURE, wilayah.xy + UV * wilayah.zw);
	vec3 w = mix(g.rgb, vec3(1.0), bingkai);
	COLOR = vec4(w, isi);
}
