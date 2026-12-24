extends Interacao
## Baú: abre uma vez. Só guarda item (regra do Jorge): amuleto, chave de portão, aljava maior, vida ou fragmento.
## Nas salas secretas, quatro guardam uma arma (plano do Jorge, 23/12: uma arma por região).

const TEX := preload("res://assets/cenario/at_NChest.webp")
const Q := [[0, 113, 56.2], [115, 120, 62.2], [237, 139, 69.0], [378, 139, 67.1]]

@export var amuleto := ""
## chave de um portão (o mesmo nome que o portão pede) e o recado que aparece
@export var chave := ""
@export_multiline var recado := ""
@export var aljava := false
## vida máxima a mais, para sempre
@export var vida := 0
## "vida" ou "folego": 4 iguais aumentam o máximo em 25
@export var fragmento := ""
## arma escondida (chave de personagens/armas.gd: yari, tessen, tanto, yumi...)
@export var arma := ""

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
	if amuleto != "":
		Progresso.ganhar_amuleto(amuleto)
		var a: Dictionary = Progresso.AMULETOS[amuleto]
		get_tree().call_group("hud", "mensagem", "%s\n%s%s" % [a.nome, a.efeito, "" if Progresso.usa(amuleto) else "\nVocê já leva 3 amuletos: troque na lanterna"], 5.0)
		mk.aplicar_amuletos()
	if chave != "":
		Mapa.feito[chave] = true
	if vida > 0:
		Progresso.vida_extra += vida
		mk.aplicar_amuletos()
		mk.vida = mk.VIDA_MAX
	if fragmento != "":
		get_tree().call_group("hud", "mensagem", Progresso.ganhar_fragmento(fragmento), 4.0)
		mk.aplicar_amuletos()
	if aljava:
		Progresso.aumentar_aljava()
	if arma != "" and not Progresso.ganhar_arma(arma):   # anuncia e grava; não troca a arma em uso
		# jogo salvo de quando as armas vinham liberadas: avisa, em vez de abrir sem mostrar nada
		if Progresso.ARMAS.ARMAS.has(arma):
			get_tree().call_group("hud", "mensagem", "%s: você já tem esta arma" % Progresso.ARMAS.ARMAS[arma].nome, 4.0)
	if recado != "":
		get_tree().call_group("hud", "mensagem", recado, 4.0)
