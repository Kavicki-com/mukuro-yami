extends CanvasLayer
## Lições de comando: na primeira vez em que um comando serve para alguma coisa, uma tira de papel no pé da tela
## mostra a tecla e o botão do controle e o que ela faz. Não para o jogo. Some quando o jogador usa o comando
## ou depois de um tempo. Cada uma aparece uma vez só (pedido do Jorge, 29/12/2026): conta como vista assim que surge
## na tela, e a lista fica num arquivo à parte, que vale também para jogo novo.

const FONTES := preload("res://sistema/fonte.gd")
const BOTOES := preload("res://sistema/botoes.gd")
const FAIXA := "res://assets/interface/hud/hud_faixa.webp"
const SUMI := Color("1d1410")
const VERMELHAO := Color("b7282e")
const PAPEL := Color("f4ead2")
const ARQUIVO := "user://licoes.cfg"
const TEMPO := 9.0
const MINIMO := 1.6            # mesmo quem já aperta a tecla consegue ler

var _papel: NinePatchRect
var _teclas: HBoxContainer
var _texto: Label
var _id := ""
var _t := 0.0
var _usou: Callable
var _vistas := ConfigFile.new()
var _descanso := 0.0
var _f: Font
var _parado := 0.0


func _ready() -> void:
	layer = 60
	_vistas.load(ARQUIVO)
	process_mode = Node.PROCESS_MODE_ALWAYS   # some quando um menu para o jogo
	_f = FONTES.tela()
	_papel = NinePatchRect.new()
	_papel.texture = load(FAIXA)
	_papel.patch_margin_left = 40
	_papel.patch_margin_right = 40
	_papel.visible = false
	add_child(_papel)
	var h := HBoxContainer.new()
	h.name = "Linha"
	h.add_theme_constant_override("separation", 14)
	_papel.add_child(h)
	_teclas = HBoxContainer.new()
	_teclas.add_theme_constant_override("separation", 6)
	h.add_child(_teclas)
	_texto = Label.new()
	_texto.add_theme_font_override("font", _f)
	_texto.add_theme_font_size_override("font_size", 24)
	_texto.add_theme_color_override("font_color", SUMI)
	h.add_child(_texto)


func sabe(id: String) -> bool:
	return Mapa.feito.has("tut/" + id) or _vistas.has_section_key("vistas", id)


func _marcar(id: String) -> void:
	Mapa.feito["tut/" + id] = true
	_vistas.set_value("vistas", id, true)
	# teste automático não escreve nos arquivos do jogador (mesma regra do salvar.gd)
	if DisplayServer.get_name() == "headless" or "--script" in OS.get_cmdline_args() or "-s" in OS.get_cmdline_args():
		return
	_vistas.save(ARQUIVO)


func mostrando() -> String:
	return _id


func _ensinar(id: String, acoes: Array, texto: String, usou: Callable) -> bool:
	if _id != "" or sabe(id):
		return false
	_id = id
	_marcar(id)
	_t = 0.0
	_usou = usou
	for c in _teclas.get_children():
		c.free()
	if not acoes.is_empty():
		for a: String in acoes:
			_por_tecla(a if a == "+" else BOTOES.so_tecla(a), a == "+", VERMELHAO, 6)
		_por_tecla("controle", true, SUMI, 0, 18)
		for a: String in acoes:
			_por_tecla(a if a == "+" else BOTOES.botao(a), a == "+", SUMI, 18)
	_texto.text = texto
	_papel.modulate.a = 0.0
	_papel.visible = true
	_arrumar.call_deferred()
	return true


## um quadradinho com o nome da tecla (vermelhão) ou do botão do controle (redondo e escuro); solto = só a palavra
func _por_tecla(txt: String, solto: bool, cor: Color, canto: int, tam := 24) -> void:
	var l := Label.new()
	l.text = txt
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	l.add_theme_font_override("font", _f)
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", SUMI if solto else PAPEL)
	if not solto:
		var s := StyleBoxFlat.new()
		s.bg_color = cor
		s.set_corner_radius_all(canto)
		s.content_margin_left = 12
		s.content_margin_right = 12
		l.add_theme_stylebox_override("normal", s)
	_teclas.add_child(l)


func _arrumar() -> void:
	var h := _papel.get_node("Linha") as HBoxContainer
	h.reset_size()
	var tela := get_viewport().get_visible_rect().size
	_papel.size = Vector2(h.size.x + 80.0, 64.0)
	_papel.position = Vector2((tela.x - _papel.size.x) / 2.0, tela.y - 150.0)
	h.position = Vector2(40.0, (64.0 - h.size.y) / 2.0 - 2.0)


func _fechar() -> void:
	_id = ""
	_descanso = maxf(_descanso, 1.2)


func _physics_process(dt: float) -> void:
	var mk = get_tree().get_first_node_in_group("mukuro")
	var pode: bool = mk != null and not mk.morto and not Mapa.trocando and not Dialogo.ocupado() and not Progresso.teste and not get_tree().paused
	if _id != "":
		_papel.visible = pode
		if mk == null:
			_id = ""
			return
		if not pode:
			return
		_t += dt
		_papel.modulate.a = minf(1.0, _papel.modulate.a + dt * 4.0)
		var usou: bool = _usou.call(mk)
		if usou and _t >= MINIMO:
			_fechar()
		elif usou:
			_usou = func(_m): return true    # já usou: falta só o tempo de ler
		elif _t >= TEMPO:
			_fechar()
		return
	if _papel.visible and not pode:
		_papel.visible = false
	if _papel.visible:
		_papel.modulate.a -= dt * 4.0
		if _papel.modulate.a <= 0.0:
			_papel.visible = false
	_descanso = maxf(0.0, _descanso - dt)
	if pode and _descanso <= 0.0:
		_escolher(mk, dt)


## a lição que serve agora, da mais urgente para a menos
func _escolher(mk, dt: float) -> void:
	if mk.especial >= 3 and not sabe("especial") and _ensinar("especial", ["fantasma"], "As três chamas acesas: chame a Hotaru. Ela ataca e as chamas se apagam.", func(m): return m.fantasma > 0.0):
		return
	if mk.vida <= mk.VIDA_MAX * 0.5 and Progresso.onigiri > 0 and _ensinar("onigiri", ["curar"], "Coma um onigiri para recuperar a vida.", func(m): return m.cura_t > 0.0):
		return
	if mk.especial >= 1 and _ensinar("chamas", [], "Combo de 3 cortes certeiros acende uma chama do especial. Cada golpe levado apaga uma.", func(_m): return false):
		return
	if mk.folego < mk.FOLEGO_MAX * 0.25 and _ensinar("folego", [], "O traço azul é o fôlego: cortar e esquivar gastam. Ele volta sozinho e a cada corte certeiro.", func(_m): return false):
		return
	var perto := 1.0e9
	var bambu := 1.0e9
	var arqueiro := false
	for e in get_tree().get_nodes_in_group("alvos"):
		var d: Vector2 = e.global_position - mk.global_position
		if absf(d.y) > 260.0:
			continue
		if "golpes" in e and "quebra" in e:
			bambu = minf(bambu, absf(d.x))
		elif e.is_in_group("inimigos"):
			perto = minf(perto, absf(d.x))
			if absf(d.x) < 900.0 and "tipo" in e and str(e.tipo).contains("arqueiro"):
				arqueiro = true
			if absf(d.x) < 260.0 and e.has_method("pode_finalizar") and e.pode_finalizar() \
					and _ensinar("finalizar", ["golpe"], "Inimigo atordoado: corte agora para finalizar.", func(m): return m.fin != null):
				return
	if bambu < 420.0 and _ensinar("bambu", ["golpe"], "Corte o bambu para abrir passagem.", func(m): return m.atk != null):
		return
	if perto < 800.0:
		if _ensinar("cortar", ["golpe"], "Cortar. Aperte de novo para o combo de 3 cortes.", func(m): return m.atk != null):
			return
		if arqueiro and _ensinar("agachar", ["baixo"], "Agache para passar por baixo das flechas e dos golpes lilases.", func(m): return m.agachado):
			return
		if _ensinar("esquiva", ["esquiva"], "Esquivar: durante o movimento nada acerta você.", func(m): return m.dash > 0.0):
			return
		if _ensinar("aparar", ["aparar"], "Aparar: aperte na hora em que o golpe chega.", func(_m): return Input.is_action_just_pressed("aparar")):
			return
		return
	if _ensinar("andar", ["esquerda", "direita"], "Andar", func(_m): return absf(Input.get_axis("esquerda", "direita")) > 0.3):
		return
	if _ensinar("pular", ["pular"], "Pular. Segure para subir mais.", func(m): return m.velocity.y < -200.0):
		return
	for k: String in Progresso.equipados:
		var a: Dictionary = Progresso.ARVORE[k]
		if _ensinar("golpe_" + k, [], "%s: %s" % [a.nome, BOTOES.frase(str(a.como))], func(_m): return false):
			return
	if not sabe("descer") and mk.em_plataforma():
		_parado += dt
		if _parado > 0.5 and _ensinar("descer", ["baixo", "+", "pular"], "Descer da plataforma.", func(_m): return Input.is_action_pressed("baixo") and Input.is_action_just_pressed("pular")):
			_parado = 0.0
	else:
		_parado = 0.0
