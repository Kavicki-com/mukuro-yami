extends Interacao
## Velhinha da casa de chá, a do HTML (kp_tray e kp_bow): segura a bandeja, respira, vira para o Mukuro
## e faz uma reverência quando ele fala com ela. As duas figuras olham para a esquerda.

const BANDEJA := preload("res://assets/cenario/ch_dona_bandeja.webp")
const REVERENCIA := preload("res://assets/cenario/ch_dona_reverencia.webp")
const MEIO_BANDEJA := 122.5     # meio dos pés em cada figura (ax do HTML)
const MEIO_REVERENCIA := 110.2
const ESCALA := 0.688           # 0,579 x 0,95 do HTML, vezes 1,25 do Godot
const FALAS := [
	"Sentem, sentem. O chá ainda está quente.",
	"Tem gente armada na cozinha e lá em cima. Aqui no salão eles não entram.",
	"O alçapão da cozinha desce para a adega. De lá uma escada sobe até o último andar.",
	"A menina quer mais um bolinho? Come, que a estrada é longa.",
]

var n := 0
var t := 0.0
var reverencia := 0.0
var spr: Sprite2D


func _pronto() -> void:
	texto_aviso = "↑ · Falar"
	altura_aviso = 260.0
	z_index = -1
	spr = Sprite2D.new()
	spr.centered = false
	add_child(spr)


func _viver(dt: float) -> void:
	t += dt
	reverencia = maxf(0.0, reverencia - dt)
	var curva := reverencia > 0.0
	spr.texture = REVERENCIA if curva else BANDEJA
	spr.offset = Vector2(-MEIO_REVERENCIA if curva else -MEIO_BANDEJA, -spr.texture.get_height() + 2)
	var lado := 1.0 if mk.global_position.x < global_position.x else -1.0
	spr.scale = Vector2(ESCALA * lado, ESCALA * (1.0 + sin(t * 2.0) * 0.01))


func _usar() -> void:
	dizer(FALAS[n % FALAS.size()], 4.0)
	n += 1
	reverencia = 2.5
	Sons.tocar("kCloth1", 0.3, 40)
