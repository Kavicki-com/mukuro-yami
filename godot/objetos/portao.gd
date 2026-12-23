extends StaticBody2D
## Portão de madeira: fechado, barra o caminho. Abre quando a chave dele fica pronta
## (alavanca puxada, luta vencida) ou quando o Mukuro tem o poder pedido.

const TEX := preload("res://assets/cenario/at_obj3.webp")
const FECHADO := Rect2(1447, 32, 416, 388)
const ABERTO := Rect2(1868, 32, 418, 388)

@export var chave := ""
@export var poder := ""
@export_multiline var aviso := ""

var aberto := false
var _avisou := 0.0
var _forma: CollisionShape2D

@onready var spr := Sprite2D.new()


func _ready() -> void:
	z_index = -1   # por cima do piso, como todo elemento de cenário
	spr.texture = TEX
	spr.centered = false
	spr.region_enabled = true
	spr.scale = Vector2.ONE * 1.05
	spr.offset = Vector2(-208, -380)
	add_child(spr)
	_forma = CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(90, 1600)
	_forma.shape = r
	_forma.position.y = -800
	add_child(_forma)
	aberto = _livre()
	_mostrar()


func _livre() -> bool:
	if poder != "":
		return Progresso.poderes.get(poder, false)
	return Mapa.feito.has(chave)


func _mostrar() -> void:
	spr.region_rect = ABERTO if aberto else FECHADO
	_forma.set_deferred("disabled", aberto)


func _process(dt: float) -> void:
	if aberto:
		return
	if _livre():
		aberto = true
		_mostrar()
		Sons.tocar("kCreak", 0.7, 20, 0.7)
		Sons.tocar("impDeep", 0.5, 20)
		Impacto.tremer(8.0)
		Efeitos.de(self).desenho("poeira", global_position, 0.8)
		return
	_avisou = maxf(0.0, _avisou - dt)
	var mk := get_tree().get_first_node_in_group("mukuro") as Node2D
	if mk != null and aviso != "" and _avisou <= 0.0 and (mk.global_position - global_position).length() < 150.0:
		_avisou = 6.0
		get_tree().call_group("hud", "mensagem", aviso, 2.8)
