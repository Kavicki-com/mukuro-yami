extends Node2D
## Luta que tranca a sala: os inimigos são filhos deste nó. Venceu todos, guarda a chave e o caminho fica aberto.
## Depois do descanso os guardas voltam como inimigos comuns; chefes não voltam.

@export var chave := ""
@export var recado := ""
## poder que a Hotaru ensina quando a luta acaba (Progresso.poderes)
@export var ensina := ""

var _acabou := false
var _leva := 1


func _ready() -> void:
	if Mapa.feito.has(chave):
		_acabou = true
		if chave.begins_with("chefe_"):
			for e in get_children():
				e.queue_free()
		return
	# as levas seguintes esperam escondidas
	for e in get_children():
		if "leva" in e and e.leva > 1:
			_guardar(e)


func _guardar(e: Node2D) -> void:
	e.visible = false
	e.process_mode = Node.PROCESS_MODE_DISABLED
	e.remove_from_group("alvos")
	e.remove_from_group("inimigos")


## a leva cai do alto, no lugar em que cada um foi posto
func _chamar(n: int) -> void:
	Sons.tocar("kCloth3", 0.7, 40, 0.8)
	var mk := get_tree().get_first_node_in_group("mukuro") as Node2D
	var espera := 0.3
	for e in get_children():
		if not "leva" in e or e.leva != n or e.dorme:
			continue
		var chao: float = e.position.y
		e.position.y = chao - 900.0
		if mk != null:
			e.lado = 1 if mk.global_position.x > e.global_position.x else -1
		e.visible = true
		e.reset_physics_interpolation()
		var tw := create_tween()
		tw.tween_interval(espera)
		tw.tween_property(e, "position:y", chao, 0.42).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		tw.tween_callback(_pousar.bind(e))
		espera += 0.22


func _pousar(e: Node2D) -> void:
	e.process_mode = Node.PROCESS_MODE_INHERIT
	e.add_to_group("alvos")
	e.add_to_group("inimigos")
	Efeitos.de(self).desenho("poeira", e.global_position, 0.6)
	Sons.tocar("impSoft", 0.5, 40)
	Impacto.tremer(5.0)


func _process(_dt: float) -> void:
	if _acabou:
		return
	var proxima := 0
	for e in get_children():
		if not "estado" in e:
			continue   # flecha ou moeda que um inimigo deixou cair
		if e.leva > _leva:
			proxima = e.leva if proxima == 0 else mini(proxima, e.leva)
			continue
		if e.global_position.y > 2800.0:
			if e.estado != "morto":
				e.afogar()   # caiu num buraco: conta como vencido
			continue
		if e.estado != "morto":
			return
	if proxima > 0:
		_leva = proxima
		_chamar(proxima)
		return
	_acabou = true
	Mapa.feito[chave] = true
	if ensina != "":
		Progresso.poderes[ensina] = true
		Sons.tocar("iBell1", 0.6, 20)
		var ho := get_tree().get_first_node_in_group("hotaru") as Node2D
		if ho != null:
			ho.comemorar()
			Efeitos.de(self).desenho("fx_vagalumes", ho.global_position, 1.0)
	if recado != "":
		get_tree().call_group("hud", "mensagem", recado, 3.0 if ensina == "" else 6.0)
