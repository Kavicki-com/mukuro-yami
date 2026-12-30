extends Interacao
## Sensei do dojo: de braços cruzados, vira para o Mukuro. Ensina as técnicas por ouro e prata
## (tela da árvore, abrir_loja) e, quando o Mukuro aprende uma, mostra o corte. Sem compra, dá um conselho.

const TEX := preload("res://assets/cenario/vi_sensei.webp")
# x, y, largura, altura, meio dos pés
const PARADO := [[0, 15, 167, 355, 85.9], [169, 15, 167, 355, 86.0], [338, 15, 167, 355, 85.7], [507, 15, 167, 355, 86.1]]
const CORTE := [[676, 0, 225, 370, 127.2], [903, 0, 219, 370, 115.9], [1124, 0, 347, 370, 125.5], [1473, 0, 312, 370, 108.8]]
const TEMPOS := [0.45, 0.8, 1.0, 1.9]     # até quando dura cada quadro do corte
const FALAS := [
	"O boneco não revida. Treine nele até o corte sair sem pensar.",
	"Não corte sem parar. Quem perde o fôlego não esquiva.",
	"Aparar vale mais que bater. Espere o golpe chegar e só então responda.",
	"Cuide do fio da lâmina. Espada cega cansa o braço e não derruba ninguém.",
]
# roteiro, VI8: entra no lugar do conselho "A menina confia em você". É a primeira coisa que ele diz
# quando o Mukuro fecha a loja sem aprender nada; depois vêm os conselhos.
const ROTEIRO := "Sensei: Você luta deixando espaço para alguém atrás de você. Quem era?\nMukuro: Quem é."

var n := 0
var t := 0.0
var mostra := 9.0
var _cortou := true
var spr: Sprite2D


func _pronto() -> void:
	texto_aviso = "↑ · Aprender"
	altura_aviso = 335.0
	z_index = -1
	spr = Sprite2D.new()
	spr.texture = TEX
	spr.centered = false
	spr.region_enabled = true
	add_child(spr)


func _viver(dt: float) -> void:
	t += dt
	mostra += dt
	texto_aviso = "" if mostra < 2.2 else "↑ · Aprender"
	var f: Array = PARADO[int(t * 2.2) % PARADO.size()]
	for i in TEMPOS.size():
		if mostra < TEMPOS[i]:
			f = CORTE[i]
			if i == 2 and not _cortou:
				_cortou = true
				Sons.tocar("swMed", 0.5, 20)
			break
	if mostra > TEMPOS[-1]:   # só vira de lado quando não está no meio do corte
		spr.scale = Vector2(0.88 * (-1.0 if mk.global_position.x < global_position.x else 1.0), 0.88)
	spr.region_rect = Rect2(f[0], f[1], f[2], f[3])
	spr.offset = Vector2(-f[4], -f[3] + 2)


func _usar() -> void:
	var tela := get_tree().get_first_node_in_group("arvore")
	tela.fechou.connect(_depois, CONNECT_ONE_SHOT)
	tela.abrir_loja()


func _depois(aprendidas: Array) -> void:
	for c in get_children():      # a fala anterior sai para não ficar uma em cima da outra
		if c is Label and c != aviso:
			c.queue_free()
	if aprendidas.is_empty():
		if not Dialogo.feita("vi8_sensei"):
			Dialogo.cena("vi8_sensei", ROTEIRO, self)
			return
		dizer(FALAS[n % FALAS.size()], 4.5)
		n += 1
		return
	dizer("Assim. Agora repita até esquecer que aprendeu.", 4.5)
	mostra = 0.0
	_cortou = false
	spr.scale.x = 0.88 if mk.global_position.x < global_position.x else -0.88   # corta para o lado livre
