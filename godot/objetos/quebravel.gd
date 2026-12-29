extends StaticBody2D
## Obstáculo desenhado que quebra com a espada (bambu, parede rachada). Golpe pesado vale por dois.
## A folha tem um quadro parado para cada golpe levado e, no fim, a quebra; o último quadro fica no chão.

@export var textura: Texture2D
## cada quadro: x na folha, largura, altura, apoio x, apoio y, esticada na vertical
@export var quadros: Array[PackedFloat32Array] = []
## quadros que tocam a cada golpe antes de quebrar (o último fica parado)
@export var golpes: Array[PackedInt32Array] = []
## quadros da quebra
@export var quebra := PackedInt32Array()
@export var escala := 1.0
## altura do corpo para o golpe acertar (do chão para cima)
@export var altura := 380.0
@export var som := ""
## o que voa a cada golpe: fx_pedras ou fx_lascas (vazio = nada)
@export var voa := ""

var vida := 1
var _fila: Array = []
var _t := 0.0
var _treme := 0.0
var _spr := Sprite2D.new()


func _ready() -> void:
	_spr.texture = textura
	_spr.centered = false
	_spr.region_enabled = true
	add_child(_spr)
	vida = golpes.size() + 1
	if Mapa.feito.has(Mapa.chave(self)):
		vida = 0
		($Corpo as CollisionShape2D).disabled = true
		_mostrar(quadros.size() - 1)
		return
	add_to_group("alvos")
	_mostrar(0)


func _mostrar(i: int) -> void:
	var q := quadros[i]
	_spr.region_rect = Rect2(q[0], 0, q[1], q[2])
	_spr.offset = Vector2(-q[3], -q[4])
	_spr.scale = Vector2(escala, escala * q[5])


func levar_golpe(_dano: float, dir: int, pesado: bool, ponto: Vector2) -> void:
	if vida <= 0:
		return
	vida = maxi(0, vida - (2 if pesado else 1))
	_treme = 0.2
	Efeitos.de(self).desenho("corte_impacto", ponto, 0.52 if pesado else 0.38, dir)
	if som == "":
		Sons.cena("bambu", 1.18 if pesado else 1.0)
	else:
		Sons.acerto(pesado, "ac_mad" if voa == "fx_lascas" else "")
	if voa != "":
		var fx := Efeitos.de(self)
		fx.desenho(voa, ponto, 1.0 if pesado else 0.75, dir)
		if vida <= 0:   # desaba: pedaços para os dois lados, em duas alturas
			fx.desenho(voa, global_position + Vector2(0, -altura * 0.7), 1.2, dir)
			fx.desenho(voa, global_position + Vector2(0, -altura * 0.35), 1.3, -dir)
	if vida > 0:
		_fila = Array(golpes[golpes.size() - vida])
	else:
		_fila = Array(quebra)
		Mapa.feito[Mapa.chave(self)] = true
		remove_from_group("alvos")
		($Corpo as CollisionShape2D).set_deferred("disabled", true)
		if som != "":
			Sons.cena("paredeq")
			Impacto.tremer(8.0)
	_t = 0.0
	_mostrar(_fila.pop_front())


func _process(delta: float) -> void:
	var dt := Impacto.dt(delta)
	_treme = maxf(0.0, _treme - dt)
	_spr.position.x = sin(_treme * 90.0) * 5.0 * (_treme / 0.2) if vida > 0 else 0.0
	_t += dt
	if not _fila.is_empty() and _t >= 0.08:
		_t = 0.0
		_mostrar(_fila.pop_front())
