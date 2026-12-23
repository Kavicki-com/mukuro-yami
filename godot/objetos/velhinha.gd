extends Interacao
## Velhinha da casa de chá: respira, vira para o Mukuro e, quando ele fala com ela, serve um chá.

const TEX := preload("res://assets/cenario/ch_velhinha.webp")
const QUADROS := [[0, 107, 56], [111, 107, 56], [222, 107, 56], [333, 107, 56], [444, 137, 56], [585, 138, 54]]
const RESPIRA := [0, 1, 2, 1, 0, 3]
const FALAS := [
	"Sentem, sentem. O chá ainda está quente.",
	"Tem gente armada na cozinha e lá em cima. Aqui no salão eles não entram.",
	"O alçapão da cozinha desce para a adega. De lá uma escada sobe até o último andar.",
	"A menina quer mais um bolinho? Come, que a estrada é longa.",
]

var n := 0
var t := 0.0
var servindo := 0.0
var spr: Sprite2D


func _pronto() -> void:
	texto_aviso = "↑ · Falar"
	altura_aviso = 260.0
	z_index = -1
	spr = Sprite2D.new()
	spr.texture = TEX
	spr.centered = false
	spr.region_enabled = true
	add_child(spr)


func _viver(dt: float) -> void:
	t += dt
	servindo = maxf(0.0, servindo - dt)
	var i: int = RESPIRA[int(t * 2.5) % RESPIRA.size()]
	if servindo > 0.0:
		i = 4 if servindo > 2.8 else 5
	var lado := -1.0 if mk != null and mk.global_position.x < global_position.x else 1.0
	var f: Array = QUADROS[i]
	spr.scale = Vector2(0.75 * lado, 0.75)
	spr.region_rect = Rect2(f[0], 0, f[1], 324)
	spr.offset = Vector2(-f[2], -322)


func _usar() -> void:
	dizer(FALAS[n % FALAS.size()], 4.0)
	n += 1
	servindo = 4.0
	Sons.tocar("kCloth1", 0.3, 40)
