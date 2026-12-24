extends SceneTree
## Leva os atlas recortados para o jogo e atualiza godot/inimigos/quadros_inimigos.gd:
## - recortes novos (recortes.json) entram no lugar dos antigos;
## - andar dos mobs de 9 quadros e dos chefes: a âncora segue o corpo, não o pé que está no chão
##   (com o meio dos pés, o corpo pulava para os lados a cada passo);
## - morte: 7º valor do quadro = aumento. As folhas do Gemini desenham o corpo caído menor que em pé;
##   a conta usa a área do corpo e o comprimento dele deitado contra a altura em pé.
## Uso: Godot --headless --script tools/sprites/instalar_inimigos.gd -- <raiz do repo> [pasta com subpastas recortadas]

const ANDAR := ["NKw", "Mcarw", "Mgenw", "Mkunw", "Mratw", "Mganw", "Mdisw", "Mnagw", "Mmonw", "Msomw", "NOw", "NNw", "NAw", "NRw", "NYw", "Mkusw", "Msohw", "Mbruw", "Mvetw", "Mfanw"]
# folha de morte: primeiro quadro que já é fumaça, cinza ou poça (dali em diante repete o aumento anterior)
const MORTE := {"NKd": 9, "Mcard": 9, "Mgend": 4, "Mkund": 9, "Mratd": 9, "Mgand": 9, "Mdisd": 9, "Mnagd": 9, "Mmond": 9, "Msomd": 6, "NOd": 9, "NNd": 6, "NAd": 9, "Mkusd": 9, "Msohd": 9, "Mbrud": 9, "Mvetd": 9, "Mfand": 9}


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var raiz: String = a[0]
	var tabela := raiz.path_join("godot/inimigos/quadros_inimigos.gd")
	var pasta := raiz.path_join("godot/assets/inimigos")
	var txt := FileAccess.get_file_as_string(tabela)
	var q: Dictionary = load(tabela).QUADROS.duplicate(true)
	if a.size() > 1:
		for d in DirAccess.get_directories_at(a[1]):
			var j = JSON.parse_string(FileAccess.get_file_as_string(a[1].path_join(d).path_join("recortes.json")))
			for k in j:
				q[k] = [int(j[k].x), 0, int(j[k].w), int(j[k].h), j[k].ax, j[k].atlas]
			DirAccess.copy_absolute(a[1].path_join(d).path_join("at_%s.webp" % d), pasta.path_join("at_%s.webp" % d))
	for p in ANDAR:
		_andar(q, p, pasta)
	for p in MORTE:
		_morte(q, p, MORTE[p], pasta)
	var sai := txt.substr(0, txt.find("const QUADROS"))
	if not sai.contains("aumento"):
		sai = sai.replace("âncora x, atlas].", "âncora x, atlas, aumento (só na morte)].")
	sai += "const QUADROS := {\n"
	for k in q:
		var v: Array = q[k]
		sai += "\t\"%s\": [%d, %d, %d, %d, %s, \"%s\"%s],\n" % [k, v[0], v[1], v[2], v[3], str(snappedf(v[4], 0.1)), v[5], (", " + str(v[6])) if v.size() > 6 else ""]
	sai += "}\n"
	var f := FileAccess.open(tabela, FileAccess.WRITE)
	f.store_string(sai)
	print("quadros: ", q.size())
	quit()


func _medir(im: Image, v: Array) -> Dictionary:
	# centro de massa em x, área e caixa do desenho; meio dos pés nos 10% de baixo
	var soma := 0.0
	var n := 0
	var b := [99999, 99999, -1, -1]
	for y in range(0, int(v[3]), 2):
		for x in range(0, int(v[2]), 2):
			if im.get_pixel(v[0] + x, v[1] + y).a > 0.5:
				soma += x
				n += 1
				b = [mini(b[0], x), mini(b[1], y), maxi(b[2], x), maxi(b[3], y)]
	var p0 := 99999
	var p1 := -1
	for y in range(b[1] + int((b[3] - b[1]) * 0.9), b[3] + 1):
		for x in int(v[2]):
			if im.get_pixel(v[0] + x, v[1] + y).a > 0.16:
				p0 = mini(p0, x)
				p1 = maxi(p1, x)
	return {"cx": soma / maxi(1, n), "n": float(maxi(1, n)), "w": float(b[2] - b[0]), "h": float(b[3] - b[1]), "pe": (p0 + p1) / 2.0}


func _andar(q: Dictionary, p: String, pasta: String) -> void:
	var im := Image.load_from_file(pasta.path_join("at_%s.webp" % p))
	var m := []
	var dif := 0.0
	for i in 9:
		m.append(_medir(im, q[p + str(i)]))
		dif += (m[i].pe - m[i].cx) / 9.0
	var maior := 0.0
	for i in 9:
		var novo: float = m[i].cx + dif
		maior = maxf(maior, absf(novo - m[i].pe))
		q[p + str(i)][4] = novo
	print(p, ": o corpo pulava até ", roundi(maior), " px")


func _morte(q: Dictionary, p: String, fim: int, pasta: String) -> void:
	var im := Image.load_from_file(pasta.path_join("at_%s.webp" % p))
	var m0 := _medir(im, q[p + "0"])
	var s := 1.0
	var l := ""
	for i in 9:
		var v: Array = q[p + str(i)]
		if i >= 3 and i < fim:
			var m := _medir(im, v)
			var pela_area := 1.0 + (sqrt(m0.n / m.n) - 1.0) * 0.65
			var pelo_comprimento: float = m0.h / m.w
			s = maxf(s, minf(pela_area, pelo_comprimento))
		v.resize(6)
		v.append(snappedf(s, 0.01))
		l += " %.2f" % s
	print(p, ":", l)
