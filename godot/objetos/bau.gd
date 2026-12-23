extends Interacao
## Baú: abre uma vez. Dá prata e, se tiver, um amuleto, uma chave de portão ou uma aljava maior.

const TEX := preload("res://assets/cenario/at_NChest.webp")
const Q := [[0, 113, 56.2], [115, 120, 62.2], [237, 139, 69.0], [378, 139, 67.1]]

@export var prata := 0
@export var amuleto := ""
## chave de um portão (o mesmo nome que o portão pede) e o recado que aparece
@export var chave := ""
@export_multiline var recado := ""
@export var aljava := false
## vida máxima a mais, para sempre
@export var vida := 0

var aberto := false
var t := 9.0
var espera := 0.0           # o Mukuro ainda está se abaixando
var spr: Sprite2D


func _pronto() -> void:
	texto_aviso = "↑ · Abrir"
	z_index = -1
	spr = Sprite2D.new()
	spr.texture = TEX
	spr.centered = false
	spr.region_enabled = true
	spr.scale = Vector2.ONE * 0.75
	add_child(spr)
	aberto = Mapa.feito.has(Mapa.chave(self))
	_viver(0.0)


func _pode() -> bool:
	return not aberto and espera <= 0.0


func _viver(dt: float) -> void:
	t += dt
	if espera > 0.0:
		espera -= dt
		if espera <= 0.0:
			_abrir()
	var i := 0
	if aberto:
		i = 1 if t < 0.15 else (2 if t < 1.2 else 3)
	spr.region_rect = Rect2(Q[i][0], 0, Q[i][1], 147)
	spr.offset = Vector2(-Q[i][2], -147)


## a tampa sobe junto com as mãos (5º quadro do Mukuro)
func _usar() -> void:
	mk.abrir_bau(global_position.x)
	espera = mk.BAU_T * 0.46
	Sons.tocar("kCloth1", 0.4, 40, 0.9)


func _abrir() -> void:
	aberto = true
	t = 0.0
	Mapa.feito[Mapa.chave(self)] = true
	Sons.tocar("kCreak", 0.6, 40)
	Sons.tocar("iBell1", 0.45, 20)
	Impacto.tremer(4.0)
	var fx := Efeitos.de(self)
	if prata > 0:
		Mapa.ganhar_prata(prata)
		fx.numero(global_position + Vector2(0, -150), "%d prata" % prata, Color("e4e8f0"))
		Sons.tocar("kCoins", 0.5, 40)
	if amuleto != "":
		Progresso.ganhar_amuleto(amuleto)
		var a: Dictionary = Progresso.AMULETOS[amuleto]
		get_tree().call_group("hud", "mensagem", "%s\n%s" % [a.nome, a.efeito], 4.0)
		mk.aplicar_amuletos()
	if chave != "":
		Mapa.feito[chave] = true
	if vida > 0:
		Progresso.vida_extra += vida
		mk.aplicar_amuletos()
		mk.vida = mk.VIDA_MAX
	if aljava:
		Progresso.aumentar_aljava()
	if recado != "":
		get_tree().call_group("hud", "mensagem", recado, 4.0)
