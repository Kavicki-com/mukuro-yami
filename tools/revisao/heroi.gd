extends SceneTree
# Mukuro e Hotaru jogando com comandos de verdade: uma foto a cada troca de desenho.
# -- sala  -> build/revisao/heroi/NNN_quadro.png e a lista dos desenhos usados
const DIR := "C:/Users/aluga.com/Documents/mukuro-yami/build/revisao/heroi/"
var n := 0; var ult := ""; var ulth := ""; var k := 0; var visto := []; var seg := {}; var parede_x := 0.0
var P := [[60, "golpe", 3], [72, "golpe", 3], [88, "golpe", 3], [190, "pular", 18], [300, "esquiva", 3], [380, "pular", 16], [396, "esquiva", 3], [480, "baixo", 50], [700, "aparar", 3]]
func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	change_scene_to_file("res://salas/%s.tscn" % (OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args() else "ky2"))
	process_frame.connect(_foto)
func _physics_process(_d: float) -> bool:
	n += 1
	var mk = get_first_node_in_group("mukuro")
	if mk == null: return false
	for c in current_scene.find_children("Cena*", "", true, false): c.queue_free()
	for e in get_nodes_in_group("inimigos"): e.queue_free()
	mk.vida = 100.0; mk.folego = 100.0
	if n == 5: mk.global_position.x += 900.0
	if n == 6: root.get_node("Progresso").poderes["ar"] = true; root.get_node("Progresso").poderes["parede"] = true
	if n == 706: print("aparou: ", mk.aparar_golpe())
	for a in P:
		if n == a[0]: Input.action_press(a[1])
		if n == a[0] + a[2]: Input.action_release(a[1])
	if n == 600: mk.ferir(1.0, -1)
	if n == 760: _parede(mk)
	if n > 760 and n < 900 and parede_x != 0.0:
		Input.action_press("direita" if parede_x > 0 else "esquerda")
		if n == 766 or n == 850: Input.action_press("pular")
		if n == 782 or n == 858: Input.action_release("pular")
	if n == 900: Input.action_release("direita"); Input.action_release("esquerda")
	var h = get_first_node_in_group("hotaru")
	if h != null:
		if n == 960: h.global_position = mk.global_position; h.ferir()
		if n == 1060: h.comemorar()
		if n == 1240: Input.action_press("esquerda")
		if n == 1330: Input.action_release("esquerda")
	if n > 1420: print("usados: ", " ".join(visto), " hotaru=", h != null, " parede=", parede_x); return true
	return false
func _parede(mk) -> void:   # parede de mentira, só no teste
	var b := StaticBody2D.new(); b.collision_layer = mk.collision_mask
	var c := CollisionShape2D.new(); c.shape = RectangleShape2D.new(); c.shape.size = Vector2(60, 1600); b.add_child(c)
	var d := ColorRect.new(); d.size = Vector2(60, 1600); d.position = Vector2(-30, -800); d.color = Color(0.5, 0.5, 0.55); b.add_child(d)
	mk.global_position.x -= 500.0
	current_scene.add_child(b); b.global_position = mk.global_position + Vector2(130, -700); parede_x = 1.0
func _foto() -> void:
	var mk = get_first_node_in_group("mukuro"); if mk == null or n < 50: return
	var h = get_first_node_in_group("hotaru")
	if n < 940:
		if mk.nome_ant != ult: ult = mk.nome_ant; _salva(mk, ult)
	elif h != null:
		var q: String = h._quadro()
		if q != ulth: ulth = q; _salva(h, q)
func _salva(o, nome: String) -> void:
	if not nome in visto: visto.append(nome)
	if k > 150 or nome.begins_with("NMid") or nome.begins_with("NHi"): return
	var c: Vector2 = o.get_global_transform_with_canvas().origin
	var im := root.get_texture().get_image()
	var e := float(im.get_width()) / root.get_visible_rect().size.x
	var r := Rect2i(Vector2i((c + Vector2(-200, -290)) * e), Vector2i(Vector2(400, 330) * e)).intersection(Rect2i(Vector2i.ZERO, im.get_size()))
	if r.size.x < 20 or r.size.y < 20: return
	var t := Image.create(int(400 * e), int(330 * e), false, im.get_format()); t.blit_rect(im, r, r.position - Vector2i((c + Vector2(-200, -290)) * e))
	t.resize(200, 165); t.save_png(DIR + "%03d_%s.png" % [k, nome]); k += 1
