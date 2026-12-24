extends Interacao
## Alavanca: puxa uma vez e abre os portões que têm a mesma chave. Presa enquanto houver inimigo na sala.

const TEX := preload("res://assets/cenario/at_obj1.webp")
const Q := [Rect2(0, 0, 402, 420), Rect2(404, 0, 312, 420), Rect2(718, 0, 356, 420)]
const PE := [234.0, 154.0, 172.0]     # meio da base de pedra em cada quadro

@export var chave := ""
@export var luta := ""
@export var recado := "Um portão se abriu lá em cima, perto do cemitério."

var t := 9.0
var spr: Sprite2D


func _pronto() -> void:
	texto_aviso = "↑ · Puxar a alavanca"
	z_index = -1
	spr = Sprite2D.new()
	spr.texture = TEX
	spr.centered = false
	spr.region_enabled = true
	spr.scale = Vector2.ONE * 0.45
	add_child(spr)


func _pode() -> bool:
	return not Mapa.feito.has(chave) and (luta == "" or Mapa.feito.has(luta))


func _viver(dt: float) -> void:
	t += dt
	var i := 0
	if Mapa.feito.has(chave):
		i = 1 if t < 0.15 else 2
	spr.region_rect = Q[i]
	spr.offset = Vector2(-PE[i], -412)


func _usar() -> void:
	t = 0.0
	Mapa.feito[chave] = true
	Sons.tocar("kLatch", 0.7, 20)
	Sons.tocar("impWood", 0.6, 20, 0.7)
	Impacto.tremer(6.0)
	get_tree().call_group("hud", "mensagem", recado, 3.5)
