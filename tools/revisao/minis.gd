extends SceneTree
# o mini chefe na própria sala: 12 s de luta e a queda
var n := 0; var m; var usou := {}; var sem := {}; var est := {}; var QP; var Q; var Q2; var tipo
func _initialize() -> void:
	Q = load("res://inimigos/quadros_inimigos.gd"); QP = load("res://inimigos/quadros_passagem.gd"); Q2 = load("res://inimigos/quadros_lote2.gd")
	change_scene_to_file("res://salas/%s.tscn" % OS.get_cmdline_user_args()[0])
func _physics_process(_d: float) -> bool:
	n += 1
	var mk = get_first_node_in_group("mukuro")
	if mk == null or n < 30: return false
	for c in current_scene.find_children("Cena*", "", true, false): c.queue_free()
	mk.vida = 100.0
	if m == null:
		for e in current_scene.find_children("*", "", true, false):
			if e.get_script() and "mini_chefe" in str(e.get_script().resource_path): m = e; tipo = e.get("tipo")
		if m == null: print("nao achei"); return true
	if n % 240 == 31 and is_instance_valid(m): mk.global_position = m.global_position + Vector2(-160, -10)
	if n == 760 and is_instance_valid(m): m.levar_golpe(99999.0, 1, true, mk.global_position)
	if n > 900 or not is_instance_valid(m):
		print(tipo, " ", est, " ", usou, " sem=", sem); return true
	var q: String = m._quadro(); est[m.estado] = est.get(m.estado, 0) + 1
	if Q2.QUADROS.has(q) or QP.QUADROS.has(q): usou[q.right(2)] = usou.get(q.right(2), 0) + 1
	elif not Q.QUADROS.has(q): sem[q] = 1
	return false
