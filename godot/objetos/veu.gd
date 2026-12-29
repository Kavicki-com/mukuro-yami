extends StaticBody2D
## Maldição roxa: barra a passagem. Espada comum não corta; só o corte do véu (Onomichi) rasga. Não volta mais, a não ser com "volta".
## Em pé fecha um corredor (a posição é o pé dele); deitado cobre um buraco (a posição é o meio da borda).

const TEX := preload("res://assets/cenario/on_veu.webp")
const QUADRO := Vector2(216, 378)
const COLUNA := preload("res://objetos/coluna_roxa.gd")

## só para o deitado; em pé ele mede sozinho, do chão até o teto da sala
@export var comprimento := 384.0
@export var deitado := false
## segundos aberto até fechar de novo (0 = rasgou, acabou)
@export var volta := 0.0
## com chefe, o véu só surge quando a vida dele chega nesta fração, e some quando ele cai (use com "volta")
@export var chefe: NodePath
@export var fracao := 0.6

var altura := 300.0
var vida := 1
var _t := 0.0
var _rasgou := -1.0
var _avisou := 0.0
var _spr: Node2D
var _dorme := false


func _ready() -> void:
	if Mapa.feito.has(Mapa.chave(self)):
		queue_free()
		return
	add_to_group("alvos")
	add_to_group("veus")
	var teto := [comprimento, false] if deitado else COLUNA.ate_o_teto(self, global_position)
	altura = 40.0 if deitado else teto[0]
	z_index = 1
	if deitado:
		var s := Sprite2D.new()
		s.texture = TEX
		s.region_enabled = true
		s.scale = Vector2(0.75, comprimento / QUADRO.y)
		s.rotation = PI / 2
		s.position = Vector2(0, 26)
		_spr = s
	else:
		_spr = COLUNA.new()
		_spr.montar(altura)
	add_child(_spr)
	var f := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	var parede: float = altura if teto[1] else maxf(altura + 400.0, 1600.0)
	r.size = Vector2(comprimento, 50) if deitado else Vector2(90, parede)
	f.shape = r
	f.position = Vector2(0, 15) if deitado else Vector2(0, -parede / 2.0)
	add_child(f)
	_quadro(0)
	if not chefe.is_empty():
		_dorme = true
		_spr.visible = false
		f.disabled = true
		remove_from_group("alvos")


func _quadro(i: int) -> void:
	if deitado:
		(_spr as Sprite2D).region_rect = Rect2(Vector2(i * QUADRO.x, 0), QUADRO)
	else:
		_spr.quadro(i)


func _process(dt: float) -> void:
	_t += dt
	if not chefe.is_empty() and _espera_chefe():
		return
	_avisou = maxf(0.0, _avisou - dt)
	if _rasgou >= 0.0:
		_rasgou += dt
		_quadro(mini(5, 3 + int(_rasgou / 0.14)))
		_spr.modulate.a = 1.0 - clampf((_rasgou - 0.4) / 0.35, 0.0, 1.0)
		if volta > 0.0:
			_voltando()
		elif _rasgou > 0.75:
			queue_free()
		return
	_quadro([0, 1, 2, 1][int(_t * 5.0) % 4])


## true enquanto o véu do chefe ainda não surgiu
func _espera_chefe() -> bool:
	var c := get_node_or_null(chefe)
	var vivo: bool = c != null and c.vida > 0.0
	if _dorme:
		if vivo and c.vida <= c.VIDA_MAX * fracao:
			_dorme = false
			_spr.visible = true
			_rasgou = maxf(0.0, volta - 1.2)
		return _dorme
	if not vivo:
		chefe = NodePath("")
		volta = 0.0
		rasgar()
	return false


## o véu que se refaz: avisa com um fio fraco, espera quem estiver no meio sair e fecha
func _voltando() -> void:
	var falta := volta - _rasgou
	if falta > 1.2:
		return
	_quadro([0, 1, 2, 1][int(_t * 9.0) % 4])
	_spr.modulate.a = 0.12 + 0.3 * absf(sin(_t * 11.0))
	if falta > 0.0:
		return
	var mk := get_tree().get_first_node_in_group("mukuro") as Node2D
	if mk != null:
		var d := mk.global_position - global_position
		if (absf(d.x) < comprimento / 2.0 + 40.0 and absf(d.y - 60.0) < 220.0) if deitado else (absf(d.x) < 95.0 and d.y < 60.0 and d.y > -altura - 60.0):
			return
	_rasgou = -1.0
	_spr.modulate.a = 1.0
	add_to_group("alvos")
	for f in get_children():
		if f is CollisionShape2D:
			f.set_deferred("disabled", false)
	Sons.cena("veu", 0.6)


func levar_golpe(_dano: float, _dir: int, _pesado: bool, ponto: Vector2) -> void:
	Efeitos.de(self).faiscas(ponto, 8, Color("b06bff"), 320, 0.4, 5, 0)
	if _avisou <= 0.0 and _rasgou < 0.0:
		_avisou = 5.0
		get_tree().call_group("hud", "aviso", "Uma maldição roxa. A espada passa sem cortar." if not Progresso.poderes.get("veu", false) else "Corte do véu: segure o ataque (%s), segure ↑ e solte." % preload("res://sistema/botoes.gd").tecla("golpe"), 2.8)


## o corte do véu chega até aqui? em pé: na frente do Mukuro; deitado: embaixo ou logo ao lado
func alcanca(de: Vector2, lado: int) -> bool:
	var d := global_position - de
	if deitado:
		return absf(d.x) < comprimento / 2.0 + 180.0 and absf(d.y) < 160.0
	return absf(d.x) < 330.0 and (d.x * lado > 0.0 or absf(d.x) < 70.0) and absf(d.y) < 420.0


## chamado pelo corte do véu
func rasgar() -> void:
	if _rasgou >= 0.0 or _dorme:
		return
	_rasgou = 0.0
	if volta <= 0.0:
		Mapa.feito[Mapa.chave(self)] = true
	remove_from_group("alvos")
	for f in get_children():
		if f is CollisionShape2D:
			f.set_deferred("disabled", true)
	Sons.cena("veu")
	Impacto.tremer(8.0)
