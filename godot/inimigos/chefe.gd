extends "res://inimigos/inimigo.gd"
## Chefes como no HTML: TYPES.sumo/ninja/assassino/rival/feiticeiro, bossAI, bossStrike, bossAfterRecover,
## spStart/spEnd, shadowUp, yomiPhase2, oiwaQuake. Na sala de teste não há arena: o chefe para nas paredes.
## Atordoam sozinhos a 50% e a 20% da vida (não dá para finalizar chefe); a 50% vestem as sombras
## (mais fortes e mais rápidos).

const RAIO := preload("res://inimigos/raio.gd")
const ONDA := preload("res://objetos/onda.tscn")
const CENA := preload("res://inimigos/inimigo.tscn")

# números do HTML já com o ajuste que o HTML aplica aos chefes (spd ×1,25, wind ×0,82, rec ×0,75;
# feiticeiro: spd ×1,6, wind ×0,7)
const CHEFES := {
	"sumo": {"nome": "Ōiwa, o Monte Amaldiçoado", "w": "NOw", "a": "NOa", "d": "NOd", "n": 9, "hp": 520, "dmg": 30, "spd": 287.5, "wind": 0.574, "reach": 250, "rec": 0.7125, "h": 360, "stride": 46, "shock": true},
	"ninja": {"nome": "Kagerō, a Sombra de Himeji", "w": "NNw", "a": "NNa", "d": "NNd", "n": 9, "hp": 460, "dmg": 20, "spd": 600, "wind": 0.279, "reach": 230, "rec": 0.375, "combo": 3, "h": 290, "stride": 52, "dash": true},
	"assassino": {"nome": "Mukade, o Assassino dos Becos", "w": "NAw", "a": "NAa", "d": "NAd", "n": 9, "hp": 560, "dmg": 24, "spd": 525, "wind": 0.3116, "reach": 210, "rec": 0.4125, "combo": 3, "h": 290, "stride": 40, "dash": true},
	"rival": {"nome": "Ryūga, o Samurai Rival", "w": "NRw", "a": "NRa", "d": "NRd", "n": 9, "hp": 700, "dmg": 32, "spd": 412.5, "wind": 0.3936, "reach": 340, "rec": 0.45, "combo": 2, "h": 310, "stride": 40},
	"feiticeiro": {"nome": "Yomikage, o Feiticeiro", "w": "NYw", "a": "NYa", "d": "NYd", "n": 9, "hp": 1000, "dmg": 24, "spd": 544, "wind": 0.385, "reach": 950, "rec": 0.4125, "h": 330, "stride": 60, "ranged": true, "blink": true},
}

var mv := ""                # golpe especial em andamento
var ms := 0                 # etapa do golpe especial
var mt := 0.0
var acertou_sp := false
var pousou := false
var destino := 0.0
var fr := ""                # quadro forçado pelo golpe especial
var wy := 0.0               # altura do desenho acima do chão
var rot := 0.0
var esconde := false
var alfa := 1.0
var tel := false            # brilho de aviso
var stag := 0               # atordoamentos de chefe já usados (50% e 20%)
var sombra := false
var sombra_t := 0.0
var barra: CanvasLayer


func _dados() -> Dictionary:
	var d: Dictionary = CHEFES[tipo].duplicate()
	d["golpes"] = ["rapido"]
	return d


func _ready() -> void:
	super()
	add_to_group("chefes")
	estado = "persegue"
	cd = 1.2
	_criar_barra()


var _apresentou := false   # a fala de entrada, quando o Mukuro chega perto
# a conversa de antes da luta ainda não aconteceu (objetos/cena.gd, gatilho chefe_antes): fica parado,
# de frente para o Mukuro, sem atacar, sem apanhar e sem a voz de entrada. soltar_cena() começa a luta.
var espera_cena := false


func _voz() -> String:
	return tipo


func _fase2() -> bool:
	return vida < VIDA_MAX * 0.5


func _process(delta: float) -> void:
	# soltou o Mukuro se saiu do golpe de agarrar
	if mk != null and mk.agarrado != null and mk.agarrado.e == self and estado != "sp":
		mk.agarrado = null
	if espera_cena:
		estado = "parado"
		if mk != null and absf(mk.global_position.x - global_position.x) > 8.0:
			lado = 1 if mk.global_position.x > global_position.x else -1
		tempo += delta
		barra.visible = false
		_mostrar()
		return
	if not _apresentou and mk != null and not mk.morto and mk.global_position.distance_to(global_position) < 1000.0:
		_apresentou = true
		VOZ.falar(self, tipo, "entrada")
	if sombra:
		sombra_t += Impacto.dt(delta)
	super(delta)
	if barra != null:
		barra.get_child(0).queue_redraw()


## acabou a conversa: a luta começa como se a sala tivesse acabado de abrir
func soltar_cena() -> void:
	if not espera_cena:
		return
	espera_cena = false
	estado = "persegue"
	cd = 1.2
	barra.visible = true


func _estados(dt: float, dP: float) -> void:
	if estado == "sp":
		_especial(dt)
		return
	# chefe não desiste: longe na arena, continua vindo atrás (inimigo comum perde o Mukuro de vista)
	if estado == "parado" and not mk.morto:
		estado = "persegue"
	# a espera do especial corre também na recuperação (no HTML só corria perseguindo, e o Yomikage,
	# que alcança de longe, quase nunca perseguia)
	if estado == "recupera" or estado == "golpe":
		cd -= dt
	if estado == "persegue" and not mk.morto:
		cd -= dt
		if cd <= 0.0 and _escolher_especial():
			return
	super(dt, dP)


## os chefes têm os próprios golpes para alcançar quem está no alto
func _pular() -> bool:
	return false


## a Kagerō salta de um telhado para outro; o Ryūga vence os degraus do arco da ponte
func _pular_obstaculo(sd: float) -> bool:
	return super(sd) if tipo in ["ninja", "rival"] else false


## o recuo de um golpe não derruba o chefe da beirada
func _andar(dx: float, empurrado := false) -> bool:
	var andou := super(dx, false)
	if empurrado and not andou:
		kb = 0.0
	return andou


func _sortear() -> String:
	return "rapido"


# ---------- golpes especiais (bossAI no HTML) ----------

func _escolher_especial() -> bool:
	var d: float = absf(mk.global_position.x - global_position.x)
	var acima: float = global_position.y - mk.global_position.y
	match tipo:
		"sumo":
			# no HTML a cabeçada só saía de longe (> 560) e quase nunca acontecia;
			# aqui, de perto, ele sorteia meio a meio entre pisão e cabeçada (pedido do Jorge)
			if acima > 90.0 and mk.is_on_floor():
				_comecar("stomp")
				return true
			if d > 260.0 and (d >= 560.0 or randf() < 0.5):
				_comecar("head")
				return true
			_comecar("stomp")
			return true
		"rival":
			if acima > 160.0 and d < 950.0:
				_comecar("shoryu")
				return true
			if d > 200.0:
				_comecar("wave")
				return true
		"ninja", "assassino":
			if acima > 160.0:
				_shuriken()
				cd = 1.3 + randf() * 0.6
				return false
			if tipo == "ninja":
				_comecar("smoke")
				return true
			if d < 700.0:
				_comecar("grab")
				return true
		"feiticeiro":
			_comecar("thunder" if randf() < (0.6 if _fase2() else 0.45) else "orbs")
			return true
	return false


func _comecar(k: String) -> void:
	estado = "sp"
	mv = k
	mt = 0.0
	ms = 0
	kb = 0.0
	acertou_sp = false
	pousou = false
	lado = int(signf(mk.global_position.x - global_position.x)) if mk.global_position.x != global_position.x else lado
	Sons.cena("en_aviso", 1.3, 0.85)
	VOZ.falar(self, tipo, "ataque", 0.75)
	if ho != null:
		ho.avisar()


func _fim(rec: float) -> void:
	estado = "recupera"
	t = rec
	mv = ""
	fr = ""
	esconde = false
	wy = 0.0
	rot = 0.0
	alfa = 1.0
	tel = false
	cd = ((0.8 if _fase2() else 1.3) + randf() * 0.7) * (0.7 if tipo == "feiticeiro" else 1.0)


func _sobe(acima_max: float) -> bool:
	# Mukuro na altura do golpe (P.y - e.y < acima_max no HTML)
	return global_position.y - mk.global_position.y < acima_max


func _especial(dt: float) -> void:
	mt += dt
	kb = 0.0
	var tt := mt
	var dano: float = T.dmg
	var fx := Efeitos.de(self)
	var dx: float = mk.global_position.x - global_position.x
	match mv:
		"head":   # cabeçada voadora do Ōiwa
			if ms == 0:
				fr = "NOc" + str(mini(2, int(tt * 5.0)))
				tel = true
				if tt > 0.6:
					ms = 1
					mt = 0.0
					tel = false
					Sons.cena("ch_dash")
					Impacto.tremer(8.0)
					fx.faiscas(global_position, 16, Color("b9a58a"), 400, 0.5, 6, 300)
			elif ms == 1:
				fr = "NOc3" if tt < 0.1 else "NOc" + str(4 + int(tt * 8.0) % 2)
				wy = 30.0 + sin(minf(1.0, tt * 2.5) * PI) * 40.0
				var bateu := not _andar(lado * 1500.0 * dt)
				if randf() < 0.8:
					fx.faiscas(global_position + Vector2(-lado * 120, -wy - 90), 1, Color(1, 0.94, 0.86, 0.5), 300, 0.35, 10, 0)
				if not acertou_sp and absf(dx) < 170.0 and _sobe(230.0):
					acertou_sp = mk.golpe_chefe(dano * 1.4, lado, self)
					if acertou_sp:
						mk.velocity.x = lado * 900.0
				if estado != "sp":
					return
				if bateu:
					ms = 2
					mt = 0.0
					Impacto.tremer(24.0)
					get_tree().call_group("cargas", "cair")
					Sons.cena("ch_onda")
					fx.faiscas(global_position + Vector2(lado * 120, -150), 30, Color("d8c8a8"), 600, 0.6, 7, 500)
					fx.numero(global_position + Vector2(0, -altura - 70), "Atordoado!", Color("ffd36b"))
			else:
				rot = 0.0
				wy = maxf(0.0, 40.0 - tt * 200.0)
				fr = "NOc8"
				_andar(-lado * 260.0 * dt * maxf(0.0, 1.0 - tt * 2.0))
				if tt > 1.1:
					_fim(0.3)
		"stomp":   # pisão do Ōiwa: o chão treme
			if ms == 0:
				fr = "NOp" + str(mini(3, int(tt / 0.85 * 4.0)))
				tel = true
				if randf() < 0.7:
					fx.faiscas(global_position + Vector2(lado * 90, 0), 2, Color("b9a58a"), 160, 0.35, 4, 200)
				if tt > 0.85:
					ms = 1
					mt = 0.0
					tel = false
					wy = 0.0
					_tremor()
			else:
				fr = "NOp" + str(4 if tt < 0.2 else mini(8, 5 + int((tt - 0.2) * 7.0)))
				if tt > 0.75:
					_fim(0.7)
		"smoke":   # Kagerō: bomba de fumaça e corte do alto
			if ms == 0:
				fr = "NNf" + ("1" if tt < 0.13 else "2")
				if tt > 0.25:
					ms = 1
					mt = 0.0
					Sons.cena("ch_some")
					fx.desenho("fx_fumaca_sombra", global_position, altura * 1.15 / 480.0)
					esconde = true
			elif ms == 1:
				esconde = true
				if tt > 0.45:
					ms = 2
					mt = 0.0
					var nx: float = mk.global_position.x + mk.velocity.x * 0.15
					var c := _chao(nx, mk.global_position.y)
					if c != INF:
						global_position = Vector2(nx, c)
					lado = mk.lado
					esconde = false
					wy = 520.0
					Sons.tocar("kCloth3", 0.5, 40, 1.2)
			elif ms == 2:
				fr = "NNf" + ("4" if tt < 0.25 else "5")
				wy = 520.0 + sin(tt * 20.0) * 6.0
				tel = true
				_andar(dx * minf(1.0, dt * 2.5))
				if tt > 0.5:
					ms = 3
					mt = 0.0
					Sons.cena("ch_dash", 1.0, 1.15)
			else:
				tel = false
				fr = "NNf6" if wy > 0.0 else "NNf7"
				wy = maxf(0.0, 520.0 - tt * 3400.0)
				if wy == 0.0 and not acertou_sp:
					acertou_sp = true
					Impacto.tremer(14.0)
					fx.faiscas(global_position, 22, Color("e0e0f0"), 600, 0.4, 5, 400)
					if absf(dx) < 150.0 and _sobe(260.0):
						mk.golpe_chefe(dano * 1.3, int(signf(dx)) if dx != 0.0 else 1, self)
				if estado == "sp" and tt > 0.55:
					_fim(0.55)
		"wave":   # Ryūga: corte que solta onda de energia (duas na fase 2)
			var n := 2 if _fase2() else 1
			if ms < n * 2:
				if ms % 2 == 0:
					fr = "NRo" + str(mini(4, int(tt / (0.35 if ms > 0 else 0.6) * 5.0)))
					tel = true
					if tt > (0.35 if ms > 0 else 0.6):
						ms += 1
						mt = 0.0
						tel = false
						Impacto.tremer(10.0)
						Sons.cena("ch_onda", 0.9, 1.1)
						var o := ONDA.instantiate()
						o.lado = lado
						o.inimiga = true
						o.dano = roundf(dano * 1.1)
						o.vel = 900.0
						o.dura = 3.0
						get_parent().add_child(o)
						o.global_position = global_position + Vector2(lado * 140, 0)
						o.reset_physics_interpolation()
				else:
					fr = "NRo" + str(5 + mini(3, int(tt * 13.0)))
					if tt > 0.3:
						ms += 1
						mt = 0.0
			else:
				_fim(0.6)
		"shoryu":   # Ryūga: avança e sobe cortando em arco
			if ms == 0:
				fr = "NRs" + ("0" if tt < 0.22 else "1")
				tel = true
				if randf() < 0.8:
					fx.faiscas(global_position + Vector2(lado * 90, -40), 1, Color(0.59, 0.84, 1, 0.8), 200, 0.35, 7, 0)
				if tt > 0.45:
					ms = 1
					mt = 0.0
					tel = false
					Impacto.tremer(8.0)
					Sons.cena("ch_dash", 1.0, 1.1)
					fx.faiscas(global_position, 18, Color("cfeaff"), 520, 0.45, 6, 420)
			elif ms == 1:
				fr = "NRs" + str(mini(5, 2 + int(tt * 10.0)))
				wy = 430.0 * minf(1.0, tt / 0.42)
				_andar(lado * 1150.0 * dt)
				fx.faiscas(global_position + Vector2(lado * 110, -wy - 170), 1, Color(0.67, 0.88, 1, 0.75), 260, 0.3, 16, 0)
				var rel: float = global_position.y - mk.global_position.y
				if not acertou_sp and absf(dx) < 195.0 and rel > wy - 110.0 and rel < wy + 380.0:
					acertou_sp = mk.golpe_chefe(dano * 1.25, lado, self)
					if acertou_sp:
						mk.velocity = Vector2(lado * 620.0, -520.0)
				if estado != "sp":
					return
				if tt > 0.42:
					ms = 2
					mt = 0.0
			else:
				fr = "NRs" + ("6" if wy > 0.0 else ("7" if tt < 0.52 else "8"))
				wy = maxf(0.0, 430.0 * (1.0 - tt / 0.45))
				_andar(lado * 320.0 * dt)
				if wy == 0.0 and not pousou:
					pousou = true
					Impacto.tremer(12.0)
					Sons.tocar("impSoft", 0.6, 40, 0.8)
					fx.faiscas(global_position, 20, Color("b9a58a"), 560, 0.45, 6, 460)
				if tt > 0.6:
					_fim(0.65)
		"grab":   # Mukade: passa por você e agarra
			if ms == 0:
				fr = "NAg0"
				tel = true
				if tt > 0.3:
					ms = 1
					mt = 0.0
					tel = false
					destino = mk.global_position.x + lado * 200.0
					Sons.cena("ch_dash")
			elif ms == 1:
				fr = "NAg" + str(1 + int(tt * 12.0) % 3)
				alfa = 0.55
				var s := signf(destino - global_position.x)
				var andou := _andar(s * 1700.0 * dt)
				if randf() < 0.9:
					fx.faiscas(global_position + Vector2(0, -150), 1, Color(0.16, 0.08, 0.24, 0.35), 0, 0.25, 40, 0)
				if not andou or signf(destino - global_position.x) != s or tt > 0.6:
					ms = 2
					mt = 0.0
					alfa = 1.0
					var nd := int(signf(mk.global_position.x - global_position.x))
					lado = nd if nd != 0 else -lado
			elif ms == 2:
				fr = "NAg" + ("4" if tt < 0.12 else "5")
				if tt < 0.22:
					_andar(lado * 600.0 * dt)
				dx = mk.global_position.x - global_position.x
				if not acertou_sp and tt < 0.25 and absf(dx) < 150.0 and _sobe(120.0) and not mk.morto:
					acertou_sp = true
					if mk.aparar_golpe(self):
						_aparado()
						return
					elif mk.inv > 0.0:
						if mk.dash > 0.0:
							fx.numero(mk.global_position + Vector2(0, -300), "Esquiva", Color("9fd3cf"))
					else:
						mk.agarrar(self)
						ms = 3
						mt = 0.0
				if ms == 2 and tt > 0.5:
					_fim(0.5)
			else:
				fr = "NAg6" if mk.agarrado == null or mk.agarrado.t > 0.6 else "NAg7"
				global_position.x = mk.global_position.x - lado * 70.0
				sprite.position.x = sin(tt * 30.0) * 3.0
				if mk.agarrado == null:
					sprite.position.x = 0.0
					_fim(0.0)
					estado = "atordoado"
					por_aparar = true
					t = 1.3
					kb = -lado * 700.0
					fx.numero(mk.global_position + Vector2(0, -330), "Escapou!", Color("9fd3cf"))
				elif mk.agarrado.t <= 0.0:
					sprite.position.x = 0.0
					mk.agarrado = null
					fr = "NAg8"
					Sons.tocar("kSlice", 0.8, 30, 0.8)
					Impacto.clarao(Color.RED, 0.55, 0.4)
					fx.numero(mk.global_position + Vector2(0, -330), "Degolado!", Color("ff3a2a"))
					mk.inv = 0.0
					mk.parry_t = 0.0
					mk.golpe_chefe(mk.VIDA_MAX * 0.6, lado, null)
					_fim(0.8)
		"orbs":   # Yomikage: bolas de energia que perseguem
			fr = "NYo" + str(mini(8, int(tt * 9.0)))
			tel = tt < 0.5
			if tt > 0.55 and ms == 0:   # quando a bola desenhada sai da mão
				ms = 1
				Sons.cena("ch_orbe", 1.15)
				var n := 5 if _fase2() else 3
				var s := global_position + Vector2(lado * 180, -280) * (sprite.scale.y / 0.825)   # onde a bola está no desenho
				var base_a := (mk.global_position + Vector2(0, -150) - s).angle()
				for i in n:
					var an := base_a + (i - (n - 1) / 2.0) * 0.22
					_orbe(s, Vector2.from_angle(an) * 560.0, i * 0.1, true)
			if tt > 1.0:
				_fim(0.4)
		"thunder":   # Yomikage: raios do céu
			fr = "NYr" + (str(mini(2, int(tt * 4.0))) if tt < 0.6 else (str(3 + int((tt - 0.6) * 8.0) % 4) if tt < 1.3 else str(mini(8, 7 + int((tt - 1.3) * 10.0)))))
			tel = tt < 0.7
			if tt > 0.6 and ms == 0:
				ms = 1
				Sons.cena("ch_raio", 0.75)
				var n := 6 if _fase2() else 4
				for i in n:
					var x: float = mk.global_position.x if i == 0 else mk.global_position.x + randf_range(-600.0, 600.0)
					var c := _chao(x, mk.global_position.y - 200.0)
					if c == INF:
						continue
					var r := Node2D.new()
					r.set_script(RAIO)
					r.t = -i * 0.18
					r.dano = roundf(dano * 1.2)
					get_parent().add_child(r)
					r.global_position = Vector2(x, c)
			if tt > 1.5:
				_fim(0.4)


## o chão treme (oiwaQuake no HTML)
func _tremor() -> void:
	Impacto.tremer(30.0)
	Impacto.pausar(0.06)
	Sons.cena("ch_onda", 1.15, 0.9)
	var fx := Efeitos.de(self)
	fx.onda_terra(global_position + Vector2(lado * 110, 0), 960.0, 0.8)
	get_tree().call_group("cargas", "cair")
	if mk.morto:
		return
	var dir := int(signf(mk.global_position.x - global_position.x))
	mk.tropecar(dir if dir != 0 else 1, global_position.y - mk.global_position.y > 10.0)


func _shuriken() -> void:
	var s := global_position + Vector2(lado * 60, -T.h * 0.6)
	var alvo: Vector2 = mk.global_position + Vector2(0, -130)
	lado = int(signf(mk.global_position.x - global_position.x)) if mk.global_position.x != global_position.x else lado
	var f := FLECHA.instantiate()
	f.tipo = "shuriken"
	f.g = 0.0
	f.vel = (alvo - s).normalized() * 1000.0
	f.dano = roundf(T.dmg * 0.8)
	get_parent().add_child(f)
	f.global_position = s
	f.reset_physics_interpolation()
	Sons.cena("en_shuri", 0.9)


func _orbe(s: Vector2, v: Vector2, espera: float, segue: bool) -> void:
	var f := FLECHA.instantiate()
	f.tipo = "orbe"
	f.g = 0.0
	f.vel = v
	f.espera = espera
	f.segue = segue
	f.dano = roundf(T.dmg)
	get_parent().add_child(f)
	f.global_position = s
	f.reset_physics_interpolation()


# ---------- golpe comum (bossStrike no HTML) ----------

func _golpear() -> void:
	if T.get("ranged", false):
		VOZ.falar(self, tipo, "ataque", 0.5)
		var y := -200.0
		_orbe(global_position + Vector2(lado * 90, y), Vector2(lado * 620.0, 0), 0.0, false)
		if _fase2():
			_orbe(global_position + Vector2(lado * 90, y - 120.0), Vector2(lado * 520.0, 0), 0.5, false)
		Sons.cena("ch_orbe")
		return
	if T.get("shock", false):
		_tremor()
		var d: Vector2 = mk.global_position - global_position
		if d.y > -40.0 and absf(d.x) < 380.0 and mk.inv <= 0.0 and not mk.morto:
			if mk.aparar_golpe(self):
				_aparado()
				return
			mk.ferir(roundf(T.dmg * 0.6), int(signf(d.x)) if d.x != 0.0 else 1)
	if T.get("dash", false):
		kb = lado * 1100.0
	golpe = golpe.duplicate()
	golpe["chefe"] = true   # golpe de chefe não passa agachado
	super()


func _aparado() -> void:
	if estado == "sp":
		_fim(1.0)
	else:
		estado = "recupera"
		t = 1.0
	kb = -lado * 520.0
	flash = 0.15


## nada de parede nem portão fechado entre o Mukuro e esse ponto (com folga para o corpo)
func _livre_ate(x: float) -> bool:
	var de: Vector2 = mk.global_position + Vector2(0, -120)
	var q := PhysicsRayQueryParameters2D.create(de, Vector2(x + signf(x - de.x) * 70.0, de.y))
	q.collision_mask = 1
	q.exclude = [mk.get_rid()]
	if tipo == "feiticeiro":   # os véus do trono são dele: atravessa sumindo
		for v: CollisionObject2D in get_tree().get_nodes_in_group("veus"):
			q.exclude += [v.get_rid()]
	return get_world_2d().direct_space_state.intersect_ray(q).is_empty()


## Yomikage some e reaparece do outro lado (bossAfterRecover)
func _depois_recuperar() -> void:
	if not T.get("blink", false) or randf() >= (0.9 if _fase2() else 0.5):
		return
	var fx := Efeitos.de(self)
	var lado_mk := signf(global_position.x - mk.global_position.x)
	if lado_mk == 0.0:
		lado_mk = 1.0
	for s in [-lado_mk, lado_mk]:
		var x: float = mk.global_position.x + s * 650.0
		var c := _chao(x, global_position.y - 100.0)
		if c != INF and absf(c - global_position.y) < 60.0 and _livre_ate(x):
			fx.desenho("morte_sombra", global_position, altura * 1.1 / 812.0)
			global_position = Vector2(x, c)
			reset_physics_interpolation()
			lado = int(signf(mk.global_position.x - x))
			fx.desenho("morte_sombra", global_position, altura * 1.1 / 812.0)
			Sons.cena("ch_some")
			return


# ---------- dano ----------

func levar_golpe(dano: float, dir: int, pesado: bool, ponto: Vector2) -> void:
	if estado == "morto" or esconde or espera_cena:
		return
	vida -= dano
	if estado != "sp":
		kb = dir * 420.0
	flash = 0.1
	var fx := Efeitos.de(self)
	fx.desenho("corte_impacto", ponto, 0.52 if pesado else 0.38, dir)
	fx.numero(global_position + Vector2(randf_range(-20, 20), -altura - 30), str(roundi(dano)))
	Sons.acerto(pesado)
	if vida <= 0.0:
		_soltar()
		_morrer()
		return
	VOZ.falar(self, tipo, "dor", 0.3)
	if (stag == 0 and vida <= VIDA_MAX * 0.5) or (stag == 1 and vida <= VIDA_MAX * 0.2):
		stag += 1
		_soltar()
		_fim(0.0)
		estado = "atordoado"
		por_aparar = true   # chefe não pode ser finalizado
		t = 1.9
		fx.numero(global_position + Vector2(0, -altura - 70), "Atordoado!", Color("ffd36b"))
	if not sombra and vida <= VIDA_MAX * 0.5:
		_sombras()


func _soltar() -> void:
	sprite.position.x = 0.0
	if mk != null and mk.agarrado != null and mk.agarrado.e == self:
		mk.agarrado = null


## a 50% da vida: as sombras de Yomikage (shadowUp / yomiPhase2)
func _sombras() -> void:
	sombra = true
	sombra_t = 0.0
	T.dmg = T.dmg * 1.25
	rapido = 1.6 if tipo == "feiticeiro" else 1.25
	Impacto.tremer(28.0)
	Impacto.pausar(0.15)
	Impacto.clarao(Color("1a0626"), 0.55, 0.5)
	var fx := Efeitos.de(self)
	for i in [-1, 0, 1]:
		fx.desenho("fx_fumaca_sombra", global_position + Vector2(i * 120.0, 0), altura * (1.25 if i == 0 else 0.8) / 480.0, 1 if i < 1 else -1)
	var txt := "Yomikage desperta as sombras!" if tipo == "feiticeiro" else "As sombras de Yomikage!"
	fx.numero(global_position + Vector2(0, -altura - 140), txt, Color("c79bff"))
	if tipo == "feiticeiro":
		# chama dois fantasmas
		for s in [-1.0, 1.0]:
			var x: float = global_position.x + s * 450.0
			var c := _chao(x, global_position.y - 100.0)
			if c == INF or not _livre_ate(x):
				continue
			var e := CENA.instantiate()
			e.tipo = "fantasma"
			e.extra = true
			e.position = Vector2(x, c)
			get_parent().add_child(e)
			e.estado = "persegue"
			fx.faiscas(Vector2(x, c - 150.0), 24, Color("7a2cff"), 520, 0.6, 6, 0)


func atordoar(_tt: float) -> void:
	pass   # chefe não é atordoado por golpe (só pela vida)


func pode_finalizar() -> bool:
	return false


func _pagar() -> void:
	MOEDA.soltar(get_parent(), global_position + Vector2(0, -altura * 0.5), 1, true)


func _morrer() -> void:
	super()
	Impacto.lento = 1.0
	Efeitos.de(self).numero(global_position + Vector2(0, -altura - 140), T.nome.split(",")[0] + " caiu", Color("ffd36b"))


# ---------- desenho ----------

func _quadro() -> String:
	if estado == "sp" and fr != "":
		return fr
	return super()


func _mostrar() -> void:
	super()
	if estado == "morto":
		sprite.visible = true
		if sombra:   # vestido de sombras é 30% maior: continua desse tamanho ao cair
			sprite.scale *= 1.0 + 0.3 * minf(1.0, sombra_t / 0.8)
		return
	sprite.visible = not esconde
	sprite.position.y -= wy
	if rot != 0.0:
		sprite.rotation = rot
	sprite.modulate.a *= alfa
	var m := sprite.material as ShaderMaterial
	if tel and flash <= 0.0:
		m.set_shader_parameter("cor", Color("ff5a3c"))
		m.set_shader_parameter("quanto", 0.22 + sin(tempo * 14.0) * 0.1)
	if sombra:
		var g := minf(1.0, sombra_t / 0.8)
		sprite.scale *= 1.0 + 0.3 * g
		sprite.self_modulate = Color(1, 1, 1).lerp(Color(0.55, 0.4, 0.7), g)
	queue_redraw()


## sombra no chão quando está no alto (marca onde a Kagerō vai cair)
func _draw() -> void:
	if estado == "morto" or esconde or wy < 30.0:
		return
	var pts := PackedVector2Array()
	for i in 20:
		var an := TAU * i / 20.0
		pts.append(Vector2(cos(an) * 62.0, sin(an) * 10.0 + 4.0))
	draw_colored_polygon(pts, Color(0, 0, 0, 0.38))


# ---------- barra de vida do chefe ----------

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
	if estado == "morto":
		return
	var tam := c.get_viewport_rect().size
	var w := 760.0
	var x := (tam.x - w) / 2.0
	var y := tam.y - 70.0
	var f := ThemeDB.fallback_font
	c.draw_string(f, Vector2(x, y - 12), T.nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("e9dfc8"))
	c.draw_rect(Rect2(x, y, w, 16), Color(0, 0, 0, 0.6))
	c.draw_rect(Rect2(x + 2, y + 2, (w - 4) * clampf(vida / VIDA_MAX, 0.0, 1.0), 12), Color("7a2cff") if sombra else Color("b8322a"))
	c.draw_line(Vector2(x + w * 0.5, y), Vector2(x + w * 0.5, y + 16), Color(1, 1, 1, 0.4), 2.0)
	c.draw_line(Vector2(x + w * 0.2, y), Vector2(x + w * 0.2, y + 16), Color(1, 1, 1, 0.4), 2.0)
