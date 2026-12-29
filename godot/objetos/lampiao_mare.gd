extends Node2D
## Lampião de pedra da praia: aceso enquanto a areia em volta está firme. Pisca e apaga antes de a água vir.
## A posição do nó é o pé do lampião.

@export var agua: NodePath
## segundos antes da enchente em que ele apaga
@export var aviso := 1.4
@export var escala := 0.85

const REG := Rect2(721, 0, 115, 323)

var _a: Node
var _luz := Sprite2D.new()
var _forca := 1.0
var _acesa := true


func _ready() -> void:
	z_index = -2
	_a = get_node(agua)
	var s := Sprite2D.new()
	s.texture = preload("res://assets/cenario/mi_objetos.webp")
	s.region_enabled = true
	s.region_rect = REG
	s.centered = false
	s.offset = Vector2(-REG.size.x / 2.0, -REG.size.y + 8)
	s.scale = Vector2.ONE * escala
	s.modulate = Color(0.8, 0.84, 0.92)
	add_child(s)
	var g := Gradient.new()
	g.set_color(0, Color(1.0, 0.78, 0.4, 0.95))
	g.set_color(1, Color(1.0, 0.6, 0.25, 0.0))
	g.add_point(0.18, Color(1.0, 0.68, 0.32, 0.5))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 256
	t.height = 256
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	_luz.texture = t
	_luz.position = Vector2(0, -216.0 * escala)
	_luz.scale = Vector2.ONE * 2.2
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_luz.material = m
	add_child(_luz)


## falta quanto para a água começar a subir (0 = já está subindo ou cheia)
func _falta() -> float:
	return maxf(0.0, _a.espera - _a._mare) if _a._nivel <= 0.0 else 0.0


func _process(dt: float) -> void:
	var f := _falta()
	var firme := f > aviso
	if _acesa and not firme and f > 0.0:
		Sons.cena("ag_passo", 0.6)
	_acesa = firme
	var alvo := 1.0
	if not firme:
		alvo = 0.0
	elif f < aviso + 0.9:
		alvo = 1.0 if fmod(f, 0.3) > 0.14 else 0.35
	_forca = move_toward(_forca, alvo, dt * 7.0)
	_luz.modulate.a = _forca * (0.92 + 0.08 * sin(Time.get_ticks_msec() * 0.011))
