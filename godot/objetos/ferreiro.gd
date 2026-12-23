extends Interacao
## Ferreiro preso na cela. Aberta a jaula, ele refaz o fio da espada sempre que o Mukuro pedir.

const TEX := preload("res://assets/cenario/fu_ferreiro.webp")
const OBJ := preload("res://assets/cenario/fu_objetos.webp")
const QUADROS := [[3, 119], [130, 118], [256, 119], [383, 144], [535, 145], [688, 140]]
const JAULA := Rect2(0, 0, 257, 292)
const FALAS := [
	"Fio novo. Corta até sombra.",
	"Volte quando ela cegar. Eu espero aqui.",
	"O feiticeiro está lá no alto, depois do salão dos orbes.",
]

var n := 0
var t := 0.0
var falando := 0.0
var spr := Sprite2D.new()
var jaula: Sprite2D


func _pronto() -> void:
	altura_aviso = 330.0
	z_index = -1
	spr.texture = TEX
	spr.centered = false
	spr.region_enabled = true
	add_child(spr)
	if not Mapa.feito.has(Mapa.chave(self)):
		jaula = Sprite2D.new()
		jaula.texture = OBJ
		jaula.centered = false
		jaula.region_enabled = true
		jaula.region_rect = JAULA
		jaula.scale = Vector2.ONE * 1.1
		jaula.offset = Vector2(-JAULA.size.x / 2.0, -JAULA.size.y + 6)
		jaula.modulate = Color(0.85, 0.85, 0.9, 0.72)
		add_child(jaula)
	texto_aviso = "↑ · Abrir a jaula" if jaula != null else "↑ · Refazer o fio"


func _viver(dt: float) -> void:
	t += dt
	falando = maxf(0.0, falando - dt)
	var i: int = [0, 1, 2, 1][int(t * 2.2) % 4] if falando <= 0.0 else 3 + int(t * 4.0) % 3
	var lado := -1.0 if mk != null and mk.global_position.x < global_position.x else 1.0
	spr.scale = Vector2(0.75 * lado, 0.75)
	spr.region_rect = Rect2(QUADROS[i][0], 0, QUADROS[i][1], 360)
	spr.offset = Vector2(-62, -358)


func _usar() -> void:
	falando = 2.5
	if jaula != null:
		Mapa.feito[Mapa.chave(self)] = true
		Sons.tocar("impDeep", 0.6, 30, 1.2)
		Efeitos.de(self).faiscas(global_position + Vector2(40, -120), 24, Color("c9a26a"), 380, 0.7, 6, 700)
		var tw := create_tween()
		tw.tween_property(jaula, "modulate:a", 0.0, 0.4)
		tw.tween_callback(jaula.queue_free)
		jaula = null
		texto_aviso = "↑ · Refazer o fio"
		dizer("Você abriu… Então me dê essa espada. É o que eu sei fazer.", 4.0)
	else:
		dizer(FALAS[n % FALAS.size()], 3.5)
		n += 1
	mk.fio = 1.0
	Sons.variacao("iMetH", 3, 0.6, 40)
	Efeitos.de(self).faiscas(mk.global_position + Vector2(mk.lado * 60, -150), 18, Color("ffd36b"), 300, 0.6, 4, 300)
	get_tree().call_group("hud", "mensagem", "O fio da espada está novo.", 2.5)
