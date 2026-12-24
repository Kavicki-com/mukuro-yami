extends Interacao
## O 11º Jizō (FU2, docs/enredo-roteiro.md): está quebrado e só se conserta quando os outros dez já foram rezados.
## Consertado, vale como os de objetos/jizo.gd: grava "jizo/<sala>/<nó>" em Mapa.feito (é o que o fim.gd,
## o inventário e o mapa contam) e mostra o que está escrito no babador.
## Folha: 6 quadros de 360x429 numa linha (1 quebrado, 2 cabeça no lugar, 3 fios de luz, 4 inteiro,
## 5 com babador, 6 igual ao 5 com brilho: não é usado), na mesma escala do Jizō de at_obj1.

const TEX := preload("res://assets/cenario/fu_jizo_conserto.webp")
const QUADRO := Vector2(360, 429)
const BASE := Vector2(-180, -403)   # o pé do pedestal, igual nos 6 quadros
const ESCALA := 0.42
const OUTROS := 10                  # os Jizōs das outras regiões
## conserto: [segundo em que entra, quadro]. O último é o do babador: é nele que a reza conta.
const PASSOS := [[0.55, 1], [1.25, 2], [2.05, 3], [2.75, 4]]
const FUNDIR := 0.3                 # um quadro aparece por cima do outro
const SOLTAR := 3.3                 # o Mukuro se levanta
const AJOELHADO := 0.64             # fração de BAU_T em que ele fica de joelhos, mãos para baixo (NMbau3)

@export_multiline var escrito := "Para Hotaru. Pode soltar a mão dele."
## enfeite que este Jizō substitui na sala (o quebrado antigo de fu_objetos): some
@export var esconde: NodePath

var inteiro := false
var _k := ""
var _outros := 0
var _t := -1.0              # tempo do conserto; < 0 = parado
var _passo := 0
var _spr: Sprite2D
var _novo: Sprite2D
var _tw: Tween              # a fusão entre dois quadros


func _pronto() -> void:
	z_index = -1
	var velho := get_node_or_null(esconde) if not esconde.is_empty() else null
	if velho is CanvasItem:
		velho.visible = false
	_spr = _sprite()
	_novo = _sprite()
	_novo.visible = false
	_k = "jizo/" + Mapa.chave(self)
	inteiro = Mapa.feito.has(_k)
	_quadro(_spr, 4 if inteiro else 0)
	_contar()


func _sprite() -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = TEX
	s.centered = false
	s.region_enabled = true
	s.offset = BASE
	s.scale = Vector2.ONE * ESCALA
	add_child(s)
	return s


func _quadro(s: Sprite2D, i: int) -> void:
	s.region_rect = Rect2(Vector2(QUADRO.x * i, 0), QUADRO)


## quantos dos outros Jizōs já foram rezados, e o que o ↑ faz agora
func _contar() -> void:
	_outros = 0
	for c in Mapa.feito:
		if str(c).begins_with("jizo/") and str(c) != _k:
			_outros += 1
	texto_aviso = "↑ · Rezar" if inteiro else ("↑ · Consertar" if _outros >= OUTROS else "↑ · Olhar")


func _pode() -> bool:
	return _t < 0.0


func _usar() -> void:
	_contar()
	if inteiro:
		Sons.tocar("iBell0", 0.45, 20)
		dizer("“%s”" % escrito, 4.0)
		return
	if _outros < OUTROS:
		var n := OUTROS - _outros
		Sons.tocar("fStone1", 0.3, 40)
		dizer("O Jizō está quebrado. %s." % ("Falta 1 Jizō" if n == 1 else "Faltam %d Jizōs" % n), 3.5)
		return
	# os dez estão rezados: o Mukuro se ajoelha e a estátua se refaz, com luz de vaga-lume
	# (o roteiro não diz quem conserta)
	_t = 0.0
	_passo = 0
	mk.abrir_bau(global_position.x)
	Sons.tocar("kCloth1", 0.4, 40, 0.9)
	Efeitos.de(self).desenho("fx_vagalumes", global_position, 0.9)


func _viver(dt: float) -> void:
	if _t < 0.0:
		return
	if mk.morto:
		_t = -1.0
		if not inteiro:      # morreu antes do babador: a estátua volta a estar quebrada
			if _tw != null:
				_tw.kill()
			_quadro(_spr, 0)
			_spr.modulate.a = 1.0
			_novo.visible = false
		return
	_t += dt
	# durante o conserto o Mukuro não toma dano e fica de joelhos (a pose do baú, parada no 4º quadro).
	# A Hotaru fica como está: o "inv" dela é a pose de machucada, piscando.
	mk.inv = maxf(mk.inv, 0.3)
	while _passo < PASSOS.size() and _t >= PASSOS[_passo][0]:
		_passar(PASSOS[_passo][1])
		_passo += 1
	if _t >= SOLTAR:
		_t = -1.0
		mk.bau_t = mk.BAU_T * 0.2      # os dois últimos quadros: ele se levanta
	else:
		mk.bau_t = maxf(mk.bau_t, mk.BAU_T * AJOELHADO)


func _passar(i: int) -> void:
	var fx := Efeitos.de(self)
	var cabeca := global_position + Vector2(0, -150)
	var peito := global_position + Vector2(0, -95)
	_quadro(_novo, i)
	_novo.modulate.a = 0.0
	_novo.visible = true
	_tw = create_tween()
	_tw.tween_property(_novo, "modulate:a", 1.0, FUNDIR)
	_tw.tween_property(_spr, "modulate:a", 0.0, 0.15)
	_tw.tween_callback(_trocar.bind(i))
	match i:
		1:      # a cabeça volta para o lugar
			Sons.tocar("fStone2", 0.5, 40)
			fx.faiscas(cabeca, 10, Color("ffe9a0"), 120.0, 0.6, 4.0, -200.0)
		2:      # fios de luz nas rachaduras
			Sons.tocar("iBell1", 0.35, 20)
			fx.desenho("fx_luz_ouro", peito, 0.6)
			fx.faiscas(peito, 16, Color("ffe07a"), 160.0, 0.8, 4.0, -260.0)
		3:      # a pedra fecha
			Sons.tocar("fStone0", 0.35, 40)
		4:      # o babador: agora ele é o décimo primeiro
			inteiro = true
			Mapa.feito[_k] = true
			_contar()
			get_tree().call_group("hud", "mensagem", "Jizō %d de 11" % (_outros + 1), 2.5)
			fx.desenho("fx_vagalumes", global_position, 0.9)
			Sons.tocar("iBell0", 0.45, 20)
			dizer("“%s”" % escrito, 4.0)


func _trocar(i: int) -> void:
	_quadro(_spr, i)
	_spr.modulate.a = 1.0
	_novo.visible = false
