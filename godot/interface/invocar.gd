extends CanvasLayer
## Menu da sala de teste para chamar mobs, um por um (F2, ou pelo menu de pausa).
## Só os mobs já feitos no Godot podem ser chamados; os outros entram aqui quando ficarem prontos.

const BOTOES := preload("res://sistema/botoes.gd")
const DOURADO := Color("ffd36b")
const CINZA := Color(0.55, 0.55, 0.55)
# ordem e nomes do HTML (TYPES)
const MOBS := [
	{"nome": "Capanga", "tipo": "capanga"},
	{"nome": "Lanceiro", "tipo": "lanceiro"},
	{"nome": "Samurai", "tipo": "samurai"},
	{"nome": "Veterano", "tipo": "veterano"},
	{"nome": "Lanceiro arremessador", "tipo": "lanceiroT"},
	{"nome": "Arqueiro", "tipo": "arqueiro"},
	{"nome": "Brutamontes", "tipo": "brutamontes"},
	{"nome": "Fantasma", "tipo": "fantasma"},
	{"nome": "Rikishi aprendiz (novo)", "tipo": "rikishi"},
	{"nome": "Carregador de barril", "tipo": "carregador"},
	{"nome": "Genin do shuriken", "tipo": "genin"},
	{"nome": "Kunoichi da corrente", "tipo": "kunoichi"},
	{"nome": "Rato dos becos", "tipo": "rato"},
	{"nome": "Ladrão do gancho", "tipo": "gancho"},
	{"nome": "Discípulo de Ryūga", "tipo": "discipulo"},
	{"nome": "Guarda da naginata", "tipo": "naginata"},
	{"nome": "Monge morto", "tipo": "monge"},
	{"nome": "Sombra viva", "tipo": "sombra"},
	{"nome": "Chefe · Ōiwa (sumô)", "tipo": "sumo", "chefe": true},
	{"nome": "Chefe · Kagerō (ninja)", "tipo": "ninja", "chefe": true},
	{"nome": "Chefe · Mukade (assassino)", "tipo": "assassino", "chefe": true},
	{"nome": "Chefe · Ryūga (rival)", "tipo": "rival", "chefe": true},
	{"nome": "Chefe · Yomikage (feiticeiro)", "tipo": "feiticeiro", "chefe": true},
	{"nome": "Tirar todos", "tipo": "-"},
]
const INIMIGO := preload("res://inimigos/inimigo.tscn")
const CHEFE := preload("res://inimigos/chefe.tscn")

@onready var tela: Control = $Tela

var sel := 2
var aviso := ""
var aviso_t := 0.0
var _acabou_de_abrir := false     # o botão que abriu a tela não pode valer dentro dela


func _ready() -> void:
	add_to_group("invocar")
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	tela.draw.connect(_desenhar)


func _process(dt: float) -> void:
	aviso_t = maxf(0.0, aviso_t - dt)
	if not visible:
		# não abre por cima da árvore de habilidades
		if OS.is_debug_build() and Input.is_action_just_pressed("invocar") and not get_tree().paused:
			abrir()
		return
	if _acabou_de_abrir:
		_acabou_de_abrir = false
		tela.queue_redraw()
		return
	if Input.is_action_just_pressed("ui_down") or Input.is_action_just_pressed("baixo"):
		sel = (sel + 1) % MOBS.size()
	elif Input.is_action_just_pressed("ui_up") or Input.is_action_just_pressed("cima"):
		sel = (sel - 1 + MOBS.size()) % MOBS.size()
	elif Input.is_action_just_pressed("golpe") or Input.is_action_just_pressed("ui_accept"):
		_escolher()
	elif Input.is_action_just_pressed("esquiva") or Input.is_action_just_pressed("ui_cancel") or Input.is_action_just_pressed("invocar"):
		_fechar()
	tela.queue_redraw()


## também chamado pelo menu de pausa, com o jogo já parado
func abrir() -> void:
	_acabou_de_abrir = true
	visible = true
	get_tree().paused = true
	Sons.tocar("kCloth1", 0.3, 40, 1.1)


func _fechar() -> void:
	visible = false
	# o botão que fechou a tela não pode virar esquiva, golpe ou pulo quando o jogo volta
	for i in 2:
		await get_tree().physics_frame
	get_tree().paused = false


func _escolher() -> void:
	var m: Dictionary = MOBS[sel]
	if m.tipo == "-":
		for e in get_tree().get_nodes_in_group("inimigos"):
			e.queue_free()
		var mk0 := get_tree().get_first_node_in_group("mukuro")
		if mk0 != null:
			mk0.agarrado = null
		_fechar()
		return
	var mk := get_tree().get_first_node_in_group("mukuro")
	var e: Node2D = (CHEFE if m.get("chefe", false) else INIMIGO).instantiate()
	e.tipo = m.tipo
	# nasce uns 550 px na frente do Mukuro, onde tiver chão na altura dele; senão atrás; senão mais perto
	var base: Vector2 = mk.global_position
	var pos := Vector2.INF
	for dx in [550.0, -550.0, 350.0, -350.0, 200.0]:
		var x: float = base.x + mk.lado * dx
		var c := _chao(x, base.y - 150.0)
		if c < base.y + 300.0:
			pos = Vector2(x, c)
			break
	if pos == Vector2.INF:
		pos = base
	e.position = pos
	mk.get_parent().add_child(e)
	_fechar()


func _chao(x: float, y: float) -> float:
	var q := PhysicsRayQueryParameters2D.create(Vector2(x, y), Vector2(x, y + 2000.0))
	var mk := get_tree().get_first_node_in_group("mukuro")
	q.exclude = [mk.get_rid()]
	var r := get_viewport().world_2d.direct_space_state.intersect_ray(q)
	return INF if r.is_empty() else r.position.y


func _desenhar() -> void:
	var f := ThemeDB.fallback_font
	var r := Rect2(Vector2(480, 16), Vector2(600, 120 + MOBS.size() * 34))
	tela.draw_rect(r, Color(0.03, 0.02, 0.05, 0.92))
	tela.draw_rect(r, DOURADO, false, 2.0)
	tela.draw_string(f, r.position + Vector2(30, 50), "INVOCAR INIMIGO", HORIZONTAL_ALIGNMENT_LEFT, -1, 30, DOURADO)
	for i in MOBS.size():
		var m: Dictionary = MOBS[i]
		var y := r.position.y + 96 + i * 34
		if i == sel:
			tela.draw_rect(Rect2(r.position.x + 16, y - 24, r.size.x - 32, 32), Color(1, 0.83, 0.42, 0.18))
		tela.draw_string(f, Vector2(r.position.x + 36, y), m.nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, CINZA if m.tipo == "-" else (DOURADO if m.get("chefe", false) else Color.WHITE))
	var yb := r.end.y - 20
	if aviso_t > 0.0:
		tela.draw_string(f, Vector2(r.position.x + 30, yb - 30), aviso, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("ff9b7a"))
	tela.draw_string(f, Vector2(r.position.x + 30, yb), "↑ ↓ escolher   J/%s chamar   K/%s sair" % [BOTOES.nomes().direita, BOTOES.nomes().baixo], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, CINZA)
