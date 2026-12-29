extends Node2D
## Mob genérico: capanga, lanceiro, samurai, veterano, lanceiro arremessador, arqueiro, brutamontes e fantasma.
## Números e comportamento de game/index.html: TYPES, MOVES, MOVESET, updEnemy, strike, hitEnemy, tryParry,
## enemyFrame, archerAI, enemyJump, enemyAir e pick. Diferença da sala de teste: quem é invocado pelo menu
## some depois de morrer e deixa moeda. Vencido, só volta quando o Mukuro descansa (ou morre).

const VOZ := preload("res://sistema/vozes.gd")
# quem não está aqui usa a voz do inimigo comum
const VOZ_DE := {"veterano": "grande", "brutamontes": "grande", "rikishi": "grande", "carregador": "grande",
	"kunoichi": "kunoichi", "naginata": "kunoichi", "fantasma": "fantasma", "sombra": "fantasma"}
const ESCALA := 0.75
const DE_ARMADURA := ["veterano", "naginata"]   # o corte neles soa em placa
# os inimigos saíam uns 10% mais baixos que o Mukuro (256 px contra 281 na tela); o Jorge pediu do tamanho dele.
# Vale para desenho, altura do acerto e alcance do golpe.
const TAMANHO := 1.1
const GRAV := 3400.0
const VE := 760.0           # mvDetect
const DESISTE := 1300.0
const VOLTA_T := 2.0

# tipos (TYPES no HTML). sees: vê a Hotaru e às vezes vai atrás dela. light: golpe nele no preparo cancela.
# big: investida e pisão. combo: golpes seguidos. archer/thrower: atira parado. float: flutua.
const TIPOS := {
	"capanga": {"guarda": "5", "w": "NCw", "a": "NCa", "d": "NCd", "hp": 40, "dmg": 14, "spd": 240, "wind": 0.5, "reach": 185, "rec": 0.6, "sees": true, "light": true, "h": 250, "stride": 34,
		"golpes": ["rapido", "rapido", "estocada", "alto"]},
	"lanceiro": {"guarda": "0", "w": "NLw", "a": "NLa", "d": "NLd", "hp": 52, "dmg": 16, "spd": 190, "wind": 0.65, "reach": 285, "rec": 0.75, "sees": true, "light": true, "h": 255, "stride": 30,
		"golpes": ["estocada", "estocada", "rasteira"]},
	"samurai": {"guarda": "5", "w": "NSw", "a": "NSa", "d": "NSd", "jumper": true, "sprint": 2.4, "hp": 75, "dmg": 18, "spd": 250, "wind": 0.45, "reach": 205, "rec": 0.6, "h": 255, "stride": 32,
		"golpes": ["rapido", "pesado", "estocada", "alto"]},
	"veterano": {"w": "NVw", "a": "NVa", "d": "NVd", "big": true, "sprint": 3.3, "hp": 150, "dmg": 24, "spd": 200, "wind": 0.6, "reach": 235, "rec": 0.8, "combo": 2, "h": 285, "stride": 30,
		"golpes": ["pesado", "estocada", "rasteira", "alto"]},
	"lanceiroT": {"guarda": "0", "w": "NLw", "a": "NLa", "d": "NLd", "hp": 52, "dmg": 14, "spd": 0, "wind": 0.8, "reach": 0, "rec": 0.8, "light": true, "h": 255, "stride": 30, "archer": true, "thrower": true,
		"golpes": ["rapido"]},
	"arqueiro": {"guarda": "5", "w": "NQw", "a": "NQa", "d": "NQd", "hp": 44, "dmg": 12, "spd": 0, "wind": 0.7, "reach": 0, "rec": 0.8, "light": true, "h": 255, "stride": 30, "archer": true,
		"golpes": ["rapido"]},
	"brutamontes": {"w": "NBw", "a": "NBa", "d": "NBd", "big": true, "sprint": 3.8, "hp": 150, "dmg": 26, "spd": 170, "wind": 0.75, "reach": 250, "rec": 0.85, "sees": true, "combo": 2, "h": 330, "stride": 44, "swing": true,
		"golpes": ["pesado", "rapido", "pesado", "rasteira"]},
	# guarda: quadro do ataque com os dois pés no chão, usado quando o mob está parado (sem ela, o quadro 0 do andar)
	# mobs novos por chefe (folhas de 9 quadros: ataque 0-3 preparo, 4-5 golpe, 6-8 volta;
	# morte 0 dano, 1-2 atordoado, 3-8 queda). armadura: apanhar não interrompe.
	"rikishi": {"w": "NKw", "a": "NKa", "d": "NKd", "n": 9, "hp": 90, "dmg": 20, "spd": 200, "wind": 0.7, "reach": 210, "rec": 0.8, "h": 300, "stride": 40, "armadura": true, "sc": 1.3,
		"golpes": ["ombro"]},
	# mobs por chefe com folhas novas. Quem ainda não tem folha de ataque ou de morte usa o andar no lugar.
	"carregador": {"w": "Mcarw", "a": "Mcara", "d": "Mcard", "n": 9, "hp": 80, "dmg": 22, "spd": 170, "wind": 0.9, "reach": 220, "rec": 0.9, "h": 300, "stride": 36, "armadura": true, "arremessa": true,
		"golpes": ["pesado"]},
	"genin": {"w": "Mgenw", "a": "Mgena", "d": "Mgend", "n": 9, "hp": 40, "dmg": 10, "spd": 360, "wind": 0.5, "reach": 0, "rec": 0.35, "light": true, "h": 255, "stride": 28, "archer": true, "proj": "shuriken", "guarda": "8", "voo": "4",
		"golpes": ["rapido"]},
	"kunoichi": {"w": "Mkunw", "a": "Mkuna", "d": "Mkund", "n": 9, "hp": 50, "dmg": 15, "spd": 380, "wind": 0.6, "reach": 320, "rec": 0.5, "light": true, "h": 255, "stride": 28, "guarda": "8", "voo": "0",
		"golpes": ["estocada", "estocada", "rasteira"]},
	"rato": {"guarda": "0", "w": "Mratw", "a": "Mrata", "d": "Mratd", "n": 9, "jumper": true, "sprint": 2.6, "hp": 34, "dmg": 13, "spd": 320, "wind": 0.4, "reach": 175, "rec": 0.5, "light": true, "sees": true, "h": 220, "stride": 38, "ciclo": [3, 5], "voo": "5",
		"golpes": ["rapido", "rasteira"]},
	"gancho": {"guarda": "1", "w": "Mganw", "a": "Mgana", "d": "Mgand", "n": 9, "hp": 55, "dmg": 12, "spd": 210, "wind": 0.8, "reach": 300, "rec": 0.8, "h": 255, "stride": 32, "puxa": true,
		"golpes": ["estocada"]},
	"discipulo": {"guarda": "8", "w": "Mdisw", "a": "Mdisa", "d": "Mdisd", "n": 9, "jumper": true, "sprint": 2.4, "hp": 80, "dmg": 19, "spd": 250, "wind": 0.5, "reach": 225, "rec": 0.6, "h": 260, "stride": 34,
		"golpes": ["rapido", "pesado", "alto"]},
	"naginata": {"w": "Mnagw", "a": "Mnaga", "d": "Mnagd", "n": 9, "hp": 70, "dmg": 17, "spd": 210, "wind": 0.75, "reach": 290, "rec": 0.75, "h": 260, "stride": 34,
		"golpes": ["rasteira", "estocada", "rasteira"]},
	"monge": {"w": "Mmonw", "a": "Mmona", "d": "Mmond", "n": 9, "hp": 48, "dmg": 13, "spd": 0, "wind": 0.9, "reach": 0, "rec": 0.9, "light": true, "h": 260, "stride": 30, "archer": true, "proj": "orbe", "float": true, "ronda": 80.0,
		"golpes": ["rapido"]},
	"sombra": {"guarda": "7", "w": "Msomw", "a": "Msoma", "d": "Msomd", "n": 9, "hp": 70, "dmg": 20, "spd": 260, "wind": 0.55, "reach": 230, "rec": 0.65, "sees": true, "h": 265, "stride": 38, "ciclo": [3, 4], "voo": "7",
		"golpes": ["alto", "rapido", "estocada"]},
	"fantasma": {"w": "NGw", "a": "NGa", "d": "NGd", "hp": 90, "dmg": 22, "spd": 220, "wind": 0.55, "reach": 240, "rec": 0.7, "sees": true, "h": 300, "stride": 40, "float": true,
		"golpes": ["estocada", "alto", "pesado"]},
}

# golpes (MOVES no HTML): w preparo, r alcance, d dano, cor do aviso
const GOLPES := {
	"rapido": {"w": 0.6, "r": 1.0, "d": 0.8, "cor": Color("ffdc3c")},
	"pesado": {"w": 1.55, "r": 1.15, "d": 1.7, "cor": Color("ff2814"), "hv": true},
	"estocada": {"w": 1.1, "r": 1.7, "d": 1.1, "cor": Color("5aaaff"), "lg": true},
	"alto": {"w": 0.85, "r": 1.1, "d": 1.0, "cor": Color("cd82ff"), "hi": true},
	"rasteira": {"w": 0.95, "r": 1.25, "d": 1.0, "cor": Color("78ff96"), "sw": true},
	"ombro": {"w": 1.0, "r": 1.3, "d": 1.2, "cor": Color("ff8a2a"), "lg": true, "ombro": true},
	"arremesso": {"w": 1.0, "r": 1.0, "d": 1.0, "cor": Color("ff8a2a"), "hv": true, "barril": true},
	"investida": {"w": 1.0, "r": 1.0, "d": 1.3, "cor": Color("ff3c1e"), "ch": true, "hv": true},
	"pisao": {"w": 1.1, "r": 1.0, "d": 0.6, "cor": Color("ff3c1e"), "st": true, "hv": true},
}

const Q := preload("res://inimigos/quadros_inimigos.gd")
const QP := preload("res://inimigos/quadros_passagem.gd")   # parado e passagens: tools/sprites2d/exporta.py
const Q2 := preload("res://inimigos/quadros_lote2.gd")   # andar, golpe e queda de 8 desenhos: tools/sprites2d/exporta2.py
const FLECHA := preload("res://inimigos/flecha.tscn")
const MOEDA := preload("res://objetos/moeda.gd")
const BARRIL := preload("res://objetos/barril.gd")
const FLECHA_CHAO := preload("res://objetos/flecha_chao.gd")

@export var tipo := "samurai"
## volta 2 s depois de morrer; quem é invocado pelo menu some de vez
@export var volta := false
## luta em levas: só aparece quando a leva anterior acaba (objetos/luta.gd)
@export var leva := 1

@onready var sprite: Sprite2D = $Sprite

var T: Dictionary
var altura := 255.0         # para o golpe do Mukuro acertar
var vida := 75.0
var VIDA_MAX := 75.0
var estado := "parado"
var t := 0.0
var wt := 0.0
var golpe := {}
var nome_golpe := ""
var ultimos := ["", ""]
var cmb := 0
var lado := -1
var kb := 0.0
var flash := 0.0
var dist := 0.0
var alvo_h := false
var rcd := 0.0
var lado_mk := 0
var casa := Vector2.ZERO
var atravessa := false      # fantasma que passa pelas paredes (objetos/atravessa.gd)
var casa_id := ""             # "ky2/Capanga1": para lembrar que já foi vencido
var dorme := false             # vencido: fica guardado, invisível, até o próximo descanso
var extra := false             # chamado no meio da luta: não deixa moeda nem volta
var patrulha := 0.0
var pdir := 1
var andando := false
var morto_t := 0.0
var tempo := 0.0
var por_aparar := false
var acertou := false        # investida já acertou
var ccd := -1.0             # espera da investida
var scd := 0.0              # espera do pisão
var cd := -1.0              # espera do tiro (arqueiros)
var jcd := 1.0              # espera do pulo
var tcd := 0.8              # espera do barril (carregador)
var barril_dura := 0.0      # quanto o barril dele rola, e o dano (objetos/solta_barris.gd); 0 = o normal
var barril_dano := 0.0
var mexeu := 0.0            # > 0: andou há pouco (parado de pé não fica na pose de corrida)
var x_antes := 0.0
var mexia := false          # estava andando no quadro anterior
var muda_t := 9.0           # há quanto tempo começou a andar ou parou
var de_re := false          # o último passo foi para trás
var susto := 0.0            # acabou de ver o Mukuro: reage antes de correr
var estuda := 0.0           # mede a distância em guarda antes de atacar de novo
var estuda_dir := 0
var estuda_t := 0.0
var atira_no_ar := false    # ninja: pulo para trás jogando shuriken
var passeio := 0.0          # ninja: anda de lado entre um tiro e outro
var passeio_dir := 0
var no_ar := false
var vel := Vector2.ZERO
var cai_ataque := false     # pulou de cima para cair em cima do Mukuro
var notou := 0.0            # há quanto tempo o Mukuro está à vista (Máscara de kitsune)
var caiu := false           # caiu no buraco
var fase := 0.0
var alt_b := false          # lanceiro com o outro desenho (NLb)
var rapido := 1.0           # capanga apressado
var mk: CharacterBody2D
var ho: Node2D


func _dados() -> Dictionary:
	return TIPOS[tipo]


func _voz() -> String:
	return VOZ_DE.get(tipo, "inimigo")


func _ready() -> void:
	T = _dados()
	vida = T.hp
	VIDA_MAX = T.hp
	altura = T.h * T.get("sc", 1.0) * TAMANHO
	add_to_group("alvos")
	add_to_group("inimigos")
	add_to_group("reinicia")
	if owner != null and not volta:   # posto na sala; quem é invocado não tem dono e some de vez
		casa_id = owner.scene_file_path.get_file().get_basename() + "/" + str(owner.get_path_to(self))
	if casa_id != "" and Mapa.vencidos.has(casa_id):
		_dormir.call_deferred()
	casa = global_position
	fase = randf() * 6.0
	dist = T.stride * 9000.0   # longe do zero: ele também anda de costas
	if tipo == "capanga" and randf() < 0.3:
		rapido = 2.5
	if tipo == "lanceiro" and randf() < 0.5:
		alt_b = true
	mk = get_tree().get_first_node_in_group("mukuro")
	ho = get_tree().get_first_node_in_group("hotaru")
	if T.get("float", false):
		sprite.modulate.a = 0.85
	_mostrar()


func mira_hotaru() -> bool:
	return alvo_h and estado != "morto"


func _alvo() -> Node2D:
	return ho if alvo_h and ho != null else mk


func _process(delta: float) -> void:
	var dt := Impacto.dt(delta)
	if dt <= 0.0 or mk == null:
		_mostrar()
		return
	tempo += dt
	flash = maxf(0.0, flash - dt)
	rcd = maxf(0.0, rcd - dt)
	tcd = maxf(0.0, tcd - dt)
	jcd = maxf(0.0, jcd - dt)
	var passo_x := global_position.x - x_antes
	mexeu = 0.1 if absf(passo_x) > 0.2 else maxf(0.0, mexeu - dt)
	if absf(passo_x) > 0.2:
		de_re = passo_x * lado < 0.0
	muda_t = 0.0 if (mexeu > 0.0) != mexia else muda_t + dt
	mexia = mexeu > 0.0
	x_antes = global_position.x
	if estado == "morto":
		_morto(dt)
		_mostrar()
		return
	if estado == "preso":
		_mostrar()
		return
	if no_ar:
		_no_ar(dt)
		_mostrar()
		return
	# o chão sumiu embaixo (empurrado da beirada): cai
	if not T.get("float", false) and _chao(global_position.x, global_position.y) > global_position.y + 4.0:
		no_ar = true
		vel = Vector2(kb * 0.5, 0.0)
		_mostrar()
		return
	var dP: float = absf(mk.global_position.x - global_position.x)
	# contornou por trás de perto: vira e dá um golpe rápido (anti-truque do HTML)
	if not mk.morto and not T.get("archer", false):
		var sd := int(signf(mk.global_position.x - global_position.x))
		if sd == 0:
			sd = lado
		if lado_mk != 0 and sd != lado_mk and dP < 230.0 and absf(mk.global_position.y - global_position.y) < 150.0 and rcd <= 0.0 and (estado == "persegue" or (estado == "recupera" and t < 0.25)):
			lado = sd
			_preparar("rapido", 0.17)
			rcd = 1.6
		lado_mk = sd
	if estado == "investida":
		_investida(dt)
	elif T.get("archer", false) and estado in ["parado", "persegue", "mira"]:
		_arqueiro(dt)
	else:
		_estados(dt, dP)
	_empurrao(dt)
	_mostrar()


func _estados(dt: float, dP: float) -> void:
	match estado:
		"parado":
			_patrulhar(dt)
			notou = notou + dt if dP < VE and not mk.morto else 0.0
			if notou > (0.8 if Progresso.usa("kitsune") else 0.0):
				estado = "persegue"
				if TIPOS.has(tipo):
					susto = 0.18 + randf() * 0.14
				_escolher_alvo()
				Sons.tocar("kCloth3", 0.35, 60, 0.9)
		"persegue":
			if mk.morto:
				estado = "parado"
			elif not _pular():
				if not _grandalhao(dt, dP):
					_perseguir(dt, dP)
		"prepara":
			t -= dt
			if golpe.get("lg", false) and t > 0.12:
				_andar(-lado * 110.0 * dt)
			if t <= 0.0 and golpe.get("ch", false):
				estado = "investida"
				t = 0.85
				acertou = false
				Sons.cena("en_invest")
			elif t <= 0.0:
				estado = "golpe"
				t = 0.18
				if golpe.get("lg", false):
					kb = lado * (1500.0 if golpe.get("ombro", false) else 1100.0)
				if golpe.get("hv", false):
					Impacto.tremer(10.0)
				_golpear()
		"golpe":
			t -= dt
			if t <= 0.0:
				if golpe.get("barril", false):
					_soltar_barril()
				if T.has("combo") and cmb < T.combo - 1:
					cmb += 1
					var k := _sortear()
					_preparar(k, maxf(0.32, T.wind * GOLPES[k].w * 0.6))
				else:
					cmb = 0
					estado = "recupera"
					t = T.rec
		"recupera", "ferido":
			t -= dt
			if t <= 0.0:
				estado = "persegue"
				if TIPOS.has(tipo) and randf() < 0.55:
					estuda = 0.35 + randf() * 0.55
				_escolher_alvo()
				_depois_recuperar()
		"atordoado":
			t -= dt
			if t <= 0.0:
				estado = "recupera"
				t = 0.3


## chefes: o Yomikage some e reaparece do outro lado
func _depois_recuperar() -> void:
	pass


func _empurrao(dt: float) -> void:
	if kb != 0.0:
		_andar(kb * dt, true)
		kb *= pow(0.02, dt)
		if absf(kb) < 1.0:
			kb = 0.0


# ---------- chão (raio para baixo nas peças da sala) ----------

## altura do chão em x, procurando a partir de um pouco acima de y. INF = buraco.
func _chao(x: float, y: float) -> float:
	var q := PhysicsRayQueryParameters2D.create(Vector2(x, y - 40.0), Vector2(x, y + 2000.0))
	q.collision_mask = 1
	if mk != null:
		q.exclude = [mk.get_rid()]   # só as peças da sala
	var r := get_world_2d().direct_space_state.intersect_ray(q)
	return INF if r.is_empty() else r.position.y


## anda dx sem cair de beirada nem entrar em degrau (empurrão pode jogar da beirada)
func _andar(dx: float, empurrado := false) -> bool:
	if dx == 0.0:
		return false
	var nx := global_position.x + dx
	if atravessa:
		global_position.x = nx
		return true
	var frente := nx + signf(dx) * 40.0
	# parede na frente (raio na altura da cintura)
	var qp := PhysicsRayQueryParameters2D.create(global_position + Vector2(0, -60), Vector2(frente, global_position.y - 60.0))
	qp.collision_mask = 1
	if mk != null:
		qp.exclude = [mk.get_rid()]
	if not get_world_2d().direct_space_state.intersect_ray(qp).is_empty():
		if empurrado:
			kb = 0.0
		return false
	if T.get("float", false):
		var cf := _chao(frente, global_position.y)
		if cf < global_position.y - 30.0:
			return false
		global_position.x = nx
		return true
	var c := _chao(frente, global_position.y)
	if c < global_position.y - 30.0:
		return false   # degrau ou parede
	if c > global_position.y + 30.0 and not empurrado:
		return false   # beirada ou buraco: não anda para lá
	if not empurrado and Espinho.em(self, Vector2(frente, c)) and not Espinho.em(self, Vector2(global_position.x, c)):
		return false   # estacas: não pisa
	global_position.x = nx
	return true


func _no_ar(dt: float) -> void:
	vel.y += GRAV * dt
	var y0 := global_position.y
	# parede ou degrau na altura dos pés: sobe rente a ele e só avança depois de passar por cima
	var passo_x := vel.x * dt
	if passo_x != 0.0:
		var q := PhysicsRayQueryParameters2D.create(global_position + Vector2(0, -8), global_position + Vector2(passo_x + signf(passo_x) * 30.0, -8))
		q.collision_mask = 1
		if mk != null:
			q.exclude = [mk.get_rid()]
		if not get_world_2d().direct_space_state.intersect_ray(q).is_empty():
			passo_x = 0.0
	global_position += Vector2(passo_x, vel.y * dt)
	if atira_no_ar and vel.y > -200.0:
		atira_no_ar = false
		if not mk.morto and estado != "morto":
			lado = int(signf(mk.global_position.x - global_position.x)) if mk.global_position.x != global_position.x else lado
			_atirar()
	if vel.y > 0.0:
		var c := _chao(global_position.x, y0)
		if global_position.y >= c:
			global_position.y = c
			no_ar = false
			vel = Vector2.ZERO
			Efeitos.de(self).desenho("poeira", global_position, 0.5)
			if cai_ataque and not mk.morto:
				var d: Vector2 = mk.global_position - global_position
				if absf(d.x) < 130.0 and absf(d.y) < 90.0:
					mk.receber_golpe(roundf(T.dmg), int(signf(d.x)) if d.x != 0.0 else lado, {"quem": self, "hv": true})
			if estado != "morto":
				estado = "recupera"
				t = 0.4 if cai_ataque else 0.12   # pulo só para se mexer: volta logo a andar
			cai_ataque = false
			atira_no_ar = false
		elif global_position.y > Mapa.fundo():
			# caiu no buraco
			caiu = true
			no_ar = false
			Efeitos.de(self).numero(Vector2(global_position.x, Mapa.fundo() - 1600.0 if Mapa.fundo() <= 2500.0 else Mapa.fundo() - 700.0), "Caiu!", Color("e9dfc8"))
			_morrer()


## pula até o Mukuro numa plataforma, ou de cima dela em cima dele (enemyJump no HTML).
## No HTML só os leves pulavam; aqui todos os mobs pulam (pedido do Jorge, 22/12).
func _pular() -> bool:
	if jcd > 0.0 or mk.morto:
		return false
	var dy: float = global_position.y - mk.global_position.y   # positivo = Mukuro mais alto
	var dx: float = mk.global_position.x - global_position.x
	if dy > 110.0 and mk.is_on_floor() and absf(dx) < 560.0:
		var pk := minf(560.0, dy + 90.0)
		var vy := sqrt(2.0 * GRAV * pk)
		var tf := vy / GRAV + sqrt(2.0 * maxf(1.0, pk - dy) / GRAV)
		vel = Vector2(clampf(dx / tf, -720.0, 720.0), -vy)
		_saltar(dx)
		return true
	if dy < -110.0 and absf(dx) < 760.0 and _chao(global_position.x, global_position.y + 200.0) > global_position.y + 100.0:
		var sd := signf(dx) if dx != 0.0 else float(lado)
		var beira := 0.0
		while beira < 800.0 and _chao(global_position.x + sd * (beira + 20.0), global_position.y) <= global_position.y + 30.0:
			beira += 20.0
		if _chao(global_position.x + sd * (beira + 90.0), global_position.y) == INF:
			return false   # embaixo é buraco ou água: espera na beirada
		vel = Vector2(sd * minf(950.0, (beira + 90.0) / 0.3), -520.0)
		cai_ataque = true
		_saltar(dx)
		return true
	# leves e saltadores: de vez em quando atacam pulando em cima dele
	if (T.get("light", false) or T.get("jumper", false)) and absf(dy) < 60.0 and absf(dx) > 300.0 and absf(dx) < 560.0:
		if randf() < 0.45:
			return _salto_ate(mk.global_position.x - signf(dx) * 60.0, 190.0, true)
		jcd = 1.0 + randf()
	return false


## salto em arco até x, no chão que houver lá. Não pula se cairia em buraco ou em lugar alto demais.
func _salto_ate(x: float, altura_pulo: float, atacando := false) -> bool:
	var c := _chao(x, global_position.y - 340.0)
	if c == INF or c > global_position.y + 400.0 or c < global_position.y - 330.0:
		return false
	var sobe := global_position.y - c   # positivo = o destino é mais alto
	var pk := maxf(altura_pulo, sobe + 90.0)
	var tf := sqrt(2.0 * pk / GRAV) + sqrt(2.0 * maxf(1.0, pk - sobe) / GRAV)
	vel = Vector2(clampf((x - global_position.x) / tf, -1100.0, 1100.0), -sqrt(2.0 * GRAV * pk))
	cai_ataque = atacando
	_saltar(x - global_position.x)
	return true


## caminho fechado por degrau ou buraco: pula
func _pular_obstaculo(sd: float) -> bool:
	if jcd > 0.0:
		return false
	var y := global_position.y
	var perto := _chao(global_position.x + sd * 90.0, y - 340.0)
	if perto < y - 30.0:
		return perto > y - 330.0 and _salto_ate(global_position.x + sd * 110.0, 120.0)
	var d := 120.0
	while d <= 620.0:
		var c := _chao(global_position.x + sd * d, y)
		if absf(c - y) < 120.0:
			return _salto_ate(global_position.x + sd * (d + 50.0), 150.0)
		d += 40.0
	return false


func _saltar(dx: float) -> void:
	no_ar = true
	jcd = 2.4 + randf()
	lado = int(signf(dx)) if dx != 0.0 else lado
	Sons.tocar("jump", 0.3, 50, 0.9)


# ---------- comportamento ----------

func _patrulhar(dt: float) -> void:
	patrulha -= dt
	andando = false
	if T.spd <= 0 and not T.has("ronda"):
		lado = int(signf(mk.global_position.x - global_position.x)) if mk.global_position.x != global_position.x else lado
		return
	if patrulha < 0.0:
		var sp: float = T.get("ronda", T.spd * 0.35)
		lado = pdir
		andando = true
		var andou := _andar(pdir * sp * dt)
		if andou:
			dist += sp * dt
		if not andou or (pdir < 0 and global_position.x <= casa.x - 260.0) or (pdir > 0 and global_position.x >= casa.x + 260.0):
			pdir = -pdir
			patrulha = 0.4 + randf() * 0.9
		elif TIPOS.has(tipo) and not T.has("ronda") and randf() < dt * 0.22:
			patrulha = 0.5 + randf() * 0.8   # para no meio do caminho e olha em volta
			if randf() < 0.5:
				lado = -lado


## em guarda, sem tirar os olhos do Mukuro: avança, recua ou espera antes do próximo golpe
func _estudar(dt: float, d: float) -> void:
	estuda -= dt
	estuda_t -= dt
	if estuda_t <= 0.0:
		estuda_t = 0.2 + randf() * 0.25
		estuda_dir = [-1, -1, 0, 1].pick_random()
	if d < T.reach * TAMANHO * 0.6:
		estuda_dir = -1
	var passo: float = lado * estuda_dir * T.spd * 0.4 * dt
	if estuda_dir != 0 and _andar(passo):
		dist += estuda_dir * absf(passo)


func _perseguir(dt: float, dP: float) -> void:
	var dx: float = _alvo().global_position.x - global_position.x
	lado = int(signf(dx)) if dx != 0.0 else lado
	var mesma_altura: bool = absf(mk.global_position.y - global_position.y) < 120.0
	if susto > 0.0:
		susto -= dt
		return
	if estuda > 0.0 and mesma_altura and absf(dx) < 460.0:
		_estudar(dt, absf(dx))
		return
	estuda = 0.0
	# carregador: de longe joga o barril e espera o próximo; de perto, bate com ele
	if T.get("arremessa", false) and mesma_altura and absf(dx) > 380.0 and absf(dx) < 950.0:
		if tcd <= 0.0:
			_preparar("arremesso", T.wind)
			tcd = 3.2 + randf()
		return
	if absf(dx) > T.reach * TAMANHO * 0.82 or not mesma_altura:
		var corre: float = T.get("sprint", 1.0) if absf(dx) > 420.0 and mesma_altura else 1.0
		var passo: float = lado * T.spd * rapido * corre * dt
		if _andar(passo):
			dist += absf(passo)
		elif _pular_obstaculo(float(lado)):
			return
	else:
		var k := _sortear()
		_preparar(k, T.wind * GOLPES[k].w)
	if dP > DESISTE:
		estado = "parado"


## veterano e brutamontes: investida de longe e pisão em quem está na plataforma acima
func _grandalhao(dt: float, dP: float) -> bool:
	if not T.get("big", false):
		return false
	if ccd < 0.0:
		ccd = 1.5 + randf() * 2.0
	ccd -= dt
	scd -= dt
	var mesma: bool = absf(mk.global_position.y - global_position.y) < 60.0
	if ccd <= 0.0 and mesma and dP > 360.0 and dP < 1000.0:
		lado = int(signf(mk.global_position.x - global_position.x))
		_preparar("investida", 0.8)
		ccd = 4.0 + randf() * 2.0
		Impacto.tremer(6.0)
		Efeitos.de(self).desenho("poeira", global_position, 0.7)
		return true
	if scd <= 0.0 and global_position.y - mk.global_position.y > 100.0 and mk.is_on_floor() and dP < 300.0:
		_preparar("pisao", 0.7)
		scd = 4.5
		return true
	return false


func _investida(dt: float) -> void:
	t -= dt
	var passo := lado * 1000.0 * dt
	if _andar(passo):
		dist += absf(passo)
	else:
		t = 0.0
	if randf() < 0.8:
		Efeitos.de(self).faiscas(global_position - Vector2(lado * 60, 0), 2, Color("b9a58a"), 160, 0.35, 4, 200)
	var d: Vector2 = mk.global_position - global_position
	if not acertou and absf(d.x) < 115.0 and d.y < 60.0 and d.y > -200.0 and not mk.morto:
		acertou = true
		var res: String = mk.receber_golpe(roundf(T.dmg * 1.3), lado, {"quem": self, "hv": true, "empurra": 900.0})
		if res == "aparado":
			_aparado()
			return
	if t <= 0.0:
		estado = "recupera"
		t = 1.15
		kb = 0.0


## arqueiro e lanceiro arremessador: param, miram e atiram (archerAI no HTML)
func _arqueiro(dt: float) -> void:
	var dx: float = mk.global_position.x - global_position.x
	lado = int(signf(dx)) if dx != 0.0 else lado
	if cd < 0.0:
		cd = 1.0 + randf()
	cd -= dt
	if estado == "mira":
		t -= dt
		if t <= 0.0:
			estado = "parado"
			cd = 1.8 + randf() * 0.8
			if T.get("n", 6) == 9:
				estado = "golpe"   # mostra os quadros do arremesso e da volta
				t = 0.18
				golpe = {}
				nome_golpe = ""
			_atirar()
	elif not mk.morto and absf(dx) < 260.0 and jcd <= 0.0 and absf(mk.global_position.y - global_position.y) < 150.0 and _fugir_pulando():
		pass
	elif T.has("ronda") and (mk.morto or absf(dx) >= 1100.0 or cd > 0.0):
		_patrulhar(dt)   # monge: flutua de um lado para o outro entre um orbe e outro
	elif T.spd > 0 and not mk.morto and absf(dx) < 1100.0 and cd > 0.0:
		_ninja_anda(dt, absf(dx))
	elif T.spd > 0 and (mk.morto or absf(dx) >= 1100.0):
		_patrulhar(dt)
	elif absf(dx) < 1100.0 and not mk.morto and cd <= 0.0:
		estado = "mira"
		t = T.wind
		Sons.cena("en_arco")


## quem atira não deixa chegar perto: pula para trás; encurralado, pula por cima do Mukuro
func _fugir_pulando() -> bool:
	var longe := 420.0 if T.get("light", false) else 300.0
	for x in [global_position.x - lado * longe, mk.global_position.x + lado * longe]:
		var meio: float = (global_position.x + x) / 2.0
		var c := _chao(x, global_position.y)
		if absf(c - global_position.y) < 60.0 and _sem_parede(x) and _chao(meio, global_position.y) != INF:
			var frente := lado
			if _salto_ate(x, 260.0):
				lado = frente   # pula olhando para o Mukuro
				atira_no_ar = T.get("proj", "") == "shuriken"
				return true
	jcd = 0.5
	return false


func _sem_parede(x: float) -> bool:
	var q := PhysicsRayQueryParameters2D.create(global_position + Vector2(0, -60), Vector2(x, global_position.y - 60.0))
	q.collision_mask = 1
	if mk != null:
		q.exclude = [mk.get_rid()]
	return get_world_2d().direct_space_state.intersect_ray(q).is_empty()


## ninja: chega até a distância de tiro, recua se o Mukuro se aproxima e corre de lado entre os tiros
func _ninja_anda(dt: float, d: float) -> void:
	passeio -= dt
	if d > 720.0:
		passeio_dir = 1
	elif d < 400.0:
		passeio_dir = -1
	elif passeio <= 0.0:
		passeio_dir = [-1, 1, 0].pick_random()
		passeio = 0.35 + randf() * 0.4
	if passeio_dir == 0:
		return
	var sd := lado * passeio_dir
	if _andar(sd * T.spd * dt):
		dist += T.spd * dt
		lado = sd   # corre olhando para onde vai; vira para o Mukuro ao mirar
	elif not _pular_obstaculo(float(sd)):
		passeio_dir = 0


## carregador: o barril sai rolando pelo chão
func _soltar_barril() -> void:
	var b := Node2D.new()
	b.set_script(BARRIL)
	b.lado = lado
	b.dano = barril_dano if barril_dano > 0.0 else roundf(T.dmg)
	if barril_dura > 0.0:
		b.dura = barril_dura
	get_parent().add_child(b)
	b.global_position = global_position + Vector2(lado * 90.0, -1.0)
	b.reset_physics_interpolation()
	Impacto.tremer(8.0)
	Sons.tocar("impMed", 0.5, 40, 0.7)


func _atirar() -> void:
	VOZ.falar(self, _voz(), "ataque", 0.35)
	var arco: bool = not T.get("thrower", false)
	var proj: String = T.get("proj", "flecha" if arco else "lanca")
	var s := global_position + Vector2(lado * 60.0, -T.h * 0.75)
	if proj == "orbe":   # monge: bola de energia reta, que persegue um pouco
		var o := FLECHA.instantiate()
		o.tipo = "orbe"
		o.g = 0.0
		o.vel = (mk.global_position + Vector2(0, -150) - s).normalized() * 520.0
		o.segue = true
		o.tamanho = 0.48
		o.dano = roundf(T.dmg * 1.2)
		get_parent().add_child(o)
		o.global_position = s
		o.reset_physics_interpolation()
		Sons.cena("ch_orbe")
		return
	if proj == "shuriken":   # genin: três estrelas em leque
		for i in 3:
			var sh := FLECHA.instantiate()
			sh.tipo = "shuriken"
			sh.g = 0.0
			var an := (mk.global_position + Vector2(0, -140) - s).angle() + (i - 1) * 0.12
			sh.vel = Vector2.from_angle(an) * 1050.0
			sh.dano = roundf(T.dmg)
			get_parent().add_child(sh)
			sh.global_position = s
			sh.reset_physics_interpolation()
		Sons.cena("en_shuri")
		return
	var alvo: Vector2 = mk.global_position + Vector2(mk.velocity.x * (0.18 if arco else 0.25), -140.0)
	var sp := 1300.0 if arco else 950.0
	var g := 520.0 if arco else 900.0
	var tf := maxf(0.2, s.distance_to(alvo) / sp)
	var f := FLECHA.instantiate()
	f.tipo = proj
	f.g = g
	f.vel = Vector2((alvo.x - s.x) / tf, (alvo.y - s.y) / tf - 0.5 * g * tf)
	f.dano = roundf(T.dmg * 1.2)
	get_parent().add_child(f)
	f.global_position = s
	f.reset_physics_interpolation()
	Sons.cena("en_flecha" if arco else "en_shuri", 1.0, 1.0 if arco else 0.7)


## não repete o mesmo golpe três vezes seguidas (pickMove no HTML)
func _sortear() -> String:
	var lista: Array = T.golpes
	var k: String = lista[randi() % lista.size()]
	if k == ultimos[0] and ultimos[1] == k:
		for o in lista:
			if o != k:
				k = o
				break
	ultimos = [k, ultimos[0]]
	return k


func _preparar(k: String, tempo_preparo: float) -> void:
	nome_golpe = k
	golpe = GOLPES[k]
	estado = "prepara"
	wt = tempo_preparo
	t = wt
	Sons.cena("en_aviso")
	if ho != null and golpe.get("hv", false):
		ho.avisar()


func _escolher_alvo() -> void:
	# os mascarados (sees) veem a Hotaru: 40% das vezes vão atrás dela
	alvo_h = T.get("sees", false) and ho != null and ho.vida > 0 and randf() < 0.4


## o golpe sai (strike no HTML)
func _golpear() -> void:
	var fx := Efeitos.de(self)
	VOZ.falar(self, _voz(), "ataque", 0.7)
	if golpe.get("barril", false):
		return   # o barril sai no fim do golpe
	if golpe.get("st", false):
		# pisão: treme o chão; acerta quem está na plataforma logo acima
		Impacto.tremer(22.0)
		fx.desenho("poeira", global_position, 1.3)
		Sons.cena("en_forte")
		if mk.is_on_floor() and global_position.y - mk.global_position.y > 10.0 and absf(mk.global_position.x - global_position.x) < 380.0 and mk.inv <= 0.0:
			mk.ferir(10.0, int(signf(mk.global_position.x - global_position.x)) if mk.global_position.x != global_position.x else 1)
			fx.numero(mk.global_position + Vector2(0, -330), "Pisão!", Color("ff9b7a"))
		return
	var r: float = T.reach * TAMANHO * golpe.r + 40.0
	var dx: float = (mk.global_position.x - global_position.x) * lado
	var dy: float = mk.global_position.y - global_position.y
	# rasteira: pular por cima escapa
	if golpe.get("sw", false) and not mk.is_on_floor() and dy < -40.0 and dx > -40.0 and dx < r:
		fx.numero(mk.global_position + Vector2(0, -250), "Pulou!", Color("9fd3cf"))
		Sons.cena("en_golpe")
		return
	if dx > -40.0 and dx < r and dy > -230.0 and dy < 70.0:
		var mv: Dictionary = golpe.duplicate()
		mv["quem"] = self
		if golpe.get("ombro", false):
			mv["empurra"] = 1800.0   # o empurrão do Rikishi joga o Mukuro longe
		if T.get("puxa", false):
			mv["empurra"] = -900.0   # ladrão do gancho: puxa o Mukuro para perto
		var res: String = mk.receber_golpe(roundf(T.dmg * golpe.d), lado, mv)
		if estado == "morto":
			return   # o Contra-golpe de Mukade matou
		if res == "aparado":
			_aparado()
		elif res != "dano":
			Sons.cena("en_golpe")
		return
	if alvo_h and ho != null:
		var hx: float = (ho.global_position.x - global_position.x) * lado
		if hx > -40.0 and hx < r:
			ho.ferir()
			return
	Sons.cena("en_golpe")


func _aparado() -> void:
	estado = "atordoado"
	por_aparar = true
	t = 1.3
	kb = -lado * 400.0
	Efeitos.de(self).numero(global_position + Vector2(0, -altura - 70), "Atordoado!", Color("ffd36b"))


## golpe do Mukuro (hitEnemy no HTML)
func levar_golpe(dano: float, dir: int, pesado: bool, ponto: Vector2) -> void:
	if estado == "morto":
		return
	if estado == "parado" and Progresso.usa("kitsune"):
		dano *= 1.5
	vida -= dano
	kb = dir * 420.0
	flash = 0.1
	var fx := Efeitos.de(self)
	fx.desenho("corte_impacto", ponto, 0.52 if pesado else 0.38, dir)
	fx.numero(global_position + Vector2(randf_range(-20, 20), -altura - 30), str(roundi(dano)))
	Sons.acerto(pesado, "ac_arma" if tipo in DE_ARMADURA else "")
	if vida <= 0.0:
		_morrer()
		return
	VOZ.falar(self, _voz(), "dor", 0.6)
	if estado == "prepara" and T.get("light", false):
		estado = "recupera"   # os leves perdem o golpe se apanham no preparo
		t = 0.4
	elif estado in ["prepara", "golpe", "atordoado", "preso", "investida"] or T.get("armadura", false):
		pass
	elif estado != "mira" or T.get("light", false):
		estado = "ferido"
		t = 0.22


func atordoar(tt: float) -> void:
	if estado != "morto":
		estado = "atordoado"
		por_aparar = false
		t = tt


## finalizador do Mukuro: atordoado por golpe (Hotaru, Racha-terra), não por ter sido aparado
func pode_finalizar() -> bool:
	return estado == "atordoado" and not por_aparar


func prender() -> void:
	estado = "preso"
	kb = 0.0


func finalizar(dir: int) -> void:
	vida = 0.0
	kb = dir * 600.0
	flash = 0.1
	_morrer()


func _morrer() -> void:
	estado = "morto"
	t = 1.6 if T.get("n", 6) == 9 else 1.1   # tempo de cair inteiro antes de sumir
	morto_t = 0.0
	alvo_h = false
	Sons.cena("en_cai")
	VOZ.falar(self, _voz(), "morte")
	if ho != null:
		ho.acenar()
	_soltar_flecha()
	if not extra:
		_pagar()


## 2 de prata por inimigo comum, 10 por inimigo grande. Chefe: 1 de ouro. Baú não dá dinheiro.
func _pagar() -> void:
	if casa_id != "":
		Mapa.vencidos[casa_id] = true
	var grande: bool = T.get("big", false)
	MOEDA.soltar(get_parent(), global_position + Vector2(0, -90), 10 if grande else 2, false)


func _dormir() -> void:
	dorme = true
	estado = "morto"
	visible = false
	remove_from_group("alvos")
	remove_from_group("inimigos")
	set_process(false)
	set_physics_process(false)
	add_to_group("dormindo")


## caiu na água: vale como vencido
func afogar() -> void:
	if estado != "morto" and not extra:
		_pagar()
	estado = "morto"
	if casa_id == "" or extra:
		queue_free()
	else:
		_dormir()


## o Mukuro descansou: os vencidos desta sala voltam
func acordar() -> void:
	dorme = false
	visible = true
	remove_from_group("dormindo")
	add_to_group("alvos")
	add_to_group("inimigos")
	set_process(true)
	set_physics_process(true)
	reiniciar()


## flechas da Yumi caem de inimigos (regra do Jorge). Chances minhas: arqueiro 60%, os outros 12%.
## Só cai se o Mukuro já tem o arco. Chefes não passam por aqui (têm o próprio _morrer).
func _soltar_flecha() -> void:
	if not Progresso.tem_arco():
		return
	if randf() >= (0.6 if tipo == "arqueiro" else 0.12):
		return
	var f := Node2D.new()
	f.set_script(FLECHA_CHAO)
	get_parent().add_child(f)
	f.global_position = global_position + Vector2(0, -60)


func _morto(dt: float) -> void:
	# a fumaça sobe quando o corpo começa a sumir (último 0,5 s)
	if t > 0.5 and t - dt <= 0.5 and not caiu:
		Efeitos.de(self).desenho("morte_sombra", global_position, altura * 1.1 / 812.0, lado)
	t -= dt
	morto_t += dt
	if no_ar and not caiu:
		_no_ar(dt)
	elif caiu:
		global_position.y += 900.0 * dt
	if t <= -VOLTA_T:
		if volta:
			reiniciar()
		elif extra or casa_id == "":
			queue_free()
		else:
			_dormir()


func reiniciar() -> void:
	global_position = casa
	vida = VIDA_MAX
	estado = "parado"
	t = 0.0
	kb = 0.0
	alvo_h = false
	no_ar = false
	caiu = false
	modulate.a = 1.0


# ---------- desenho (enemyFrame no HTML) ----------

func _quadro() -> String:
	var passagem := _passagem()
	if passagem != "":
		return passagem
	var novo := _lote2()
	if novo != "":
		return novo
	var a: String = T.a
	var w: String = T.w
	var d: String = T.d
	if alt_b:
		# lanceiro com o outro desenho: ataque e morte na folha NLb
		match estado:
			"prepara":
				return "NLbA%d" % mini(2, int((1.0 - t / wt) * 3.2))
			"golpe":
				return "NLbA3" if t > 0.09 else "NLbA4"
			"recupera":
				return "NLbA5" if t > T.rec - 0.15 else "NLa0"
			"morto":
				return "NLbD%d" % mini(5, int(morto_t * 9.0))
			"ferido", "atordoado", "preso":
				return "NLbA0"
	if T.get("n", 6) == 9:
		return _quadro9(a, w, d)
	# parado de pé: guarda, em vez de congelar no meio de um passo
	var de_pe: String = a + T.guarda if T.has("guarda") else w + "0"
	if no_ar and estado != "morto":
		return a + "3" if cai_ataque and vel.y > 0.0 else w + "2"
	match estado:
		"prepara":
			return a + str(mini(2, int((1.0 - t / wt) * 3.2)))
		"golpe":
			return a + ("3" if t > 0.09 else "4")
		"recupera":
			return a + "5" if t > T.rec - 0.15 else de_pe
		"ferido":
			return d + "0"
		"atordoado", "preso":
			return d + "1"
		"morto":
			return d + str(mini(5, int(morto_t * 9.0)))
		"mira":
			return a + str(mini(2, int((1.0 - t / T.wind) * 3.0)))
		"investida":
			return w + str(int(dist / (T.stride * 0.8)) % 6)
		"persegue", "parado":
			return w + str(int(dist / T.stride) % 6) if mexeu > 0.0 else de_pe
	return de_pe


## folhas de 9 quadros dos mobs novos
func _quadro9(a: String, w: String, d: String) -> String:
	if no_ar and estado != "morto":
		if atira_no_ar:
			return a + "3"
		return a + "4" if cai_ataque and vel.y > 0.0 else w + str(T.get("voo", "2"))
	var ciclo: Array = T.get("ciclo", [0, 9])
	var anda: String = w + str(ciclo[0] + int(dist / T.stride) % int(ciclo[1]))
	# parado de pé: guarda, em vez de congelar no meio de um passo de corrida
	var de_pe: String = a + T.guarda if T.has("guarda") else w + "0"
	match estado:
		"prepara":
			return a + str(mini(3, int((1.0 - t / wt) * 4.2)))
		"golpe":
			return a + ("4" if t > 0.09 else "5")
		"recupera":
			return a + str(6 + mini(2, int((1.0 - t / T.rec) * 3.0)))
		"ferido":
			return d + "0"
		"atordoado", "preso":
			return d + str(1 + int(tempo * 4.0) % 2)
		"morto":
			# leva o golpe, dobra e cai: antes ia direto de pé para de joelhos, e parecia encolher
			return d + ["0", "2", "3", "4", "5", "6", "7", "8"][mini(int(T.get("cai", 7)), int(morto_t * 10.0))]   # cai: último quadro da queda (mini chefes cuja folha estraga no fim)
		"mira":
			return a + str(mini(3, int((1.0 - t / T.wind) * 4.0)))
		"persegue", "investida":
			return anda if mexeu > 0.0 else de_pe
		"parado":
			return anda if mexeu > 0.0 else de_pe
	return de_pe


const PARADO_T := [0.34, 0.26, 0.36, 0.26]

## parado respirando (p0-p3) e os desenhos entre uma ação e outra; "" = segue a folha antiga.
## Só troca o desenho: os tempos de preparo, golpe e volta são os mesmos.
func _passagem() -> String:
	var p: String = T.w + "_p"
	if no_ar or estado == "morto" or not QP.QUADROS.has(p + "0"):
		return ""
	var ordem: Array = [0, 1, 3] if T.w in ["NBw", "NKw"] else [0, 1, 2, 3]   # nestes dois o terceiro desenho muda a roupa
	var ciclo := 0.0
	for k in ordem.size():
		ciclo += PARADO_T[k]
	var u := fmod(tempo + fase, ciclo)
	var parado: String = p + "0"
	for k in ordem.size():
		if u < PARADO_T[k]:
			parado = p + str(ordem[k])
			break
		u -= PARADO_T[k]
	if T.w == "NBw":   # as passagens dele saíram sem as mangas: ficam só os desenhos de parado
		return parado if estado == "sp" or (estado in ["parado", "persegue", "investida"] and mexeu <= 0.0) or (estado == "recupera" and 1.0 - t / T.rec > 0.75) else ""
	var arco: bool = T.w == "NQw"
	var golpe8: bool = Q2.QUADROS.has(T.w + "_g0") and not alt_b and not T.has("thrower")
	match estado:
		"parado", "persegue", "investida":
			if mexeu > 0.0:
				return p + "4" if muda_t < 0.11 and not de_re and not arco and estado != "investida" else ""
			return p + "5" if muda_t < 0.17 and not de_re and not arco else parado
		"sp":
			return parado
		"prepara":
			return p + "6" if not alt_b and not arco and 1.0 - t / wt < 0.2 else ""
		"mira":
			var f: float = 1.0 - t / T.wind
			if arco:
				return ""
			return p + "6" if f < 0.2 and not T.has("thrower") else ""
		"recupera":
			var f: float = 1.0 - t / T.rec
			if golpe8 and f < (0.55 if arco else 0.6):
				return ""
			if arco:
				return p + "7" if f < 0.8 else parado
			if alt_b or T.has("thrower"):
				return "" if t > T.rec - 0.15 else parado
			if f > 0.68:
				return p + "7"
			return T.a + "5" if T.get("n", 6) != 9 else ""
	return ""


## andar, golpe e queda com 8 desenhos; "" = este mob ainda não tem a folha e segue a antiga.
## Os tempos são os mesmos de antes: a queda de 8 desenhos dura o que durava a de 6.
func _lote2() -> String:
	var w: String = T.w
	if estado == "morto" or estado in ["ferido", "atordoado", "preso"]:
		if alt_b or not Q2.QUADROS.has(w + "_d0"):
			return ""
		var bruto: bool = w == "NBw"   # nele o primeiro desenho saiu sem as mangas e os dois últimos já queimando
		if estado == "morto":
			var k := mini(7, int(morto_t * 12.0))
			return w + "_d%d" % (clampi(k, 1, 5) if bruto else k)
		if estado == "ferido":
			return w + ("_d1" if bruto else "_d0")
		return w + "_d1" if bruto or int(tempo * 3.0) % 2 == 0 else w + "_d0"
	if no_ar:
		return ""
	match estado:
		"prepara", "mira", "golpe", "recupera":
			if alt_b or T.has("thrower") or not Q2.QUADROS.has(w + "_g0"):
				return ""
			match estado:
				"prepara":
					return w + "_g%d" % mini(3, int((1.0 - t / wt) * 4.2))
				"mira":
					return w + "_g%d" % mini(4, int((1.0 - t / T.wind) * 6.0))
				"golpe":
					return w + ("_g4" if t > 0.09 else "_g5")
			var f: float = 1.0 - t / T.rec
			if T.has("archer"):
				return w + ("_g5" if f < 0.18 else ("_g6" if f < 0.36 else "_g7"))
			return w + ("_g6" if f < 0.3 else "_g7")
		"persegue", "parado", "investida":
			if mexeu <= 0.0 or not Q2.QUADROS.has(w + "_a0"):
				return ""
			if T.get("float", false):   # quem flutua não dá passo: o pano ondula no tempo
				return w + "_a%d" % (int((tempo + fase) * 9.0) % 8)
			# a volta completa (dois passos) cobre o mesmo chão de antes; quem dava passo curto demais patinava
			var volta: float = maxf(float(T.stride) * (T.ciclo[1] if T.has("ciclo") else T.get("n", 6)), float(T.h) * 0.8)
			if estado == "investida":
				volta *= 0.8
			return w + "_a%d" % (int(dist * 8.0 / volta) % 8)
	return ""


func _mostrar() -> void:
	var nome := _quadro()
	var novo: bool = Q2.QUADROS.has(nome)
	var passagem: bool = novo or QP.QUADROS.has(nome)
	if not passagem and not Q.QUADROS.has(nome):
		nome = T.w + "0"
	var q: Array = Q2.QUADROS[nome] if novo else (QP.QUADROS[nome] if passagem else Q.QUADROS[nome])
	sprite.texture = load("res://assets/inimigos/%s.webp" % q[5])
	sprite.region_rect = Rect2(q[0], q[1], q[2], q[3])
	sprite.offset = Vector2(-q[4], -q[3] - (q[6] if passagem else 0.0))
	sprite.scale = Vector2(ESCALA * lado, ESCALA) * T.get("sc", 1.0) * TAMANHO   # sc: mobs novos desenhados maiores
	if not passagem and q.size() > 6 and estado == "morto":
		sprite.scale *= q[6]   # a folha desenha o corpo caído menor que em pé
	# fantasma flutua; brutamontes inclina o corpo no golpe (swing)
	sprite.position.y = sin(tempo * 2.2 + fase) * 12.0 if T.get("float", false) and estado != "morto" else 0.0
	sprite.rotation = 0.0
	if T.get("swing", false) and estado in ["prepara", "golpe"]:
		sprite.rotation = (-0.12 if estado == "prepara" else 0.28) * lado
	var base_a := 0.85 if T.get("float", false) else 1.0
	modulate.a = clampf(t / 0.5, 0.0, 1.0) if estado == "morto" else 1.0
	sprite.modulate.a = base_a
	var m := sprite.material as ShaderMaterial
	if flash > 0.0:
		m.set_shader_parameter("cor", Color.WHITE)
		m.set_shader_parameter("quanto", 0.3)
	elif estado == "prepara" or estado == "mira":
		var cor: Color = golpe.cor if estado == "prepara" else Color("ffdc3c")
		var dur := wt if estado == "prepara" else float(T.wind)
		m.set_shader_parameter("cor", cor)
		# na roupa preta do arqueiro o amarelo somado parecia erro de cor (QA, item 8): a mira brilha bem menos
		m.set_shader_parameter("quanto", minf(0.3, (1.0 - t / dur) * 0.34) if estado == "prepara" else minf(0.07, (1.0 - t / dur) * 0.08))
	elif estado == "atordoado":
		m.set_shader_parameter("cor", Color("ffd040"))
		m.set_shader_parameter("quanto", 0.25 + sin(tempo * 12.0) * 0.15)
	else:
		m.set_shader_parameter("quanto", 0.0)
