extends Node
## Na sala com este nó, os fantasmas passam pelas paredes.


func _ready() -> void:
	await get_tree().process_frame   # os inimigos da sala entram no grupo depois deste nó
	for e in get_tree().get_nodes_in_group("inimigos"):
		if e.owner == owner and e.tipo == "fantasma":
			e.atravessa = true
