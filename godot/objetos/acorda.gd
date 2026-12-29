extends Node2D
## Inimigos que só aparecem se a chave "quando" surgir enquanto "sem" ainda não existe (comporta puxada fora de ordem),
## ou, com "perto", quando o Mukuro passa a essa distância (emboscada nos juncos).

@export var quando := ""
@export var sem := ""
@export var perto := 0.0
@export var tipo := "fantasma"
## onde cada um aparece, em relação a este nó
@export var lugares := PackedVector2Array([Vector2.ZERO])

const INIMIGO := preload("res://inimigos/inimigo.tscn")


func _ready() -> void:
	if (quando != "" and Mapa.feito.has(quando)) or Mapa.feito.has(sem):
		queue_free()
	elif range(lugares.size()).all(func(i): return Mapa.vencidos.has(_id(i))):
		queue_free()


func _id(i: int) -> String:
	return "%s/%s%d" % [owner.scene_file_path.get_file().get_basename(), name, i]


func _process(_dt: float) -> void:
	if Mapa.feito.has(sem):
		queue_free()
		return
	var mk := get_tree().get_first_node_in_group("mukuro") as Node2D
	if perto > 0.0:
		if mk == null or absf(mk.global_position.x - global_position.x) > perto or absf(mk.global_position.y - global_position.y) > 260.0:
			return
	elif not Mapa.feito.has(quando):
		return
	Sons.cena("en_embosc")
	for i in lugares.size():
		if Mapa.vencidos.has(_id(i)):
			continue
		var e := INIMIGO.instantiate()
		e.tipo = tipo
		e.position = position + lugares[i]
		e.casa_id = _id(i)
		e.lado = 1 if mk != null and mk.global_position.x > e.position.x else -1
		get_parent().add_child(e)
		Efeitos.de(self).desenho("poeira", e.position, 0.6)
	queue_free()
