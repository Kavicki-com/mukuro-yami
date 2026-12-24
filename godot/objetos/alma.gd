extends Node2D
## Alma perdida (dropSoul, updSoul e drawSoul no HTML): quando o Mukuro morre, a prata que ele levava fica
## no último chão firme, numa chama azul. Passar por ela devolve tudo. Morrer de novo antes de pegar perde
## o que estava nela. A sala cria este nó quando a alma está nela (salas/sala.gd).

const CHAMA := preload("res://assets/efeitos/alma_chama.png")
const PERTO := Vector2(95, 170)     # como no HTML

var t := 0.0
var _letra: Label


func _ready() -> void:
	z_index = 5
	_letra = Label.new()
	_letra.text = "Alma perdida"
	_letra.add_theme_font_size_override("font_size", 20)
	_letra.add_theme_color_override("font_color", Color("bfe0ff"))
	_letra.add_theme_color_override("font_outline_color", Color(0.03, 0.05, 0.1))
	_letra.add_theme_constant_override("outline_size", 8)
	add_child(_letra)


func _process(dt: float) -> void:
	t += dt
	_letra.position = Vector2(-_letra.size.x / 2.0, -205)
	queue_redraw()
	var mk := get_tree().get_first_node_in_group("mukuro") as Node2D
	if mk == null or mk.morto or Mapa.alma.is_empty():
		return
	var d: Vector2 = mk.global_position - global_position
	if absf(d.x) < PERTO.x and absf(d.y) < PERTO.y:
		var n := int(Mapa.alma.prata)
		Mapa.prata += n
		Mapa.alma = {}
		Efeitos.de(self).faiscas(global_position + Vector2(0, -90), 26, Color("9fd0ff"), 340, 0.8, 5, -120)
		Efeitos.de(self).numero(mk.global_position + Vector2(0, -320), Progresso.dinheiro(n) + " de volta", Color("ffd36b"))
		Sons.tocar("kCoins", 0.6, 40)
		Sons.tocar("iBell1", 0.4, 20)
		Salvar.gravar()
		queue_free()


## chama pintada (docs/gemini/alma): 8 quadros de 176 px numa linha; o 8º é quase igual ao 1º e fica de fora
func _draw() -> void:
	var q := int(t * 9.0) % 7
	var lado := 150.0
	var topo := Vector2(-lado / 2.0, -lado - 22.0 + sin(t * 3.0) * 6.0)
	draw_texture_rect_region(CHAMA, Rect2(topo, Vector2(lado, lado)), Rect2(q * 176, 0, 176, 176))
