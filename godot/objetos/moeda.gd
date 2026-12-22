extends Node2D
## Moeda parada no caminho: pega ao encostar, uma vez só. Prata vale 5, ouro vale 25.

const TEX_P := preload("res://assets/cenario/at_NCoinS.webp")
const TEX_O := preload("res://assets/cenario/at_NCoinG.webp")
const QP := [[0, 81, 40.3], [83, 71, 35.5], [156, 47, 23.6], [205, 14, 7.1], [221, 53, 26.5], [276, 78, 38.7]]
const QO := [[0, 52, 26.0], [54, 47, 23.4], [103, 33, 16.7], [138, 12, 5.9], [152, 37, 18.5], [191, 49, 24.6]]

@export var ouro := false

var t := randf()
var spr := Sprite2D.new()


func _ready() -> void:
	if Mapa.feito.has(Mapa.chave(self)):
		queue_free()
		return
	spr.texture = TEX_O if ouro else TEX_P
	spr.centered = false
	spr.region_enabled = true
	spr.scale = Vector2.ONE * (0.82 if ouro else 0.6)
	add_child(spr)


func _process(dt: float) -> void:
	t += dt
	var q: Array = (QO if ouro else QP)[int(t * 12.0) % 6]
	spr.region_rect = Rect2(q[0], 0, q[1], 75)
	spr.offset = Vector2(-q[2], -37 + sin(t * 3.0) * 5.0)
	var mk := get_tree().get_first_node_in_group("mukuro") as Node2D
	if mk == null or mk.morto:
		return
	var d := mk.global_position - global_position
	if absf(d.x) < 60.0 and d.y > -30.0 and d.y < 270.0:
		Mapa.feito[Mapa.chave(self)] = true
		Mapa.ganhar_prata(25 if ouro else 5)
		Sons.tocar("kCoins", 0.4, 80, 1.2)
		Efeitos.de(self).numero(global_position + Vector2(0, -40), "+%d" % (25 if ouro else 5), Color("ffd36b") if ouro else Color("e4e8f0"))
		queue_free()
