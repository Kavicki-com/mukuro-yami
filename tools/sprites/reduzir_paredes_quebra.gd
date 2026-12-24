extends SceneTree
## Refaz as folhas das paredes secretas para combinar com os blocos menores (reduzir_paredes.gd).
## Quadros de pé: a parede da própria sala, com as trincas e os buracos tirados da folha antiga.
## Desabamento: a folha antiga no tom da parede. Entulho: menor.
## Grava a folha e a lista de quadros da cena. Folha já refeita (quadros de 300 px) é pulada.

const L := 300
const A := 420
## linha dos pés dentro do quadro novo
const PE := 400
## a cena da parede fica 10 px abaixo do chão das peças: os quadros de pé sobem para as fiadas casarem
const FIADA := 10
## sigla, folha dos blocos, cena, canto da Frente na folha dos blocos (region_rect na sala)
const PAREDES := [
	["vi", "vi_madeira", "tabuas", Vector2i(384, 448)],
	["ch", "ch_parede", "adega", Vector2i(832, 0)],
	["ko", "ko_parede", "castelo", Vector2i(896, 256)],
	["fu", "fu_parede", "feiticeiro", Vector2i(576, 256)],
]


func _init() -> void:
	for p: Array in PAREDES:
		_refazer(p[0], p[1], p[2], p[3])
	quit()


func _refazer(sigla: String, bloco: String, cena: String, canto: Vector2i) -> void:
	var fc := "res://objetos/parede_%s.tscn" % cena
	var texto := FileAccess.get_file_as_string(fc)
	var qs := []
	for linha in texto.split("\n"):
		if linha.begins_with("quadros = "):
			for parte in linha.split("PackedFloat32Array(").slice(1):
				qs.append(PackedFloat32Array(Array(parte.get_slice(")", 0).split_floats(","))))
	if qs[0][1] == L:
		print(sigla, " já refeita")
		return
	var ff := ProjectSettings.globalize_path("res://assets/cenario/%s_parede_quebra.webp" % sigla)
	var velha := Image.load_from_file(ff)
	velha.convert(Image.FORMAT_RGBA8)
	var parede := Image.load_from_file(ProjectSettings.globalize_path("res://assets/pecas/%s.png" % bloco))
	parede.convert(Image.FORMAT_RGBA8)
	# todos os quadros antigos na mesma régua: corpo com 128 px, centro em L / 2, pés em PE
	var inteiro := velha.get_region(Rect2i(qs[0][0], 0, qs[0][1], qs[0][2]))
	var x0 := L
	var x1 := 0
	for x in inteiro.get_width():
		var cheio := 0
		for y in inteiro.get_height():
			cheio += int(inteiro.get_pixel(x, y).a > 0.5)
		if cheio > 250:
			x0 = mini(x0, x)
			x1 = maxi(x1, x + 1)
	var ex := 128.0 / (x1 - x0)
	var meio: float = (x0 + x1) / 2.0 - qs[0][3]
	var a := _media(parede)
	var b := _media(inteiro)
	var ganho := Vector3(a.x / b.x, a.y / b.y, a.z / b.z)
	print(sigla, " corpo ", x0, "-", x1, " ganho ", ganho)
	var q := []
	for i in 6:
		var im := velha.get_region(Rect2i(qs[i][0], 0, qs[i][1], qs[i][2]))
		im.resize(roundi(qs[i][1] * ex), im.get_height(), Image.INTERPOLATE_LANCZOS)
		var o := Image.create(L, A, false, Image.FORMAT_RGBA8)
		var d := Vector2i(roundi(L / 2.0 - (qs[i][3] + meio) * ex), PE - int(qs[i][4]))
		o.blend_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), d)
		for y in A:
			for x in L:
				var c := o.get_pixel(x, y)
				o.set_pixel(x, y, Color(minf(c.r * ganho.x, 1), minf(c.g * ganho.y, 1), minf(c.b * ganho.z, 1), c.a))
		q.append(o)
	var claro := a.x + a.y + a.z
	var nova := Image.create(L * 6, A, false, Image.FORMAT_RGBA8)
	for i in 5:
		var o: Image = q[i]
		if i < 3:
			o = _de_pe(q[i], q[0], parede, canto, claro)
		nova.blit_rect(o, Rect2i(0, 0, L, A), Vector2i(i * L, 0))
	# entulho: dois montes menores, um por cima do outro
	var monte: Image = q[5].get_region(q[5].get_used_rect())
	for m: Array in [[0.55, 34, true], [0.7, -14, false]]:
		var im: Image = monte.duplicate()
		im.resize(roundi(im.get_width() * m[0]), roundi(im.get_height() * m[0]), Image.INTERPOLATE_LANCZOS)
		if m[2]:
			im.flip_x()
		nova.blend_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), Vector2i(5 * L + L / 2 + m[1] - im.get_width() / 2, PE + 4 - im.get_height()))
	nova.save_webp(ff)
	var lista := PackedStringArray()
	for i in 6:
		lista.append("PackedFloat32Array(%d, %d, %d, %d, %d, 1)" % [i * L, L, A, L / 2, PE + (FIADA if i < 4 else 0)])
	var linhas := texto.split("\n")
	for i in linhas.size():
		if linhas[i].begins_with("quadros = "):
			linhas[i] = "quadros = Array[PackedFloat32Array]([%s])" % ", ".join(lista)
	var f := FileAccess.open(fc, FileAccess.WRITE)
	f.store_string("\n".join(linhas))
	f.close()


## a parede da sala com as trincas (escuro que não existia no quadro inteiro) e os buracos do quadro antigo
func _de_pe(velho: Image, inteiro: Image, parede: Image, canto: Vector2i, claro: float) -> Image:
	var o := velho.duplicate() as Image
	var mudou := velho != inteiro
	for v in 384:
		for u in 128:
			var x := L / 2 - 64 + u
			var y := PE - 384 + v
			var c := parede.get_pixel((canto.x + u) % parede.get_width(), (canto.y + v) % parede.get_height())
			var k := 1.0
			if mudou:
				c.a = velho.get_pixel(x, y).a
				var beira := u < 3 or u > 124 or v < 3 or v > 380
				if not beira and c.a > 0.5:
					if u > 9 and u < 118:
						for d: Vector2i in [Vector2i.ZERO, Vector2i(1, 0), Vector2i(0, 1)]:
							var t := _soma(velho, x + d.x, y + d.y) / claro
							if t < 0.6 and _minimo(inteiro, x + d.x, y + d.y) / claro > t * 1.6:
								k = 0.22 if d == Vector2i.ZERO else minf(k, 0.45)
					# contorno escuro em volta do buraco
					for d: Vector2i in [Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, 2), Vector2i(0, -2)]:
						if u > 5 and u < 122 and velho.get_pixelv(Vector2i(x, y) + d).a < 0.5:
							k = 0.25
				elif beira and velho.get_pixel(clampi(x, L / 2 - 60, L / 2 + 59), clampi(y, PE - 380, PE - 5)).a > 0.5:
					c.a = 1.0
			o.set_pixel(x, y, Color(c.r * k, c.g * k, c.b * k, c.a))
	return o


func _soma(im: Image, x: int, y: int) -> float:
	var c := im.get_pixel(x, y)
	return c.r + c.g + c.b


func _minimo(im: Image, x: int, y: int) -> float:
	var m := 9.0
	for j in range(-2, 3):
		for i in range(-2, 3):
			m = minf(m, _soma(im, x + i, y + j))
	return m


func _media(im: Image) -> Vector3:
	var s := Vector3.ZERO
	var n := 0
	for y in range(0, im.get_height(), 2):
		for x in range(0, im.get_width(), 2):
			var c := im.get_pixel(x, y)
			if c.a > 0.9:
				s += Vector3(c.r, c.g, c.b)
				n += 1
	return s / n
