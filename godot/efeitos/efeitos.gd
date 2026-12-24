class_name Efeitos
extends Node2D
## Faíscas e números flutuantes no mundo (burst e float do HTML).
## e os efeitos desenhados (quadros_efeitos.gd): bola, corte, aparar, poeira, morte, espírito, barril.
## Fica dentro da sala; quem precisa chama Efeitos.de(no).desenho(...) / .faiscas(...) / .numero(...).

var _pts: Array = []    # [pos, vel, vida, max, tamanho, gravidade, cor, soma]
var _txt: Array = []    # [Label, posição inicial, tempo]
var _des: Array = []    # [Sprite2D, nome, tempo]
var _ondas: Array = []  # [Sprite2D, centro, lado, alcance, tempo]
var _aneis: Array = []  # [[metade de trás, metade da frente], tempo]


static func de(no: Node) -> Node2D:
	return no.get_tree().get_first_node_in_group("efeitos")


func _ready() -> void:
	add_to_group("efeitos")
	z_index = 20


## burst(x, y, n, cor, velocidade, vida, tamanho, gravidade, somar) do HTML
func faiscas(pos: Vector2, n: int, cor: Color, vel: float, vida: float, tam: float, grav := 900.0) -> void:
	for i in n:
		var a := randf() * TAU
		var v := vel * (0.35 + randf() * 0.65)
		_pts.append([pos, Vector2(cos(a) * v, sin(a) * v - vel * 0.25), vida, vida, tam * (0.6 + randf() * 0.6), grav, cor])


## efeito desenhado, toca uma vez e some. lado -1 espelha; giro em radianos.
## O corte e o aparar já começam no quadro grande, que é o que fica parado na pausa de impacto.
const COMECO := {"corte_impacto": 1, "aparar": 2, "fx_palha": 1}


func desenho(nome: String, pos: Vector2, escala: float, lado := 1, giro := 0.0) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = QuadrosEfeitos.FX[nome].tex
	s.centered = false
	s.region_enabled = true
	s.scale = Vector2(-escala if lado < 0 else escala, escala)
	s.rotation = giro
	add_child(s)
	s.global_position = pos
	s.reset_physics_interpolation()
	var i: int = COMECO.get(nome, 0)
	por_quadro(s, nome, i)
	_des.append([s, nome, i / QuadrosEfeitos.FX[nome].fps + 0.001])
	return s


static func por_quadro(s: Sprite2D, nome: String, i: int) -> void:
	var q: Array = QuadrosEfeitos.FX[nome].q[i]
	s.region_rect = Rect2(q[0], q[1], q[2], q[3])
	s.offset = Vector2(-q[4], -q[5])


## anel de luz que envolve a Hotaru (amuletos), tingido da cor pedida. São duas metades presas nela:
## a de cima do desenho passa por trás do corpo e a de baixo pela frente.
func anel(quem: Node2D, altura: float, cor: Color) -> void:
	var metades: Array[Sprite2D] = []
	for frente: bool in [false, true]:
		var s := Sprite2D.new()
		s.texture = QuadrosEfeitos.FX.fx_anel.tex
		s.centered = false
		s.region_enabled = true
		s.scale = Vector2(0.72, 0.72)
		s.modulate = Color(cor, 0.9)
		s.position = Vector2(0, -altura)
		quem.add_child(s)
		if not frente:
			quem.move_child(s, 0)   # antes do corpo na ordem de desenho, na mesma camada
		s.reset_physics_interpolation()
		metades.append(s)
	_aneis.append([metades, 0.0])
	_quadro_anel(metades, 0)


func _quadro_anel(m: Array[Sprite2D], i: int) -> void:
	var q: Array = QuadrosEfeitos.FX.fx_anel.q[i]
	m[0].region_rect = Rect2(q[0], 0, q[2], q[5])
	m[0].offset = Vector2(-q[4], -q[5])
	m[1].region_rect = Rect2(q[0], q[5], q[2], q[3] - q[5])
	m[1].offset = Vector2(-q[4], 0)


## onda do Ōiwa: uma crista de terra para cada lado, que corre pelo chão até o alcance em 0,8 s.
## Para na parede e na beirada (sem chão embaixo ela some).
const ONDA_DURA := 0.8


func onda_terra(pos: Vector2, alcance: float, escala: float) -> void:
	for lado: int in [-1, 1]:
		var s := Sprite2D.new()
		s.texture = QuadrosEfeitos.FX.fx_onda_terra.tex
		s.centered = false
		s.region_enabled = true
		s.scale = Vector2(escala * lado, escala)
		add_child(s)
		s.global_position = pos + Vector2(lado * 60.0, 0)
		s.reset_physics_interpolation()
		por_quadro(s, "fx_onda_terra", 0)
		_ondas.append([s, pos, lado, alcance, 0.0])


func _mover_ondas(dt: float) -> void:
	for i in range(_ondas.size() - 1, -1, -1):
		var o: Array = _ondas[i]
		o[4] += dt
		var p: float = o[4] / ONDA_DURA
		var x: float = o[1].x + o[2] * lerpf(60.0, o[3], minf(p, 1.0))
		var y: float = o[0].global_position.y
		var r := PhysicsRayQueryParameters2D.create(Vector2(x, y - 50.0), Vector2(x, y + 60.0), 1)
		var c := get_world_2d().direct_space_state.intersect_ray(r)
		if p >= 1.0 or c.is_empty() or c.position.y < y - 49.0:
			o[0].queue_free()
			_ondas.remove_at(i)
			continue
		o[0].global_position = Vector2(x, c.position.y)
		por_quadro(o[0], "fx_onda_terra", int(p * 9.0))


## número que sobe 90 px/s e some em 1 s
func numero(pos: Vector2, texto: String, cor := Color.WHITE) -> void:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_size_override("font_size", 30)
	l.add_theme_color_override("font_color", cor)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 8)
	add_child(l)
	l.reset_size()
	l.position = pos - l.size / 2.0
	_txt.append([l, l.position, 0.0])


func _process(delta: float) -> void:
	var dt := Impacto.dt(delta)
	for i in range(_pts.size() - 1, -1, -1):
		var p: Array = _pts[i]
		p[2] -= dt
		if p[2] <= 0.0:
			_pts.remove_at(i)
			continue
		p[1].y += p[5] * dt
		p[0] += p[1] * dt
	for i in range(_txt.size() - 1, -1, -1):
		var t: Array = _txt[i]
		t[2] += dt
		var l: Label = t[0]
		l.position = t[1] - Vector2(0, t[2] * 90.0)
		l.modulate.a = maxf(0.0, 1.0 - t[2])
		if t[2] >= 1.0:
			l.queue_free()
			_txt.remove_at(i)
	for i in range(_des.size() - 1, -1, -1):
		var d: Array = _des[i]
		d[2] += dt
		var k := int(d[2] * QuadrosEfeitos.FX[d[1]].fps)
		if k >= QuadrosEfeitos.FX[d[1]].q.size():
			d[0].queue_free()
			_des.remove_at(i)
		else:
			por_quadro(d[0], d[1], k)
	for i in range(_aneis.size() - 1, -1, -1):
		var a: Array = _aneis[i]
		if not is_instance_valid(a[0][0]):
			_aneis.remove_at(i)
			continue
		a[1] += dt
		var k := int(a[1] * QuadrosEfeitos.FX.fx_anel.fps)
		if k >= QuadrosEfeitos.FX.fx_anel.q.size():
			for s: Sprite2D in a[0]:
				s.queue_free()
			_aneis.remove_at(i)
		else:
			_quadro_anel(a[0], k)
	_mover_ondas(dt)
	queue_redraw()


func _draw() -> void:
	for p in _pts:
		var k: float = p[2] / p[3]
		var c: Color = p[6]
		c.a *= k
		draw_circle(p[0] - global_position, p[4] * k, c)
