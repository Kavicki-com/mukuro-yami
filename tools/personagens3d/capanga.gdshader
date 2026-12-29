shader_type canvas_item;
render_mode unshaded;
// Capanga esculpido em campos de distância. As juntas chegam prontas de anima.gd; x = frente, y = cima, z = para a câmera.
uniform vec3 J[20];      // 0 quadril 1 peito 2 cabeça 3-5 perna D (coxa, joelho, pé) 6-8 perna E 9-11 braço D 12-14 braço E 15 lâmina 16 eixo dos ombros 17 frente da cabeça 18 passo D/E, deitado 19 respiro, giro do pé D/E
uniform vec3 R[6];       // rabo de cavalo
uniform vec3 F[10];      // duas pontas da faixa
uniform vec2 tam = vec2(800.0, 800.0);
uniform float escala = 400.0;   // px por unidade
uniform vec2 pe = vec2(400.0, 760.0);
const float GIRO = 0.45;
const vec3 CAM = vec3(0.43497, 0.0, 0.90045);
const vec3 DIR = vec3(0.90045, 0.0, -0.43497);

float smin(float a, float b, float k) { float h = max(k - abs(a - b), 0.0) / k; return min(a, b) - h * h * k * 0.25; }
float smax(float a, float b, float k) { return -smin(-a, -b, k); }
float cone(vec3 p, vec3 a, vec3 b, float r1, float r2) {
	vec3 ba = b - a; float h = clamp(dot(p - a, ba) / max(dot(ba, ba), 1e-5), 0.0, 1.0);
	return (length(p - a - ba * h) - mix(r1, r2, h)) * 0.92;
}
float elip(vec3 p, vec3 r) { float k0 = length(p / r); return k0 * (k0 - 1.0) / max(length(p / (r * r)), 1e-4); }
float caixa(vec3 p, vec3 b, float r) { vec3 q = abs(p) - b; return length(max(q, 0.0)) + min(max(q.x, max(q.y, q.z)), 0.0) - r; }
vec2 u(vec2 a, vec2 b) { return a.x < b.x ? a : b; }
vec3 base(vec3 p, vec3 fx, vec3 fy, vec3 fz) { return vec3(dot(p, fx), dot(p, fy), dot(p, fz)); }
float ale(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float rui(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(ale(i), ale(i + vec2(1.0, 0.0)), f.x), mix(ale(i + vec2(0.0, 1.0)), ale(i + vec2(1.0, 1.0)), f.x), f.y); }
// posição colada no osso (ao longo, em volta, distância): o pano e o traço andam junto com o corpo
vec3 osso(vec3 p, vec3 a, vec3 b) {
	vec3 e = normalize(b - a), w = normalize(CAM - e * dot(CAM, e) + e.yzx * 0.001), z = cross(e, w), q = p - a;
	float ao = dot(q, e);
	return vec3(ao, atan(dot(q, z), dot(q, w)), length(q - e * clamp(ao, 0.0, length(b - a))));
}
float fita(vec3 p, vec3 a, vec3 b, float i) {
	vec3 e = normalize(b - a), z = normalize(CAM - e * dot(e, CAM)), w = cross(e, z), q = p - (a + b) * 0.5;
	vec3 l = vec3(dot(q, e), dot(q, w), dot(q, z));
	float ponta = i > 2.5 && l.x > 0.0 ? 0.022 * sin(l.y * 150.0 + 1.0) : 0.0;
	return caixa(l + vec3(0.0, 0.0, 0.006 * sin(l.y * 90.0)), vec3(length(b - a) * 0.5 + 0.012 + ponta, 0.021 + 0.0055 * i, 0.002), 0.005) * 0.75;
}

vec2 pe_(vec3 p, vec3 t, vec3 j, float passo, float giro) {
	vec3 fx = vec3(cos(passo) * cos(giro), sin(passo), cos(passo) * sin(giro)), fz = normalize(cross(fx, vec3(0.0, 1.0, 0.0))), fy = cross(fz, fx);
	vec3 l = base(p - t, fx, fy, fz);
	float longe = length(l - vec3(0.05, -0.03, 0.0)) - 0.17;
	if (longe > 0.08) return vec2(longe, 4.0);
	// calcanhar, peito do pé descendo, dedos
	float d = smin(elip(l - vec3(-0.022, -0.03, 0.0), vec3(0.042, 0.036, 0.034)), cone(l, vec3(0.0, 0.0, 0.0), vec3(0.09, -0.043, 0.0), 0.036, 0.021), 0.04);
	d = smin(d, elip(l - vec3(0.085, -0.045, 0.0), vec3(0.05, 0.02, 0.043)), 0.025);
	for (int i = 0; i < 4; i++) { float z = -0.03 + 0.019 * float(i); d = smin(d, cone(l, vec3(0.115, -0.047, z), vec3(0.146 - 0.012 * abs(float(i) - 2.4), -0.054, z * 1.05), 0.0125, 0.0105), 0.007); }
	vec2 r = vec2(d, 4.0);
	// sola de palha e tiras
	vec3 s = l - vec3(0.05, -0.069, 0.0); s.z *= 1.0 - 0.25 * smoothstep(0.05, -0.12, l.x) + 0.0;
	r = u(r, vec2(caixa(s, vec3(0.088, 0.0005, 0.03), 0.0095) * 0.9, 5.0));
	float t1 = abs(l.x - 0.092 + abs(l.z) * 0.95) - 0.0065, t2 = abs(l.x + 0.012 + l.y * 0.7) - 0.0065;
	r = u(r, vec2(max(d - 0.0055, min(t1, t2)) * 0.8, 15.0));
	return r;
}
vec2 perna(vec3 p, vec3 q, vec3 j, vec3 t, float passo, float giro) {
	vec3 ca = normalize(t - j);
	vec3 m = mix(j, t, 0.42);
	// calça: justa no quadril, larga no joelho, sobra de pano que cai por cima da amarra
	vec3 bolsa = mix(j, t, 0.2) + vec3(0.0, -0.012, 0.0);
	float c = smin(cone(p, q, mix(q, j, 0.75), 0.112, 0.118), cone(p, mix(q, j, 0.7), j, 0.116, 0.104), 0.05);
	c = smin(c, cone(p, j, bolsa, 0.102, 0.116), 0.05);
	vec3 o = osso(p, j, t);
	c += 0.006 * sin(o.y * 6.0 + 1.0) * smoothstep(0.02, 0.14, o.x);
	c = smax(c, o.x - 0.165 - 0.01 * sin(o.y * 6.0 + 1.0), 0.045);
	vec2 r = vec2(c, 1.0);
	r = u(r, vec2(cone(p, mix(j, t, 0.3), m, 0.072, 0.06), 1.0));
	// panturrilha enfaixada
	float vol = 0.052 + 0.012 * smoothstep(0.32, 0.2, o.x) - 0.012 * smoothstep(0.26, 0.38, o.x);
	float fx = fract(o.x * 24.0 + o.y * 0.32);
	r = u(r, vec2(max(o.z - vol - 0.0035 * fx, 0.14 - o.x) * 0.85, 3.0));
	return u(r, pe_(p, t, j, passo, giro));
}
vec2 mao(vec3 p, vec3 m, vec3 co, vec3 d, vec3 lado) {
	// punho fechado em volta do cabo: palma, quatro dedos e polegar
	float longe = length(p - m) - 0.075;
	if (longe > 0.06) return vec2(longe, 4.0);
	vec3 e = normalize(m - co), n = normalize(e - d * dot(e, d)), w = cross(d, n);
	vec3 l = base(p - m, d, n, w);
	float r = smin(elip(l - vec3(0.0, -0.022, 0.0), vec3(0.042, 0.026, 0.032)), cone(p, m - e * 0.075, m - e * 0.03, 0.027, 0.026), 0.03);
	for (int i = 0; i < 4; i++) {
		float x = 0.032 - 0.0205 * float(i), g = 0.0118 - 0.0006 * float(i);
		float a = cone(l, vec3(x, -0.012, 0.031), vec3(x, 0.02, 0.027), g, g);
		a = min(a, cone(l, vec3(x, 0.02, 0.027), vec3(x, 0.03, -0.006), g, g * 0.92));
		r = smin(r, a, 0.006);
	}
	r = smin(r, cone(l, vec3(0.03, -0.02, -0.025), vec3(0.046, 0.016, -0.022), 0.013, 0.01), 0.01);
	return vec2(r, 4.0);
}
vec2 braco(vec3 p, vec3 o, vec3 c, vec3 m) {
	vec3 e = normalize(m - c), baixo = normalize(vec3(0.0, -1.0, 0.0) - e * dot(vec3(0.0, -1.0, 0.0), e) + vec3(0.001));
	float lc = length(m - c);
	// manga: solta, a boca cai com o peso
	float s1 = cone(p, o, c, 0.077, 0.072);
	vec3 boca = c + e * lc * 0.56 + baixo * 0.05;
	float s2 = cone(p, c + baixo * 0.012, boca, 0.07, 0.092);
	vec3 bz = cross(e, baixo);
	float ach = abs(dot(p - boca, bz)) - 0.062;       // achatada dos lados
	s2 = smax(s2, ach, 0.03);
	float d = smin(s1, s2, 0.045);
	vec3 os = osso(p, c, m);
	d = smax(d, (os.x - lc * 0.54 - 0.016 * sin(os.y * 3.0 + 1.0) - 0.012 * sin(os.y * 11.0)) * 0.7, 0.008);
	d = max(d, -max(cone(p, c + e * lc * 0.3 + baixo * 0.02, boca + e * 0.08, 0.045, 0.08), abs(dot(p - boca, bz)) - 0.05));
	vec2 r = vec2(d, 2.0);
	// antebraço com braçadeira de pano escuro
	float v = 0.041 - 0.009 * smoothstep(0.1, 0.24, os.x) + 0.0028 * fract(os.x * 34.0 - os.y * 0.32);
	return u(r, vec2(max(os.z - v, os.x - lc + 0.05) * 0.85, 13.0));
}
vec2 cabeca(vec3 p, vec3 c, vec3 h, vec3 up, vec3 lz) {
	vec3 hx = J[17], hz = normalize(cross(hx, vec3(0.0, 1.0, 0.0) + up * 0.4)), hy = cross(hz, hx);
	vec3 k = base(p - h, hx, hy, hz) * 1.1;
	vec2 r = vec2(smin(cone(p, c + up * 0.03, h - up * 0.03, 0.05, 0.043), cone(p, c + up * 0.02 - lz * 0.07, c + up * 0.02 + lz * 0.07, 0.04, 0.04), 0.06), 4.0);
	// crânio, queixo, orelha
	r = u(r, vec2(smin(elip(k - vec3(0.0, 0.01, 0.0), vec3(0.1, 0.112, 0.088)), elip(k - vec3(0.035, -0.06, 0.0), vec3(0.06, 0.055, 0.055)), 0.04) / 1.1, 4.0));
	vec3 kk = vec3(k.xy, abs(k.z));
	float ore = elip(kk - vec3(-0.012, -0.008, 0.09), vec3(0.021, 0.031, 0.012));
	r = u(r, vec2(max(ore, -elip(kk - vec3(-0.008, -0.004, 0.102), vec3(0.012, 0.02, 0.01))) / 1.1, 4.0));
	// cabelo puxado para trás, com sulcos que correm para o coque
	vec3 co = vec3(-0.105, 0.075, 0.0);
	float raio_ = atan(kk.z, k.y - co.y + 0.02);
	float cab = elip(k - vec3(-0.012, 0.022, 0.0), vec3(0.111, 0.118, 0.098)) + 0.0028 * sin(raio_ * 34.0 + k.x * 22.0);
	cab = smax(cab, -(kk.z * 0.55 + k.y * 0.72 - k.x * 0.75 + 0.052), 0.012);
	cab = max(cab, k.x - 0.06);
	cab = min(cab, cone(kk, vec3(0.03, 0.03, 0.09), vec3(0.028, -0.09, 0.083), 0.013, 0.002));   // mecha na frente da orelha
	r = u(r, vec2(cab / 1.1, 7.0));
	// cordão da máscara
	r = u(r, vec2(max(elip(k - vec3(-0.012, 0.022, 0.0), vec3(0.1145, 0.1215, 0.1015)), abs(k.y - 0.02 + k.x * 0.25) - 0.005) / 1.1, 6.0));
	// máscara de raposa: testa larga, maçãs, focinho curto e fino, orelhas altas
	float mk = elip(k - vec3(0.048, 0.018, 0.0), vec3(0.074, 0.1, 0.09));
	mk = smin(mk, elip(k - vec3(0.068, -0.052, 0.0), vec3(0.058, 0.066, 0.054)), 0.05);
	mk = smin(mk, cone(k, vec3(0.095, -0.03, 0.0), vec3(0.152, -0.052, 0.0), 0.034, 0.0135), 0.035);
	mk = smax(mk, -elip(kk - vec3(0.128, 0.014, 0.05), vec3(0.03, 0.02, 0.034)), 0.02);   // órbita
	mk = smin(mk, cone(kk, vec3(0.1, 0.042, 0.028), vec3(0.095, 0.056, 0.066), 0.013, 0.008), 0.02);   // sobrancelha
	mk = max(mk, 0.028 - k.x + kk.z * 0.1);
	vec3 oa = kk - vec3(0.05, 0.095, 0.052);
	vec3 od = normalize(vec3(-0.06, 0.98, 0.2)); float ot = clamp(dot(oa, od) / 0.105, 0.0, 1.0);
	vec3 oq = oa - od * ot * 0.105;
	float orl = (length(oq * vec3(1.7, 1.0, 1.0)) - mix(0.035, 0.002, ot) * (1.0 + 0.25 * sin(ot * 3.14))) * 0.6;
	orl = smax(orl, -(length((oq - vec3(0.022, 0.0, 0.0)) * vec3(1.2, 1.0, 1.0)) - mix(0.025, 0.0, ot)) * 0.7, 0.005);
	mk = smin(mk, orl, 0.012);
	r = u(r, vec2(mk / 1.1, 8.0));
	return r;
}
vec2 mapa(vec3 p) {
	vec3 q = J[0], c = J[1], h = J[2], lz = J[16];
	vec3 up = normalize(c - q), fr = normalize(cross(up, lz)), la = cross(fr, up);
	vec3 l = base(p - q, fr, up, la);
	float alt = length(c - q);
	vec3 a = l; a.z *= 0.76; a.x *= 1.02;
	// tronco: caixa do peito, cintura marcada pela faixa, ombro caindo
	float t = smin(cone(a, vec3(0.0, 0.0, 0.0), vec3(0.0, 0.1, 0.0), 0.112, 0.104), cone(a, vec3(0.0, 0.13, 0.0), vec3(0.008, alt - 0.05, 0.0), 0.108, 0.13 + J[19].x), 0.07);
	t = smin(t, cone(l, vec3(-0.01, alt + 0.012, -0.14), vec3(-0.01, alt + 0.012, 0.14), 0.066, 0.066), 0.07);
	t = smin(t, elip(l - vec3(0.0, 0.17, 0.0), vec3(0.125, 0.05, 0.16)), 0.05);    // o pano estufa em cima da faixa
	t = max(t, -cone(l, vec3(0.05, alt + 0.1, 0.0), vec3(0.15, alt - 0.11, 0.0), 0.075, 0.006));   // decote em V
	// gola: tira grossa que cruza o peito
	float vg = abs(abs(l.z) - (l.y - alt + 0.12) * 0.44) - 0.013;
	float go = max(max(t - 0.011, vg), max(alt - 0.125 - l.y, -l.x - 0.02));
	float vb = abs(l.z + 0.02 + (l.y - alt + 0.12) * 0.42) - 0.013;   // a de fora continua até a faixa
	go = min(go, max(max(t - 0.013, vb), max(l.y - alt + 0.1, max(0.1 - l.y, -l.x))));
	vec2 r = vec2(t, 2.0);
	r = u(r, vec2(go * 0.8, 14.0));
	r = u(r, vec2(max(elip(l - vec3(0.035, alt - 0.03, 0.0), vec3(0.085, 0.13, 0.075)), l.y - alt - 0.05), 4.0));
	// aba do quimono, aberta na frente e rasgada
	vec3 meio = base((J[4] + J[7]) * 0.5 - q, fr, up, la) * vec3(1.0, 1.0, 0.76);
	vec3 bx = normalize(mix(vec3(0.0, -1.0, 0.0), normalize(meio), 0.5));
	float an = atan(l.z, l.x);
	float fora = cone(a, vec3(0.0, 0.03, 0.0), bx * 0.3, 0.113, 0.19) + 0.007 * sin(an * 7.0 + 1.0) * smoothstep(0.02, -0.15, l.y);
	float aba = max(abs(fora) - 0.007, dot(a, bx) - 0.175 - 0.02 * sin(an * 5.0 + 2.0) - 0.013 * sin(an * 17.0));
	aba = max(aba, 0.012 - abs(l.z + 0.02 - l.y * 0.2) + step(l.x, 0.0) * -1.0);
	r = u(r, vec2(aba * 0.75, 2.0));
	r = u(r, perna(p, J[3], J[4], J[5], J[18].x, J[19].y));
	r = u(r, perna(p, J[6], J[7], J[8], J[18].y, J[19].z));
	// faixa em três voltas, nó e pontas
	vec3 s = l - vec3(0.0, 0.07, 0.0); s.z *= 0.76;
	r = u(r, vec2(max(length(s.xz) - 0.124 - 0.006 * abs(sin(s.y * 62.0 + an * 0.4)), abs(s.y) - 0.045) * 0.8, 6.0));
	vec3 no = l - vec3(0.135, 0.065, 0.03);
	r = u(r, vec2(smin(elip(no, vec3(0.022, 0.03, 0.026)), min(elip(no - vec3(-0.004, 0.012, 0.038), vec3(0.014, 0.022, 0.034)), elip(no - vec3(-0.004, 0.008, -0.038), vec3(0.014, 0.02, 0.032))), 0.008), 6.0));
	for (int i = 0; i < 4; i++) { r = u(r, vec2(fita(p, F[i], F[i + 1], float(i)), 6.0)); r = u(r, vec2(fita(p, F[i + 5], F[i + 6], float(i)), 6.0)); }
	r = u(r, braco(p, J[9], J[10], J[11]));
	r = u(r, braco(p, J[12], J[13], J[14]));
	r = u(r, mao(p, J[11], J[10], J[15], lz));
	r = u(r, mao(p, J[14], J[13], J[15], lz));
	r = u(r, cabeca(p, c, h, up, lz));
	// rabo de cavalo: mechas soltas
	vec3 rd = normalize(R[2] - R[0]), rl = normalize(cross(rd, lz + vec3(0.01))), rz = cross(rl, rd), rv = normalize(R[5] - R[2]);
	float lr = length(p - R[0]) - 0.3;
	if (lr > 0.05) r = u(r, vec2(lr, 7.0));
	else {
		r = u(r, vec2(elip(base(p - R[0] - rd * 0.012, rd, rl, rz), vec3(0.02, 0.026, 0.026)), 6.0));
		float ch = 1.0;
		for (int i = 0; i < 13; i++) {
			float k1 = fract(float(i) * 0.618) * 2.0 - 1.0, k2 = fract(float(i) * 0.383 + 0.2) * 2.0 - 1.0, cp = 0.75 + 0.5 * fract(float(i) * 0.77);
			vec3 dd = normalize(rd + rl * k1 * 0.75 + rz * k2 * 0.6);
			vec3 m1 = R[0] + dd * 0.07 * cp, m2 = m1 + normalize(dd * 0.8 + rv * 0.8) * 0.065 * cp, m3 = m2 + normalize(rv + dd * 0.35 + rl * k2 * 0.4) * 0.05 * cp;
			ch = smin(ch, min(cone(p, R[0], m1, 0.012, 0.019), min(cone(p, m1, m2, 0.019, 0.0105), cone(p, m2, m3, 0.0105, 0.001))), 0.006);
		}
		r = u(r, vec2(ch, 7.0));
	}
	// katana
	vec3 d = normalize(J[15]), n = normalize(cross(lz + CAM, d)), w = cross(d, n);
	vec3 e = base(p - J[11], d, n, w);
	if (length(e - vec3(0.35, 0.0, 0.0)) < 0.7) {
		float cab = length(e.yz * vec2(1.0, 1.3)) - 0.0165 - 0.002 * abs(sin(e.x * 90.0 + e.y * 60.0));
		r = u(r, vec2(max(cab, abs(e.x + 0.035) - 0.115), 9.0));
		r = u(r, vec2(max(length(e.yz * vec2(1.0, 1.2)) - 0.04, abs(e.x - 0.085) - 0.005), 10.0));
		r = u(r, vec2(elip(e + vec3(0.15, 0.0, 0.0), vec3(0.01, 0.02, 0.017)), 10.0));
		float cv = 0.11 * (e.x - 0.09) * (e.x - 0.09);
		float lar = 0.0165 * smoothstep(0.72, 0.64, e.x + (e.y - cv) * 1.4) + 0.0006;
		r = u(r, vec2(caixa(vec3(e.x - 0.4, e.y - cv, e.z), vec3(0.315, lar, 0.0025), 0.0015) * 0.8, 11.0));
	}
	// bainha na cintura
	vec3 b1 = vec3(0.12, 0.1, -0.13), b2 = mix(vec3(-0.42, -0.2, -0.27), vec3(0.02, -0.5, -0.2), J[18].z);
	r = u(r, vec2(cone(l, b1, b2, 0.021, 0.0185), 12.0));
	r.x = max(r.x, -0.008 - p.y);   // nada passa do chão
	return r;
}
// dobras do pano: x = altura, y = risco no fundo da dobra
vec2 pano(vec3 p, float id) {
	vec3 o; float s0 = 0.0, ao = 0.0;
	if (id < 1.5) {
		vec3 a = osso(p, J[3], J[4]), b = osso(p, J[4], J[5]), c = osso(p, J[6], J[7]), d = osso(p, J[7], J[8]);
		a.x -= 0.4; c.x -= 0.4;
		o = a; if (b.z < o.z - 0.0005) o = b; if (min(c.z, d.z) < o.z) { o = c; if (d.z < o.z - 0.0005) o = d; s0 = 5.0; }
		ao = abs(o.x + 0.02);
	} else {
		vec3 a = osso(p, J[9], J[10]), b = osso(p, J[10], J[11]), c = osso(p, J[12], J[13]), d = osso(p, J[13], J[14]);
		a.x -= 0.27; c.x -= 0.27;
		o = osso(p, J[0], J[1]); o.z -= 0.045; o.x -= 0.1; s0 = 2.0;
		if (a.z < o.z) { o = a; s0 = 8.0; } if (b.z < o.z - 0.0005) { o = b; s0 = 8.0; } if (c.z < o.z - 0.0005) { o = c; s0 = 11.0; } if (d.z < o.z - 0.0005) { o = d; s0 = 11.0; }
		ao = abs(o.x);
	}
	float n = rui(vec2(o.x * 9.0 + s0, o.y * 1.6)), n2 = rui(vec2(o.x * 5.0 - s0, o.y * 1.1 + 4.0));
	// dobras saem das juntas em diagonal e somem no meio do osso
	float s = o.x * 21.0 + o.y * (o.x > 0.0 ? 1.3 : -1.3) + n * 3.4 + s0;
	float v = pow(1.0 - abs(sin(s)), 4.0) * smoothstep(0.42, 0.72, n2 + 0.32 * smoothstep(0.2, 0.0, ao));
	float larga = rui(vec2(o.x * 7.0 + o.y * 1.4, o.y * 1.9 + s0));
	return vec2(larga * 0.55 - v * 0.6, v);
}
vec3 normal(vec3 p, float id) {
	vec2 e = vec2(1.0, -1.0) * 0.0016;
	vec4 m = vec4(mapa(p + e.xyy).x, mapa(p + e.yyx).x, mapa(p + e.yxy).x, mapa(p + e.xxx).x);
	if (id < 2.5) {
		e *= 3.0;
		vec4 b = vec4(pano(p + e.xyy, id).x, pano(p + e.yyx, id).x, pano(p + e.yxy, id).x, pano(p + e.xxx, id).x);
		m += b * 0.0115 / 3.0; e /= 3.0;
	}
	return normalize(e.xyy * m.x + e.yyx * m.y + e.yxy * m.z + e.xxx * m.w);
}
vec2 raio(vec2 px) {
	vec2 s = (px - pe) / escala;
	vec3 o = DIR * s.x + vec3(0.0, -s.y, 0.0) + CAM * 1.2;
	float t = 0.0; vec2 r = vec2(1.0, 0.0);
	for (int i = 0; i < 80; i++) { r = mapa(o - CAM * t); t += r.x * 0.88; if (r.x < 0.0012 || t > 2.4) break; }
	return r.x < 0.005 ? vec2(t, r.y) : vec2(9.0, 0.0);
}
// pincelada que afina nas pontas
float tra(vec2 p, vec2 a, vec2 b, float w) { vec2 ba = b - a; float h = clamp(dot(p - a, ba) / dot(ba, ba), 0.0, 1.0); return length(p - a - ba * h) - w * sin(3.1416 * mix(0.12, 0.95, h)); }
vec3 cor_de(float id, vec3 p, vec3 n) {
	if (id < 1.5) return vec3(0.265, 0.245, 0.235);
	if (id < 2.5) return vec3(0.29, 0.265, 0.25);
	if (id < 3.5) return vec3(0.69, 0.62, 0.52);
	if (id < 4.5) return vec3(0.83, 0.62, 0.46);
	if (id < 5.5) return vec3(0.6, 0.45, 0.28);
	if (id < 6.5) return vec3(0.46, 0.17, 0.17);
	if (id < 7.5) return vec3(0.2, 0.175, 0.175);
	if (id < 8.5) {
		vec3 up = normalize(J[1] - J[0]);
		vec3 hx = J[17], hz = normalize(cross(hx, vec3(0.0, 1.0, 0.0) + up * 0.4)), hy = cross(hz, hx);
		vec3 k = base(p - J[2], hx, hy, hz) * 1.1; float z = abs(k.z);
		vec3 ver = vec3(0.6, 0.15, 0.14);
		vec2 f = vec2(z, k.y);
		if (k.y > 0.1 && dot(n, hx) > 0.1 && abs(z - 0.052 - (k.y - 0.095) * 0.2) < 0.02 * (1.0 - (k.y - 0.095) / 0.1)) return vec3(0.6, 0.2, 0.18);
		if (tra(f, vec2(0.024, 0.0), vec2(0.07, 0.029), 0.0085) < 0.0) return vec3(0.06, 0.03, 0.035);
		if (tra(f, vec2(0.017, -0.004), vec2(0.084, 0.039), 0.015) < 0.0) return ver;
		if (tra(f, vec2(0.0, 0.055), vec2(0.0, 0.098), 0.0075) < 0.0 || tra(f, vec2(0.018, 0.056), vec2(0.026, 0.088), 0.0065) < 0.0) return ver;
		if (tra(f, vec2(0.05, -0.024), vec2(0.088, -0.006), 0.0055) < 0.0 || tra(f, vec2(0.046, -0.041), vec2(0.082, -0.03), 0.005) < 0.0) return ver;
		if (k.x > 0.05 && tra(vec2(k.x, k.y), vec2(0.088, -0.07), vec2(0.156, -0.062), 0.0045) < 0.0) return ver * 0.75;
		if (k.x > 0.152 && k.y > -0.053) return vec3(0.3, 0.13, 0.13);
		return vec3(0.93, 0.89, 0.82);
	}
	if (id < 9.5) return vec3(0.36, 0.27, 0.2);
	if (id < 10.5) return vec3(0.66, 0.5, 0.26);
	if (id < 11.5) return vec3(0.86, 0.88, 0.92);
	if (id < 12.5) return vec3(0.44, 0.14, 0.15);
	if (id < 13.5) return vec3(0.33, 0.245, 0.205);
	if (id < 14.5) return vec3(0.2, 0.18, 0.175);
	return vec3(0.36, 0.25, 0.16);
}
void fragment() {
	vec2 px = UV * tam;
	// longe de todas as juntas não há nada: nem calcula
	vec2 aqui = vec2(px.x - pe.x, pe.y - px.y) / escala; float longe = 9.0;
	for (int i = 0; i < 15; i++) longe = min(longe, distance(aqui, vec2(dot(J[i], DIR), J[i].y)));
	for (int i = 0; i < 6; i++) longe = min(longe, distance(aqui, vec2(dot(R[i], DIR), R[i].y)));
	for (int i = 0; i < 10; i++) longe = min(longe, distance(aqui, vec2(dot(F[i], DIR), F[i].y)));
	for (int i = 1; i < 6; i++) { vec3 lm = J[11] + J[15] * 0.15 * float(i); longe = min(longe, distance(aqui, vec2(dot(lm, DIR), lm.y)) + 0.1); }
	vec3 bu = normalize(J[1] - J[0]), bf = normalize(cross(bu, J[16])), bl = cross(bf, bu);
	for (int i = 1; i < 6; i++) { vec3 b = J[0] + (bf * mix(-0.42, 0.02, J[18].z) + bu * mix(-0.2, -0.5, J[18].z) - bl * 0.25) * float(i) * 0.2; longe = min(longe, distance(aqui, vec2(dot(b, DIR), b.y)) + 0.1); }
	if (longe > 0.25) discard;
	vec2 r = raio(px);
	// nanquim: grosso na silhueta, fino onde muda a peça
	float linha = 0.0;
	for (int i = 0; i < 4; i++) {
		vec2 o = (i == 0) ? vec2(1.5, 0.0) : (i == 1) ? vec2(-1.5, 0.0) : (i == 2) ? vec2(0.0, 1.5) : vec2(0.0, -1.5);
		vec2 v = raio(px + o);
		bool aco = (r.y > 10.5 && r.y < 11.5) || (v.y > 10.5 && v.y < 11.5);
		if (v.x > 8.0 != r.x > 8.0) linha = max(linha, aco ? 0.6 : 1.0);
		else if (r.x < 8.0 && v.x < 8.0 && (abs(v.x - r.x) > 0.03 || v.y != r.y)) linha = max(linha, aco ? 0.45 : 0.85);
	}
	vec3 nanq = vec3(0.075, 0.045, 0.06);
	if (r.x > 8.0) { COLOR = vec4(nanq, linha); }
	else {
		vec2 s = (px - pe) / escala;
		vec3 p = DIR * s.x + vec3(0.0, -s.y, 0.0) + CAM * (1.2 - r.x);
		vec3 n = normal(p, r.y), c = cor_de(r.y, p, n);
		vec3 luz = normalize(DIR * 0.45 + vec3(0.0, 0.8, 0.0) + CAM * 0.55);
		float d = dot(n, luz) * 0.5 + 0.5;
		float oc = clamp(mapa(p + n * 0.03).x / 0.03, 0.0, 1.0) * 0.45 + clamp(mapa(p + n * 0.1).x / 0.1, 0.0, 1.0) * 0.55;
		d *= mix(0.45, 1.0, oc);
		float risco = 0.0;
		if (r.y < 2.5) { vec2 f = pano(p, r.y); risco = smoothstep(0.45, 0.85, f.y) * 0.75; d += (rui(p.xy * 38.0) - 0.5) * 0.1; }
		else if (r.y > 2.5 && r.y < 3.5) { d += (rui(p.xy * 45.0) - 0.5) * 0.14; }
		else if (r.y > 5.5 && r.y < 6.5) d += (rui(p.xy * vec2(70.0, 14.0)) - 0.5) * 0.16;
		else if (r.y > 6.5 && r.y < 7.5) d += 0.08;
		// pintura em três tons, com borda macia
		float tom = 0.36 + 0.3 * smoothstep(0.26, 0.42, d) + 0.26 * smoothstep(0.52, 0.68, d) + 0.18 * smoothstep(0.78, 0.92, d) + 0.22 * (d - 0.5);
		vec3 fr = mix(vec3(0.74, 0.7, 0.95), vec3(1.06, 1.0, 0.92), smoothstep(0.3, 0.7, d));
		c *= tom * fr * 1.12;
		if (r.y > 10.5 && r.y < 11.5) {
			vec3 dd = normalize(J[15]), nn = normalize(cross(J[16] + CAM, dd)); vec3 e = p - J[11]; float ex = dot(e, dd), ey = dot(e, nn) - 0.11 * (ex - 0.09) * (ex - 0.09);
			c = mix(vec3(0.5, 0.52, 0.6), vec3(0.97, 0.97, 1.0), smoothstep(0.003, -0.002, ey + 0.0015 * sin(ex * 70.0)));   // fio claro, dorso escuro
		}
		c = mix(c, c * 0.3, risco);
		COLOR = vec4(mix(c, nanq, linha), 1.0);
	}
}
