class_name Interacao
extends Node2D
## Base do que se usa com ↑ ou E perto (baú, alavanca, Jizō, cartógrafo). Entra no grupo das lanternas,
## que é o que impede o ↑ de virar pulo quando há algo para usar.

const FONTES := preload("res://sistema/fonte.gd")   # a letra do inventário
@export var texto_aviso := "↑ · Usar"
@export var perto := 110.0
@export var altura_aviso := 200.0

var aviso: Label
var mk: CharacterBody2D


func _ready() -> void:
	add_to_group("lanternas")
	aviso = Label.new()
	aviso.visible = false
	aviso.z_index = 30
	aviso.size = Vector2(500, 38)
	aviso.position = Vector2(-250, -altura_aviso - 38)
	aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aviso.add_theme_font_size_override("font_size", 26)
	aviso.add_theme_color_override("font_color", Color("ffd36b"))
	aviso.add_theme_color_override("font_outline_color", Color.BLACK)
	aviso.add_theme_constant_override("outline_size", 8)
	add_child(aviso)
	_pronto()


func _process(delta: float) -> void:
	if mk == null:
		mk = get_tree().get_first_node_in_group("mukuro")
		if mk == null:
			return
	var d: Vector2 = mk.global_position - global_position
	aviso.text = preload("res://sistema/botoes.gd").aviso(texto_aviso)
	aviso.visible = _pode() and absf(d.x) < perto and absf(d.y) < 100.0 and mk.pode_descansar() and not Mapa.trocando
	_viver(delta)
	if aviso.visible:
		mk.usar_quadro = Engine.get_physics_frames()   # o A do controle aqui interage, não esquiva
	if aviso.visible and (Input.is_action_just_pressed("usar") or Input.is_action_just_pressed("cima") or Input.is_action_just_pressed("confirmar")):
		_usar()


## fala solta em cima do objeto
func dizer(txt: String, tempo := 3.5, cor := Color("fff2d6")) -> void:
	var l := aviso.duplicate() as Label
	l.visible = true
	l.text = txt
	l.add_theme_color_override("font_color", cor)
	l.add_theme_font_override("font", FONTES.tela())
	l.add_theme_font_size_override("font_size", 21)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.grow_vertical = Control.GROW_DIRECTION_BEGIN
	l.position.y -= 50.0
	add_child(l)
	var tw := l.create_tween()
	tw.tween_interval(tempo)
	tw.tween_property(l, "modulate:a", 0.0, 0.4)
	tw.tween_callback(l.queue_free)


func _pronto() -> void: pass
func _pode() -> bool: return true
func _viver(_dt: float) -> void: pass
func _usar() -> void: pass
