extends SceneTree
## Guarda da naginata, folha de ataque (docs/gemini/mobs/mob_naginata_ataque.jpeg, 1493x640):
## a naginata de cada quadro atravessa os quadros vizinhos, e nenhum recorte por coluna, contorno
## ou núcleo separa as armas. Aqui cada arma foi marcada à mão (cabo → ponta, medido na folha com
## grade, 22/12) e cada pixel vai para o quadro certo:
##   - perto da própria arma: é do quadro;
##   - dentro da coluna do corpo e longe das armas dos outros: é do quadro;
##   - onde a lâmina de outro quadro passa por cima do corpo, a fresta é fechada com a cor de cima e de baixo.
## Espessura fina (cabo 5, lâmina 11) para não levar pedaço do corpo do vizinho; o que sobra solto
## o recorte tira com a opção "contorno" (só o maior pedaço ligado).
## Sai mob_naginata_ataque_sep.png, com os 9 quadros afastados em células de 420 px no magenta,
## que o recortar_godot.gd corta normalmente por colunas.
##
## Serve também para o discípulo, o Ryūga e o ladrão do gancho (DADOS).
## Uso: Godot --headless --script tools/sprites/separar_naginata.gd -- <folha de entrada> <png de saída> [naginata|discipulo|ryuga|gancho]

const CELULA := 420
# por folha: CORPO = faixa x do corpo de cada quadro; ARMA = segmentos [x0, y0, x1, y1, espessura]
# (cabo até a ponta da lâmina); RASTRO = [quadro, segmentos, azul]: só pixels claros e sem cor
# (azul: só os azulados, para não levar o quimono creme do vizinho)
const DADOS := {
	"naginata": {
		"CORPO": [[20, 195], [205, 340], [350, 482], [505, 650], [655, 818], [830, 968], [990, 1112], [1112, 1258], [1262, 1435]],
		"ARMA": [
			# lâmina em dois trechos: a ponta mais fina, para não levar pedaço do corpo do vizinho
			[[32, 414, 192, 258, 5], [188, 262, 222, 218, 11], [222, 218, 238, 198, 6]],
			[[156, 370, 356, 314, 5], [352, 316, 402, 298, 11], [402, 298, 428, 287, 5]],
			[[320, 370, 496, 258, 5], [490, 262, 535, 224, 11], [535, 224, 553, 208, 6]],
			[[497, 309, 660, 366, 5], [656, 366, 708, 383, 11], [708, 383, 728, 387, 5]],
			[[780, 322, 852, 342, 5], [848, 342, 900, 352, 11], [900, 352, 924, 354, 5]],
			[[815, 287, 965, 374, 5], [960, 372, 1015, 398, 11], [1015, 398, 1036, 407, 5]],
			[[977, 430, 1110, 258, 5], [1106, 262, 1138, 214, 11], [1138, 214, 1153, 190, 6]],
			[[1107, 411, 1268, 258, 5], [1264, 262, 1300, 220, 11], [1300, 220, 1316, 199, 6]],
			[[1267, 414, 1428, 258, 5], [1424, 262, 1458, 220, 11], [1458, 220, 1473, 196, 6]],
		],
		# rastro branco do giro do quadro 5
		"RASTRO": [[4, [[645, 318, 722, 382, 24], [718, 382, 932, 352, 24]], false]],
	},
	# discípulo do Ryūga (mob_discipulo_ataque.jpeg): a katana erguida de um quadro passa por cima
	# da cabeça do vizinho; medido na folha com grade, 22/12
	"discipulo": {
		"CORPO": [[20, 186], [188, 340], [345, 500], [505, 655], [660, 826], [828, 995], [996, 1140], [1145, 1300], [1305, 1462]],
		"ARMA": [
			[[140, 316, 186, 202, 7]],
			[[256, 302, 193, 170, 7]],
			[[470, 236, 312, 183, 7]],
			[[630, 225, 465, 185, 7]],
			[[815, 296, 892, 208, 7]],
			[[985, 314, 1050, 301, 6], [1050, 301, 1082, 294, 4]],
			# a lâmina curva passa por cima da cintura do quadro 8: medida a 5x, em três trechos finos
			[[1128, 340, 1138, 345, 7], [1138, 346, 1180, 355, 6], [1180, 355, 1215, 359, 5], [1215, 359, 1253, 361, 4]],
			[[1272, 312, 1316, 188, 7]],
			[[1430, 322, 1473, 200, 7]],
		],
		# rastro do corte do quadro 6 (claro, azulado)
		"RASTRO": [[5, [[930, 352, 1086, 292, 18]], true], [4, [[850, 200, 900, 236, 14]], true]],
	},
	# Ryūga (chefes/chefe_ryuga_ataque.png, 2986x1280): a lâmina do quadro 6 passa por cima do rosto do 7,
	# e a do 7 cruza a do 8. Medido na folha a 3x, 22/12
	"ryuga": {
		"CELULA": 920, "cruza": true,
		# [quadro de trás, quadro da frente, desvio]: no cruzamento, a lâmina de trás é completada com um trecho dela mesma
		"TRAS": [6, 7, [-20, 33]],
		"CORPO": [[30, 387], [388, 700], [701, 1003], [1004, 1325], [1326, 1640], [1646, 1975], [1977, 2275], [2312, 2590], [2592, 2970]],
		"ARMA": [
			[], [],
			[[686, 379, 800, 568, 11]],
			[],
			[[1626, 606, 1683, 556, 12], [1683, 556, 1745, 495, 11], [1745, 495, 1775, 455, 10], [1775, 455, 1791, 427, 6]],
			[[1945, 612, 1994, 610, 24], [2000, 607, 2043, 595, 8], [2043, 595, 2087, 581, 8], [2087, 581, 2120, 569, 8], [2120, 569, 2150, 556, 8.5], [2150, 556, 2193, 536, 8.5], [2193, 536, 2217, 525, 7], [2217, 525, 2234, 512, 4]],
			[[2262, 635, 2298, 570, 11], [2298, 570, 2340, 505, 11], [2340, 505, 2354, 477, 11], [2354, 477, 2363, 434, 8]],
			[[2463, 600, 2400, 547, 11], [2400, 547, 2350, 502, 11], [2350, 502, 2300, 463, 11], [2300, 463, 2273, 446, 8], [2273, 446, 2257, 441, 5]],
			[],
		],
		"RASTRO": [],
		# [quadro, quadro de onde copiar, retângulo da cabeça na folha, distância aproximada entre os dois]
		"REMENDO": [[6, 5, [2020, 480, 230, 140], 325]],
	},
	# ladrão do gancho (mob_gancho_ataque.jpeg, 1493x640): o gancho e o braço de um quadro caem em cima do
	# vizinho. Medido na folha a 5x-7x, 22/12
	"gancho": {
		"CELULA": 640,
		# o braço do quadro 5 cobre o rosto e o peito do 6, sem desenho embaixo: o 6 repete o 5 (gancho esticado)
		"COPIA": {6: 5},
		"FRESTA": 48,
		"CORPO": [[10, 186], [187, 338], [339, 500], [501, 654], [655, 823], [824, 991], [992, 1147], [1148, 1316], [1317, 1485]],
		"ARMA": [
			[],
			[[166.6, 342, 156.4, 347, 3.2], [156.4, 347, 154.7, 357, 3.2], [154.7, 357, 160.7, 364.3, 3.4], [160.7, 365, 191.4, 353.6, 4],
				[160.7, 365.7, 161.4, 375.7, 3.8], [161.4, 375.7, 166.4, 382.9, 3.8], [166.4, 382.9, 175.7, 384.3, 3.6], [175.7, 384.3, 186, 381.7, 3], [325, 474, 343, 476, 8]],
			[[334, 232, 334, 262, 5], [334, 262, 342, 272, 3.5]],
			[[455, 235, 452, 210, 8], [452, 210, 480, 190, 12], [480, 190, 487, 198, 6], [460, 205, 500, 228, 10],
				[482, 240, 476, 255, 5], [476, 255, 485, 267, 5], [485, 267, 500, 265, 5], [485, 250, 500, 250, 12], [640, 312, 672, 318, 12]],
			[[815, 255, 862, 254, 16], [860, 254, 876, 262, 8], [860, 252, 887, 250, 8], [815, 300, 842, 290, 5]],
			[[795, 331, 796, 335, 3.4], [796, 335, 802, 342, 3.4], [802, 342, 812, 343.6, 3.4], [812, 343.6, 840, 338, 3.4], [840, 338, 890, 325, 3.4],
				[985, 273, 1010, 273, 15], [1008, 271, 1045, 271, 9.5], [1045, 271, 1062, 273, 10], [1055, 278, 1069, 277, 7.5], [985, 297.5, 1026, 286, 3.4], [1026, 286, 1052, 279, 3.4],
				[1068, 271.5, 1090, 269, 6], [1090, 268, 1145, 260, 7], [1104, 245, 1118, 241.5, 6], [1118, 241.5, 1133, 244, 7], [1133, 244, 1140, 252, 8], [1140, 252, 1147, 260, 7],
				[1115, 267, 1138, 268, 6], [1138, 268, 1141, 278, 8], [1141, 278, 1131, 287, 8], [1131, 287, 1117, 289.5, 6]],
			[[1130, 318, 1160, 320, 8], [1148, 326, 1164, 326, 10]],
			[[1290, 328, 1310, 338, 11], [1314, 341, 1328, 349, 5.5], [1328, 349, 1357, 367, 5.5], [1358, 368, 1366.5, 365, 5.5], [1366.5, 365, 1366.5, 357, 5], [1366.5, 357, 1362, 350, 4],
				[1358, 369, 1361, 377, 6.5], [1361, 377, 1356, 385, 6], [1356, 385, 1346, 389, 5], [1346, 389, 1335, 384.5, 4]],
			[[1310, 303, 1318, 292, 5]],
		],
		# rastros brancos do arremesso no quadro 4 ("claro": tudo que não é marrom)
		"RASTRO": [[4, [[840, 230, 885, 230, 7], [885, 230, 905, 243, 9], [905, 243, 890, 262, 9], [812, 294, 850, 266, 8]], "claro"]],
	},
}
var CORPO: Array
var ARMA: Array
var RASTRO: Array


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var dados: Dictionary = DADOS[a[2] if a.size() > 2 else "naginata"]
	CORPO = dados.CORPO
	ARMA = dados.ARMA
	RASTRO = dados.RASTRO
	var cel: int = dados.get("CELULA", CELULA)
	var cruza: bool = dados.get("cruza", false)
	var vao: int = dados.get("FRESTA", 26)
	var tras: Array = dados.get("TRAS", [-1, -1, [0, 0]])
	var im := Image.load_from_file(a[0])
	im.convert(Image.FORMAT_RGBA8)
	var w := im.get_width()
	var h := im.get_height()
	# dono de cada pixel: -1 fundo ou ninguém; i = quadro
	var dono_de := PackedInt32Array()
	dono_de.resize(w * h)
	dono_de.fill(-1)
	for y in h:
		for x in w:
			var c := im.get_pixel(x, y)
			if c.r > 0.85 and c.g < 0.25 and c.b > 0.85:
				continue   # fundo magenta
			var p := Vector2(x, y)
			var dono := -1
			for i in 9:
				if _perto(p, ARMA[i], c):
					dono = i
					break
			if dono < 0 and c.v > 0.5:
				for r in RASTRO:
					# rastro branco: pouca cor; rastro azulado: mais azul que vermelho
					if r[2] is String:
						if c.b < c.r - 0.06:
							continue
					elif (r[2] and c.b < c.r + 0.04) or (not r[2] and c.s >= 0.35):
						continue
					if _perto(p, r[1]):
						dono = r[0]
						break
			if dono < 0:
				for i in 9:
					if x >= CORPO[i][0] and x <= CORPO[i][1]:
						dono = i
						break
			dono_de[y * w + x] = dono
	var fonte := im.duplicate() as Image
	for r in dados.get("REMENDO", []):
		_remendar(im, fonte, dono_de, r)
	var sai := Image.create(cel * 9, h, false, Image.FORMAT_RGBA8)
	sai.fill(Color(1, 0, 1))
	var fresta := {}   # pixels de saída preenchidos (para suavizar depois)
	for vaga in 9:
		var i: int = dados.get("COPIA", {}).get(vaga, vaga)
		var meio: float = (CORPO[i][0] + CORPO[i][1]) / 2.0
		for x in range(0, w):
			var nx := int(vaga * cel + cel / 2 + (x - meio))
			if nx < vaga * cel or nx >= (vaga + 1) * cel:
				continue
			var na_coluna: bool = x >= CORPO[i][0] and x <= CORPO[i][1]
			var y := 0
			while y < h:
				var d := dono_de[y * w + x]
				# cruza: onde duas lâminas se cruzam, o pedaço aparece nas duas
				if d == i or (cruza and d >= 0 and _perto(Vector2(x, y), ARMA[i])):
					var de := Vector2i(x, y)
					if i == tras[0] and _perto(Vector2(x, y), ARMA[tras[1]]):
						de += Vector2i(tras[2][0], tras[2][1])
					sai.set_pixel(nx, y, im.get_pixel(x, y) if remendado.get(y * w + x, -1) == i else fonte.get_pixelv(de))
					y += 1
					continue
				# fresta: a arma de outro quadro passa por cima do corpo deste. Fecha puxando a cor
				# de cima e de baixo (até 26 px), só se houver corpo deste quadro dos dois lados.
				if na_coluna and remendado.has(y * w + x) and remendado[y * w + x] == i:
					sai.set_pixel(nx, y, im.get_pixel(x, y))
					y += 1
					continue
				if na_coluna and d >= 0 and y > 0 and dono_de[(y - 1) * w + x] == i:
					var fim := y
					while fim < h and dono_de[fim * w + x] >= 0 and dono_de[fim * w + x] != i and fim - y <= vao:
						fim += 1
					if fim < h and fim - y <= vao and dono_de[fim * w + x] == i:
						var c0 := im.get_pixel(x, y - 1)
						var c1 := im.get_pixel(x, fim)
						for yy in range(y, fim):
							sai.set_pixel(nx, yy, c0.lerp(c1, float(yy - y + 1) / float(fim - y + 1)))
							fresta[Vector2i(nx, yy)] = true
						y = fim
						continue
				y += 1
	# o preenchimento coluna a coluna deixa riscos verticais: média com os vizinhos na horizontal
	var copia := sai.duplicate()
	for q: Vector2i in fresta:
		var soma := Color(0, 0, 0, 0)
		var k := 0
		for dx in range(-4, 5):
			var v := Vector2i(q.x + dx, q.y) as Vector2i
			if v.x < 0 or v.x >= copia.get_width():
				continue
			var c: Color = copia.get_pixelv(v)
			if c.r > 0.85 and c.g < 0.25 and c.b > 0.85:
				continue
			soma += c
			k += 1
		if k > 0:
			sai.set_pixelv(q, soma / k)
	sai.save_png(a[1])
	print("salvo: ", a[1])
	quit()


var remendado := {}   # pixel da folha -> quadro que recebe a cor copiada


## a lâmina do vizinho cobre a cabeça: copia o pedaço coberto da cabeça igual de outro quadro,
## no encaixe em que o resto da cabeça mais combina
func _remendar(im: Image, fonte: Image, dono_de: PackedInt32Array, r: Array) -> void:
	var w := im.get_width()
	var q: Rect2i = Rect2i(r[2][0], r[2][1], r[2][2], r[2][3])
	# a área coberta, com folga para o contorno preto da lâmina
	var largo := []
	for g in ARMA[r[1]]:
		largo.append([g[0], g[1], g[2], g[3], g[4] + 5])
	var melhor := INF
	var des := Vector2i.ZERO
	for dy in range(-24, 25, 1):
		for dx in range(r[3] - 40, r[3] + 41, 1):
			var soma := 0.0
			for y in range(q.position.y, q.end.y, 6):
				for x in range(q.position.x, q.end.x, 6):
					var d := dono_de[y * w + x]
					if (d >= 0 and d != r[0]) or _perto(Vector2(x, y), largo):
						continue   # embaixo da lâmina
					var a := fonte.get_pixel(x, y)
					var b := fonte.get_pixel(x - dx, y - dy)
					soma += absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b)
			if soma < melhor:
				melhor = soma
				des = Vector2i(dx, dy)
	print("remendo: encaixe ", des, " diferença ", melhor)
	for y in range(q.position.y, q.end.y):
		for x in range(q.position.x, q.end.x):
			var d := dono_de[y * w + x]
			if d < 0 or x < CORPO[r[0]][0] or (d == r[0] and not _perto(Vector2(x, y), largo)):
				continue
			if dono_de[(y - des.y) * w + x - des.x] != r[1]:
				remendado[y * w + x] = -1
				continue
			im.set_pixel(x, y, fonte.get_pixel(x - des.x, y - des.y))
			remendado[y * w + x] = r[0]


func _perto(p: Vector2, segs: Array, c := Color(1, 1, 1)) -> bool:
	for s in segs:
		var a := Vector2(s[0], s[1])
		var b := Vector2(s[2], s[3])
		var t := clampf((p - a).dot(b - a) / (b - a).length_squared(), 0.0, 1.0)
		if p.distance_to(a + (b - a) * t) <= s[4]:
			if s.size() > 5 and s[5] and not (c.v > 0.55 and c.s < 0.3):
				continue   # trecho só para pixels claros (lâmina)
			return true
	return false
