extends Node
## Sensação de impacto, como no HTML: pausa de impacto (hitstop), tremor de tela e clarão.
## Uso: Impacto.pausar(0.05)  Impacto.tremer(7)  Impacto.clarao(Color.WHITE, 0.35, 0.12)
## Na pausa o jogo continua lendo os botões; só movimento, animação e efeitos param.
## Quem anima usa Impacto.dt(delta), que vale 0 durante a pausa (dt_ no HTML).

var pausa := 0.0        # segundos reais que o jogo fica parado
var tremor := 0.0       # força do tremor (cai 40 por segundo)
var lento := 1.0        # câmera lenta (finalizador: 0,3)
var _clarao: ColorRect
var _clarao_a := 0.0
var _clarao_d := 0.0
var _clarao_t := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var camada := CanvasLayer.new()
	camada.layer = 50
	add_child(camada)
	_clarao = ColorRect.new()
	_clarao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clarao.set_anchors_preset(Control.PRESET_FULL_RECT)
	_clarao.color = Color(1, 1, 1, 0)
	camada.add_child(_clarao)


func _process(rdt: float) -> void:
	# o delta daqui não é zerado pela pausa de impacto (só Impacto.dt é), então serve de relógio
	if pausa > 0.0:
		pausa -= rdt
		if pausa <= 0.0:
			pausa = 0.0
	tremor = maxf(0.0, tremor - rdt * 40.0)
	_descanso = maxf(0.0, _descanso - rdt)
	if _clarao_t < _clarao_d:
		_clarao_t += rdt
		_clarao.color.a = _clarao_a * maxf(0.0, 1.0 - _clarao_t / _clarao_d)


func pausar(t: float) -> void:
	pausa = maxf(pausa, t)


## delta do jogo: 0 durante a pausa de impacto
func dt(delta: float) -> float:
	return 0.0 if pausa > 0.0 else delta * lento


## Os números de quem chama são os do HTML; aqui o golpe comum quase não treme e só o impacto grande sacode
## (QA de 24/12/2026, item 6). O ajuste do menu multiplica o resto.
func tremer(forca: float) -> void:
	var k := 0.2 if forca < 10.0 else (0.4 if forca < 20.0 else 0.65)
	tremor = maxf(tremor, forca * k * Ajustes.tremor)


## deslocamento da câmera neste instante (mesma fórmula do HTML)
func deslocamento() -> Vector2:
	var t := Time.get_ticks_msec() / 1000.0 * 38.0
	return Vector2(tremor * sin(t * 1.7), tremor * sin(t * 2.3 + 2.0))


## sequência de clarões (flashSeq no HTML): [[cor ou null, alfa, duração, some?], ...]
## Piscar várias vezes seguidas é risco para quem tem epilepsia fotossensível: toca só o último clarão, que some devagar.
func sequencia(passos: Array) -> void:
	var p: Array = passos[-1]
	_descanso = 0.0
	clarao(p[0], p[1], maxf(p[2], 0.5))


const ENTRE_CLAROES := 0.5     # nunca mais de dois clarões por segundo
var _descanso := 0.0


func clarao(cor: Color, alfa: float, duracao: float) -> void:
	if _descanso > 0.0:
		return
	_descanso = ENTRE_CLAROES
	alfa *= 0.12 if Ajustes.menos_clarao else 0.5
	_clarao.color = Color(cor.r, cor.g, cor.b, alfa)
	_clarao_a = alfa
	_clarao_d = maxf(duracao, 0.25)
	_clarao_t = 0.0
