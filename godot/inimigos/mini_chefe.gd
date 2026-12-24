extends "res://inimigos/inimigo.gd"
## Mini chefes (plano do Jorge, 23/12): um por região, guardando a arma da região. O MVMINI do HTML
## (mvSpawnEnemies, mvMiniDown): inimigo comum com vida ×2,2, dano ×1,15, velocidade ×1,1 e desenho ×1,18.
## Vencido, fica vencido para sempre (Mapa.feito["mini_<região>"]) e entrega a arma (Progresso.ganhar_arma).
## Não guarda chave. Quando o Mukuro entra na arena, uma barreira de maldição roxa fecha os dois lados
## (objetos/barreira_luta.gd) até o mini chefe cair ou o Mukuro morrer.
##
## Quase tudo é do inimigo comum (inimigo.gd): perseguir, sortear o golpe, aviso colorido, investida e pisão
## dos grandes, aparar. Daqui são só:
## - não é empurrado para fora da beirada, e cair na água ou no buraco não conta como vencido (volta ao lugar dele);
## - "troca": um golpe da lista sai com outros números (corrente que puxa, corte largo que empurra, clava que atordoa);
## - "corrente": a kusarigama lança a corrente de longe, sem precisar chegar perto;
## - "blink": o fantasma some e reaparece do outro lado (a mesma ideia do Yomikage em chefe.gd);
## - nome e barra de vida embaixo da tela (o desenho da barra dos chefes, menor);
## - não pode ser finalizado e fica atordoado metade do tempo.

# Vida e dano:
# - Osaka, Iwakuni e Miyajima: a conta do HTML, tipo comum × região (vida ×(1 + 0,12·reg) ×2,2; dano ×(1 + 0,06·reg) ×1,15),
#   com reg 0, 3 e 4 (a ordem das regiões do metroidvania do HTML: Osaka, Himeji, Onomichi, Iwakuni, Miyajima).
# - Vila e Ponte não existiam no HTML: ficam entre o inimigo comum mais forte de antes de Osaka
#   (veterano: 150 de vida, 24 de dano) e o primeiro chefe (Ōiwa: 520 e 30).
# Golpes: os nomes são os de GOLPES do inimigo.gd (mesma cor de aviso).
const MINIS := {
	# arte nova (docs/gemini/mini_chefes/mini_vila). A folha de ataque só tem o lançamento da corrente:
	# os golpes de perto usam o mesmo desenho.
	"mini_vila": {"nome": "Camponês renegado da Vila dos arrozais", "arma": "kusarigama",
		"w": "Mkusw", "a": "Mkusa", "d": "Mkusd", "n": 9, "guarda": "8", "ciclo": [0, 8],
		"hp": 220, "dmg": 18, "spd": 215, "wind": 0.55, "reach": 200, "rec": 0.65, "h": 300, "stride": 34,
		"golpes": ["rapido", "rasteira", "rapido"],
		# a corrente: de longe, mesma cor da estocada (golpe comprido), puxa o Mukuro para perto
		"corrente": [300.0, 560.0],
		"troca": {"estocada": {"w": 1.25, "r": 2.3, "d": 0.7, "cor": Color("5aaaff"), "empurra": -1300.0}}},
	# arte nova (docs/gemini/mini_chefes/mini_ponte). Varrida longa = a rasteira (verde, dá para pular) com o alcance da naginata.
	"mini_ponte": {"nome": "Monge guerreiro da Ponte da névoa", "arma": "naginata", "voz": "grande",
		"w": "Msohw", "a": "Msoha", "d": "Msohd", "n": 9, "guarda": "8",
		"hp": 280, "dmg": 22, "spd": 200, "wind": 0.7, "reach": 300, "rec": 0.75, "h": 310, "stride": 36, "armadura": true,
		"golpes": ["rasteira", "estocada", "rasteira", "alto"]},
	# arte nova (docs/gemini/mini_chefes/mini_osaka, 24/12). A morte para no 8º quadro: no 9º a clava some.
	# O golpe pesado da clava é mais lento e deixa o Mukuro tonto.
	"mini_osaka": {"nome": "Brutamontes do Poço do cais", "arma": "kanabo", "voz": "grande",
		"w": "Mbruw", "a": "Mbrua", "d": "Mbrud", "n": 9, "guarda": "8", "ciclo": [0, 8], "cai": 6, "big": true, "sprint": 3.8,
		"hp": 330, "dmg": 30, "spd": 187, "wind": 0.75, "reach": 250, "rec": 0.85, "h": 390, "stride": 50,
		"golpes": ["pesado", "rasteira", "pesado", "rapido"],
		# tonto do tamanho da proteção depois do golpe (mukuro.gd, ferir: inv = 0.7): não sobra tempo sem defesa
		"troca": {"pesado": {"w": 1.85, "r": 1.15, "d": 1.7, "cor": Color("ff2814"), "hv": true, "atordoa": 0.7}}},
	# arte nova (docs/gemini/mini_chefes/mini_iwakuni, 24/12).
	# O golpe pesado vira o corte largo do nodachi: alcança mais e joga o Mukuro longe.
	"mini_iwakuni": {"nome": "Samurai veterano das Pedras do rio", "arma": "nodachi", "voz": "grande",
		"w": "Mvetw", "a": "Mveta", "d": "Mvetd", "n": 9, "guarda": "8", "ciclo": [0, 8], "big": true, "sprint": 3.3, "combo": 2,
		"hp": 450, "dmg": 33, "spd": 220, "wind": 0.6, "reach": 235, "rec": 0.8, "h": 336, "stride": 36,
		"golpes": ["pesado", "alto", "pesado", "estocada"],
		"troca": {"pesado": {"w": 1.55, "r": 1.45, "d": 1.4, "cor": Color("ff2814"), "hv": true, "empurra": 900.0}}},   # 900 = o da investida dos grandes (~150 px); com 1500 (~300 px) jogava o Mukuro pela saída leste
	# arte nova (docs/gemini/mini_chefes/mini_miyajima, 24/12). A morte para no 8º quadro (o 9º tem outro traço).
	"mini_miyajima": {"nome": "Fantasma rōnin do Santuário", "arma": "kekkai", "voz": "fantasma",
		"w": "Mfanw", "a": "Mfana", "d": "Mfand", "n": 9, "guarda": "8", "ciclo": [0, 8], "cai": 6, "float": true, "blink": 0.6,
		"hp": 295, "dmg": 31, "spd": 242, "wind": 0.55, "reach": 240, "rec": 0.7, "h": 354, "stride": 47,
		"golpes": ["estocada", "alto", "pesado"]},
}
const BARREIRA := preload("res://objetos/barreira_luta.gd")
const ARENA := 760.0        # meia largura da arena, a partir do lugar dele (= a distância em que ele vê o Mukuro)
const PRATA := 30           # o HTML dava 1 de ouro, o mesmo que o chefe dá aqui; fica entre o inimigo grande (10) e o chefe

var pcd := 1.5              # espera da corrente
var barra: CanvasLayer
## meia largura da arena para cada lado, em px a partir do lugar dele. 0 = medir sozinho: até ARENA,
## parando antes de buraco (aí a barreira fica na beirada) ou de parede (aí não precisa de barreira).
@export var arena_esq := 0.0
@export var arena_dir := 0.0
var barreiras: Array[Node2D] = []
var _lados := []


func _dados() -> Dictionary:
	return MINIS[tipo]


func _voz() -> String:
	return MINIS[tipo].get("voz", "inimigo")


func _ready() -> void:
	if Mapa.feito.has(tipo):
		# já vencido: não volta. Se o jogo fechou antes de a arma ser guardada, ela é entregue agora.
		Progresso.ganhar_arma(MINIS[tipo].arma)
		visible = false
		set_process(false)
		queue_free()
		return
	super()
	# fora do sorteio da sala (salas/sala.gd) e da lista dos vencidos até o descanso: ele tem a própria marca
	casa_id = ""
	_criar_barra()


func _process(delta: float) -> void:
	_esvaziar()
	pcd = maxf(0.0, pcd - Impacto.dt(delta))
	_barreira()
	super(delta)
	if barra != null:
		barra.get_child(0).queue_redraw()


## golpe da lista que neste mini chefe sai com outros números
func _preparar(k: String, tempo_preparo: float) -> void:
	super(k, tempo_preparo)
	var troca: Dictionary = T.get("troca", {})
	if troca.has(k):
		golpe = troca[k]
		wt = tempo_preparo * golpe.w / GOLPES[k].w
		t = wt
		if ho != null and golpe.get("hv", false):
			ho.avisar()


## kusarigama: com o Mukuro longe e na mesma altura, lança a corrente em vez de chegar perto
func _perseguir(dt: float, dP: float) -> void:
	if T.has("corrente") and pcd <= 0.0 and not alvo_h:
		var dx: float = mk.global_position.x - global_position.x
		if absf(dx) > T.corrente[0] and absf(dx) < T.corrente[1] and absf(mk.global_position.y - global_position.y) < 120.0:
			lado = int(signf(dx))
			_preparar("estocada", T.wind * GOLPES.estocada.w)
			pcd = 3.0 + randf() * 1.5
			return
	super(dt, dP)


## kanabō: o golpe pesado que acerta deixa o Mukuro tonto (sem controle por um instante)
func _golpear() -> void:
	var antes: float = mk.vida
	var g := golpe
	super()
	if g.has("atordoa") and mk.vida < antes and not mk.morto:
		mk.atk = null
		mk.ferido = maxf(mk.ferido, g.atordoa)
		Efeitos.de(self).numero(mk.global_position + Vector2(0, -330), "Tonto!", Color("ff9b7a"))


## fantasma: some e reaparece do outro lado do Mukuro
func _depois_recuperar() -> void:
	if not T.has("blink") or randf() >= T.blink or mk.morto:
		return
	var s := signf(mk.global_position.x - global_position.x)
	if s == 0.0:
		s = 1.0
	var x: float = mk.global_position.x + s * 330.0
	var c := _chao(x, global_position.y - 100.0)
	if c == INF or absf(c - global_position.y) > 60.0 or not _livre_ate(x):
		return
	var fx := Efeitos.de(self)
	fx.desenho("morte_sombra", global_position, altura * 1.1 / 812.0)
	global_position = Vector2(x, c)
	reset_physics_interpolation()
	lado = -int(s)
	fx.desenho("morte_sombra", global_position, altura * 1.1 / 812.0)
	Sons.tocar("swipeFast", 0.5, 40, 0.7)


## sem parede entre o Mukuro e x
func _livre_ate(x: float) -> bool:
	var de: Vector2 = mk.global_position + Vector2(0, -120)
	var q := PhysicsRayQueryParameters2D.create(de, Vector2(x + signf(x - de.x) * 70.0, de.y))
	q.collision_mask = 1
	q.exclude = [mk.get_rid()]
	return get_world_2d().direct_space_state.intersect_ray(q).is_empty()


# ---------- barreira da luta ----------

## a luta é só com ele: enquanto não cai, os inimigos comuns que moram dentro da arena ficam de fora da sala.
## Conferido no começo e com o Mukuro longe (depois do descanso eles acordam), nunca à vista dele.
var _vazia := false

func _esvaziar() -> void:
	if mk == null or not barreiras.is_empty():
		return
	if _vazia and absf(mk.global_position.x - casa.x) < ARENA + 1000.0:
		return
	_vazia = true
	for n in get_tree().get_nodes_in_group("inimigos"):
		if n != self and "casa_id" in n and n.casa_id != "" and absf(n.casa.x - casa.x) < ARENA and absf(n.casa.y - casa.y) < 500.0:
			n._dormir()


## fecha quando o Mukuro está bem dentro da arena; abre se ele morrer (a vitória abre em _vencer)
func _barreira() -> void:
	if mk == null:
		return
	if not barreiras.is_empty():
		if mk.morto:
			_abrir()
		return
	if mk.morto or estado == "morto" or no_ar or Mapa.feito.has(tipo):
		return
	if absf(mk.global_position.y - casa.y) > 380.0:
		return
	if absf(mk.global_position.x - casa.x) > ARENA + 100.0:
		return
	if _lados.is_empty():
		_lados = [_limite(-1), _limite(1)]   # medido uma vez só, com a sala já montada
	var lados := _lados
	var e: float = casa.x - lados[0][0]
	var d: float = casa.x + lados[1][0]
	# nem com o Mukuro do lado de fora ou em cima da barreira, nem com o mini chefe fora
	if mk.global_position.x < e + 130.0 or mk.global_position.x > d - 130.0:
		return
	if global_position.x < e + 70.0 or global_position.x > d - 70.0:
		return
	for i in 2:
		if lados[i][1]:
			continue   # parede da sala: já está fechado
		var b := StaticBody2D.new()
		b.set_script(BARREIRA)
		b.position = Vector2(e if i == 0 else d, casa.y)   # antes de entrar na cena: ela mede o teto a partir daqui
		get_parent().add_child(b)
		barreiras.append(b)
	if not barreiras.is_empty():
		Sons.tocar("kSlice", 0.5, 30, 0.6)
		get_tree().call_group("hud", "aviso", "Uma maldição roxa fecha o caminho.", 2.6)


## [distância do lugar dele até o fim da arena para o lado s, se o fim é parede]
func _limite(s: int) -> Array:
	var fixo := arena_esq if s < 0 else arena_dir
	if fixo > 0.0:
		return [fixo, false]
	var sp := get_world_2d().direct_space_state
	var q := PhysicsRayQueryParameters2D.create(casa + Vector2(0, -60), casa + Vector2(s * (ARENA + 60.0), -60))
	q.collision_mask = 1
	q.exclude = [mk.get_rid()]
	var r := sp.intersect_ray(q)
	if not r.is_empty():
		return [absf(r.position.x - casa.x), true]
	var x := 64.0
	while x <= ARENA:
		var c := _chao(casa.x + s * x, casa.y)
		if absf(c - casa.y) > 40.0:
			return [maxf(200.0, x - 96.0), false]   # buraco ou degrau: a barreira fica um passo antes
		x += 32.0
	return [ARENA, false]


func _abrir() -> void:
	for b in barreiras:
		if is_instance_valid(b):
			b.desfazer()
	barreiras.clear()


func atordoar(tt: float) -> void:
	super(tt * 0.5)


func pode_finalizar() -> bool:
	return false


func _pagar() -> void:
	MOEDA.soltar(get_parent(), global_position + Vector2(0, -altura * 0.5), PRATA, false)


## empurrão (o recuo do golpe dele ou o golpe do Mukuro) não tira o mini chefe da beirada:
## a arma só sai com a luta vencida, não com ele caindo no rio
func _andar(dx: float, empurrado := false) -> bool:
	var andou := super(dx, false)
	if empurrado and not andou:
		kb = 0.0
	return andou


func _morrer() -> void:
	if caiu:
		# caiu num buraco: vivo, volta para o lugar dele; já vencido, o corpo só some
		if estado != "morto":
			_voltar()
		return
	super()
	_vencer()


## caiu na água: não vale como vencido. Volta para o lugar dele com a vida que tinha.
func afogar() -> void:
	if estado == "morto":
		super()
	else:
		_voltar()


func _voltar() -> void:
	global_position = casa
	reset_physics_interpolation()
	no_ar = false
	caiu = false
	vel = Vector2.ZERO
	kb = 0.0
	estado = "recupera"
	t = 0.6


## a marca que não se apaga no descanso, o aviso e a arma
func _vencer() -> void:
	if Mapa.feito.has(tipo):
		return
	Mapa.feito[tipo] = true
	_abrir()
	Efeitos.de(self).numero(global_position + Vector2(0, -altura - 140), T.nome.split(" d")[0] + " caiu", Color("ffd36b"))
	if not Progresso.ganhar_arma(T.arma):
		# jogo salvo de quando as armas vinham liberadas: avisa, em vez de não mostrar nada
		get_tree().call_group("hud", "mensagem", "%s: você já tem esta arma" % Progresso.ARMAS.ARMAS[T.arma].nome, 4.0)


## o Mukuro morreu ou descansou: se a luta não acabou, recomeça inteira; vencido, não volta
func reiniciar() -> void:
	_abrir()
	if Mapa.feito.has(tipo):
		queue_free()
		return
	super()


# ---------- nome e barra de vida (como a do chefe, menor; só durante a luta) ----------

func _criar_barra() -> void:
	barra = CanvasLayer.new()
	barra.layer = 10
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(_desenhar_barra.bind(c))
	barra.add_child(c)
	add_child(barra)


func _desenhar_barra(c: Control) -> void:
	if estado == "morto" or estado == "parado":   # parado: ainda não viu o Mukuro, ou desistiu de ir atrás
		return
	var tam := c.get_viewport_rect().size
	var w := 520.0
	var x := (tam.x - w) / 2.0
	var y := tam.y - 70.0
	var f := ThemeDB.fallback_font
	c.draw_string(f, Vector2(x, y - 12), T.nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("e9dfc8"))
	c.draw_rect(Rect2(x, y, w, 14), Color(0, 0, 0, 0.6))
	c.draw_rect(Rect2(x + 2, y + 2, (w - 4) * clampf(vida / VIDA_MAX, 0.0, 1.0), 10), Color("b8322a"))
