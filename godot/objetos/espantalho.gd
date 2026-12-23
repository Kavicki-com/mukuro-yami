extends Sprite2D
## Espantalho que é um capanga disfarçado. Chegou perto ou levou um golpe: a palha voa e ele ataca.

const INIMIGO := preload("res://inimigos/inimigo.tscn")

@export var tipo := "capanga"
@export var perto := 250.0

var altura := 250.0         # para o golpe do Mukuro acertar


func _ready() -> void:
	if Mapa.vencidos.has(_id()):
		queue_free()   # já foi vencido: só volta depois do descanso
		return
	add_to_group("alvos")


func _id() -> String:
	return owner.scene_file_path.get_file().get_basename() + "/" + str(name)


func _process(_dt: float) -> void:
	var mk := get_tree().get_first_node_in_group("mukuro") as Node2D
	if mk == null or mk.morto:
		return
	var d := mk.global_position - global_position
	if absf(d.x) < perto and absf(d.y) < 220.0:
		_revelar(mk)


func levar_golpe(dano: float, dir: int, pesado: bool, ponto: Vector2) -> void:
	var e := _revelar(get_tree().get_first_node_in_group("mukuro"))
	if e != null:
		e.levar_golpe(dano, dir, pesado, ponto)


func _revelar(mk: Node2D) -> Node2D:
	if is_queued_for_deletion():
		return null
	remove_from_group("alvos")
	var e := INIMIGO.instantiate()
	e.tipo = tipo
	e.position = position
	e.casa_id = _id()
	e.lado = 1 if mk.global_position.x > global_position.x else -1
	get_parent().add_child(e)
	for i in 10:
		Efeitos.de(self).faiscas(global_position + Vector2(randf_range(-70, 70), -randf_range(20, 240)), 4, Color("d9b868") if i % 3 else Color("3f4a68"), 380, 0.7, 8, 1100)
	Efeitos.de(self).desenho("poeira", global_position, 0.6)
	Sons.tocar("kCloth3", 0.7, 40, 0.8)
	queue_free()
	return e
