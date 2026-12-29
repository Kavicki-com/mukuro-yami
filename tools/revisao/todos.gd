extends SceneTree
# cada tipo de mob, mini chefe e chefe ao lado do Mukuro por 10 s: quadros que faltam e passagens usadas
var n := 0; var m; var usou := {}; var sem := {}; var est := {}; var QP; var Q; var L; var i := 0; var Q2
func _initialize() -> void:
	Q = load("res://inimigos/quadros_inimigos.gd"); QP = load("res://inimigos/quadros_passagem.gd"); Q2 = load("res://inimigos/quadros_lote2.gd"); L = OS.get_cmdline_user_args()
	root.get_node("Mapa").feito["cena/ky2_mascarado"] = true
	change_scene_to_file("res://salas/ky2.tscn")
func _physics_process(_d: float) -> bool:
	n += 1
	var mk = get_first_node_in_group("mukuro")
	if mk != null and n == 5: mk.global_position.x += 900.0
	if mk == null or n < 40: return false
	for c in current_scene.find_children("Cena*", "", true, false): c.queue_free()
	mk.vida = 100.0
	if n % 600 == 40:
		if i > 0: print(L[i - 1], " ", est, " ", usou, " sem=", sem, "" if is_instance_valid(m) else " (sumiu antes)")
		if is_instance_valid(m): m.queue_free()
		if i >= L.size(): return true
		for e in get_nodes_in_group("inimigos"): e.queue_free()
		usou = {}; sem = {}; est = {}
		m = load("res://inimigos/%s.tscn" % ("chefe" if L[i] in ["sumo", "ninja", "assassino", "rival", "feiticeiro"] else "inimigo")).instantiate(); m.tipo = L[i]; i += 1
		current_scene.add_child(m); m.global_position = mk.global_position + Vector2(40, -4)
		return false
	if not is_instance_valid(m): return false
	if n % 600 == 500: m.levar_golpe(9999.0, 1, true, m.global_position)
	var q: String = m._quadro(); est[m.estado] = est.get(m.estado, 0) + 1
	if QP.QUADROS.has(q) or Q2.QUADROS.has(q): usou[q.right(2)] = usou.get(q.right(2), 0) + 1
	elif not Q.QUADROS.has(q): sem[q] = 1
	return false
