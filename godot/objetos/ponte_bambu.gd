extends StaticBody2D
## Bambu cortado que tomba e vira ponte. Fica escondida até o bambu (objetos/bambu.tscn) quebrar.
## A posição do nó é a ponta esquerda da ponte, na altura em que se pisa.

@export var bambu: NodePath
## em pixels, múltiplo de 64
@export var largura := 896.0
## cai para a esquerda (o bambu está na ponta direita)
@export var para_esquerda := false

const TEX := preload("res://assets/pecas/bb_plataformas.png")

var _b: Node
var _tronco := Node2D.new()
var _forma := CollisionShape2D.new()
var _caiu := false


func _ready() -> void:
	_b = get_node(bambu)
	z_index = -1
	var n := int(largura / 64.0)
	_tronco.position = Vector2(largura if para_esquerda else 0.0, 0)
	for i in n:
		var s := Sprite2D.new()
		s.texture = TEX
		s.centered = false
		s.region_enabled = true
		# passarela de bambu: ponta, meio repetido, ponta
		var c := 5 if i == 0 else (10 if i == n - 1 else 6 + (i - 1) % 4)
		s.region_rect = Rect2(c * 64, 13 * 64, 64, 64)
		s.position = Vector2(i * 64 - (largura if para_esquerda else 0.0), -10)
		_tronco.add_child(s)
	add_child(_tronco)
	var r := RectangleShape2D.new()
	r.size = Vector2(largura, 24)
	_forma.shape = r
	_forma.position = Vector2(largura / 2.0, 12)
	_forma.one_way_collision = true
	add_child(_forma)
	_caiu = _b.vida <= 0 or Mapa.feito.has(Mapa.chave(_b))
	_forma.disabled = not _caiu
	_tronco.visible = _caiu


func _process(_dt: float) -> void:
	if _caiu or _b.vida > 0:
		return
	_caiu = true
	_tronco.visible = true
	_tronco.rotation = PI / 2.0 if para_esquerda else -PI / 2.0
	var tw := create_tween()
	tw.tween_property(_tronco, "rotation", 0.0, 0.55).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.tween_callback(_assentar)


func _assentar() -> void:
	_forma.disabled = false
	Impacto.tremer(7.0)
	Sons.tocar("impWood", 0.6, 40, 0.7)
	for x: float in [40.0, largura - 40.0]:
		Efeitos.de(self).desenho("poeira", global_position + Vector2(x, 0), 0.6)
