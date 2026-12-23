extends Node2D
## Raiz de cada sala do mapa.

const DISCRETO := preload("res://efeitos/cenario_discreto.gdshader")

@export var nome := ""
## quantos dos inimigos soltos aparecem (mínimo, máximo); sorteado de novo a cada descanso. Zero = todos
@export var sorteio := Vector2i.ZERO


func _ready() -> void:
	_amenizar()
	_sortear()
	if Mapa.descanso.is_empty():
		# antes da primeira lanterna, morrer volta para onde o jogo começou
		Mapa.descanso = {"sala": Mapa.sala(), "pos": ($Mukuro as Node2D).global_position}
	var k := "visitou/" + str(name)
	if not Mapa.feito.has(k):
		Mapa.feito[k] = true
		get_tree().call_group.call_deferred("hud", "titulo", nome)


## os que ficam de fora contam como vencidos até o próximo descanso
func _sortear() -> void:
	if sorteio == Vector2i.ZERO or Mapa.sorteadas.has(name):
		return
	Mapa.sorteadas[name] = true
	var soltos := get_children().filter(func(e): return "casa_id" in e and e.casa_id != "")
	soltos.shuffle()
	for e in soltos.slice(randi_range(sorteio.x, sorteio.y)):
		Mapa.vencidos[e.casa_id] = true
		e._dormir()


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
