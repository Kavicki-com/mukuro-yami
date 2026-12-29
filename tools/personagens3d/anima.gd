extends SceneTree
## Desenha o capanga de capanga.gdshader quadro a quadro. Uso: godot --path godot --script <este> -- <pasta> [parado,anda,ataca]
const N := {"parado": 24, "anda": 20, "ataca": 28, "dor": 10, "cai": 26}
var fila := []
var pasta := ""
var ret := ColorRect.new()
var vp := SubViewport.new()
var mat := ShaderMaterial.new()
var i := -1
var espera := 0
var rab := []
var fxa := []
var ant_rab := []
var ant_fxa := []

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	pasta = a[0]
	var quais: PackedStringArray = a[1].split(",") if a.size() > 1 else PackedStringArray(N.keys())
	var pulo := int(a[2]) if a.size() > 2 else 1
	for q in quais:
		var p := q.split(":")
		for k in range(int(p[1]) if p.size() > 1 else 0, int(p[2]) if p.size() > 2 else N[p[0]], pulo): fila.append([p[0], k])
	mat.shader = Shader.new()
	mat.shader.code = FileAccess.get_file_as_string(get_script().resource_path.get_base_dir() + "/capanga.gdshader")
	vp.size = Vector2i(1160, 1040)
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	ret.size = vp.size
	ret.material = mat
	mat.set_shader_parameter("tam", Vector2(vp.size))
	mat.set_shader_parameter("pe", Vector2(560, 990))
	mat.set_shader_parameter("escala", 400.0)
	vp.add_child(ret)
	root.add_child(vp)

func ik(a: Vector3, b: Vector3, l1: float, l2: float, polo: Vector3) -> Array:
	var d := b - a
	var L := clampf(d.length(), 0.05, (l1 + l2) * 0.998)
	var n := d.normalized()
	b = a + n * L
	var x := (l1 * l1 - l2 * l2 + L * L) / (2.0 * L)
	var h := sqrt(maxf(0.0, l1 * l1 - x * x))
	return [a + n * x + (polo - n * polo.dot(n)).normalized() * h, b]

func mix(a, b, t): return a + (b - a) * t
func suave(t: float) -> float: return t * t * (3.0 - 2.0 * t)

## pose: quadril, inclina (tronco), torce, cabeca (olhar), pes, passo, maos, ang (lâmina), resp
func pose(q: String, f: float) -> Dictionary:
	var w := f * TAU
	if q == "parado":
		var s := sin(w)
		return {"q": Vector3(0.03 * s, 0.68 - 0.012 * cos(w * 2.0), 0.01 * s), "inc": 0.1 + 0.025 * sin(w - 0.5), "tor": -0.85 + 0.06 * sin(w - 0.3), "cab": 0.02 + 0.04 * sin(w - 1.1), "vira": 0.22 + 0.08 * sin(w - 0.9),
			"pd": Vector3(-0.38, 0.078, 0.14), "pe": Vector3(0.38, 0.078, -0.13), "ppd": 0.0, "ppe": 0.0, "abre": 1.0,
			"m": Vector3(0.02 + 0.02 * sin(w - 0.7), 0.87 + 0.014 * sin(w * 2.0 - 0.9), 0.32), "ang": 0.5 + 0.06 * sin(w - 1.3), "duas": 1.0, "me": Vector3.ZERO, "resp": 0.008 * sin(w * 2.0 - 0.3)}
	if q == "anda":
		var pd := passada(fposmod(f, 1.0), 0.13)
		var pe := passada(fposmod(f + 0.5, 1.0), -0.13)
		return {"q": Vector3(0.0, 0.725 + 0.022 * cos(w * 2.0 + 0.9), 0.0), "inc": 0.36 + 0.03 * sin(w * 2.0), "tor": 0.26 * sin(w + 0.4), "cab": 0.05 - 0.03 * sin(w * 2.0), "vira": 0.0,
			"pd": pd[0], "pe": pe[0], "ppd": pd[1], "ppe": pe[1],
			"m": Vector3(-0.02 - 0.1 * cos(w), 0.8 + 0.02 * sin(w * 2.0), 0.3), "ang": -2.72 + 0.08 * sin(w * 2.0 - 0.6), "duas": 0.0, "me": Vector3(0.17 + 0.24 * cos(w), 0.93 + 0.07 * cos(w), -0.24), "resp": 0.004}
	if q == "dor" or q == "cai": return tomba(q, f)
	# ataque: guarda, arma atrás da cabeça, segura, corta, afunda e volta
	var K := [
		[0.0, Vector3(0.0, 0.67, 0), 0.1, -0.85, Vector3(-0.38, 0.078, 0.14), Vector3(0.38, 0.078, -0.13), Vector3(0.02, 0.86, 0.32), 0.5],
		[0.22, Vector3(-0.12, 0.69, 0), -0.06, -0.55, Vector3(-0.38, 0.078, 0.14), Vector3(0.24, 0.15, -0.13), Vector3(-0.02, 1.52, 0.12), 2.2],
		[0.42, Vector3(-0.15, 0.67, 0), -0.12, -0.68, Vector3(-0.38, 0.078, 0.14), Vector3(0.2, 0.17, -0.13), Vector3(-0.09, 1.53, 0.13), 2.5],
		[0.5, Vector3(0.12, 0.64, 0), 0.3, 0.0, Vector3(-0.38, 0.078, 0.14), Vector3(0.54, 0.07, -0.13), Vector3(0.44, 1.26, 0.04), 0.75],
		[0.56, Vector3(0.2, 0.59, 0), 0.52, 0.3, Vector3(-0.38, 0.085, 0.14), Vector3(0.6, 0.07, -0.13), Vector3(0.56, 0.86, -0.02), -0.45],
		[0.7, Vector3(0.21, 0.575, 0), 0.56, 0.36, Vector3(-0.38, 0.085, 0.14), Vector3(0.6, 0.07, -0.13), Vector3(0.5, 0.74, -0.04), -0.72],
		[1.0, Vector3(0.0, 0.67, 0), 0.1, -0.85, Vector3(-0.38, 0.078, 0.14), Vector3(0.38, 0.078, -0.13), Vector3(0.02, 0.86, 0.32), 0.5]]
	var j := 0
	while j < K.size() - 2 and f >= K[j + 1][0]: j += 1
	var t: float = (f - K[j][0]) / (K[j + 1][0] - K[j][0])
	t = t if j in [3] else suave(t)
	var v := []
	for c in range(1, 8): v.append(mix(K[j][c], K[j + 1][c], t))
	return {"q": v[0], "inc": v[1], "tor": v[2], "cab": -v[1] * 0.45 + 0.04, "vira": 0.22 * clampf(-v[2] * 1.18, 0.0, 1.0), "pd": v[3], "pe": v[4], "ppd": -0.5 * clampf(v[0].x * 3.0, 0.0, 1.0), "ppe": clampf((v[4].y - 0.07) * 3.0, 0.0, 0.5), "m": v[5], "ang": v[6], "duas": 1.0, "me": Vector3.ZERO, "resp": 0.0, "abre": clampf(-v[2] * 1.18, 0.0, 1.0)}

## apanhou: o tronco dobra para trás e volta; caiu: recua, os joelhos cedem e as costas batem no chão
func tomba(q: String, f: float) -> Dictionary:
	var G := [0.0, Vector3(0, 0.67, 0), 0.1, -0.85, Vector3(-0.38, 0.078, 0.14), Vector3(0.38, 0.078, -0.13), Vector3(0.02, 0.86, 0.32), 0.5, Vector3(-0.05, 0.82, 0.3)]
	var K := [G, [0.25, Vector3(-0.1, 0.72, 0), -0.36, 0.25, Vector3(-0.34, 0.07, 0.13), Vector3(0.22, 0.12, -0.13), Vector3(0.18, 1.1, 0.3), 1.25, Vector3(0.22, 1.2, -0.3)], [0.5, Vector3(-0.1, 0.7, 0), -0.2, 0.15, Vector3(-0.34, 0.07, 0.13), Vector3(0.24, 0.07, -0.13), Vector3(0.22, 0.98, 0.26), 1.0, Vector3(0.2, 0.95, -0.2)], G.duplicate()]
	K[3][0] = 1.0
	if q == "cai":
		K = [G, [0.13, Vector3(-0.1, 0.73, 0), -0.42, 0.3, Vector3(-0.32, 0.07, 0.13), Vector3(0.24, 0.14, -0.13), Vector3(0.12, 1.22, 0.34), 1.5, Vector3(0.2, 1.3, -0.32)],
			[0.33, Vector3(-0.24, 0.56, 0), -0.62, 0.35, Vector3(-0.3, 0.07, 0.14), Vector3(0.2, 0.09, -0.14), Vector3(0.05, 1.05, 0.4), 1.2, Vector3(0.12, 1.2, -0.36)],
			[0.55, Vector3(-0.38, 0.24, 0), -1.0, 0.3, Vector3(-0.02, 0.07, 0.15), Vector3(0.32, 0.12, -0.14), Vector3(-0.45, 0.72, 0.42), 0.6, Vector3(-0.3, 0.8, -0.4)],
			[0.68, Vector3(-0.4, 0.17, 0), -1.5, 0.12, Vector3(0.12, 0.08, 0.15), Vector3(0.36, 0.2, -0.14), Vector3(-0.72, 0.16, 0.44), 0.12, Vector3(-0.78, 0.3, -0.42)],
			[0.76, Vector3(-0.4, 0.2, 0), -1.44, 0.12, Vector3(0.18, 0.08, 0.15), Vector3(0.38, 0.12, -0.14), Vector3(-0.7, 0.1, 0.45), 0.05, Vector3(-0.8, 0.12, -0.42)],
			[1.0, Vector3(-0.4, 0.17, 0), -1.52, 0.1, Vector3(0.24, 0.08, 0.16), Vector3(0.39, 0.09, -0.15), Vector3(-0.7, 0.1, 0.45), 0.0, Vector3(-0.82, 0.1, -0.42)]]
	var j := 0
	while j < K.size() - 2 and f >= K[j + 1][0]: j += 1
	var t: float = suave(clampf((f - K[j][0]) / (K[j + 1][0] - K[j][0]), 0.0, 1.0))
	var v := []
	for c in range(1, 9): v.append(mix(K[j][c], K[j + 1][c], t))
	var deita: float = clampf(-v[1] - 0.6, 0.0, 1.0)
	return {"q": v[0], "inc": v[1], "tor": v[2], "cab": v[1] * (0.35 + 0.6 * deita), "vira": 0.22 * (1.0 - clampf(f * 5.0, 0.0, 1.0)) if q == "cai" else 0.22, "pd": v[3], "pe": v[4], "ppd": 0.5 * deita, "ppe": 0.9 * deita, "m": v[5], "ang": v[6], "duas": 0.0, "me": v[7], "resp": 0.0, "deita": minf(1.0, deita * 1.3), "abre": (1.0 - clampf(f * 3.0, 0.0, 1.0)) if q == "cai" else 1.0}

func rabo_(p: Dictionary) -> Vector3:
	var x := Vector3(cos(p.cab) * cos(p.vira), -sin(p.cab + p.inc * 0.15), sin(p.vira)).normalized()
	return -x * 0.098 + Vector3(0.0, 0.07, 0.0)

func passada(f: float, z: float) -> Array:
	if f < 0.5:
		var t := f / 0.5
		return [Vector3(mix(0.28, -0.26, t), 0.07 + 0.05 * pow(maxf(0.0, t - 0.7) / 0.3, 2.0), z), mix(0.22, 0.0, minf(1.0, t * 4.0)) - 0.65 * pow(maxf(0.0, t - 0.65) / 0.35, 2.0)]
	var t := (f - 0.5) / 0.5
	return [Vector3(mix(-0.26, 0.28, suave(t)) , 0.12 + 0.2 * sin(PI * pow(t, 0.8)) * (1.0 - 0.45 * t) - 0.05 * t, z), mix(-0.95, 0.22, suave(minf(1.0, t * 1.15)))]

func juntas(q: String, f: float) -> Dictionary:
	var p := pose(q, f)
	var up := Vector3(sin(p.inc), cos(p.inc), 0)
	var lz := Vector3(sin(p.tor), 0, cos(p.tor))       # ombros torcem; o quadril acompanha pouco
	lz = (lz - up * lz.dot(up)).normalized()
	var qz := Vector3(sin(p.tor * 0.7), 0, cos(p.tor * 0.7))
	var J := []
	J.resize(20)
	J.fill(Vector3.ZERO)
	J[0] = p.q
	J[1] = p.q + up * 0.37
	var fr := up.cross(lz)
	J[2] = J[1] + up * 0.21 + fr * 0.035
	J[3] = p.q + qz * 0.085; J[6] = p.q - qz * 0.085
	var r := ik(J[3], p.pd, 0.4, 0.4, Vector3(1, 0.1, 0.35).lerp(Vector3(-0.1, 0.1, 1.0), p.get("abre", 0.0))); J[4] = r[0]; J[5] = r[1]
	r = ik(J[6], p.pe, 0.4, 0.4, Vector3(1, 0.1, -0.35).lerp(Vector3(1.0, 0.1, 0.1), p.get("abre", 0.0))); J[7] = r[0]; J[8] = r[1]
	var d := Vector3(cos(p.ang), sin(p.ang), 0.0)
	J[9] = J[1] + lz * 0.2 + up * 0.0; J[12] = J[1] - lz * 0.2 + up * 0.0
	r = ik(J[9], p.m, 0.27, 0.27, (-up * (1.0 - 1.6 * p.get("deita", 0.0)) + lz * 0.95 - fr * 0.35)); J[10] = r[0]; J[11] = r[1]
	var me: Vector3 = J[11] - d * 0.085 if p.duas > 0.5 else p.me
	r = ik(J[12], me, 0.27, 0.27, (-up * (1.0 - 1.6 * p.get("deita", 0.0)) - lz * 0.95 - fr * 0.35)); J[13] = r[0]; J[14] = r[1]
	J[15] = d
	J[16] = lz
	J[17] = Vector3(cos(p.cab) * cos(p.vira), -sin(p.cab + p.inc * 0.15), sin(p.vira)).normalized()
	J[18] = Vector3(p.ppd, p.ppe, p.get("deita", 0.0))
	J[19] = Vector3(p.resp, 1.9 * p.get("abre", 0.0), 0.25 * p.get("abre", 0.0))
	return {"J": J, "rab": J[2] + rabo_(p), "fxa": p.q + up * 0.05 + fr * 0.15 + lz * 0.03, "lado": lz, "vento": Vector3(-3.4, 0, 0) if q == "anda" else Vector3(-0.35 + 0.25 * sin(f * TAU), 0, 0)}

func corda(c: Array, a: Array, raiz: Vector3, passo: float, sai: Vector3, vento: Vector3, dt: float) -> void:
	c[0] = raiz
	for k in range(1, c.size()):
		var v: Vector3 = (c[k] - a[k]) * 0.9
		a[k] = c[k]
		c[k] += v + (Vector3(0, -5.0, 0) + vento) * dt * dt + sai * dt * dt * maxf(0.0, 3.0 - k) * 4.0
	for z in 6:
		c[0] = raiz
		for k in range(1, c.size()):
			var e: Vector3 = c[k] - c[k - 1]
			c[k] = c[k - 1] + e.normalized() * passo
			c[k].y = maxf(c[k].y, 0.03)

func simula(q: String, n: int) -> Dictionary:
	# roda voltas inteiras antes, para o pano já chegar no ritmo do ciclo
	var tot: int = N[q]
	var dur := {"parado": 2.6, "anda": 0.62, "ataca": 1.15, "dor": 0.4, "cai": 0.95}
	var sub := 4
	var dt: float = dur[q] / tot / sub
	var g := juntas(q, 0.0)
	rab = []; fxa = [[], []]
	for k in 6: rab.append(g.rab + Vector3(-0.045 * k, 0.0, 0))
	for l in 2:
		for k in 5: fxa[l].append(g.fxa + Vector3(0, -0.07 * k, 0.03 * l))
	ant_rab = rab.duplicate(); ant_fxa = [fxa[0].duplicate(), fxa[1].duplicate()]
	var voltas := 0 if q in ["dor", "cai"] else (2 if q == "ataca" else 3)
	for s in range(0, (tot * voltas + n) * sub + 1):
		var f := float(s) / (tot * sub)
		g = juntas(q, minf(f, 1.0) if voltas == 0 else fposmod(f, 1.0))
		corda(rab, ant_rab, g.rab, 0.05, Vector3(-16, 22, 0), g.vento, dt)
		corda(fxa[0], ant_fxa[0], g.fxa, 0.07, Vector3(2, 0, 1), g.vento, dt)
		corda(fxa[1], ant_fxa[1], g.fxa + g.lado * 0.05 + Vector3(0, 0, 0.012), 0.058, Vector3(4, 0, 3), g.vento * 0.8, dt)
	return g

func _process(_d: float) -> bool:
	if espera > 0:
		espera -= 1
		return false
	if i >= 0:
		vp.get_texture().get_image().save_png("%s/%s_%02d.png" % [pasta, fila[i][0], fila[i][1]])
	i += 1
	if i >= fila.size():
		return true
	var g := simula(fila[i][0], fila[i][1])
	mat.set_shader_parameter("J", PackedVector3Array(g.J))
	mat.set_shader_parameter("R", PackedVector3Array(rab))
	mat.set_shader_parameter("F", PackedVector3Array(fxa[0] + fxa[1]))
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	espera = 1
	return false
