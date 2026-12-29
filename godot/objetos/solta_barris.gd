extends Node2D
## Posto de um carregador: de tempos em tempos ele joga um barril que desce rolando (objetos/barril.gd).
## Enquanto o Mukuro está longe, ele fica no posto; de perto, luta como qualquer carregador. Morreu, acabaram os barris.
## A posição do nó é o chão onde ele fica.

@export_enum("Direita:1", "Esquerda:-1") var lado := 1
@export var intervalo := 3.4
@export var comeco := 0.0
@export var dano := 22.0
## segundos que cada barril rola antes de sumir
@export var dura := 9.0
## só joga com o Mukuro a esta distância (em pixels)
@export var alcance := 2200.0

const INIMIGO := preload("res://inimigos/inimigo.tscn")
const PERTO := 950.0       # daí para dentro ele joga e bate por conta própria

var _t := 0.0
var _quem: Node2D
var _mk: Node2D


func _ready() -> void:
	_t = comeco
	_por.call_deferred()


func _por() -> void:
	_quem = INIMIGO.instantiate()
	_quem.tipo = "carregador"
	_quem.position = position
	get_parent().add_child(_quem)
	_quem.lado = lado
	_quem.barril_dura = dura
	_quem.barril_dano = dano


func _process(delta: float) -> void:
	if _quem == null:
		return
	if not is_instance_valid(_quem) or _quem.estado == "morto":
		set_process(false)
		return
	if _mk == null:
		_mk = get_tree().get_first_node_in_group("mukuro")
		return
	_t += Impacto.dt(delta)
	if _quem.estado not in ["parado", "persegue"]:
		return
	var d := _mk.global_position.distance_to(global_position)
	if d < PERTO:
		return
	# longe: no posto, virado para a descida
	_quem.estado = "parado"
	_quem.patrulha = 0.5
	_quem.notou = 0.0
	if absf(_quem.global_position.x - global_position.x) < 140.0:
		_quem.lado = lado
	if _t >= intervalo and d < alcance:
		_t = 0.0
		_quem._preparar("arremesso", _quem.T.wind)
