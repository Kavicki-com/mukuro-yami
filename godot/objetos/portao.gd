extends StaticBody2D
## Portão visto de lado: fechado, barra o caminho. Abre quando a chave dele fica pronta
## (alavanca puxada, luta vencida) ou quando o Mukuro tem o poder pedido.

const TEX := preload("res://assets/cenario/rv_portao.webp")
const Q := [[0, 102, 444, 34.2], [106, 108, 444, 34.1], [218, 140, 444, 34.2], [362, 159, 444, 34.2]]   # x, largura, altura, meio do pilar
const ESCALA := 1.4         # tamanho do portão na tela
const ABRE := 0.55          # tempo da folha girando
const PILAR := 60.0         # largura do pilar da frente, que passa na frente de quem atravessa
const PORTA := [22.0, 41.0, 80.0, 99.0]   # largura da folha em cada quadro: ela também passa na frente
const VERGA := 142.0        # acima desta linha, ao lado do pilar, é a trave e o pilar de trás
const AFUNDA := 24.0        # o pilar da frente pisa na beira do caminho; o de trás, no fundo

@export var chave := ""
@export var poder := ""
@export_multiline var aviso := ""
## altura que ele barra: menor quando há caminho por cima
@export var barra := 1600.0

var aberto := false
var _avisou := 0.0
var _forma: CollisionShape2D
var _t := 9.0

@onready var spr := Sprite2D.new()
@onready var frente := Sprite2D.new()
@onready var folha := Sprite2D.new()


func _ready() -> void:
	z_index = -1   # por cima do piso, como todo elemento de cenário
	for s: Sprite2D in [spr, frente, folha]:
		s.texture = TEX
		s.centered = false
		s.region_enabled = true
		s.position.y = AFUNDA
		s.scale = Vector2.ONE * ESCALA
		add_child(s)
	folha.z_index = 5
	frente.z_index = 5   # soma com o do portão: fica na frente do Mukuro, da Hotaru e dos inimigos
	# a folha abre para o lado da saída mais próxima
	if _saida_a_esquerda():
		spr.scale.x = -ESCALA
		frente.scale.x = -ESCALA
		folha.scale.x = -ESCALA
	_forma = CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(90, barra)
	_forma.shape = r
	_forma.position.y = -barra / 2.0
	add_child(_forma)
	aberto = _livre()
	_mostrar()


func _livre() -> bool:
	if poder != "":
		return Progresso.poderes.get(poder, false)
	if not Mapa.feito.has(chave):
		return false
	# a luta acabou, mas a conversa de depois dela ainda não (objetos/cena.gd): o portão espera
	for c in get_tree().get_nodes_in_group("cenas"):
		if c.segura(chave):
			return false
	return true


func _saida_a_esquerda() -> bool:
	var perto := INF
	var esq := false
	for n in get_parent().get_children():
		if n is Node2D and str(n.name).begins_with("Saida") and n != self:
			var d: float = n.position.x - position.x
			if absf(d) < perto:
				perto = absf(d)
				esq = d < 0.0
	return esq


func _mostrar() -> void:
	var i := mini(3, int(_t / ABRE * 4.0)) if aberto else 0
	var q: Array = Q[i]
	spr.region_rect = Rect2(q[0], 0, q[1], q[2])
	spr.offset = Vector2(-q[3], -q[2] + 4)
	frente.region_rect = Rect2(q[0], 0, PILAR, q[2])
	frente.offset = spr.offset
	folha.region_rect = Rect2(q[0] + PILAR, VERGA, PORTA[i], q[2] - VERGA)
	folha.offset = spr.offset + Vector2(PILAR, VERGA)
	queue_redraw()
	_forma.set_deferred("disabled", aberto)


func _process(dt: float) -> void:
	if aberto:
		if _t < ABRE:
			_t += dt
			_mostrar()
		return
	if _livre():
		aberto = true
		_t = 0.0
		_mostrar()
		Sons.cena("portao")
		Impacto.tremer(8.0)
		Efeitos.de(self).desenho("poeira", global_position, 0.8)
		return
	_avisou = maxf(0.0, _avisou - dt)
	var mk := get_tree().get_first_node_in_group("mukuro") as Node2D
	if mk != null and aviso != "" and _avisou <= 0.0 and (mk.global_position - global_position).length() < 190.0:
		_avisou = 6.0
		get_tree().call_group("hud", "aviso", aviso, 3.2)


func _draw() -> void:   # sombra que assenta o portão no chão
	var lado := signf(spr.scale.x)
	draw_set_transform(Vector2(26.0 * lado, 8.0), 0.0, Vector2(1.0, 0.2))
	for i in 5:
		draw_circle(Vector2.ZERO, (86.0 - i * 12.0) * ESCALA, Color(0, 0, 0, 0.13))
	draw_set_transform(Vector2.ZERO)
	if not aberto:   # o pilar de trás desce até o caminho
		draw_set_transform(Vector2(0, AFUNDA), 0.0, Vector2(lado, 1.0) * ESCALA)
		draw_texture_rect_region(TEX, Rect2(79.0 - 34.2, -440.0 + 330.0 + 24.0, 23.0, 67.0), Rect2(79, 330, 23, 67))
