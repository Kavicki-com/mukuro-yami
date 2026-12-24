extends Interacao
## Ferreiro. O de Fukuoka (FU5) está preso na cela: aberta a jaula, refaz o fio da espada sempre que o Mukuro
## pedir. O de Osaka (OS2) trabalha solto (preso = false). Os dois refazem o fio de graça e vendem a têmpera,
## que aumenta o dano base de todas as armas (interface/loja.gd); ate_nivel diz até que nível cada um faz.

@export var preso := true
@export var ate_nivel := 3

const TEX := preload("res://assets/cenario/fu_ferreiro.webp")
const OBJ := preload("res://assets/cenario/fu_objetos.webp")
const QUADROS := [[3, 119], [130, 118], [256, 119], [383, 144], [535, 145], [688, 140]]
const JAULA := Rect2(0, 0, 257, 292)
const FALAS := [
	"Fio novo. Corta até sombra.",
	"Volte quando ela cegar. Eu espero aqui.",
	"O feiticeiro está lá no alto, depois do salão dos orbes.",
]

# o ferreiro solto de Osaka, ao fechar a loja
const FALAS_SOLTO := [
	"Fio novo. A têmpera é outra conversa, e outro preço.",
	"Aço bom custa caro. Aço ruim custa mais.",
	"Volte quando ela cegar.",
]
const FALA_TEMPEROU := "Sinta o peso. Agora ela morde mais fundo."

# roteiro, FU5: a primeira vez que ele refaz o fio depois de solto. "O Mukuro demora": a pausa antes da resposta.
const ROTEIRO := "Ferreiro: Para quem é a segunda tigela?\n[pausa 1.6] Mukuro: …Para a minha sobrinha."

var n := 0
var t := 0.0
var falando := 0.0
var spr := Sprite2D.new()
var jaula: Sprite2D


func _pronto() -> void:
	altura_aviso = 330.0
	z_index = -1
	spr.texture = TEX
	spr.centered = false
	spr.region_enabled = true
	add_child(spr)
	if preso and not Mapa.feito.has(Mapa.chave(self)):
		jaula = Sprite2D.new()
		jaula.texture = OBJ
		jaula.centered = false
		jaula.region_enabled = true
		jaula.region_rect = JAULA
		jaula.scale = Vector2.ONE * 1.1
		jaula.offset = Vector2(-JAULA.size.x / 2.0, -JAULA.size.y + 6)
		jaula.modulate = Color(0.85, 0.85, 0.9, 0.72)
		add_child(jaula)
	texto_aviso = "↑ · Abrir a jaula" if jaula != null else "↑ · Falar com o ferreiro"


func _viver(dt: float) -> void:
	t += dt
	falando = maxf(0.0, falando - dt)
	var i: int = [0, 1, 2, 1][int(t * 2.2) % 4] if falando <= 0.0 else 3 + int(t * 4.0) % 3
	var lado := -1.0 if mk != null and mk.global_position.x < global_position.x else 1.0
	spr.scale = Vector2(0.75 * lado, 0.75)
	spr.region_rect = Rect2(QUADROS[i][0], 0, QUADROS[i][1], 360)
	spr.offset = Vector2(-62, -358)


func _usar() -> void:
	falando = 2.5
	if jaula != null:
		Mapa.feito[Mapa.chave(self)] = true
		Sons.tocar("impDeep", 0.6, 30, 1.2)
		Efeitos.de(self).desenho("fx_lascas", global_position + Vector2(40, -120), 1.0)
		var tw := create_tween()
		tw.tween_property(jaula, "modulate:a", 0.0, 0.4)
		tw.tween_callback(jaula.queue_free)
		jaula = null
		texto_aviso = "↑ · Falar com o ferreiro"
		dizer("Você abriu… Então me dê essa espada. É o que eu sei fazer.", 4.0)
	elif preso and not Dialogo.feita("fu5_ferreiro"):
		Dialogo.cena("fu5_ferreiro", ROTEIRO, self)
	else:
		# refaz o fio (abaixo) e mostra a têmpera; a fala vem quando a loja fecha
		var loja := Mapa.get_node_or_null("Loja")
		if loja != null and loja.abrir("ferreiro", ate_nivel):
			loja.fechou.connect(_depois, CONNECT_ONE_SHOT)
		else:
			_depois([])
	mk.fio = 1.0
	Sons.variacao("iMetH", 3, 0.6, 40)
	Efeitos.de(self).desenho("fx_luz_ouro", mk.global_position + Vector2(mk.lado * 60, -150), 0.6)
	get_tree().call_group("hud", "mensagem", "O fio da espada está novo.", 2.5)


## fechou a loja: uma fala curta
func _depois(comprou: Array) -> void:
	falando = 2.5
	if not comprou.is_empty():
		dizer(FALA_TEMPEROU, 3.5)
		return
	var falas: Array = FALAS if preso else FALAS_SOLTO
	dizer(falas[n % falas.size()], 3.5)
	n += 1
