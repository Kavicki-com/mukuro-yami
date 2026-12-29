extends SceneTree
# grava o jogo: um tipo por vez vem andando, ataca e cai
var n := 0; var m; var i := 0; var L
func _initialize() -> void:
	L = OS.get_cmdline_user_args(); root.get_node("Mapa").feito["cena/ky2_mascarado"] = true
	change_scene_to_file("res://salas/ky2.tscn")
func _physics_process(_d: float) -> bool:
	n += 1
	var mk = get_first_node_in_group("mukuro")
	if mk == null: return false
	for c in current_scene.find_children("Cena*", "", true, false): c.queue_free()
	mk.vida = 100.0
	if n == 5: mk.global_position.x += 900.0   # longe da porta: o golpe jogava ele para a outra sala
	if n < 60:
		for e in get_nodes_in_group("inimigos"): e.queue_free()
		return false
	var k := (n - 60) % 270
	if k == 0:
		if i >= L.size(): return true
		if is_instance_valid(m): m.queue_free()
		m = load("res://inimigos/inimigo.tscn").instantiate(); m.tipo = L[i]; i += 1
		current_scene.add_child(m); m.global_position = mk.global_position + Vector2(430, -4)
	if k == 190 and is_instance_valid(m): m.levar_golpe(9999.0, 1, true, mk.global_position)
	return false
