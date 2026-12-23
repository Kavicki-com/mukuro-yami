extends Node2D
## Chuva sobre a tela inteira, atrás do HUD. Acompanha a câmera para não parecer grudada na lente.

@export var forca := 0.5

var _m := ShaderMaterial.new()


func _ready() -> void:
	var c := CanvasLayer.new()
	c.layer = 2
	add_child(c)
	var r := ColorRect.new()
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_m.shader = preload("res://objetos/chuva.gdshader")
	_m.set_shader_parameter("forca", forca)
	r.material = _m
	c.add_child(r)


func _process(_dt: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam != null:
		_m.set_shader_parameter("camera", cam.get_screen_center_position())
