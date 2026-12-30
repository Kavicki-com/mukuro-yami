extends Node2D
## Riscos do ancinho na areia do jardim, na face da frente do chão. Desviam de todas as lanternas,
## menos de uma: nela os riscos sobem e se juntam. É a pista do quebra-cabeça.
## A posição do nó é a borda do chão, à esquerda.

@export var largura := 3000.0
## distância das lanternas até a borda esquerda, em pixels
@export var pedras := PackedFloat32Array()
@export var certa := 0

const LINHAS := 5
const AREIA := Color(0.36, 0.36, 0.36)      # leito de areia: sem ele os riscos ficavam soltos por cima da pedra


func _ready() -> void:
	z_index = -1
	var leito := Polygon2D.new()
	leito.polygon = PackedVector2Array([Vector2(0, 30), Vector2(largura, 30), Vector2(largura, 128), Vector2(largura, 176), Vector2(0, 176), Vector2(0, 128)])
	var some := Color(AREIA, 0.0)
	leito.vertex_colors = PackedColorArray([AREIA, AREIA, AREIA, some, some, AREIA])
	add_child(leito)
	for i in LINHAS:
		var l := Line2D.new()
		l.width = 4.0
		l.default_color = Color(0.78, 0.8, 0.84, 0.42 - i * 0.045)
		var x := 0.0
		while x <= largura:
			l.add_point(Vector2(x, _y(x, i)))
			x += 12.0
		add_child(l)


func _y(x: float, i: int) -> float:
	var y := 46.0 + i * 21.0 + sin(x * 0.013 + i * 0.5) * 4.0
	for k in pedras.size():
		var q := exp(-pow((x - pedras[k]) / 115.0, 2.0))
		if k == certa:
			y = lerpf(y, 16.0 + i * 3.0, q)      # sobem até o pé da lanterna
		else:
			y += q * (26.0 - i * 3.0)            # passam por baixo, desviando
	return y
