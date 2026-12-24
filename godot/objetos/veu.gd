extends StaticBody2D
## Maldição roxa: barra a passagem. Espada comum não corta; só o corte do véu (Onomichi) rasga, e aí não volta mais.
## Em pé fecha um corredor (a posição é o pé dele); deitado cobre um buraco (a posição é o meio da borda).

const TEX := preload("res://assets/cenario/on_veu.webp")
const QUADRO := Vector2(216, 378)

@export var comprimento := 384.0
@export var deitado := false

var altura := 300.0
var vida := 1
var _t := 0.0
var _rasgou := -1.0
var _avisou := 0.0
var _spr: Sprite2D


func _ready() -> void:
	if Mapa.feito.has(Mapa.chave(self)):
		queue_free()
		return
	add_to_group("alvos")
	add_to_group("veus")
	altura = 40.0 if deitado else comprimento
	z_index = 1
	_spr = Sprite2D.new()
	_spr.texture = TEX
	_spr.region_enabled = true
	_spr.scale = Vector2(0.75 if deitado else 1.0, comprimento / QUADRO.y)
	_spr.rotation = PI / 2 if deitado else 0.0
	_spr.position = Vector2(0, 26) if deitado else Vector2(0, -comprimento / 2.0)
	add_child(_spr)
	var f := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(comprimento, 50) if deitado else Vector2(90, 1600)
	f.shape = r
	f.position = Vector2(0, 15) if deitado else Vector2(0, -800)
	add_child(f)
	_quadro(0)


func _quadro(i: int) -> void:
	_spr.region_rect = Rect2(Vector2(i * QUADRO.x, 0), QUADRO)


func _process(dt: float) -> void:
	_t += dt
	_avisou = maxf(0.0, _avisou - dt)
	if _rasgou >= 0.0:
		_rasgou += dt
		_quadro(mini(5, 3 + int(_rasgou / 0.14)))
		_spr.modulate.a = 1.0 - clampf((_rasgou - 0.4) / 0.35, 0.0, 1.0)
		if _rasgou > 0.75:
			queue_free()
		return
	_quadro([0, 1, 2, 1][int(_t * 5.0) % 4])


func levar_golpe(_dano: float, _dir: int, _pesado: bool, ponto: Vector2) -> void:
	Efeitos.de(self).faiscas(ponto, 8, Color("b06bff"), 320, 0.4, 5, 0)
	if _avisou <= 0.0 and _rasgou < 0.0:
		_avisou = 5.0
		get_tree().call_group("hud", "mensagem", "Uma maldição roxa. A espada passa sem cortar." if not Progresso.poderes.get("veu", false) else "Corte do véu: segure o ataque, segure ↑ e solte.", 2.8)


## o corte do véu chega até aqui? em pé: na frente do Mukuro; deitado: embaixo ou logo ao lado
func alcanca(de: Vector2, lado: int) -> bool:
	var d := global_position - de
	if deitado:
		return absf(d.x) < comprimento / 2.0 + 180.0 and absf(d.y) < 160.0
	return absf(d.x) < 330.0 and (d.x * lado > 0.0 or absf(d.x) < 70.0) and absf(d.y) < 420.0


## chamado pelo corte do véu
func rasgar() -> void:
	if _rasgou >= 0.0:
		return
	_rasgou = 0.0
	Mapa.feito[Mapa.chave(self)] = true
	remove_from_group("alvos")
	for f in get_children():
		if f is CollisionShape2D:
			f.set_deferred("disabled", true)
	Sons.tocar("kSlice", 0.7, 30, 1.2)
	Impacto.tremer(8.0)
