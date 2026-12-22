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
	if not _seq.is_empty():
		_seq_t += rdt
		if _seq_t >= _seq[0][2]:
			_seq_t = 0.0
			_seq.pop_front()
			if _seq.is_empty():
				_clarao.color.a = 0.0
			else:
				_seq_passo()
	if _clarao_t < _clarao_d:
		_clarao_t += rdt
		_clarao.color.a = _clarao_a * maxf(0.0, 1.0 - _clarao_t / _clarao_d)


func pausar(t: float) -> void:
	pausa = maxf(pausa, t)


## delta do jogo: 0 durante a pausa de impacto
func dt(delta: float) -> float:
	return 0.0 if pausa > 0.0 else delta * lento


func tremer(forca: float) -> void:
	tremor = maxf(tremor, forca)


## deslocamento da câmera neste instante (mesma fórmula do HTML)
func deslocamento() -> Vector2:
	var t := Time.get_ticks_msec() / 1000.0 * 38.0
	return Vector2(tremor * sin(t * 1.7), tremor * sin(t * 2.3 + 2.0))


## sequência de clarões (flashSeq no HTML): [[cor ou null, alfa, duração, some?], ...]
var _seq: Array = []
var _seq_t := 0.0


func sequencia(passos: Array) -> void:
	_seq = passos.duplicate()
	_seq_t = 0.0
	_seq_passo()


func _seq_passo() -> void:
	if _seq.is_empty():
		return
	var p: Array = _seq[0]
	if p[0] == null:
		_clarao.color.a = 0.0
		_clarao_a = 0.0
		_clarao_d = p[2]
		_clarao_t = p[2]
	elif p[3]:
		clarao(p[0], p[1], p[2])
	else:
		_clarao.color = Color(p[0].r, p[0].g, p[0].b, p[1])
		_clarao_a = p[1]
		_clarao_d = p[2]
		_clarao_t = p[2]   # fica fixo até o próximo passo


func clarao(cor: Color, alfa: float, duracao: float) -> void:
	_clarao.color = Color(cor.r, cor.g, cor.b, alfa)
	_clarao_a = alfa
	_clarao_d = duracao
	_clarao_t = 0.0
