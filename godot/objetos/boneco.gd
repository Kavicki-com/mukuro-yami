extends Node2D
## Boneco de treino da sala de teste: não morre, balança ao levar golpe e mostra o dano.
## Golpe leve: quadros 1-3. Golpe pesado: quadros 4-6.

const ESCALA := 1.0   # da altura do Mukuro com o chapéu (pedido do Jorge)
const TEX := preload("res://assets/objetos/at_boneco.webp")
# recortes (assets/mukuro/recortes_golpes.json): [x no atlas, largura, altura, âncora x]
const QUADROS := [
	[0, 93, 290, 43.0], [95, 121, 290, 41.5], [218, 108, 290, 43.5], [328, 99, 290, 51.5],
	[429, 136, 290, 63.0], [567, 109, 290, 60.5], [678, 93, 290, 43.0],
]
const LEVE := [[1, 0.07], [2, 0.08], [3, 0.1]]
const PESADO := [[4, 0.08], [5, 0.1], [6, 0.12]]

## altura do corpo para o golpe acertar (do chão para cima)
var altura := 280.0

@onready var sprite: Sprite2D = $Sprite

var _seq: Array = []
var _i := 0
var _t := 0.0
var _lado := 1
var _flash := 0.0


func _ready() -> void:
	add_to_group("alvos")
	_mostrar(0)


func levar_golpe(dano: float, dir: int, pesado: bool, ponto: Vector2) -> void:
	_seq = PESADO if pesado else LEVE
	_i = 0
	_t = 0.0
	_lado = dir
	_flash = 0.1
	var fx := Efeitos.de(self)
	fx.numero(global_position + Vector2(randf_range(-28, 28), -altura - 30 - randf_range(0, 24)), str(roundi(dano)))
	fx.desenho("corte_impacto", ponto, 0.52 if pesado else 0.38, dir)
	Sons.acerto(pesado)   # som da arma que acertou (katana: lâmina)


func _process(delta: float) -> void:
	var dt := Impacto.dt(delta)
	_flash = maxf(0.0, _flash - dt)
	if _seq.is_empty():
		_mostrar(0)
		return
	_t += dt
	while _t >= _seq[_i][1]:
		_t -= _seq[_i][1]
		_i += 1
		if _i >= _seq.size():
			_seq = []
			_mostrar(0)
			return
	_mostrar(_seq[_i][0])


func _mostrar(n: int) -> void:
	var q: Array = QUADROS[n]
	sprite.region_rect = Rect2(q[0], 0, q[1], q[2])
	sprite.offset = Vector2(-q[3], -q[2])
	# os quadros balançam para a direita; golpe vindo da direita espelha
	sprite.scale = Vector2(ESCALA * (_lado if n > 0 else 1), ESCALA)
	(sprite.material as ShaderMaterial).set_shader_parameter("quanto", 0.35 if _flash > 0.0 else 0.0)  # HTML: 0.55, mas a palha clara estoura no branco
