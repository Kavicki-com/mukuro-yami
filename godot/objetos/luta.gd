extends Node2D
## Luta que tranca a sala: os inimigos são filhos deste nó. Venceu todos, guarda a chave e o caminho fica aberto.
## Depois do descanso os guardas voltam como inimigos comuns; chefes não voltam.

@export var chave := ""
@export var recado := ""
## poder que a Hotaru ensina quando a luta acaba (Progresso.poderes)
@export var ensina := ""

var _acabou := false


func _ready() -> void:
	if Mapa.feito.has(chave):
		_acabou = true
		if chave.begins_with("chefe_"):
			for e in get_children():
				e.queue_free()


func _process(_dt: float) -> void:
	if _acabou:
		return
	for e in get_children():
		if not "estado" in e:
			continue   # flecha ou moeda que um inimigo deixou cair
		if e.global_position.y > 1400.0:
			if e.estado != "morto":
				e.afogar()   # caiu num buraco: conta como vencido
			continue
		if e.estado != "morto":
			return
	_acabou = true
	Mapa.feito[chave] = true
	if ensina != "":
		Progresso.poderes[ensina] = true
		Sons.tocar("iBell1", 0.6, 20)
		var ho := get_tree().get_first_node_in_group("hotaru") as Node2D
		if ho != null:
			ho.acenar()
			Efeitos.de(self).faiscas(ho.global_position + Vector2(0, -110), 40, Color("c8ff8a"), 320, 1.4, 6, 60)
	if recado != "":
		get_tree().call_group("hud", "mensagem", recado, 3.0 if ensina == "" else 6.0)
