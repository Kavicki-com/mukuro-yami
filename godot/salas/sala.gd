extends Node2D
## Raiz de cada sala do mapa.

@export var nome := ""


func _ready() -> void:
	if Mapa.descanso.is_empty():
		# antes da primeira lanterna, morrer volta para onde o jogo começou
		Mapa.descanso = {"sala": Mapa.sala(), "pos": ($Mukuro as Node2D).global_position}
	var k := "visitou/" + str(name)
	if not Mapa.feito.has(k):
		Mapa.feito[k] = true
		get_tree().call_group.call_deferred("hud", "titulo", nome)
