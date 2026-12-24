extends Interacao
## Cartógrafo: por enquanto só conversa. A venda do mapa entra junto com a tela do mapa (UI).

const TEX := preload("res://assets/cenario/at_NCart.webp")
const QUADROS := [[0,137,82.5],[139,134,81.5],[275,138,82],[415,156,84],[573,159,83],[734,152,82.5]]
const FALAS := [
	"Caminhante! Estou desenhando esta estrada, passo por passo.",
	"Depois da ponte fica o Portão de Kyoto. Vi gente armada lá.",
	"Há uma trilha de lápides aqui em cima. O portão dela só abre pelo outro lado.",
]

var q: Array = []
var n := 0
var t := 0.0
var spr: Sprite2D


func _pronto() -> void:
	texto_aviso = "↑ · Falar"
	altura_aviso = 285.0
	z_index = -1
	spr = Sprite2D.new()
	spr.texture = TEX
	spr.centered = false
	spr.region_enabled = true
	spr.scale = Vector2.ONE * 0.75
	add_child(spr)


func _viver(dt: float) -> void:
	t += dt
	var f: Array = QUADROS[int(t * 3.0) % QUADROS.size()]
	spr.region_rect = Rect2(f[0], 0, f[1], 360)
	spr.offset = Vector2(-f[2], -360)


func _usar() -> void:
	dizer(FALAS[n % FALAS.size()], 4.0)
	n += 1
	Sons.tocar("kFlip", 0.4, 40)
