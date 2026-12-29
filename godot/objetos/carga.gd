extends Node2D
## Carga pendurada numa corda. Quando o chão treme (o Ōiwa bate), ela balança e despenca:
## machuca quem estiver embaixo, ele também. Depois de um tempo outra desce do alto.
## A posição do nó é o fundo da carga pendurada.

@export var dano := 20.0
@export var volta := 9.0
@export var corda := 1100.0
## atraso até cair, para as cargas não despencarem todas juntas
@export var atraso := 0.6

const REG := Rect2(813, 0, 193, 157)
const DESCE := 900.0

enum { PRESA, TREME, CAI, FORA, DESCENDO }

var estado := PRESA
var _t := 0.0
var _vy := 0.0
var _chao := INF
var _caixa := Node2D.new()
var _sombra := Polygon2D.new()
var _corda := Node2D.new()


func _ready() -> void:
	add_to_group("cargas")
	z_index = 1
	var s := Sprite2D.new()
	s.texture = preload("res://assets/cenario/os_objetos.webp")
	s.region_enabled = true
	s.region_rect = REG
	s.centered = false
	s.offset = Vector2(-REG.size.x / 2.0, -REG.size.y)
	_caixa.add_child(s)
	_corda.set_script(preload("res://objetos/apoio.gd"))
	_corda.tipo = "corda"
	_corda.altura = corda
	_corda.position.y = -REG.size.y + 14
	_corda.z_index = -1
	add_child(_corda)
	add_child(_caixa)
	var pts := PackedVector2Array()
	for i in 20:
		pts.append(Vector2(cos(TAU * i / 20.0) * 110.0, sin(TAU * i / 20.0) * 12.0))
	_sombra.polygon = pts
	_sombra.color = Color(0, 0, 0, 0.45)
	_sombra.visible = false
	add_child(_sombra)


## chamado pelo chefe para o grupo "cargas"
func cair() -> void:
	if estado != PRESA:
		return
	estado = TREME
	_t = 0.0
	var q := PhysicsRayQueryParameters2D.create(global_position + Vector2(0, 20), global_position + Vector2(0, 2000))
	q.collision_mask = 1
	var mk := get_tree().get_first_node_in_group("mukuro") as CharacterBody2D
	if mk != null:
		q.exclude = [mk.get_rid()]
	var r := get_world_2d().direct_space_state.intersect_ray(q)
	_chao = r.position.y - global_position.y if not r.is_empty() else 1500.0
	_sombra.position.y = _chao
	_sombra.visible = true


func _physics_process(delta: float) -> void:
	var dt := Impacto.dt(delta)
	_t += dt
	match estado:
		TREME:
			_caixa.position.x = sin(_t * 55.0) * 7.0
			_corda.position.x = _caixa.position.x * 0.5
			_sombra.modulate.a = minf(1.0, _t / atraso)
			if _t >= atraso:
				estado = CAI
				_vy = 0.0
				_corda.visible = false
				Sons.cena("tabua2")
		CAI:
			_vy += 3000.0 * dt
			_caixa.position.y += _vy * dt
			_acertar()
			if _caixa.position.y >= _chao:
				_quebrar()
		FORA:
			if _t >= volta:
				estado = DESCENDO
				_t = 0.0
				_caixa.visible = true
				_corda.visible = true
		DESCENDO:
			var k := 1.0 - smoothstep(0.0, 1.0, minf(1.0, _t / 1.4))
			_caixa.position = Vector2(0, -DESCE * k)
			_corda.position = Vector2(0, -REG.size.y + 14 - DESCE * k)
			if _t >= 1.4:
				estado = PRESA


var _acertou := []


func _acertar() -> void:
	var p := _caixa.global_position
	var mk := get_tree().get_first_node_in_group("mukuro") as CharacterBody2D
	if mk != null and not mk in _acertou and not mk.morto and mk.inv <= 0.0 and _pega(mk.global_position, p):
		_acertou.append(mk)
		mk.ferir(dano, 1 if mk.global_position.x >= p.x else -1)
	for e: Node2D in get_tree().get_nodes_in_group("inimigos"):
		if not e in _acertou and e.estado != "morto" and _pega(e.global_position, p):
			_acertou.append(e)
			e.levar_golpe(30.0, 1 if e.global_position.x >= p.x else -1, true, p)


func _pega(pes: Vector2, p: Vector2) -> bool:
	return absf(pes.x - p.x) < 125.0 and p.y > pes.y - 260.0 and p.y - REG.size.y < pes.y


func _quebrar() -> void:
	estado = FORA
	_t = 0.0
	_acertou.clear()
	_sombra.visible = false
	_caixa.visible = false
	_caixa.position = Vector2(0, -DESCE)
	var onde := global_position + Vector2(0, _chao)
	var fx := Efeitos.de(self)
	fx.desenho("barril_quebra", onde, 0.7)
	fx.desenho("poeira", onde, 0.7)
	Sons.cena("barril")
	Impacto.tremer(8.0)
