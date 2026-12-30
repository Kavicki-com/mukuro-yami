extends Node2D
## Hotaru: flutua atrás do Mukuro, leva golpe (3 de vida), fica assustada perto de inimigo
## e, no especial, vira o fantasma gigante que dá uma garrada em volta.
## Números de game/index.html: HO, updHotaru, hurtHotaru, updGhost e o desenho dela (NH*, NHg).

const VOZ := preload("res://sistema/vozes.gd")

const ESCALA := 0.75
const ESCALA_FANTASMA := 1.02
var VIDA_MAX: int:
	get: return 4 if Progresso.usa("vagalume") else 3
const VERDE := Color("c9ff8a")
const FANTASMA_T := 2.6      # GH_T
const GARRA_T := 1.45        # momento da garrada
const GARRA_DANO := 120.0
const GARRA_RAIO := 520.0

const TEX := {
	"NHi": preload("res://assets/hotaru/at_NHi.webp"),
	"NHps": preload("res://assets/hotaru/at_NHps.webp"),   # sai correndo, para, leva um susto, respira aliviada
	"NHf": preload("res://assets/hotaru/at_NHf.webp"),
	"NHvan": preload("res://assets/hotaru/at_NHvan.webp"),
	"NHscr": preload("res://assets/hotaru/at_NHscr.webp"),
	"NHhit": preload("res://assets/hotaru/at_NHhit.webp"),
	"NHhap": preload("res://assets/hotaru/at_NHhap.webp"),
	"NHcho": preload("res://assets/hotaru/at_NHcho.webp"),
}
const TEX_FANTASMA := preload("res://assets/hotaru/at_NHg.webp")
# [x, largura, altura, âncora x] (META no HTML)
const QUADROS := {
	"NHi0": [0, 73, 220, 37.3], "NHi1": [75, 73, 220, 36.9], "NHi2": [150, 73, 220, 37.1],
	"NHps0": [0, 138, 220, 72.0], "NHps1": [140, 148, 220, 75.2], "NHps2": [290, 98, 220, 51.1], "NHps3": [390, 88, 220, 44.8],
	"NHf0": [0, 136, 212, 68.9], "NHf1": [138, 98, 212, 49.4], "NHf2": [238, 138, 212, 72.9], "NHf3": [378, 144, 212, 77.7],
	"NHf4": [524, 136, 212, 68.7], "NHf5": [662, 95, 212, 49.4], "NHf6": [759, 138, 212, 73], "NHf7": [899, 144, 212, 78.3],
	"NHvan0": [0, 92, 221, 44], "NHvan1": [94, 84, 221, 42.7], "NHvan2": [180, 95, 221, 44.5], "NHvan3": [277, 129, 221, 43],
	"NHvan4": [408, 98, 221, 49.4], "NHvan5": [508, 108, 221, 52.1], "NHvan6": [618, 85, 221, 46.5], "NHvan7": [705, 71, 221, 38.4],
	"NHscr0": [0, 126, 229, 62.7], "NHscr1": [128, 120, 229, 61.4], "NHscr2": [250, 100, 229, 56.4], "NHscr3": [352, 95, 229, 46.6],
	"NHscr4": [449, 109, 229, 52.5], "NHscr5": [560, 111, 229, 57.5], "NHscr6": [673, 112, 229, 58.6], "NHscr7": [787, 113, 229, 58],
	"NHhit0": [0, 137, 219, 78.7], "NHhit1": [139, 125, 219, 61.5], "NHhit2": [266, 154, 219, 77.5], "NHhit3": [422, 151, 219, 80.2],
	"NHhit4": [575, 123, 219, 69.7], "NHhit5": [700, 113, 219, 53.5], "NHhit6": [815, 121, 219, 59.6], "NHhit7": [938, 109, 219, 56.8],
	"NHhap0": [0, 76, 251, 38.8], "NHhap1": [78, 122, 251, 61.9], "NHhap2": [202, 139, 251, 65.4], "NHhap3": [343, 117, 251, 50.5],
	"NHhap4": [462, 142, 251, 75.3], "NHhap5": [606, 108, 251, 53.7], "NHhap6": [716, 108, 251, 44.9], "NHhap7": [826, 81, 251, 39.8],
	# chora quando o Mukuro morre: tools/sprites/recortar_transparente.gd
	"NHcho0": [0, 74, 221, 39.9], "NHcho1": [78, 74, 221, 39.0], "NHcho2": [156, 102, 221, 42.6], "NHcho3": [262, 100, 221, 48.5], "NHcho4": [366, 100, 221, 48.2], "NHcho5": [470, 99, 221, 48.0], "NHcho6": [573, 99, 221, 48.0], "NHcho7": [676, 99, 221, 48.0], "NHcho8": [779, 99, 221, 47.9],
}
const IDLE_SEQ := [0, 1, 1, 2, 0]

@onready var sprite: Sprite2D = $Sprite
@onready var fantasma_spr: Sprite2D = $Fantasma
@onready var brilho: Sprite2D = $Brilho

var vida := 3
var sakura_t := 0.0         # Pétala de sakura: tempo sem levar golpe
var inv := 0.0
var lado := 1
var vel := 0.0
var dist := 0.0
var corria := false
var corre_ini := -9.0
var para_ini := -9.0
var com_medo := false
var medo_ini := -9.0
var alivio_ini := -9.0
var tempo := 0.0
var aceno := -1.0          # tempo do aceno (hoWaveAt no HTML); < 0 = sem aceno
var fant := -1.0           # tempo dentro do especial; < 0 = normal
var garrou := false
var chora := -1.0          # o Mukuro morreu: tempo de choro; < 0 = normal
var aviso_t := 0.0         # espera entre um "cuidado!" e outro
var riso_t := 0.0          # e entre um risinho e outro
var soluco := 0            # qual choro vem agora
var sumiu := false         # ela morreu: virou vaga-lumes até a volta
var mk: CharacterBody2D


## entra no grupo antes do _ready de todos: quem vem antes na sala (guardas da Luta) já o encontra
func _enter_tree() -> void:
	add_to_group("hotaru")


func _ready() -> void:
	add_to_group("reinicia")
	mk = get_tree().get_first_node_in_group("mukuro")
	if mk != null:
		global_position = mk.global_position + Vector2(-110, -18)
	fantasma_spr.visible = false
	brilho.visible = false


func _process(delta: float) -> void:
	var dt := Impacto.dt(delta)
	if mk == null or dt <= 0.0:
		return
	tempo += dt
	inv = maxf(0.0, inv - dt)
	# Pétala de sakura: 3 minutos sem levar golpe devolvem 1 de vida
	if Progresso.usa("sakura") and vida < VIDA_MAX and fant < 0.0 and not mk.morto:
		sakura_t += dt
		if sakura_t >= 180.0:
			sakura_t = 0.0
			vida += 1
			Efeitos.de(self).anel(self, 80.0, Color("ffb7cf"))
	else:
		sakura_t = 0.0
	aviso_t -= dt
	riso_t -= dt
	if aceno >= 0.0:
		aceno += dt
		if aceno > 2.2:
			aceno = -1.0
	if mk.morto and not mk.velho and fant < 0.0:
		_chorar(dt)
	elif not mk.afogando:   # o Mukuro caiu na água: ela espera na margem
		_seguir(dt)
	if fant >= 0.0:
		_fantasma(dt)
	_mostrar()


## acompanha o Mukuro (updHotaru no HTML, modo mapa: segue na altura dele)
func _seguir(dt: float) -> void:
	var tx: float = mk.global_position.x - mk.lado * 120.0
	var k := 1.0 - exp(-dt * 3.5)
	var ox := global_position.x
	global_position.x += (tx - global_position.x) * k
	vel = (global_position.x - ox) / maxf(dt, 0.0001)
	dist += absf(vel) * dt
	var ty: float = mk.global_position.y - (18.0 if mk.is_on_floor() else 40.0) + sin(tempo * 2.4) * 8.0
	var ky := 1.0 - exp(-dt * 6.0)
	global_position.y += (ty - global_position.y) * ky
	if absf(global_position.x - mk.global_position.x) > 1100.0 or absf(global_position.y - mk.global_position.y) > 700.0:
		global_position = mk.global_position + Vector2(-mk.lado * 120.0, -18.0)
	if fant >= 0.0:
		lado = mk.lado
	elif absf(vel) > 20.0:
		lado = 1 if vel > 0.0 else -1
	else:
		lado = 1 if mk.global_position.x > global_position.x else -1


## o Mukuro caiu: ela desce ao chão ao lado dele, ajoelha e chora até ele voltar
func _chorar(dt: float) -> void:
	if chora < 0.0:
		chora = 0.0
		inv = 0.0
		soluco = 0
	chora += dt
	if chora > 0.5 and not VOZ.falando(self):
		VOZ.falar(self, "hotaru", "choro", 1.0, soluco % 4)
		soluco += 1
	vel = 0.0
	lado = 1 if mk.global_position.x > global_position.x else -1
	global_position.y += (mk.global_position.y - global_position.y) * (1.0 - exp(-dt * 8.0))


func _assustada() -> bool:
	for e in get_tree().get_nodes_in_group("inimigos"):
		if e.mira_hotaru() and absf(e.global_position.x - global_position.x) < 420.0:
			return true
	return false


func _quadro() -> String:
	if chora >= 0.0:
		var i := int(chora / 0.14)
		return "NHcho%d" % (i if i < 5 else 5 + int((chora - 0.7) / 0.2) % 4)
	if inv > 0.0:
		return "NHhit%d" % mini(7, int((1.2 - inv) * 10.0))
	if absf(global_position.x - mk.global_position.x) > 760.0:
		return "NHvan%d" % [0, 1, 2, 3, 4, 5, 6, 7, 6, 5, 4, 3, 2, 1][int(tempo * 9.0) % 14]   # some e volta
	var medo := _assustada()
	if medo and not com_medo:
		medo_ini = tempo
	elif com_medo and not medo:
		alivio_ini = tempo
	com_medo = medo
	if medo:
		if tempo - medo_ini < 0.18:
			return "NHps2"
		var s := int((tempo - medo_ini - 0.18) * 9.0)
		return "NHscr%d" % (s if s < 5 else [5, 6, 5, 7][int((s - 5) / 4.0) % 4])   # encolhe e fica tremendo, espiando
	var mexendo := absf(vel) > 40.0
	if aceno >= 0.0 and not mexendo:
		return "NHhap%d" % (int(aceno * 7.0) % 8)
	if mexendo != corria:
		corria = mexendo
		if mexendo:
			corre_ini = tempo
		else:
			para_ini = tempo
	if mexendo:
		return "NHps0" if tempo - corre_ini < 0.12 else "NHf%d" % (int(dist / 45.0) % 8)
	if tempo - para_ini < 0.22:
		return "NHps1"
	if tempo - alivio_ini < 0.5:
		return "NHps3"
	return "NHi%d" % IDLE_SEQ[int(tempo * 2.6) % 5]


func _mostrar() -> void:
	sprite.visible = fant < 0.0 and not sumiu
	if not sprite.visible:
		return
	var nome := _quadro()
	var q: Array = QUADROS[nome]
	sprite.texture = TEX[nome.rstrip("0123456789")]
	sprite.region_rect = Rect2(q[0], 0, q[1], q[2])
	sprite.offset = Vector2(-q[3], -q[2])
	sprite.scale = Vector2(ESCALA * lado, ESCALA)
	# pisca enquanto está intocável depois de levar golpe
	sprite.modulate.a = 0.45 if inv > 0.0 and int(tempo * 16.0) % 2 == 0 else 1.0


## golpe inimigo nela (hurtHotaru no HTML)
var sino_ms := 0            # quando o sino pode tocar de novo


func ferir() -> void:
	if inv > 0.0 or fant >= 0.0 or mk.morto:
		return
	# Sino do santuário: toca e o golpe passa por ela
	if Progresso.usa("sino") and Time.get_ticks_msec() >= sino_ms:
		sino_ms = Time.get_ticks_msec() + 20000
		inv = 1.2
		Efeitos.de(self).anel(self, 80.0, Color("ffe19a"))
		Sons.cena("ho_prot")
		return
	vida -= 1
	sakura_t = 0.0
	inv = 1.2
	var fx := Efeitos.de(self)
	fx.desenho("espirito_verde", global_position, 0.24)
	fx.numero(global_position + Vector2(0, -160), "Hotaru!", VERDE)
	Sons.cena("ho_dor")
	VOZ.falar(self, "hotaru", "susto")
	if vida <= 0:
		sumiu = true
		fx.desenho("fx_vagalumes", global_position, 1.0)
		mk.morrer("hotaru")


func acenar() -> void:
	aceno = 0.0
	if riso_t <= 0.0 and fant < 0.0 and not mk.morto and VOZ.falar(self, "hotaru", "riso", 0.4):
		riso_t = 15.0


## um golpe pesado vem vindo perto do Mukuro
func avisar() -> void:
	if aviso_t <= 0.0 and fant < 0.0 and not sumiu and not mk.morto and VOZ.falar(self, "hotaru", "cuidado", 0.5):
		aviso_t = 12.0


## aprendeu um poder para ensinar ao Mukuro
func comemorar() -> void:
	aceno = 0.0
	VOZ.falar(self, "hotaru", "consegui")


func reiniciar() -> void:
	VOZ.calar(self)
	vida = VIDA_MAX
	chora = -1.0
	sumiu = false
	inv = 0.0
	fant = -1.0
	fantasma_spr.visible = false
	brilho.visible = false
	global_position = mk.global_position + Vector2(-110, -18)


# ---------- especial: fantasma gigante (tryGhost / updGhost no HTML) ----------

func transformar() -> void:
	fant = 0.0
	garrou = false
	var fx := Efeitos.de(self)
	fx.numero(global_position + Vector2(0, -260), "Hotaru!", VERDE)
	Sons.cena("transf")
	VOZ.falar(self, "hotaru", "mukuro")


func _fantasma(dt: float) -> void:
	fant += dt
	var t := fant
	if not garrou and t >= GARRA_T:
		garrou = true
		_garrada()
	if t >= FANTASMA_T:
		fant = -1.0
		fantasma_spr.visible = false
		brilho.visible = false
		return
	# linha T transforma, I flutua, A garra, D dissipa (desenho do HTML)
	var nome: String
	if t < 0.72:
		nome = "T%d" % mini(3, int(t / 0.18))
	elif t < 1.05:
		nome = "I%d" % (int((t - 0.72) / 0.09) % 4)
	elif t < 1.25:
		nome = "A0"
	elif t < 1.45:
		nome = "A1"
	elif t < 1.78:
		nome = "A2"
	elif t < 2.02:
		nome = "A3"
	elif t < 2.25:
		nome = "D1"
	else:
		nome = "D2"
	var linha := "TIAD".find(nome[0])
	var col := int(nome.substr(1))
	var a := maxf(0.0, 1.0 - (t - 2.25) / 0.35) if t > 2.25 else 1.0
	var bob := sin(tempo * 3.2) * 12.0 if t >= 0.72 and t < 1.05 else 0.0
	# base no chão do Mukuro, não na altura de voo dela
	var base: Vector2 = Vector2(global_position.x, mk.global_position.y + 8.0 + bob)
	fantasma_spr.visible = true
	fantasma_spr.global_position = base
	fantasma_spr.region_rect = Rect2(col * 512, linha * 512, 512, 512)
	fantasma_spr.offset = Vector2(-256, -512)
	fantasma_spr.scale = Vector2(ESCALA_FANTASMA * mk.lado, ESCALA_FANTASMA)
	fantasma_spr.modulate.a = a
	brilho.visible = true
	brilho.global_position = base + Vector2(mk.lado * 120.0, -420.0)
	brilho.scale = Vector2.ONE * 560.0 * 2.0 / 128.0
	brilho.modulate = Color(0.55, 0.82, 1.0, 0.3 * a)


func _garrada() -> void:
	var sx: float = global_position.x + mk.lado * 280.0
	var chao: float = mk.global_position.y
	Impacto.tremer(34.0)
	Impacto.pausar(0.12)
	# FLASH_GHOST: branco, preto, azul, nada, branco que some
	Impacto.sequencia([[Color.WHITE, 1.0, 0.06, false], [Color.BLACK, 1.0, 0.05, false],
		[Color("9fe3ff"), 1.0, 0.07, false], [null, 0.0, 0.04, false], [Color.WHITE, 0.9, 0.35, true]])
	Efeitos.de(self).desenho("espirito_verde", Vector2(sx, chao), 0.95)
	Sons.cena("garra")
	for alvo in get_tree().get_nodes_in_group("alvos"):
		if absf(alvo.global_position.x - sx) < GARRA_RAIO:
			var dir := int(signf(alvo.global_position.x - mk.global_position.x))
			alvo.levar_golpe(GARRA_DANO, dir if dir != 0 else mk.lado, true, alvo.global_position + Vector2(0, -120))
			if alvo.has_method("atordoar"):
				alvo.atordoar(1.2)
