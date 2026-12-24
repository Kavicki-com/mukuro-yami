extends Interacao
## Jizō escondido: rezar conta para a coleção (11 no jogo todo, como no roteiro; o 11º, de FU2, é objetos/jizo_quebrado.gd) e mostra o que está escrito no babador.

const TEX := preload("res://assets/cenario/at_obj1.webp")

@export_multiline var escrito := ""


func _pronto() -> void:
	texto_aviso = "↑ · Rezar"
	z_index = -1
	var s := Sprite2D.new()
	s.texture = TEX
	s.centered = false
	s.region_enabled = true
	s.region_rect = Rect2(1078, 8, 254, 412)
	s.offset = Vector2(-127, -404)
	s.scale = Vector2.ONE * 0.42
	add_child(s)


func _usar() -> void:
	var k := "jizo/" + Mapa.chave(self)
	if not Mapa.feito.has(k):
		Mapa.feito[k] = true
		var n := 0
		for c in Mapa.feito:
			if str(c).begins_with("jizo/"):
				n += 1
		get_tree().call_group("hud", "mensagem", "Jizō %d de 11" % n, 2.5)
		Efeitos.de(self).desenho("fx_vagalumes", global_position, 0.9)
	Sons.tocar("iBell0", 0.45, 20)
	dizer("“%s”" % escrito, 4.0)
