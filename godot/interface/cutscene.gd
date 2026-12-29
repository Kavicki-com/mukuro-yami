extends CanvasLayer
## Cutscene em tela cheia (abertura, finais e as conversas promovidas a cutscene). Quem cria é o Dialogo,
## que pausa o jogo antes e solta depois. Toca os planos de interface/cutscenes_dados.gd em sequência.
## Cada plano é um clipe curto e separado em res://assets/cutscenes/: vídeo .ogv (o Godot só toca Ogg Theora),
## ou imagem parada (.webp/.png/.jpg) com um avanço lento de câmera, ou, se o arquivo ainda não existe,
## fundo preto com as legendas. O próximo clipe é carregado enquanto o atual toca, para emendar sem tela preta.
## Se existir o arquivo único já editado (<cutscene>.ogv), ele tem prioridade: toca inteiro e as legendas
## entram pelo tempo de cada fala ("em", em segundos desde o começo; sem "em", pela soma das durações).
## Confirmar passa a fala, como na caixa de diálogo (no controle, também o botão da direita, A da Nintendo).
## Segurar esquiva (K no teclado, R no controle) ou Esc por 1 segundo pula a cutscene inteira. O botão da
## direita também é esquiva, mas aqui ele só confirma: não conta para pular.

signal acabou(completa: bool)

const FONTES := preload("res://sistema/fonte.gd")   # a letra do inventário
const PASTA := "res://assets/cutscenes/"
const VIDEO := [".ogv"]
const IMAGEM := [".webp", ".png", ".jpg"]
const ENTRA := 0.5          # escurece ao entrar
const SAI := 0.5            # e ao sair
const VOLTA := 0.6          # o preto se desfaz sobre o jogo
const PULAR := 1.0          # segundos segurando para pular
const LETRA := 0.022        # como na caixa de diálogo
const ZOOM := 0.06          # a imagem parada cresce 6% ao longo do plano
const SEM_FALA := 4.0       # plano sem mídia e sem fala: no máximo este tempo no preto
const COR_TEXTO := Color("f1e9d8")
const COR_NARRA := Color("e6dcc6")

var pasta := PASTA
var id := ""
var pulou := false
var _planos: Array = []
var _fase := ""             # entra, toca, sai, fim
var _ft := 0.0
var _unico: VideoStreamPlayer
var _unico_t := 0.0
var _unico_fim := false
var _legendas: Array = []
var _i := -1
var _pt := 0.0
var _midia: Control
var _midia_fim := false
var _prox: Control
var _prox_i := -1
var _falas: Array = []
var _fi := 0
var _fala_em := 0.0
var _mostrando := false
var _letras := 0.0
var _passou_t := 0.0
var _pula := 0.0
var _aviso_t := 4.0
var _t := 0.0
var _preto: ColorRect
var _tudo: Control
var _tela: Control
var _sombra: TextureRect
var _nome: Label
var _texto: Label
var _centro: Label
var _direcao: Label
var _seta: Control
var _aviso: Label
var _barra: ColorRect


func _ready() -> void:
	layer = 75      # acima do Fim (70), abaixo da pausa (85) e do escurecimento do Mapa (90)
	process_mode = Node.PROCESS_MODE_ALWAYS
	_preto = ColorRect.new()
	_preto.color = Color(0, 0, 0, 0)
	_preto.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_preto)
	_tudo = Control.new()
	_tudo.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tudo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tudo.visible = false
	add_child(_tudo)
	_tela = Control.new()
	_tela.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tela.clip_contents = true
	_tudo.add_child(_tela)
	# faixa escura embaixo, para a legenda se ler em cima de qualquer imagem
	var g := Gradient.new()
	g.set_color(0, Color(0, 0, 0, 0))
	g.set_color(1, Color(0, 0, 0, 0.82))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(0, 1)
	gt.width = 8
	gt.height = 64
	_sombra = TextureRect.new()
	_sombra.texture = gt
	_sombra.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_sombra.stretch_mode = TextureRect.STRETCH_SCALE
	_sombra.position = Vector2(0, 584)      # tela de 1536 x 864
	_sombra.size = Vector2(1536, 280)
	_sombra.visible = false
	_tudo.add_child(_sombra)
	_nome = _letreiro(Vector2(168, 690), Vector2(1200, 32), 20)
	_texto = _letreiro(Vector2(168, 722), Vector2(1200, 110), 23)
	_texto.add_theme_color_override("font_color", COR_TEXTO)
	_centro = _letreiro(Vector2(168, 282), Vector2(1200, 300), 27)
	_centro.add_theme_color_override("font_color", COR_NARRA)
	_centro.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# só enquanto o clipe do plano não existe: a direção do roteiro, apagada, para dar para acompanhar
	_direcao = _letreiro(Vector2(168, 120), Vector2(1200, 200), 19)
	_direcao.add_theme_color_override("font_color", Color("77708a"))
	_direcao.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_seta = Control.new()
	_seta.position = Vector2(757, 838)
	_seta.visible = false
	_seta.draw.connect(func(): _seta.draw_colored_polygon(PackedVector2Array([Vector2(0, 0), Vector2(22, 0), Vector2(11, 13)]), Color("ffd36b")))
	_tudo.add_child(_seta)
	_aviso = Label.new()
	_aviso.text = "Segure K (R no controle) para pular"
	_aviso.position = Vector2(1056, 24)
	_aviso.size = Vector2(456, 26)
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_aviso.add_theme_font_size_override("font_size", 18)
	_aviso.add_theme_color_override("font_color", Color(0.85, 0.83, 0.9))
	_aviso.add_theme_color_override("font_outline_color", Color.BLACK)
	_aviso.add_theme_constant_override("outline_size", 5)
	_tudo.add_child(_aviso)
	_barra = ColorRect.new()
	_barra.color = Color("ffd36b")
	_barra.position = Vector2(1312, 54)
	_barra.size = Vector2(0, 4)
	_tudo.add_child(_barra)


func _letreiro(pos: Vector2, tam: Vector2, letra: int) -> Label:
	var l := Label.new()
	l.position = pos
	l.size = tam
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	l.add_theme_font_override("font", FONTES.tela())
	l.add_theme_font_size_override("font_size", letra)
	l.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.03))
	l.add_theme_constant_override("outline_size", 8)
	l.add_theme_constant_override("line_spacing", 6)
	_tudo.add_child(l)
	return l


## planos: os de cutscenes_dados.gd, com as falas já escolhidas e a cor de cada nome ("cor")
func tocar(nome: String, planos: Array) -> void:
	id = nome
	_planos = planos
	_fase = "entra"
	_ft = 0.0


## o Dialogo chama depois de soltar o jogo: o preto se desfaz e a cutscene se apaga
func sumir() -> void:
	_tudo.visible = false
	var tw := create_tween()
	tw.tween_interval(0.25)     # quem troca de sala ao terminar já escureceu a tela por conta própria
	tw.tween_property(_preto, "color:a", 0.0, VOLTA)
	tw.tween_callback(queue_free)


# ---------- arquivos ----------

func _acha(nome: String, pontos: Array) -> String:
	if nome == "":
		return ""
	for p in pontos:
		var c: String = pasta + nome + p
		if ResourceLoader.exists(c) or FileAccess.file_exists(c):
			return c
	return ""


func _video(caminho: String) -> VideoStreamPlayer:
	var v := VideoStreamPlayer.new()
	v.bus = &"Efeitos"
	if ResourceLoader.exists(caminho):
		v.stream = load(caminho)
	else:
		var s := VideoStreamTheora.new()
		s.file = caminho
		v.stream = s
	v.expand = true
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.visible = false
	return v


func _imagem(caminho: String) -> TextureRect:
	var tex: Texture2D = null
	if ResourceLoader.exists(caminho):
		tex = load(caminho) as Texture2D
	else:
		var img := Image.load_from_file(ProjectSettings.globalize_path(caminho))
		if img != null:
			tex = ImageTexture.create_from_image(img)
	if tex == null:
		return null
	var r := TextureRect.new()
	r.texture = tex
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.visible = false
	return r


## vídeo, imagem ou nada (plano no preto)
func _criar_midia(plano: Dictionary) -> Control:
	var arq: String = plano.get("arquivo", "")
	var c := _acha(arq, VIDEO)
	if c != "":
		return _video(c)
	c = _acha(arq, IMAGEM)
	if c != "":
		return _imagem(c)
	return null


# ---------- andamento ----------

func _process(delta: float) -> void:
	_t += delta
	match _fase:
		"entra":
			_ft += delta
			_preto.color.a = minf(1.0, _ft / ENTRA)
			if _ft >= ENTRA:
				_comecar()
		"toca":
			_pular(delta)
			if _fase != "toca":
				return
			if _unico != null:
				_viver_unico(delta)
			else:
				_viver_plano(delta)
		"sai":
			_ft += delta
			var a := maxf(0.0, 1.0 - _ft / SAI)
			_tudo.modulate.a = a
			for v in [_unico, _midia]:
				if v is VideoStreamPlayer:
					v.volume_db = linear_to_db(maxf(a, 0.001))
			if _ft >= SAI:
				_fase = "fim"
				_tudo.visible = false
				for v in [_unico, _midia, _prox]:
					if v != null:
						v.queue_free()
				acabou.emit(true)


func _comecar() -> void:
	_fase = "toca"
	_tudo.visible = true
	var c := _acha(id, VIDEO)
	if c != "":
		# arquivo único já editado: as legendas entram pelo tempo
		_unico = _video(c)
		_unico.visible = true
		_unico.finished.connect(func(): _unico_fim = true)
		_tela.add_child(_unico)
		_unico.play()
		_legendas = _legendas_por_tempo()
		return
	_plano(0)


func _sair() -> void:
	if _fase == "sai" or _fase == "fim":
		return
	_fase = "sai"
	_ft = 0.0


func _pular(delta: float) -> void:
	var segura := Input.is_action_pressed("esquiva") or Input.is_action_pressed("ui_cancel")
	# o botão da direita do controle é esquiva e ui_cancel, mas na cutscene ele passa a fala (Dialogo.confirmou)
	for j in 16:    # o Godot aceita até 16 controles
		if Input.is_joy_button_pressed(j, JOY_BUTTON_B):
			segura = false
	_pula = _pula + delta if segura else 0.0
	_aviso_t = 1.5 if segura else maxf(0.0, _aviso_t - delta)
	_aviso.modulate.a = clampf(_aviso_t / 0.6, 0.0, 1.0) * (1.0 if segura else 0.55)
	_barra.size.x = 200.0 * minf(1.0, _pula / PULAR)
	if _pula >= PULAR:
		pulou = true
		_sair()


# ---------- planos soltos ----------

func _plano(i: int) -> void:
	if i >= _planos.size():
		_sair()
		return
	_i = i
	_pt = 0.0
	_midia_fim = false
	var p: Dictionary = _planos[i]
	var nova: Control = _prox if _prox_i == i else _criar_midia(p)
	if _prox_i == i and nova != null:
		_tela.move_child(nova, -1)
	elif nova != null:
		_tela.add_child(nova)
	_prox = null
	_prox_i = -1
	var velha := _midia
	_midia = nova
	if nova != null:
		nova.visible = true
		if nova is VideoStreamPlayer:
			nova.finished.connect(func(): if _midia == nova: _midia_fim = true)
			nova.play()
		else:
			nova.pivot_offset = Vector2(768, 432)
	if velha != null:
		# a anterior fica por baixo até o primeiro quadro da nova aparecer
		var tw := velha.create_tween()
		tw.tween_interval(0.0 if nova == null else 0.15)
		tw.tween_callback(velha.queue_free)
	_direcao.text = "" if nova != null else str(p.get("direcao", ""))
	_som(str(p.get("som", "")))
	_falas = p.get("falas", [])
	_fi = 0
	_esconder_fala()
	_fala_em = _falas[0].get("t", 0.5) if not _falas.is_empty() else 0.0
	# o próximo clipe já fica aberto, escondido atrás
	if i + 1 < _planos.size():
		_prox = _criar_midia(_planos[i + 1])
		_prox_i = i + 1
		if _prox != null:
			_tela.add_child(_prox)
			_tela.move_child(_prox, 0)


func _som(caminho: String) -> void:
	if caminho == "" or not ResourceLoader.exists(caminho):
		return
	var s := AudioStreamPlayer.new()
	s.stream = load(caminho)
	s.bus = &"Musica"
	s.finished.connect(s.queue_free)
	_tudo.add_child(s)
	s.play()


func _viver_plano(delta: float) -> void:
	_pt += delta
	var p: Dictionary = _planos[_i]
	var dur: float = p.get("dur", 6.0)
	if _midia is TextureRect:
		_midia.scale = Vector2.ONE * (1.0 + ZOOM * minf(1.0, _pt / dur))
	elif _midia is VideoStreamPlayer and not _midia_fim and _fi < _falas.size():
		# ainda há fala para ler: segura no último quadro em vez de deixar o clipe acabar
		var tam: float = _midia.get_stream_length()
		if _midia.stream_position >= (tam if tam > 0.0 else dur) - 0.12:
			_midia.paused = true
	if _fi < _falas.size():
		if not _mostrando:
			if _pt >= _fala_em:
				_mostrar_fala(_falas[_fi])
			return
		var l := _centro if _centro.visible else _texto
		var total := l.get_total_character_count()
		if _letras < total:
			_letras = minf(total, _letras + delta / LETRA)
			l.visible_characters = int(_letras)
		_seta.visible = _letras >= total and fmod(_t, 0.9) < 0.6
		return
	# as falas do plano acabaram: o clipe vai até o fim; no preto, segue logo
	if _midia is VideoStreamPlayer:
		if _midia_fim:
			_plano(_i + 1)
	elif _midia != null:
		if _pt >= dur:
			_plano(_i + 1)
	elif _falas.is_empty():
		if _pt >= minf(dur, SEM_FALA):
			_plano(_i + 1)
	elif _pt >= _passou_t + 0.3:
		_plano(_i + 1)


func _mostrar_fala(f: Dictionary) -> void:
	_mostrando = true
	var narra: bool = f.quem == ""
	_centro.visible = narra
	_nome.visible = not narra
	_texto.visible = not narra
	_sombra.visible = not narra and _midia != null
	_nome.text = f.quem
	_nome.add_theme_color_override("font_color", f.get("cor", Color("ffd36b")))
	var l := _centro if narra else _texto
	l.text = f.texto
	l.visible_characters = 0
	_letras = 0.0
	# a seta fica logo abaixo do texto no meio da tela, ou no pé da legenda
	_seta.position.y = 600.0 if narra else 838.0


func _esconder_fala() -> void:
	_mostrando = false
	_nome.visible = false
	_texto.visible = false
	_centro.visible = false
	_sombra.visible = false
	_seta.visible = false


func _input(e: InputEvent) -> void:
	if _fase != "toca":
		return
	if (e is InputEventKey or e is InputEventJoypadButton) and e.is_pressed():
		_aviso_t = maxf(_aviso_t, 2.5)
	if not Dialogo.confirmou(e):
		return
	get_viewport().set_input_as_handled()
	if _unico != null:
		return      # no arquivo único as legendas andam pelo tempo
	if _fi < _falas.size():
		if not _mostrando:
			return
		var l := _centro if _centro.visible else _texto
		if _letras < l.get_total_character_count():
			_letras = l.get_total_character_count()
			l.visible_characters = -1
			return
		Sons.cena("ui_fala")
		_esconder_fala()
		_fi += 1
		_passou_t = _pt
		if _fi < _falas.size():
			_fala_em = maxf(_pt + 0.25, _falas[_fi].get("t", 0.0))
		elif _midia is VideoStreamPlayer:
			_midia.paused = false
	elif _midia == null and _pt > 0.4:
		_plano(_i + 1)      # plano sem clipe e sem fala: confirmar segue


# ---------- arquivo único ----------

## cada fala com a hora de entrar e de sair, contadas desde o começo do arquivo editado
func _legendas_por_tempo() -> Array:
	var r := []
	var base := 0.0
	for p in _planos:
		var dur: float = p.get("dur", 6.0)
		var fs: Array = p.get("falas", [])
		for j in fs.size():
			var f: Dictionary = fs[j].duplicate()
			var t: float = f.get("t", 0.6 + j * (dur - 0.6) / fs.size())
			f["em"] = f.get("em", base + t)
			f["ate"] = f.em + maxf(2.5, 1.2 + str(f.texto).length() * 0.07)
			r.append(f)
		base += dur
	for j in r.size() - 1:
		r[j].ate = minf(r[j].ate, r[j + 1].em)
	return r


func _viver_unico(delta: float) -> void:
	_unico_t += delta
	var t := _unico.stream_position if _unico.stream_position > 0.0 else _unico_t
	var atual := -1
	for j in _legendas.size():
		if t >= _legendas[j].em and t < _legendas[j].ate:
			atual = j
	if atual != _fi or (atual == -1 and _mostrando):
		_fi = atual
		_esconder_fala()
		if atual >= 0:
			_mostrar_fala(_legendas[atual])
			var l := _centro if _centro.visible else _texto
			l.visible_characters = -1
	if _unico_fim:
		_sair()
