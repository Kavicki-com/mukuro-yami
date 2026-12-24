extends CanvasLayer
## Árvore de habilidades: abre depois de descansar na lanterna. Mostra as técnicas dos dojos
## e os golpes de chefe; o Mukuro leva no máximo 2 equipados (regra do Jorge).
## No dojo a mesma tela vira o balcão do sensei (abrir_loja): J aprende a técnica pagando em ouro e prata.
## Desenho provisório (retângulos e texto), a arte do menu entra depois.

const BOTOES := preload("res://sistema/botoes.gd")
const DOURADO := Color("ffd36b")
const LILAS := Color("d8b4ff")
const CINZA := Color(0.55, 0.55, 0.55)
const CAIXA := Vector2(250, 70)
# posição de cada golpe na grade (coluna, linha)
const POS := {
	"tsubame": Vector2(0, 1), "sobe": Vector2(1, 0), "senko": Vector2(1, 2),
	"kabuto": Vector2(2, 0), "batto": Vector2(2, 2), "kaeshi": Vector2(2, 3),
	"kagero": Vector2(4, 0), "mukade": Vector2(4, 1), "ryuga": Vector2(4, 2), "oiwa": Vector2(4, 3),
}
const ORIGEM := Vector2(80, 230)
const PASSO := Vector2(280, 115)

@onready var tela: Control = $Tela

var sel := "tsubame"
var aviso := ""
var aviso_t := 0.0
var loja := false
var _acabou_de_abrir := false     # o botão que abriu a tela não pode valer dentro dela

signal fechou(aprendidas: Array)
var _aprendidas := []


func _ready() -> void:
	add_to_group("arvore")
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	tela.draw.connect(_desenhar)


func abrir_loja() -> void:
	abrir()
	loja = true
	if Progresso.ARVORE[sel].tipo == "chefe":
		sel = "tsubame"


func abrir() -> void:
	loja = false
	_aprendidas = []
	_acabou_de_abrir = true
	visible = true
	aviso = ""
	get_tree().paused = true
	Sons.tocar("kCloth1", 0.35, 40, 1.1)


func fechar() -> void:
	visible = false
	Sons.tocar("kCloth3", 0.3, 40, 1.0)
	# o botão que fechou a tela não pode virar esquiva ou golpe quando o jogo volta
	for i in 2:
		await get_tree().physics_frame
	get_tree().paused = false
	fechou.emit(_aprendidas)


func _process(dt: float) -> void:
	if not visible:
		return
	if _acabou_de_abrir:
		_acabou_de_abrir = false
		tela.queue_redraw()
		return
	aviso_t = maxf(0.0, aviso_t - dt)
	var dir := Vector2.ZERO
	if Input.is_action_just_pressed("ui_right") or Input.is_action_just_pressed("direita"):
		dir = Vector2.RIGHT
	elif Input.is_action_just_pressed("ui_left") or Input.is_action_just_pressed("esquerda"):
		dir = Vector2.LEFT
	elif Input.is_action_just_pressed("ui_up") or Input.is_action_just_pressed("cima"):
		dir = Vector2.UP
	elif Input.is_action_just_pressed("ui_down") or Input.is_action_just_pressed("baixo"):
		dir = Vector2.DOWN
	if dir != Vector2.ZERO:
		_mover(dir)
	if Input.is_action_just_pressed("golpe") or Input.is_action_just_pressed("ui_accept"):
		if loja:
			_comprar()
		else:
			aviso = Progresso.alternar(sel)
			aviso_t = 2.0 if aviso != "" else 0.0
			Sons.tocar("kLatch" if aviso == "" else "impSoft", 0.45, 40, 1.2)
	elif Input.is_action_just_pressed("esquiva") or Input.is_action_just_pressed("ui_cancel") or Input.is_action_just_pressed("usar"):
		fechar()
	tela.queue_redraw()


func _comprar() -> void:
	aviso = Progresso.aprender(sel)
	aviso_t = 3.0
	if aviso == "":
		_aprendidas.append(sel)
		aviso = "Aprendida: " + Progresso.ARVORE[sel].nome
		if Progresso.ARVORE[sel].tipo == "dojo" and not Progresso.equipados.has(sel):
			aviso += ". Você já usa 2 golpes: troque na lanterna"
		Sons.tocar("kCoins", 0.5, 40)
		Sons.tocar("iBell1", 0.45, 20)
	else:
		Sons.tocar("impSoft", 0.45, 40, 1.2)


## vai para o golpe mais perto na direção apertada
func _mover(dir: Vector2) -> void:
	var p: Vector2 = POS[sel]
	var melhor := ""
	var md := INF
	for k in POS:
		if loja and Progresso.ARVORE[k].tipo == "chefe":
			continue
		var d: Vector2 = POS[k] - p
		if d.dot(dir) <= 0.0:
			continue
		var custo := d.dot(dir) + absf(d.dot(Vector2(dir.y, dir.x))) * 2.5
		if custo < md:
			md = custo
			melhor = k
	if melhor != "":
		sel = melhor
		Sons.tocar("kCloth1", 0.2, 60, 1.4)


func _caixa(k: String) -> Rect2:
	return Rect2(ORIGEM + POS[k] * PASSO, CAIXA)


func _desenhar() -> void:
	var f := ThemeDB.fallback_font
	var tam := tela.get_viewport_rect().size
	tela.draw_rect(Rect2(Vector2.ZERO, tam), Color(0.03, 0.02, 0.05, 0.9))
	tela.draw_string(f, Vector2(110, 80), "DOJO: TÉCNICAS DO SENSEI" if loja else "ÁRVORE DE HABILIDADES", HORIZONTAL_ALIGNMENT_LEFT, -1, 34, DOURADO)
	var eq := []
	for k in Progresso.equipados:
		eq.append(Progresso.ARVORE[k].nome)
	tela.draw_string(f, Vector2(110, 122), "Equipados (%d/%d):  %s" % [eq.size(), Progresso.MAX_EQUIPADOS, ", ".join(eq) if eq.size() > 0 else "nenhum"], HORIZONTAL_ALIGNMENT_LEFT, -1, 22)
	tela.draw_string(f, Vector2(110, 152), ("Você tem " + Progresso.dinheiro(Mapa.prata)) if loja else "As técnicas são ensinadas no dojo da Vila, por ouro e prata.", HORIZONTAL_ALIGNMENT_LEFT, -1, 22 if loja else 16, DOURADO if loja else CINZA)
	tela.draw_string(f, ORIGEM + Vector2(0, -22), "DOJOS", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, DOURADO)
	if not loja:
		tela.draw_string(f, ORIGEM + Vector2(4 * PASSO.x, -22), "GOLPES DE CHEFE  (↓ + J, só 1 por vez)", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, LILAS)
	# galhos
	for k in POS:
		var pai: String = Progresso.ARVORE[k].pai
		if pai != "":
			var a := _caixa(pai)
			var b := _caixa(k)
			var p0 := a.position + Vector2(a.size.x, a.size.y / 2.0)
			var p1 := b.position + Vector2(0, b.size.y / 2.0)
			var meio := (p0.x + p1.x) / 2.0
			tela.draw_polyline(PackedVector2Array([p0, Vector2(meio, p0.y), Vector2(meio, p1.y), p1]), Color(0.6, 0.5, 0.35), 3.0)
	# caixas
	for k in POS:
		var a: Dictionary = Progresso.ARVORE[k]
		if loja and a.tipo == "chefe":
			continue
		var r := _caixa(k)
		var liberado: bool = Progresso.liberados.has(k)
		var equipado: bool = Progresso.equipados.has(k)
		var cor_borda := DOURADO if equipado else (Color("9fd3cf") if a.tipo == "livre" else Color(0.35, 0.32, 0.4))
		tela.draw_rect(r, Color(0.12, 0.1, 0.14) if liberado else Color(0.07, 0.07, 0.08))
		tela.draw_rect(r, cor_borda, false, 4.0 if equipado else 2.0)
		if k == sel:
			tela.draw_rect(r.grow(6), Color.WHITE, false, 2.0)
		var cor_txt := Color.WHITE if liberado else CINZA
		tela.draw_string(f, r.position + Vector2(12, 28), "%s %s" % [a.kj, a.nome], HORIZONTAL_ALIGNMENT_LEFT, CAIXA.x - 16, 17, cor_txt)
		var sub := "EQUIPADO" if equipado else ("sempre ativo" if a.tipo == "livre" else ("aprendida" if a.preco > 0 else "chefe"))
		if not liberado:
			sub = Progresso.dinheiro(a.preco) if a.preco > 0 else "chefe"
		tela.draw_string(f, r.position + Vector2(12, 54), sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, DOURADO if equipado else CINZA)
	# detalhe do selecionado
	var s: Dictionary = Progresso.ARVORE[sel]
	var y := ORIGEM.y + 4 * PASSO.y + 20
	tela.draw_string(f, Vector2(110, y), "%s %s" % [s.kj, s.nome], HORIZONTAL_ALIGNMENT_LEFT, -1, 26, DOURADO)
	tela.draw_string(f, Vector2(110, y + 34), "Comando: " + s.como, HORIZONTAL_ALIGNMENT_LEFT, -1, 20)
	if s.has("desc"):
		tela.draw_string(f, Vector2(110, y + 64), s.desc, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.85, 0.82, 0.75))
	if aviso_t > 0.0:
		tela.draw_string(f, Vector2(110, y + 98), aviso, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("ff9b7a"))
	tela.draw_string(f, Vector2(110, tam.y - 30), "Setas: escolher    J ou %s: %s    K, E ou %s: sair" % [BOTOES.nomes().baixo, "aprender" if loja else "equipar / tirar", BOTOES.nomes().direita], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, CINZA)
