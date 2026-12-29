extends Node2D
## Lanterna de pedra do jardim. Só uma guarda o tesouro: o desenho da areia (objetos/areia.gd) mostra qual.
## Com um golpe ela afunda e o baú aparece; as erradas só balançam.

@export var certa := false
@export var tesouro: NodePath
@export var chave := "ko9_jardim"

const REG := Rect2(458, 0, 135, 344)
const ESC := 0.85

var altura := 290.0
var _treme := 0.0
var _spr := Sprite2D.new()


func _ready() -> void:
	z_index = -1
	_spr.texture = preload("res://assets/cenario/ko_objetos.webp")
	_spr.region_enabled = true
	_spr.region_rect = REG
	_spr.centered = false
	_spr.offset = Vector2(-REG.size.x / 2.0, -REG.size.y + 6)
	_spr.scale = Vector2.ONE * ESC
	_spr.modulate = Color(0.8, 0.84, 0.95)
	add_child(_spr)
	if certa and Mapa.feito.has(chave):
		_spr.visible = false
		return
	add_to_group("alvos")
	if certa:
		_bau(false)


func _bau(sim: bool) -> void:
	var b := get_node(tesouro) as Node2D
	b.visible = sim
	b.process_mode = Node.PROCESS_MODE_INHERIT if sim else Node.PROCESS_MODE_DISABLED


func _process(dt: float) -> void:
	_treme = maxf(0.0, _treme - dt)
	_spr.position.x = sin(_treme * 60.0) * 14.0 * _treme


func levar_golpe(_dano: float, dir: int, _pesado: bool, ponto: Vector2) -> void:
	Efeitos.de(self).desenho("corte_impacto", ponto, 0.4, dir)
	Sons.tocar("impDeep", 0.4, 40, 1.3)
	_treme = 0.35
	if not certa or Mapa.feito.has(chave):
		return
	Mapa.feito[chave] = true
	remove_from_group("alvos")
	Efeitos.de(self).desenho("poeira", global_position, 0.8)
	Impacto.tremer(6.0)
	var tw := create_tween()
	tw.tween_property(_spr, "region_rect:size:y", 0.0, 0.9).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(_spr, "offset:y", 6.0, 0.9).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void: _bau(true))
