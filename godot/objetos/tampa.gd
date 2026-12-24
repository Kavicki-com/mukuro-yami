extends StaticBody2D
## Tábuas que fecham um buraco durante uma luta. Quando a luta acaba, caem e a passagem abre.
## Se o Mukuro estiver em cima, esperam ele sair.

@export var chave := ""
@export var largura := 256.0

const TEX := preload("res://assets/pecas/bb_plataformas.png")

var _espera := 0.6


func _ready() -> void:
	if Mapa.feito.has(chave):
		queue_free()
		return
	var s := Sprite2D.new()
	s.texture = TEX
	s.centered = false
	s.region_enabled = true
	s.region_rect = Rect2(448, 192, 192, 192)
	s.position = Vector2(0, -74)
	s.scale.x = largura / 192.0
	s.z_index = -1
	add_child(s)
	var f := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(largura, 40)
	f.shape = r
	f.position = Vector2(largura / 2.0, 20)
	add_child(f)


func _physics_process(dt: float) -> void:
	if not Mapa.feito.has(chave):
		return
	_espera -= dt
	var mk := get_tree().get_first_node_in_group("mukuro") as Node2D
	if _espera > 0.0 or mk == null:
		return
	if mk.global_position.x > global_position.x - 40.0 and mk.global_position.x < global_position.x + largura + 40.0:
		return
	# lascas viradas para baixo
	for i in ceili(largura / 180.0):
		Efeitos.de(self).desenho("fx_lascas", global_position + Vector2(minf(largura, 90.0 + i * 180.0), 10), 0.8, 1, -PI / 2.0)
	Sons.tocar("impDeep", 0.5, 30)
	Impacto.tremer(6.0)
	queue_free()
