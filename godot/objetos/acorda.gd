extends Node2D
## Inimigos que só aparecem se a chave "quando" surgir enquanto "sem" ainda não existe (comporta puxada fora de ordem).

@export var quando := ""
@export var sem := ""
@export var tipo := "fantasma"
## onde cada um aparece, em relação a este nó
@export var lugares := PackedVector2Array([Vector2.ZERO])

const INIMIGO := preload("res://inimigos/inimigo.tscn")


func _ready() -> void:
	if Mapa.feito.has(quando) or Mapa.feito.has(sem):
		queue_free()


func _process(_dt: float) -> void:
	if Mapa.feito.has(sem):
		queue_free()
		return
	if not Mapa.feito.has(quando):
		return
	Sons.cena("en_embosc")
	var mk := get_tree().get_first_node_in_group("mukuro") as Node2D
	for i in lugares.size():
		var e := INIMIGO.instantiate()
		e.tipo = tipo
		e.position = position + lugares[i]
		e.casa_id = "%s/%s%d" % [owner.scene_file_path.get_file().get_basename(), name, i]
		e.lado = 1 if mk != null and mk.global_position.x > e.position.x else -1
		get_parent().add_child(e)
		Efeitos.de(self).desenho("poeira", e.position, 0.6)
	queue_free()
