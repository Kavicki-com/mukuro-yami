extends StaticBody2D
## Tábua podre, com cara de tábua inteira: racha e solta lascas quando o Mukuro pisa, quebra em pedaços e volta depois de um tempo.

@export var aguenta := 0.55
@export var volta := 3.0
@export var regiao := "po"      # de qual folha vem a tábua
## peça de 5 colunas a usar (coluna e linha da folha, já com as pontas prontas); zero = a tábua comum
@export var peca := Vector2i.ZERO
## em pixels, quanto sobe o que a segura (0 = nada); fica pendurado quando a tábua cai
@export var pendura := 0.0
@export var pendura_tipo := "corda"
## em pixels, quanto descem as estacas que a seguram (0 = nada); ficam de pé quando a tábua cai
@export var pe := 0.0
@export var pe_tipo := "pier"
## também cai quando um inimigo grande pisa
@export var pesados := false
## com chefe, não cai com o Mukuro: cai de vez quando a vida do chefe chega nesta fração
@export var chefe: NodePath
@export var fracao := 0.5

const LARG := 320.0

var _t := -1.0        # tempo pisado (-1 = ninguém pisou)
var _fora := 0.0      # tempo até voltar
var _spr: Sprite2D
var _forma: CollisionShape2D
var _cacos := []        # [sprite, velocidade, giro, atraso]
var _rachas := Node2D.new()
var _lasca := 0.0


func _ready() -> void:
	# a plataforma comum da região (peça de 6 com as pontas prontas, sem a 5ª coluna): inteira até ele pisar
	var folha: Image = (load("res://assets/pecas/%s_plataformas.png" % regiao) as Texture2D).get_image()
	if folha.is_compressed():
		folha.decompress()
	folha.convert(Image.FORMAT_RGBA8)
	var inteira := Image.create(int(LARG), 64, false, Image.FORMAT_RGBA8)
	for i in 5:
		inteira.blit_rect(folha, Rect2i((peca.x + i if peca != Vector2i.ZERO else [1, 2, 3, 4, 6][i]) * 64, (peca.y if peca != Vector2i.ZERO else 13) * 64, 64, 64), Vector2i(i * 64, 0))
	_spr = Sprite2D.new()
	_spr.texture = ImageTexture.create_from_image(inteira)
	_spr.centered = false
	_spr.region_enabled = true
	_spr.region_rect = Rect2(0, 0, LARG, 64)
	_spr.position.y = -10
	_spr.z_index = -1
	add_child(_spr)
	if pe > 0.0:
		for x: float in [44.0, LARG - 44.0]:
			var c := Node2D.new()
			c.set_script(preload("res://objetos/apoio.gd"))
			c.tipo = pe_tipo
			c.altura = pe
			c.position = Vector2(x, 14)
			c.modulate = Color(0.72, 0.74, 0.8)
			c.z_index = -3
			add_child(c)
	if pendura > 0.0:
		for x: float in ([LARG / 2.0] if pendura_tipo == "raiz" else [44.0, LARG - 44.0]):
			var c := Node2D.new()
			c.set_script(preload("res://objetos/apoio.gd"))
			c.tipo = pendura_tipo
			c.altura = pendura
			c.position = Vector2(x, 14)
			c.modulate = Color(0.72, 0.74, 0.8)
			c.z_index = -3
			add_child(c)
	# seis pedaços de larguras diferentes, com o corte torto
	var cortes := [0.0, 46.0, 104.0, 150.0, 214.0, 262.0, LARG]
	for i in 6:
		var c := Sprite2D.new()
		c.texture = _spr.texture
		c.region_enabled = true
		c.region_rect = Rect2(cortes[i], 0, cortes[i + 1] - cortes[i], 64)
		c.z_index = -1
		c.visible = false
		add_child(c)
		_cacos.append([c, Vector2.ZERO, 0.0, 0.0, Vector2((cortes[i] + cortes[i + 1]) / 2.0, 22.0)])
	for i in range(1, 6):
		var l := Line2D.new()
		var x: float = cortes[i]
		l.points = PackedVector2Array([Vector2(x - 5, -4), Vector2(x + 4, 5), Vector2(x - 3, 12), Vector2(x + 5, 21), Vector2(x, 29)])
		l.width = 3.5
		l.default_color = Color(0.05, 0.03, 0.02)
		_rachas.add_child(l)
	add_child(_rachas)
	_rachar(0.0)
	_forma = CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(LARG, 24)
	_forma.shape = r
	_forma.position = Vector2(LARG / 2.0, 12)
	_forma.one_way_collision = true
	add_child(_forma)


## o Mukuro, um inimigo grande ou a vida do chefe fazem a tábua ceder
func _cede() -> bool:
	if not chefe.is_empty():
		var c := get_node_or_null(chefe)
		return c != null and c.vida > 0.0 and c.vida <= c.VIDA_MAX * fracao
	var mk := get_tree().get_first_node_in_group("mukuro") as CharacterBody2D
	if mk != null and mk.is_on_floor() and _em_cima(mk.global_position):
		return true
	if pesados:
		for e in get_tree().get_nodes_in_group("inimigos"):
			if e.T.get("big", false) and not e.no_ar and _em_cima(e.global_position):
				return true
	return false


func _em_cima(p: Vector2) -> bool:
	return absf(p.y - global_position.y) < 12.0 and p.x > global_position.x - 24.0 and p.x < global_position.x + LARG + 24.0


func _physics_process(dt: float) -> void:
	if _fora > 0.0:
		_fora -= dt
		if not chefe.is_empty() and get_node_or_null(chefe) != null and get_node(chefe).vida > 0.0:
			_fora = maxf(_fora, 0.1)      # só volta depois da luta
		for c in _cacos:
			c[3] -= dt
			if c[3] > 0.0:
				continue
			c[1].y += 1900.0 * dt
			c[0].position += c[1] * dt
			c[0].rotation += c[2] * dt
			c[0].modulate.a = maxf(0.0, c[0].modulate.a - dt * 1.1)
		if _fora <= 0.0:
			_voltar()
		return
	if _t < 0.0:
		if _cede():
			_t = 0.0
			Sons.cena("tabua1")
		return
	_t += dt
	_spr.position = Vector2(sin(_t * 70.0) * 3.0, -10.0 + absf(sin(_t * 52.0)) * 3.0)
	_rachas.position = _spr.position + Vector2(0, 10)
	_rachar(_t / aguenta)
	_lasca -= dt
	if _lasca <= 0.0:
		_lasca = 0.09
		Efeitos.de(self).faiscas(global_position + Vector2(randf() * LARG, 20), 2, Color("7a5c3c"), 90, 0.7, 6, 1300)
	if _t >= aguenta:
		_fora = volta
		_quebrar()
		_forma.set_deferred("disabled", true)
		Sons.cena("tabua2")
		Efeitos.de(self).desenho("fx_lascas", global_position + Vector2(LARG / 2.0, 8), 0.6, 1, -PI / 2.0)


## as rachaduras aparecem uma depois da outra e descem
func _rachar(q: float) -> void:
	for i in _rachas.get_child_count():
		var l := _rachas.get_child(i) as Line2D
		var k := clampf(q * 1.6 - [0.45, 0.1, 0.3, 0.0, 0.55][i], 0.0, 0.5) * 2.0
		l.visible = k > 0.0
		l.scale.y = k


func _quebrar() -> void:
	_spr.visible = false
	_rachar(0.0)
	var ordem := [0.12, 0.05, 0.0, 0.03, 0.08, 0.16]
	for i in _cacos.size():
		var c: Array = _cacos[i]
		c[0].visible = true
		c[0].modulate.a = 1.0
		c[0].position = c[4]
		c[0].rotation = 0.0
		c[1] = Vector2(randf_range(-70, 70), randf_range(-120, 40))
		c[2] = randf_range(-3.5, 3.5)
		c[3] = ordem[i]


func _voltar() -> void:
	_t = -1.0
	_spr.visible = true
	_spr.modulate.a = 0.0
	_rachar(0.0)
	for c in _cacos:
		c[0].visible = false
	_spr.position = Vector2(0, -10)
	_forma.set_deferred("disabled", false)
	create_tween().tween_property(_spr, "modulate:a", 1.0, 0.25)
