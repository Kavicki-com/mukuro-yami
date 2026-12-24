extends Node2D
## Raiz de cada sala do mapa.

const DISCRETO := preload("res://efeitos/cenario_discreto.gdshader")
const MEIO := preload("res://efeitos/cenario_meio.gdshader")
# linha em que a arte de cada camada do meio acaba (de 864)
const CORTE := {"bb_meio": 729.0, "ky_meio": 647.0, "meio_cemiterio": 743.0, "meio_ponte": 751.0, "meio_vila": 663.0, "meio_santuario": 751.0, "vi_meio": 718.0}

@export var nome := ""
## quantos dos inimigos soltos aparecem (mínimo, máximo); sorteado de novo a cada descanso. Zero = todos
@export var sorteio := Vector2i.ZERO


var _firme := Vector2.INF     # último chão em que o Mukuro pisou dentro da sala
var _area := Rect2()


func _ready() -> void:
	var p := $Pecas as TileMapLayer
	var t := Vector2(p.tile_set.tile_size)
	_area = Rect2(Vector2(p.get_used_rect().position) * t, Vector2(p.get_used_rect().size) * t)
	_amenizar()
	_sortear()
	if Mapa.descanso.is_empty():
		# antes da primeira lanterna, morrer volta para onde o jogo começou
		Mapa.descanso = {"sala": Mapa.sala(), "pos": ($Mukuro as Node2D).global_position}
	# a prata que ficou aqui quando ele morreu
	if not Mapa.alma.is_empty() and Mapa.alma.sala == Mapa.sala():
		var alma := Node2D.new()
		alma.set_script(preload("res://objetos/alma.gd"))
		alma.position = Vector2(Mapa.alma.x, Mapa.alma.y)
		add_child(alma)
	var k := "visitou/" + str(name)
	if not Mapa.feito.has(k):
		Mapa.feito[k] = true
		get_tree().call_group.call_deferred("hud", "titulo", nome)


## ninguém cai para sempre: saiu do mapa, volta para o último chão firme
func _physics_process(_dt: float) -> void:
	var mk = get_tree().get_first_node_in_group("mukuro")
	if mk == null or mk.morto or mk.afogando or Mapa.trocando:
		return
	var p: Vector2 = mk.global_position
	if _firme == Vector2.INF:
		_firme = p
	if mk.is_on_floor() and p.y < _area.end.y and p.x > _area.position.x + 100.0 and p.x < _area.end.x - 100.0:
		_firme = p
	var caiu := p.y > _area.end.y + 500.0
	if caiu or p.x < _area.position.x - 160.0 or p.x > _area.end.x + 160.0:
		mk.global_position = _firme
		mk.velocity = Vector2.ZERO
		mk.reset_physics_interpolation()
		mk.camera.reset_smoothing()
		if caiu:
			mk.ferir(15.0, 0)
			mk.velocity = Vector2.ZERO


## os que ficam de fora contam como vencidos até o próximo descanso
func _sortear() -> void:
	if sorteio == Vector2i.ZERO or Mapa.sorteadas.has(name):
		return
	Mapa.sorteadas[name] = true
	var soltos := get_children().filter(func(e): return "casa_id" in e and e.casa_id != "")
	soltos.shuffle()
	for e in soltos.slice(randi_range(sorteio.x, sorteio.y)):
		Mapa.vencidos[e.casa_id] = true
		e._dormir()


## o cenário é complemento: fundo apagado, enfeites um pouco mais escuros que o chão
func _amenizar() -> void:
	var m := ShaderMaterial.new()
	m.shader = DISCRETO
	for n in get_children():
		var nm := str(n.name)
		if nm.begins_with("Meio"):
			_vestir_meio(n)
		elif nm.begins_with("Fundo") or nm == "Tras":
			_vestir(n, m)
		elif nm == "Enfeites":
			(n as CanvasItem).modulate *= Color(0.86, 0.88, 0.92)


func _vestir_meio(n: Node) -> void:
	for s in n.get_children():
		if not s is Sprite2D or s.texture == null or s.material != null:
			continue
		var corte: float = CORTE.get(s.texture.resource_path.get_file().get_basename(), 864.0)
		var m := ShaderMaterial.new()
		m.shader = MEIO
		m.set_shader_parameter("corte", corte / 864.0)
		s.material = m


func _vestir(n: Node, m: ShaderMaterial) -> void:
	if (n is Sprite2D or n is TileMapLayer or n is TextureRect) and n.material == null:
		n.material = m
	for c in n.get_children():
		_vestir(c, m)
