extends Node2D
## Raiz de cada sala do mapa.

const DISCRETO := preload("res://efeitos/cenario_discreto.gdshader")

@export var nome := ""


func _ready() -> void:
	_amenizar()
	if Mapa.descanso.is_empty():
		# antes da primeira lanterna, morrer volta para onde o jogo começou
		Mapa.descanso = {"sala": Mapa.sala(), "pos": ($Mukuro as Node2D).global_position}
	var k := "visitou/" + str(name)
	if not Mapa.feito.has(k):
		Mapa.feito[k] = true
		get_tree().call_group.call_deferred("hud", "titulo", nome)


## o cenário é complemento: fundo apagado, enfeites um pouco mais escuros que o chão
func _amenizar() -> void:
	var m := ShaderMaterial.new()
	m.shader = DISCRETO
	for n in get_children():
		var nm := str(n.name)
		if nm.begins_with("Fundo") or nm.begins_with("Meio") or nm == "Tras":
			_vestir(n, m)
		elif nm == "Enfeites":
			(n as CanvasItem).modulate *= Color(0.86, 0.88, 0.92)


func _vestir(n: Node, m: ShaderMaterial) -> void:
	if (n is Sprite2D or n is TileMapLayer or n is TextureRect) and n.material == null:
		n.material = m
	for c in n.get_children():
		_vestir(c, m)
