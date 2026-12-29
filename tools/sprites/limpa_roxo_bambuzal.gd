extends SceneTree
## Tira da camada do meio do bambuzal o que sobrou do recorte: borda arroxeada das folhas e furos miúdos.
const F := "res://assets/cenario/bb_meio.webp"
const FURO := 1500      # buraco menor que isto é defeito do recorte, não céu entre os bambus

func _init() -> void:
	var f := ProjectSettings.globalize_path(F)
	var im := Image.load_from_file(f)
	im.convert(Image.FORMAT_RGBA8)
	var w := im.get_width()
	var h := im.get_height()
	var d := im.get_data()
	var ruins_cor := 0
	# a copa inteira ficou lilás em volta do recorte: volta para o azul-esverdeado do resto (r = 0,76 g; b = 1,1 g)
	for p in w * 330:
		var i := p * 4
		if d[i + 2] >= d[i + 1] - 2 and d[i] > d[i + 1] * 0.76:
			ruins_cor += 1
			d[i] = int(d[i + 1] * 0.76)
			d[i + 2] = mini(d[i + 2], int(d[i + 1] * 1.1))
	print("cor ", ruins_cor)
	var ruim := PackedByteArray()
	ruim.resize(w * h)
	var roxos := 0
	for p in w * h:
		var i := p * 4
		if d[i + 3] > 0 and d[i] > d[i + 1] - 1 and d[i + 2] > d[i + 1] + 4:
			ruim[p] = 1
			roxos += 1
	# furos: manchas pequenas de transparência
	var visto := PackedByteArray()
	visto.resize(w * h)
	var furos := 0
	for p0 in w * h:
		if visto[p0] or d[p0 * 4 + 3] > 200: continue
		var fila := [p0]
		visto[p0] = 1
		var k := 0
		while k < fila.size():
			var p: int = fila[k]
			k += 1
			for v in [p - 1 if p % w > 0 else -1, p + 1 if p % w < w - 1 else -1, p - w, p + w]:
				if v >= 0 and v < w * h and not visto[v] and d[v * 4 + 3] <= 200:
					visto[v] = 1
					fila.append(v)
		if fila.size() < FURO:
			furos += 1
			for p: int in fila: ruim[p] = 1
	# cada pixel ruim recebe a média dos vizinhos bons, de fora para dentro
	var lista: Array = []
	for p in w * h: if ruim[p]: lista.append(p)
	print("roxos ", roxos, " furos ", furos, " pixels ", lista.size())
	for volta in 60:
		if lista.is_empty(): break
		var resta: Array = []
		var novo: Array = []
		for p: int in lista:
			var r := 0; var g := 0; var b := 0; var n := 0
			for dy in range(-2, 3):
				for dx in range(-2, 3):
					var x := p % w + dx
					var y := p / w + dy
					if x < 0 or y < 0 or x >= w or y >= h or ruim[y * w + x]: continue
					var i := (y * w + x) * 4
					if d[i + 3] < 200: continue
					r += d[i]; g += d[i + 1]; b += d[i + 2]; n += 1
			if n >= 3: novo.append([p, r / n, g / n, b / n])
			else: resta.append(p)
		for q: Array in novo:
			var i: int = q[0] * 4
			d[i] = q[1]; d[i + 1] = q[2]; d[i + 2] = q[3]; d[i + 3] = 255
			ruim[q[0]] = 0
		if novo.is_empty(): break
		lista = resta
	Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, d).save_webp(f, true, 0.95)
	quit()
