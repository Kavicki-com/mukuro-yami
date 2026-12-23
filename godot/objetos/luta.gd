extends Node2D
## Luta que vale uma vez: os inimigos são filhos deste nó. Venceu todos, guarda a chave; depois disso não voltam.

@export var chave := ""
@export var recado := ""

var _acabou := false


func _ready() -> void:
	if Mapa.feito.has(chave):
		_acabou = true
		for e in get_children():
			e.queue_free()


func _process(_dt: float) -> void:
	if _acabou:
		return
	for e in get_children():
		if not "estado" in e:
			continue   # flecha ou moeda que um inimigo deixou cair
		if e.global_position.y > 1400.0:
			e.queue_free()   # caiu num buraco: conta como vencido
			continue
		if e.estado != "morto":
			return
	_acabou = true
	Mapa.feito[chave] = true
	if recado != "":
		get_tree().call_group("hud", "mensagem", recado, 3.0)
