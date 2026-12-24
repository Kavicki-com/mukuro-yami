extends Node2D
## Dica da Hotaru: abre na caixa de diálogo quando o Mukuro passa por este ponto, uma vez só.

@export_multiline var texto := ""
@export var tempo := 4.0
## chave de Mapa.feito que precisa existir antes (nas salas de chefe, a dica só vem depois da conversa)
@export var depois_de := ""

var _t := -1.0
var _l: Label


func _ready() -> void:
	if Mapa.feito.has(Mapa.chave(self)):
		queue_free()


func _process(delta: float) -> void:
	var mk := get_tree().get_first_node_in_group("mukuro") as Node2D
	var ho := get_tree().get_first_node_in_group("hotaru") as Node2D
	if mk == null or ho == null:
		return
	if _t < 0.0:
		# com depois_de a posição não conta: em ko8 e fu8 ele entra pelo leste e a conversa só abre
		# depois de passar deste ponto
		if depois_de == "" and mk.global_position.x < global_position.x:
			return
		# espera a conversa do roteiro (interface/dialogo.gd) e a troca de sala acabarem
		if Dialogo.ocupado() or Mapa.trocando or (depois_de != "" and not Mapa.feito.has(depois_de)):
			return
		_t = 0.0
		Mapa.feito[Mapa.chave(self)] = true
		# a dica entra na caixa de diálogo, com o nome dela (interface/dialogo.gd)
		Dialogo.pedir([{"quem": "Hotaru", "texto": texto.replace("\n", " ")}])
		queue_free()
		return
	_t += delta
	if not is_instance_valid(_l) or _l.is_queued_for_deletion():
		queue_free()
		return
	var x := maxf(ho.global_position.x - _l.size.x / 2.0, 24.0)
	_l.global_position = Vector2(x, minf(ho.global_position.y, mk.global_position.y) - 318 - _l.size.y)
	_l.modulate.a = clampf(minf(_t / 0.25, (tempo - _t) / 0.4), 0.0, 1.0)
	if _t >= tempo:
		_l.queue_free()
		queue_free()
