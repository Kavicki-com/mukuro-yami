extends CanvasLayer
## Caixa de diálogo do roteiro (docs/enredo-roteiro.md) e porta de entrada das cutscenes (interface/cutscene.gd).
## Enquanto a conversa está aberta a árvore fica pausada, como nas outras telas. O pedido espera na fila
## se a sala está trocando, se o Mukuro morreu ou se outra tela já pausou o jogo.
## Quem não sai da árvore pode usar: await Dialogo.conversa([{"quem": "Hotaru", "texto": "..."}]).
## Os nós de sala usam pedir(), cena() e cutscene(), que respondem por Callable: se a sala trocar no meio
## da espera, o pedido cai sem acordar a função de um nó apagado.

signal terminou(id: int, completa: bool)

const BOTOES := preload("res://sistema/botoes.gd")
const FONTES := preload("res://sistema/fonte.gd")   # a letra do inventário
const CUTSCENE := preload("res://interface/cutscene.gd")
const DADOS := preload("res://interface/cutscenes_dados.gd")
const FAIXA := preload("res://assets/interface/ui_button.webp")
const LETRA := 0.022        # segundos por letra (22 ms no dialogue() do HTML)
const GUARDA := 0.25        # logo que abre, o botão que estava sendo apertado na luta não passa a fala
const NO_AR := 1.5          # espera o Mukuro pousar até este tempo; depois abre assim mesmo
const CONFIRMA := ["ui_accept", "golpe", "usar"]
const COR_HOTARU := Color("e9ffd0")    # a mesma de objetos/fala.gd
const COR_MUKURO := Color("a9c4d6")
const COR_CHEFE := Color("ee5a3c")
const COR_NPC := Color("ffd36b")       # o dourado dos avisos (objetos/interacao.gd)
const COR_TEXTO := Color("f1e9d8")
const COR_NARRA := Color("cfc6b4")
const PESSOAS := {
	"Mukuro": COR_MUKURO, "Hotaru": COR_HOTARU,
	"Ōiwa": COR_CHEFE, "Kagerō": COR_CHEFE, "Mukade": COR_CHEFE, "Ryūga": COR_CHEFE, "Yomikage": COR_CHEFE,
	"Cartógrafo": COR_NPC, "Sensei": COR_NPC, "Velhinha": COR_NPC, "Ferreiro": COR_NPC, "Voz atrás da porta": COR_NPC,
}
const UNIDADES := ["", "uma", "duas", "três", "quatro", "cinco", "seis", "sete", "oito", "nove", "dez", "onze", "doze", "treze", "catorze", "quinze", "dezesseis", "dezessete", "dezoito", "dezenove"]
const DEZENAS := ["", "", "vinte", "trinta", "quarenta", "cinquenta", "sessenta", "setenta", "oitenta", "noventa"]
const CENTENAS := ["", "cento", "duzentas", "trezentas", "quatrocentas", "quinhentas", "seiscentas", "setecentas", "oitocentas", "novecentas"]

var aberto := false
var _fila: Array = []       # pedidos esperando a vez
var _n := 0
var _atual := {}
var _falas: Array = []
var _i := 0
var _letras := 0.0
var _pausa := 0.0
var _guarda := 0.0
var _t := 0.0
var _fechando := false
var _cut: CanvasLayer
var _caixa: Control
var _nome: Label
var _texto: Label
var _narra: Label
var _seta: Control
var _tecla: Label          # o botão que passa a fala, escrito na própria caixa


func _ready() -> void:
	layer = 60      # acima do clarão do Impacto (50), abaixo do Fim (70) e da pausa (85)
	process_mode = Node.PROCESS_MODE_ALWAYS
	_caixa = Control.new()
	_caixa.set_anchors_preset(Control.PRESET_FULL_RECT)
	_caixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_caixa.visible = false
	add_child(_caixa)
	# faixa de laca na parte de baixo da tela (ui_button, 1152 x 178): as pontas de bambu e o selo não esticam
	var faixa := NinePatchRect.new()
	faixa.texture = FAIXA
	faixa.patch_margin_left = 110
	faixa.patch_margin_right = 80
	faixa.patch_margin_top = 30
	faixa.patch_margin_bottom = 74
	faixa.position = Vector2(118, 628)      # tela de 1536 x 864
	faixa.size = Vector2(1300, 212)
	_caixa.add_child(faixa)
	_nome = _letreiro(faixa, Vector2(112, 26), Vector2(1080, 36), 23)
	_texto = _letreiro(faixa, Vector2(112, 68), Vector2(1080, 120), 25)
	_texto.add_theme_color_override("font_color", COR_TEXTO)
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	_narra = _letreiro(faixa, Vector2(112, 30), Vector2(1080, 150), 25)
	_narra.add_theme_color_override("font_color", COR_NARRA)
	# narração: centralizada e mais apagada. Sem itálico: o projeto não tem fonte itálica, e a inclinação falsa deforma as letras
	_narra.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_narra.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_narra.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_narra.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	# "continua": triângulo dourado no canto
	_seta = Control.new()
	_seta.position = Vector2(1188, 168)
	_seta.draw.connect(func(): _seta.draw_colored_polygon(PackedVector2Array([Vector2(0, 0), Vector2(22, 0), Vector2(11, 13)]), COR_NPC))
	faixa.add_child(_seta)
	_tecla = _letreiro(faixa, Vector2(780, 159), Vector2(396, 30), 18)
	_tecla.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_tecla.add_theme_color_override("font_color", Color(COR_NPC, 0.85))


func _letreiro(pai: Control, pos: Vector2, tam: Vector2, letra: int) -> Label:
	var l := Label.new()
	l.position = pos
	l.size = tam
	l.add_theme_font_override("font", FONTES.tela())
	l.add_theme_font_size_override("font_size", letra)
	l.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.03))
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_constant_override("line_spacing", 6)
	pai.add_child(l)
	return l


# ---------- pedidos ----------

## conversa na caixa. falas: [{"quem": "Hotaru", "texto": "..."}]; "quem" vazio é narração.
## dono: nó da sala que pediu (se ele sair da árvore antes de abrir, o pedido cai). ao_fim(completa: bool).
func pedir(falas: Array, dono: Node = null, ao_fim := Callable()) -> int:
	return _entrar_na_fila({"falas": falas, "dono": dono, "ao_fim": ao_fim})


## cutscene em tela cheia (id de cutscenes_dados.gd)
func cutscene(id: String, dono: Node = null, ao_fim := Callable()) -> int:
	return _entrar_na_fila({"cut": id, "dono": dono, "ao_fim": ao_fim})


## cena do roteiro, uma vez só: guarda "cena/<id>" em Mapa.feito quando termina. texto: uma fala por linha,
## "Quem: fala" (ver ler()). cut: toca a cutscene em vez da conversa. marca: outra chave gravada junto.
## Falso se a cena já foi vista ou já está na fila.
func cena(id: String, texto: String, dono: Node = null, ao_fim := Callable(), cut := "", marca := "") -> bool:
	if feita(id) or _atual.get("cena", "") == id:
		return false
	for p in _fila:
		if p.cena == id:
			return false
	_entrar_na_fila({"falas": ler(texto), "cut": cut, "dono": dono, "ao_fim": ao_fim, "cena": id, "marca": marca})
	return true


func feita(id: String) -> bool:
	return Mapa.feito.has("cena/" + id)


## há conversa aberta ou esperando a vez (as falas soltas da Hotaru esperam)
func ocupado() -> bool:
	return aberto or not _fila.is_empty()


## para quem não sai da árvore (testes, autoloads): espera a conversa acabar
func conversa(falas: Array) -> bool:
	var id := pedir(falas)
	while true:
		var r: Array = await terminou
		if r[0] == id:
			return r[1]
	return false


func _entrar_na_fila(p: Dictionary) -> int:
	_n += 1
	p["id"] = _n
	p["tem_dono"] = p.get("dono") != null
	p["t"] = 0.0
	for k in ["cut", "cena", "marca"]:
		if not p.has(k):
			p[k] = ""
	if not p.has("falas"):
		p["falas"] = []
	_fila.append(p)
	return _n


# ---------- texto ----------

## "Quem: fala" por linha. Sem nome conhecido antes dos dois-pontos, a linha é narração.
## Opções entre colchetes no começo: [pausa 1.2] espera antes da fala; [mortes=0] e [mortes>0] escolhem
## a linha pelo número de mortes; {mortes} no texto vira "Doze vezes."
func ler(texto: String) -> Array:
	var r := []
	for bruta in texto.split("\n"):
		var l := bruta.strip_edges()
		if l == "":
			continue
		var f := {"quem": "", "texto": ""}
		while l.begins_with("[") and l.contains("]"):
			var op := l.substr(1, l.find("]") - 1)
			l = l.substr(l.find("]") + 1).strip_edges()
			if op.begins_with("pausa "):
				f["pausa"] = op.substr(6).to_float()
			else:
				f["se"] = op
		var p := l.find(": ")
		if p > 0 and PESSOAS.has(l.substr(0, p)):
			f.quem = l.substr(0, p)
			l = l.substr(p + 2)
		f.texto = l
		r.append(f)
	return r


## tira as linhas que não valem agora e troca {mortes}
func preparar(falas: Array) -> Array:
	var r := []
	for f in falas:
		var se: String = f.get("se", "")
		if (se == "mortes=0" and Salvar.mortes != 0) or (se == "mortes>0" and Salvar.mortes <= 0):
			continue
		var g: Dictionary = f.duplicate()
		g["texto"] = str(f.get("texto", "")).replace("{mortes}", vezes(Salvar.mortes))
		g["quem"] = str(f.get("quem", ""))
		r.append(g)
	return r


func cor(quem: String) -> Color:
	return PESSOAS.get(quem, COR_NPC)


## "Uma vez.", "Vinte e duas vezes."; de mil para cima, em algarismos
func vezes(n: int) -> String:
	if n == 1:
		return "Uma vez."
	if n <= 0 or n >= 1000:
		return "%d vezes." % n
	var t := _extenso(n)
	return t.substr(0, 1).to_upper() + t.substr(1) + " vezes."


func _extenso(n: int) -> String:
	if n == 100:
		return "cem"
	var partes := []
	if n >= 100:
		partes.append(CENTENAS[n / 100])
		n %= 100
	if n >= 20:
		partes.append(DEZENAS[n / 10])
		n %= 10
	if n > 0:
		partes.append(UNIDADES[n])
	return " e ".join(partes)


# ---------- andamento ----------

func _process(delta: float) -> void:
	if aberto:
		if _cut == null and not _fechando:
			_viver(delta)
		return
	if _fila.is_empty():
		return
	var p: Dictionary = _fila[0]
	# quem pediu saiu da árvore (a sala trocou): a conversa não acontece
	if p.tem_dono and (not is_instance_valid(p.dono) or not p.dono.is_inside_tree()):
		_fila.pop_front()
		terminou.emit(p.id, false)
		return
	if _pode(p, delta):
		_fila.pop_front()
		_abrir(p)


func _pode(p: Dictionary, delta: float) -> bool:
	var arvore := get_tree()
	if arvore.paused or Mapa.trocando or Mapa.chegou_t > 0.0 or Impacto.pausa > 0.0:
		return false
	var mk := arvore.get_first_node_in_group("mukuro")
	if mk == null:
		return true     # tela de título
	if mk.morto or mk.fin != null or mk.agarrado != null:
		return false
	p.t += delta
	return mk.pode_descansar() or p.t > NO_AR


func _abrir(p: Dictionary) -> void:
	aberto = true
	_atual = p
	get_tree().paused = true
	get_tree().call_group("falas", "queue_free")    # a fala solta da Hotaru sai da frente
	if p.cut != "":
		var dados: Dictionary = DADOS.CUTSCENES[p.cut]
		var planos := []
		for pl in dados.planos:
			var q: Dictionary = pl.duplicate()
			q["falas"] = preparar(pl.get("falas", []))
			for f in q.falas:
				f["cor"] = cor(f.quem)
			planos.append(q)
		_cut = CUTSCENE.new()
		add_child(_cut)
		_cut.acabou.connect(_fechar)
		_cut.tocar(p.cut, planos)
		return
	_falas = preparar(p.falas)
	if _falas.is_empty():
		_fechar(true)
		return
	_guarda = GUARDA
	_tecla.text = BOTOES.continuar()
	_caixa.visible = true
	_linha(0)


func _linha(i: int) -> void:
	_i = i
	var f: Dictionary = _falas[i]
	var narra: bool = f.quem == ""
	_nome.visible = not narra
	_texto.visible = not narra
	_narra.visible = narra
	_nome.text = f.quem
	_nome.add_theme_color_override("font_color", cor(f.quem))
	var l := _narra if narra else _texto
	l.text = f.texto
	l.visible_characters = 0
	_letras = 0.0
	_pausa = f.get("pausa", 0.0)
	_seta.visible = false
	if i > 0:
		Sons.cena("ui_fala")


func _viver(delta: float) -> void:
	_t += delta
	_guarda = maxf(0.0, _guarda - delta)
	if _pausa > 0.0:
		_pausa -= delta
		return
	var l := _narra if _narra.visible else _texto
	var total := l.get_total_character_count()
	if _letras < total:
		_letras = minf(total, _letras + delta / LETRA)
		l.visible_characters = int(_letras)
	_seta.visible = _letras >= total and fmod(_t, 0.9) < 0.6


## o evento é um aperto de confirmar? (a cutscene usa esta mesma função)
func confirmou(e: InputEvent, com_b := true) -> bool:
	if e.is_echo():
		return false
	for a in CONFIRMA:
		if e.is_action_pressed(a):
			return true
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		return true
	# no controle, o botão da direita (A da Nintendo) também confirma, como nos menus
	return com_b and e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_B


func _input(e: InputEvent) -> void:
	if not aberto or _cut != null or _fechando or not confirmou(e):
		return
	get_viewport().set_input_as_handled()
	if _guarda > 0.0:
		return
	var l := _narra if _narra.visible else _texto
	var total := l.get_total_character_count()
	if _pausa > 0.0 or _letras < total:
		# o primeiro aperto completa a linha
		_pausa = 0.0
		_letras = total
		l.visible_characters = -1
	elif _i + 1 < _falas.size():
		_linha(_i + 1)
	else:
		_fechar(true)


func _fechar(completa := true) -> void:
	if _fechando:
		return
	_fechando = true
	_caixa.visible = false
	# o botão que passou a última fala não pode virar golpe ou pulo quando o jogo volta (como em arvore.gd)
	var quadro := Engine.get_process_frames()
	for i in 2:
		await get_tree().physics_frame
	# nem em nova conversa com o NPC: quem lê o botão no _process (objetos/interacao.gd) ainda o vê como
	# recém-apertado se os dois passos de física couberam no mesmo quadro (jogo abaixo de 60 fps)
	while Engine.get_process_frames() == quadro:
		await get_tree().process_frame
	get_tree().paused = false
	var p := _atual
	_atual = {}
	aberto = false
	_fechando = false
	if completa and p.cena != "":
		Mapa.feito["cena/" + p.cena] = true
		if p.marca != "":
			Mapa.feito[p.marca] = true
	var volta: Callable = p.ao_fim
	if volta.is_valid():
		volta.call(completa)
	terminou.emit(p.id, completa)
	if _cut != null:
		_cut.sumir()
		_cut = null
