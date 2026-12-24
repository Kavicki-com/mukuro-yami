extends CanvasLayer
## Menu de teste: escolher a área e a sala (F4, ou pela pausa). O Mapa cria este menu; o jogo pausa enquanto ele está aberto.
## Setas ou mouse escolhem, Enter ou clique vai, Esc ou F4 fecha.
## Sala nova: pôr o id em Mapa.SALAS e o nome aqui em NOMES.

const REGIOES := [
	["Estrada de Kyoto", "ky"], ["Bambuzal", "bb"], ["Vila dos arrozais", "vi"], ["Casa de chá", "ch"],
	["Ponte da névoa", "po"], ["Osaka", "os"], ["Himeji", "ko"], ["Onomichi", "on"],
	["Iwakuni", "iw"], ["Miyajima", "mi"], ["Fukuoka", "fu"],
]
const NOMES := {
	"ky1": "Torii da estrada", "ky2": "Estrada de pinheiros", "ky3": "Cemitério de raízes", "ky4": "Ponte do riacho",
	"ky5": "Portão de Kyoto", "ky6": "Trilha das lápides", "ky7": "Santuário esquecido", "ky8": "Gruta do riacho", "ky9": "Rua das casas", "ky10": "Clareira dos condenados",
	"bb1": "Entrada do bambuzal", "bb2": "Clareira da raposa", "bb3": "Poço de bambu", "bb4": "Riacho escondido",
	"bb5": "Saída do bambuzal", "bb6": "Trilha das copas", "bb7": "Santuário da raposa", "bb9": "Passo dos bambus", "bb8": "Copas altas",
	"vi1": "Arrozal alagado", "vi2": "Praça dos aldeões", "vi3": "Celeiro", "vi4": "Roda d'água",
	"vi5": "Saída para a casa de chá", "vi6": "Telhados da vila", "vi7": "Casa de fazenda", "vi8": "Dojo", "vi9": "Várzea do arroz", "vi10": "Depósito de arroz",
	"ch1": "Jardim da casa de chá", "ch2": "Salão de chá", "ch3": "Cozinha", "ch4": "Adega de chá",
	"ch5": "Escada de serviço", "ch6": "Salão dos guardas", "ch7": "Fundos da casa", "ch9": "Telhado da casa de chá", "ch8": "Porão das lanternas", "ch10": "Pátio do Buda",
	"po1": "Cabeceira da ponte", "po2": "Tabuleiro quebrado", "po3": "Torre do meio", "po4": "Névoa densa",
	"po5": "Estrada para Osaka", "po6": "Píer dos barcos", "po7": "Torre de vigia", "po9": "Vau dos juncos", "po8": "Andaimes da ponte",
	"os1": "Portão do porto", "os2": "Mercado do porto", "os3": "Beco dos barris", "os4": "Poço do cais",
	"os5": "Margem do canal", "os6": "Docas", "os7": "Telhados dos armazéns", "os8": "Barco de carga",
	"os9": "Arena do porto", "os10": "Armazém de arroz", "os11": "Rua dos armazéns", "os12": "Santuário do cais",
	"ko1": "Colina de bambu", "ko2": "Vila do castelo", "ko3": "Fosso seco", "ko4": "Muralha externa",
	"ko5": "Telhados do castelo", "ko6": "Pátio do castelo", "ko7": "Torre do castelo", "ko8": "Terraço do castelo",
	"ko9": "Jardim de pedras", "ko10": "Poço da colina", "ko11": "Caminho das muralhas", "ko12": "Altar do terraço",
	"on1": "Ladeira dos templos", "on2": "Praça do templo", "on3": "Beco estreito", "on4": "Escadaria dos gatos",
	"on5": "Mercado da ladeira", "on6": "Becos de baixo", "on7": "Cemitério da encosta", "on8": "Beco do assassino",
	"on9": "Casas geminadas", "on10": "Capela selada", "on12": "Escadas do mercado", "on11": "Telhados da ladeira", "on13": "Jardim do templo",
	"iw1": "Margem do rio", "iw2": "Posto da ponte", "iw3": "Pontes Kintai", "iw4": "Pedras do rio",
	"iw5": "Torre da margem", "iw6": "Acampamento", "iw7": "Duelo sobre a ponte", "iw8": "Torre alagada",
	"iw9": "Píer selado", "iw10": "Trilha do mirante", "iw11": "Altar da ponte",
	"mi1": "Praia de Miyajima", "mi2": "Pátio do santuário", "mi3": "Corredores sobre palafitas", "mi4": "Poço da maré",
	"mi5": "Torii no mar", "mi6": "Barco para Fukuoka", "mi7": "Bosque sagrado", "mi8": "Passarela de madeira", "mi10": "Praia dos lampiões", "mi9": "Altar do bosque",
	"fu1": "Portão amaldiçoado", "fu2": "Pátio morto", "fu3": "Fosso de névoa", "fu4": "Celas", "fu5": "Cela do ferreiro",
	"fu6": "Muralha roxa", "fu7": "Salão dos orbes", "fu8": "Trono do feiticeiro", "fu9": "Passagem dos guardas", "fu10": "Jardim morto", "fu12": "Adarve do castelo", "fu11": "Sótão dos guardas",
}
const VERDE := Color(0.75, 1.0, 0.5)

var mapa: Node
var _regioes: VBoxContainer
var _salas: GridContainer
var _titulo: Label
var _poderes := {}            # poder: CheckButton
var _tecnicas: CheckButton


func _ready() -> void:
	layer = 80
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	var fundo := ColorRect.new()
	fundo.color = Color(0.02, 0.03, 0.05, 0.88)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)
	var margem := MarginContainer.new()
	margem.set_anchors_preset(Control.PRESET_FULL_RECT)
	for l in ["left", "right"]: margem.add_theme_constant_override("margin_" + l, 110)
	for l in ["top", "bottom"]: margem.add_theme_constant_override("margin_" + l, 60)
	add_child(margem)
	var tudo := VBoxContainer.new()
	tudo.add_theme_constant_override("separation", 14)
	margem.add_child(tudo)
	tudo.add_child(_texto("ESCOLHER ÁREA", 34, Color.WHITE))
	var colunas := HBoxContainer.new()
	colunas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	colunas.add_theme_constant_override("separation", 60)
	tudo.add_child(colunas)
	_regioes = VBoxContainer.new()
	_regioes.custom_minimum_size.x = 330
	_regioes.add_theme_constant_override("separation", 6)
	colunas.add_child(_regioes)
	var direita := VBoxContainer.new()
	direita.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	direita.add_theme_constant_override("separation", 14)
	colunas.add_child(direita)
	_titulo = _texto("", 26, VERDE)
	direita.add_child(_titulo)
	_salas = GridContainer.new()
	_salas.columns = 2
	_salas.add_theme_constant_override("h_separation", 14)
	_salas.add_theme_constant_override("v_separation", 12)
	direita.add_child(_salas)
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 26)
	tudo.add_child(linha)
	linha.add_child(_texto("Liberar para testar:", 19, Color.WHITE))
	for p in [["pulo_duplo", "Pulo duplo"], ["ar", "Esquiva no ar"], ["parede", "Garra do corvo"], ["veu", "Corte do véu"], ["garca", "Passo da garça"]]:
		var c := CheckButton.new()
		c.text = p[1]
		c.add_theme_font_size_override("font_size", 19)
		c.toggled.connect(func(liga: bool): Progresso.poderes[p[0]] = liga)
		linha.add_child(c)
		_poderes[p[0]] = c
	var linha2 := HBoxContainer.new()
	linha2.add_theme_constant_override("separation", 26)
	tudo.add_child(linha2)
	linha2.add_child(_texto("Dojo:", 19, Color.WHITE))
	_tecnicas = CheckButton.new()
	_tecnicas.text = "Todas as técnicas"
	_tecnicas.add_theme_font_size_override("font_size", 19)
	_tecnicas.toggled.connect(func(liga: bool): Progresso.liberar_tudo(liga))
	linha2.add_child(_tecnicas)
	var ouro := Button.new()
	ouro.text = "+5 ouro"
	ouro.add_theme_font_size_override("font_size", 19)
	ouro.pressed.connect(func():
		mapa.prata += 500
		ouro.text = "+5 ouro (tem %d)" % (mapa.prata / 100))
	linha2.add_child(ouro)
	tudo.add_child(_texto("Setas ou mouse: escolher     Enter ou clique: ir     Esc ou F4: fechar", 18, Color(0.7, 0.75, 0.8)))
	for r in REGIOES:
		if _da_regiao(r[1]).is_empty(): continue
		var b := _botao(r[0], 330)
		b.set_meta("regiao", r)
		b.focus_entered.connect(_mostrar.bind(r))
		b.pressed.connect(func(): (_salas.get_child(0) as Button).grab_focus())
		_regioes.add_child(b)


func _input(e: InputEvent) -> void:
	if not OS.is_debug_build():
		return     # só para testar: não existe no jogo exportado
	var abre: bool = e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_F4
	if visible and (abre or e.is_action_pressed("ui_cancel")):
		fechar()
		get_viewport().set_input_as_handled()
	elif abre and not mapa.trocando and not get_tree().paused:
		abrir()
		get_viewport().set_input_as_handled()


func abrir() -> void:
	visible = true
	get_tree().paused = true
	for p in _poderes:
		_poderes[p].set_pressed_no_signal(Progresso.poderes.get(p, false))
	_tecnicas.set_pressed_no_signal(Progresso.ARVORE.keys().all(func(k): return Progresso.liberados.has(k)))
	var aqui: String = mapa.sala()
	var alvo := _regioes.get_child(0) as Button
	for b in _regioes.get_children():
		if aqui.begins_with(b.get_meta("regiao")[1]): alvo = b
	alvo.grab_focus()
	for b in _salas.get_children():
		if b.get_meta("sala") == aqui: (b as Button).grab_focus()


func fechar() -> void:
	visible = false
	get_tree().paused = false


func _da_regiao(prefixo: String) -> Array:
	return mapa.SALAS.filter(func(s: String): return s.begins_with(prefixo))


func _mostrar(r: Array) -> void:
	if _titulo.text == r[0]: return
	_titulo.text = r[0]
	for b in _salas.get_children():
		_salas.remove_child(b)
		b.queue_free()
	for s in _da_regiao(r[1]):
		var b := _botao("%s   %s" % [s.to_upper(), NOMES.get(s, "")], 420)
		b.set_meta("sala", s)
		b.pressed.connect(_ir.bind(s))
		_salas.add_child(b)
	# esquerda volta para a área escolhida; direita entra na primeira sala
	for a in _regioes.get_children():
		if a.get_meta("regiao") == r:
			for i in range(0, _salas.get_child_count(), _salas.columns):
				var s := _salas.get_child(i) as Button
				s.focus_neighbor_left = s.get_path_to(a)
			(a as Button).focus_neighbor_right = a.get_path_to(_salas.get_child(0))


func _ir(s: String) -> void:
	fechar()
	mapa.ir_teste(s)


func _texto(t: String, tam: int, cor: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", cor)
	return l


func _botao(t: String, larg: int) -> Button:
	var b := Button.new()
	b.text = t
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(larg, 46)
	b.add_theme_font_size_override("font_size", 21)
	return b
