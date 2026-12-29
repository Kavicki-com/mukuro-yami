extends Node2D
## Lanterna de descanso (NLant no HTML): perto dela, E descansa. Enche a vida do Mukuro
## e da Hotaru, traz os inimigos de volta e enche os onigiri, vira o ponto de volta
## depois de morrer e abre a árvore de habilidades para trocar os 2 golpes equipados.

const QUADRO := [135, 254, 67.1]   # largura, altura, âncora x (todos os quadros iguais)
const PERTO := 130.0

@onready var sprite: Sprite2D = $Sprite
@onready var aviso: Label = $Aviso
@onready var brilho: Sprite2D = $Brilho

var acesa := false
var tempo := 0.0
var mk: CharacterBody2D


func _ready() -> void:
	add_to_group("lanternas")
	mk = get_tree().get_first_node_in_group("mukuro")
	aviso.text = preload("res://sistema/botoes.gd").aviso(aviso.text)


func _process(delta: float) -> void:
	tempo += delta
	var i := 1 + int(tempo * 8.0) % 5 if acesa else 0
	sprite.region_rect = Rect2(i * 137, 0, QUADRO[0], QUADRO[1])
	brilho.visible = acesa
	brilho.modulate.a = 0.5 + sin(tempo * 9.0) * 0.05
	if mk == null:
		# a lanterna vem antes do Mukuro na sala: procura de novo até ele existir
		mk = get_tree().get_first_node_in_group("mukuro")
		if mk == null:
			return
	var perto: bool = absf(mk.global_position.x - global_position.x) < PERTO and absf(mk.global_position.y - global_position.y) < 120.0
	aviso.visible = perto and mk.pode_descansar()
	# ↑ (ou E) interage com a lanterna, como com portas (pedido do Jorge)
	if aviso.visible:
		mk.usar_quadro = Engine.get_physics_frames()
	if aviso.visible and (Input.is_action_just_pressed("usar") or Input.is_action_just_pressed("cima") or Input.is_action_just_pressed("confirmar")):
		acesa = true
		mk.descansar(self)
