extends CanvasLayer
## Cena de ganhar uma habilidade de movimento (pulo duplo, garra do corvo...): o jogo para, a tela escurece,
## o nome em japonês é pincelado em vermelhão numa folha de washi e entram o nome, a descrição e o comando.
## Uso, a partir de qualquer nó da sala:
##     preload("res://interface/conquista.gd").mostrar(self, "pulo_duplo", _depois)
## ou com os dados à mão:
##     preload("res://interface/conquista.gd").mostrar(self, {"kj": "蛍跳び", "nome": "Pulo do vaga-lume",
##         "desc": "...", "como": "No ar, aperte pular de novo."}, _depois)
## A cena é filha do nó que pediu: se a sala trocar antes de abrir, ela some junto e ao_fim não é chamado.
## Espera a caixa de diálogo, a troca de sala e as outras telas acabarem antes de abrir.
## Só aceita confirmar depois que "continuar" aparece; se ninguém confirmar em LIMITE segundos, fecha sozinha.

signal terminou

const BOTOES := preload("res://sistema/botoes.gd")
const FONTES := preload("res://sistema/fonte.gd")
const PAPEL_FIG := preload("res://assets/interface/inv/papel.png")
const SELO_FIG := preload("res://assets/interface/inv/selo.png")

## as cinco habilidades de movimento (Progresso.poderes). kj e desc: docs/mapa/mecanicas_poderes.csv;
## nome e como: os recados das salas das lutas (ch6, os9, ko8, on8, iw7)
const HABILIDADES := {
	"pulo_duplo": {"kj": "蛍跳び", "nome": "Pulo do vaga-lume",
		"desc": "Um segundo pulo no ar, com um clarão de vaga-lumes sob os pés. Alcança plataformas altas e corrige quedas.",
		"como": "No ar, aperte pular de novo ({pular})."},
	"ar": {"kj": "空蝉", "nome": "Esquiva no ar",
		"desc": "Rolamento no ar que deixa uma casca espectral para trás. Atravessa buracos largos sem pousar.",
		"como": "No meio do pulo, aperte esquiva ({esquiva}). Vale uma vez por pulo."},
	"parede": {"kj": "鴉爪", "nome": "Garra do corvo",
		"desc": "Agarra paredes de bambu e de pedra e pula de uma para outra, subindo poços estreitos.",
		"como": "No ar, segure para o lado da parede e pule ({pular}) para subir."},
	"veu": {"kj": "帳斬り", "nome": "Corte do véu",
		"desc": "Corte carregado de luz de vaga-lume que rasga as barreiras de maldição roxa. A barreira cortada não volta.",
		"como": "Segure o ataque ({golpe}), segure ↑ e solte."},
	"garca": {"kj": "鷺歩き", "nome": "Passo da garça",
		"desc": "Corre sobre a água enquanto houver fôlego, deixando círculos de luz a cada passo. Sem fôlego, afunda.",
		"como": "Corra sobre a água. Gasta fôlego."},
}

const PAPEL_CLARO := Color("f4ead2")
const SUMI := Color("1d1410")
const SUMI_FRACO := Color(0.11, 0.08, 0.06, 0.6)
const VERMELHAO := Color("b7282e")
const CREME := Color("efe2c4")
const LUZ := Color("d8ff8a")           # vaga-lumes

const FOLHA := Rect2(208, 62, 1120, 705)   # a folha de washi, na tela de 1536x864
const COLUNA_X := 420.0          # meio da coluna do kanji
const TEXTO_X := 628.0           # margem esquerda dos textos
const TEXTO_L := 620.0           # largura dos textos
const T_KANJI := 0.4             # o kanji começa a ser pincelado
const KANJI_DUR := 0.34          # tempo de cada letra
const KANJI_PASSO := 0.26        # espera entre uma letra e a seguinte
const ESPERA := 1.2              # com tudo na tela, o "continuar" só aparece depois disto
const LIMITE := 12.0             # sem ninguém confirmar, fecha sozinha
const SAIDA := 0.4

var aberta := false
var _dados := {}
var _ao_fim := Callable()
var _t := 0.0
var _saindo := -1.0              # tempo de saída; < 0 enquanto não está saindo
var _fechou := false
var _f: Font
var _tela: Control
var _letras: Array[Control] = []
var _tam := 160                  # corpo do kanji
var _topo := 0.0                 # alto da coluna do kanji
var _t_nome := 0.0               # quando entra cada parte
var _t_desc := 0.0
var _t_como := 0.0
var _t_pode := 0.0
var _tocou := {}
var _lumes: Array = []


## Mostra a cena. dono: nó da sala que pede (a cena vira filha dele). dados: id de HABILIDADES ("pulo_duplo")
## ou dicionário {"kj", "nome", "desc", "como"}; "titulo" troca o "Nova habilidade" do alto.
## ao_fim: chamado sem argumentos quando a cena some e o jogo já voltou. Devolve o nó da cena.
static func mostrar(dono: Node, dados: Variant, ao_fim := Callable()) -> CanvasLayer:
	var d: Dictionary = HABILIDADES.get(dados, {}) if dados is String else dados
	var c: CanvasLayer = load("res://interface/conquista.gd").new()
	c._dados = d
	c._ao_fim = ao_fim
	dono.add_child(c)
	return c


func _ready() -> void:
	layer = 55      # acima da HUD, das outras telas de papel e do clarão do Impacto (50); abaixo do diálogo (60)
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_f = FONTES.tela()
	_tela = Control.new()
	_tela.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_tela)
	_tela.draw.connect(_desenhar)
	# o kanji: cada letra numa janela que se abre de cima para baixo, como a pincelada descendo
	var kj: String = _dados.get("kj", "")
	var n := maxi(1, kj.length())
	_tam = clampi(int(540.0 / (n * 1.08)), 96, 230)
	_topo = FOLHA.position.y + (FOLHA.size.y - n * _tam * 1.08) / 2.0
	for i in kj.length():
		var l := Control.new()
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.clip_contents = true
		l.position = Vector2(COLUNA_X - _tam * 0.7, _topo + i * _tam * 1.08)
		l.size = Vector2(_tam * 1.4, 0.0)
		_tela.add_child(l)
		l.draw.connect(_desenhar_letra.bind(l, kj[i]))
		_letras.append(l)
	_t_nome = T_KANJI + maxi(0, kj.length() - 1) * KANJI_PASSO + KANJI_DUR + 0.1
	_t_desc = _t_nome + 0.3
	_t_como = _t_desc + 0.3
	_t_pode = _t_como + 0.25 + ESPERA
	var sorte := RandomNumberGenerator.new()
	sorte.seed = 7
	for i in 34:
		_lumes.append({"x": sorte.randf_range(40.0, 1496.0), "y": sorte.randf_range(0.0, 1.0), "v": sorte.randf_range(38.0, 96.0),
			"f": sorte.randf_range(0.0, TAU), "r": sorte.randf_range(1.6, 3.4), "b": sorte.randf_range(18.0, 60.0)})


## a vez da cena: nada de diálogo aberto ou na fila, sala trocando, outra tela com o jogo parado ou Mukuro caído
func _pode_abrir() -> bool:
	var arvore := get_tree()
	if arvore.paused or Dialogo.ocupado() or Mapa.trocando or Mapa.chegou_t > 0.0 or Impacto.pausa > 0.0:
		return false
	var mk := arvore.get_first_node_in_group("mukuro")
	return mk == null or not (mk.morto or mk.fin != null or mk.agarrado != null)


func _process(delta: float) -> void:
	if _fechou:
		return
	if not aberta:
		if _pode_abrir():
			_abrir()
		return
	_t += delta
	for i in _letras.size():
		var k := clampf((_t - T_KANJI - i * KANJI_PASSO) / KANJI_DUR, 0.0, 1.0)
		_letras[i].size.y = _tam * 1.2 * (1.0 - pow(1.0 - k, 2.0))
		if k > 0.0:
			_som("letra%d" % i, "swSoft", 0.45, 0.8 - i * 0.06)
	if _t >= 0.05:
		_som("fundo", "impDeep", 0.8, 0.75)
	if _t >= _t_nome:
		_som("sino", "iBell1", 0.6, 1.0)
	if _saindo >= 0.0:
		_saindo += delta
		_tela.modulate.a = clampf(1.0 - _saindo / SAIDA, 0.0, 1.0)
		if _saindo >= SAIDA:
			_fechar()
	elif _t >= _t_pode + LIMITE:
		_sair()
	_tela.queue_redraw()


func _som(chave: String, nome: String, volume: float, afinacao: float) -> void:
	if not _tocou.has(chave):
		_tocou[chave] = true
		Sons.tocar(nome, volume, 0.0, afinacao)


func _abrir() -> void:
	aberta = true
	visible = true
	_t = 0.0
	get_tree().paused = true


func _input(e: InputEvent) -> void:
	if not aberta or _fechou:
		return
	# enquanto a cena está na tela nenhum botão chega ao jogo nem às outras telas
	if e is InputEventKey or e is InputEventJoypadButton:
		get_viewport().set_input_as_handled()
	if _saindo < 0.0 and _t >= _t_pode and Dialogo.confirmou(e):
		_sair()


func _sair() -> void:
	if _saindo < 0.0:
		_saindo = 0.0
		Sons.tocar("kCloth3", 0.3, 0.0, 1.0)


func _fechar() -> void:
	_fechou = true
	visible = false
	# o botão que confirmou não pode virar golpe ou pulo quando o jogo volta (como em interface/dialogo.gd)
	var quadro := Engine.get_process_frames()
	for i in 2:
		await get_tree().physics_frame
	while Engine.get_process_frames() == quadro:
		await get_tree().process_frame
	get_tree().paused = false
	aberta = false
	terminou.emit()
	if _ao_fim.is_valid():
		_ao_fim.call()
	queue_free()


## a sala trocou com a cena aberta (não deveria: o jogo está parado): o jogo não pode ficar preso na pausa
func _exit_tree() -> void:
	if aberta and not _fechou:
		get_tree().paused = false


# ---------- desenho ----------

## 0 antes de t0, 1 depois de t0 + dur
func _entra(t0: float, dur := 0.35) -> float:
	return smoothstep(0.0, 1.0, clampf((_t - t0) / dur, 0.0, 1.0))


func _desenhar_letra(l: Control, letra: String) -> void:
	var w := _f.get_string_size(letra, HORIZONTAL_ALIGNMENT_LEFT, -1, _tam).x
	var p := Vector2((l.size.x - w) / 2.0, _tam * 0.9)
	# a tinta ainda molhada: uma sombra mais escura por baixo, um pouco fora do lugar
	l.draw_string(_f, p + Vector2(3, 4), letra, HORIZONTAL_ALIGNMENT_LEFT, -1, _tam, Color(0.36, 0.06, 0.07, 0.35))
	l.draw_string(_f, p, letra, HORIZONTAL_ALIGNMENT_LEFT, -1, _tam, VERMELHAO)


## traço de pincel de a até b: grosso no começo, afina e falha no fim (o mesmo do inventário)
func _pincel(a: Vector2, b: Vector2, larg: float, cor: Color) -> void:
	var v := b - a
	if v.length() < 2.0:
		return
	var n := v.orthogonal().normalized()
	var cima := PackedVector2Array()
	var baixo := PackedVector2Array()
	var passos := 14
	for i in passos + 1:
		var t := float(i) / passos
		var g := larg * 0.5 * (0.55 + 0.45 * sin(minf(t * 5.0, 1.0) * PI * 0.5)) * (1.0 - pow(t, 4.0) * 0.8)
		var treme := sin(i * 12.9898 + larg) * larg * 0.06
		cima.append(a + v * t + n * (g + treme))
		baixo.append(a + v * t - n * (g * 0.85 - treme))
	baixo.reverse()
	cima.append_array(baixo)
	_tela.draw_colored_polygon(cima, cor)
	var u := v.normalized()
	for i in 3:
		var d := n * (i - 1) * larg * 0.22
		_tela.draw_line(b - u * larg * 1.2 + d, b + u * larg * (0.5 + 0.35 * i) + d, Color(cor, cor.a * 0.6), maxf(1.0, larg * 0.09), true)


## maior corpo de letra, até tam, em que s cabe em larg numa linha
func _corpo(s: String, tam: int, larg: float) -> int:
	while tam > 20 and _f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x > larg:
		tam -= 2
	return tam


func _desenhar() -> void:
	var tela := _tela.get_viewport_rect().size
	_tela.draw_rect(Rect2(Vector2.ZERO, tela), Color(0.02, 0.016, 0.04, 0.9 * _entra(0.0, 0.3)))
	# a folha desce um pouco ao aparecer
	var a := _entra(0.1, 0.3)
	var folha := Rect2(FOLHA.position + Vector2(0, -26.0 * (1.0 - a)), FOLHA.size)
	_tela.draw_texture_rect(PAPEL_FIG, Rect2(folha.position + Vector2(6, 10), folha.size), false, Color(0, 0, 0, 0.5 * a))
	_tela.draw_texture_rect(PAPEL_FIG, folha, false, Color(1, 1, 1, a))
	# traço de sumi em pé, entre o kanji e os textos: cresce junto com as letras
	var k := _entra(T_KANJI, _t_nome - T_KANJI)
	if k > 0.0:
		_pincel(Vector2(568, 150), Vector2(568, 150 + 530.0 * k), 8.0, SUMI)
	var y0 := FOLHA.position.y
	# nome
	a = _entra(_t_nome)
	if a > 0.0:
		var desliza := Vector2(18.0 * (1.0 - a), 0)
		_tela.draw_string(_f, Vector2(TEXTO_X, y0 + 132) + desliza, _dados.get("titulo", "Nova habilidade"), HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color(VERMELHAO, a))
		var nome: String = _dados.get("nome", "")
		var corpo := _corpo(nome, 62, TEXTO_L - 70.0)
		_tela.draw_string(_f, Vector2(TEXTO_X, y0 + 208) + desliza, nome, HORIZONTAL_ALIGNMENT_LEFT, -1, corpo, Color(SUMI, a))
		_pincel(Vector2(TEXTO_X - 4, y0 + 236), Vector2(TEXTO_X - 4 + 540.0 * a, y0 + 236), 9.0, SUMI)
		_tela.draw_texture_rect(SELO_FIG, Rect2(1200, y0 + 78, 62, 62), false, Color(1, 1, 1, a))
	# descrição
	a = _entra(_t_desc)
	if a > 0.0:
		_tela.draw_multiline_string(_f, Vector2(TEXTO_X, y0 + 300 + 10.0 * (1.0 - a)), _dados.get("desc", ""), HORIZONTAL_ALIGNMENT_LEFT, TEXTO_L, 28, 5, Color(SUMI, a))
	# comando
	a = _entra(_t_como)
	if a > 0.0:
		var y := y0 + 520 + 10.0 * (1.0 - a)
		_tela.draw_string(_f, Vector2(TEXTO_X, y), "Como usar", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(SUMI_FRACO, SUMI_FRACO.a * a))
		_tela.draw_multiline_string(_f, Vector2(TEXTO_X, y + 44), _como(), HORIZONTAL_ALIGNMENT_LEFT, TEXTO_L, 32, 3, Color(VERMELHAO, a))
	# vaga-lumes subindo, por cima de tudo
	var forca := _entra(0.2, 0.8)
	for l in _lumes:
		var y := tela.y + 40.0 - fposmod(l.y * (tela.y + 80.0) + _t * l.v, tela.y + 80.0)
		var p := Vector2(l.x + sin(_t * 0.9 + l.f) * l.b, y)
		var pisca: float = (0.55 + 0.45 * sin(_t * 2.6 + l.f * 3.0)) * forca
		_tela.draw_circle(p, l.r * 5.0, Color(LUZ, 0.07 * pisca))
		_tela.draw_circle(p, l.r * 2.4, Color(LUZ, 0.2 * pisca))
		_tela.draw_circle(p, l.r, Color(LUZ.lightened(0.4), 0.95 * pisca))
	# continuar
	a = _entra(_t_pode, 0.3)
	if a > 0.0 and _saindo < 0.0:
		var pulso := 0.75 + 0.25 * sin((_t - _t_pode) * 3.2)
		var botao := "Enter, J ou %s (controle)" % BOTOES.nomes().direita
		_tela.draw_string(_f, Vector2(0, FOLHA.end.y + 52), "%s: continuar" % botao, HORIZONTAL_ALIGNMENT_CENTER, tela.x, 26, Color(CREME, a * pulso))


## o comando, com a tecla e o botão do controle no lugar de {pular}, {esquiva} e {golpe}
func _como() -> String:
	var t: String = _dados.get("como", "")
	for a in ["pular", "esquiva", "golpe"]:
		t = t.replace("{%s}" % a, BOTOES.tecla(a))
	return t
