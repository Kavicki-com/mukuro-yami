extends Interacao
## Buda grande de pedra: é ele quem dá uma habilidade de movimento (Progresso.poderes), na sala depois da luta.
## Antes da luta dorme. Luta vencida: olhos entreabertos, fios de ouro e vaga-lumes chamando. Rezar: o Mukuro se
## ajoelha, a estátua acende, o poder é dado e abre a cena de ganhar habilidade (interface/conquista.gd).
## Depois fica sereno, com a vela acesa. Jogo salvo em que o poder já veio do jeito antigo: já aparece sereno.
## Folha (assets/cenario/buda.webp): 4 quadros de 490x894 numa linha, alinhados pelo pé
## (1 adormecido, 2 despertando, 3 bênção, 4 sereno com a vela). A estátua tem 831 px de altura.
## Perto dele a câmera abre e sobe para a estátua caber inteira (personagens/mukuro.gd, pede_foco e pede_zoom):
## a sala precisa ter pelo menos 1728 px de largura e 900 px livres acima do chão.

const TEX := preload("res://assets/cenario/buda.webp")
const CONQUISTA := preload("res://interface/conquista.gd")
const QUADRO := Vector2(490, 894)
const PE := Vector2(-245, -879)        # o pé da base está em (245, 887) do quadro; afunda 8 px no chão
const NIMBO := Vector2(0, -681)        # meio do disco atrás da cabeça
const VELA := Vector2(0, -90)          # a chama da vela do quadro 4
const OURO := Color("ffd884")
const LUME := Color("d8ff8a")          # vaga-lumes, a mesma cor da cena de conquista
const DORME := 0
const CHAMA := 1
const SERENO := 2
# a reza, em segundos
const T_DESPERTA := 0.7                # os fios de ouro acendem de vez, a pedra range
const T_BENCAO := 2.1                  # a mão sobe, o nimbo acende
const T_DAR := 3.7                     # o poder é dado e a cena abre
const AJOELHADO := 0.64                # fração de BAU_T em que o Mukuro fica de joelhos (como em jizo_quebrado.gd)
# câmera: a menos de CAM_PERTO do Buda ela fica toda nele; some aos poucos até CAM_LONGE
const CAM_PERTO := 260.0
const CAM_LONGE := 700.0
const CAM_ZOOM := 0.9
const CAM_MEIO := 400.0                # altura, acima do pé, do meio da tela

## poder que o Buda dá (chave de Progresso.poderes e de conquista.gd HABILIDADES)
@export var ensina := ""
## luta que precisa estar vencida (chave de Mapa.feito); vazio = já acorda
@export var depois_de := ""

var estado := DORME
var rezando := false            # do ajoelhar até a cena de conquista fechar
var _k := ""                    # chave do próprio Buda em Mapa.feito
var _t := 0.0                   # tempo da reza
var _passo := 0
var _cena_aberta := false
var _tempo := 0.0
var _brilho := 0.0              # luz de ouro atrás da cabeça, 0 a 1
var _lumes_f := 0.0             # força dos vaga-lumes, 0 a 1
var _pedi_camera := false
var _spr: Sprite2D
var _novo: Sprite2D
var _luz: Sprite2D
var _vela: Sprite2D
var _lumes: Node2D
var _voam: Array = []
var _tw: Tween


func _pronto() -> void:
	z_index = -1
	perto = 150.0
	_k = "buda/" + Mapa.chave(self)
	_luz = _clarao(NIMBO)
	_spr = _sprite()
	_novo = _sprite()
	_vela = _clarao(VELA)
	_vela.scale = Vector2.ONE * 0.5
	_lumes = Node2D.new()
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_lumes.material = m
	add_child(_lumes)
	_lumes.draw.connect(_desenhar_lumes)
	var sorte := RandomNumberGenerator.new()
	sorte.seed = 11
	for i in 26:
		_voam.append({"x": sorte.randf_range(-250.0, 250.0), "y": sorte.randf_range(0.0, 1.0), "v": sorte.randf_range(26.0, 60.0),
			"f": sorte.randf_range(0.0, TAU), "r": sorte.randf_range(2.4, 4.2), "b": sorte.randf_range(14.0, 46.0)})
	_por(_qual())
	_brilho = _brilho_alvo()
	_lumes_f = 1.0 if estado == CHAMA else 0.0


func _sprite() -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = TEX
	s.centered = false
	s.region_enabled = true
	s.offset = PE
	add_child(s)
	return s


## mancha de luz redonda, somada ao que está atrás
func _clarao(pos: Vector2) -> Sprite2D:
	var g := Gradient.new()
	g.set_color(0, Color(OURO, 0.85))
	g.set_color(1, Color(OURO, 0.0))
	g.add_point(0.42, Color(OURO, 0.4))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 256
	t.height = 256
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	var s := Sprite2D.new()
	s.texture = t
	s.position = pos
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	s.material = m
	s.modulate.a = 0.0
	add_child(s)
	return s


func _quadro(s: Sprite2D, i: int) -> void:
	s.region_rect = Rect2(Vector2(QUADRO.x * i, 0), QUADRO)


## em que pé o Buda está, pelo que o jogo guarda
func _qual() -> int:
	if Progresso.poderes.get(ensina, false):
		return SERENO
	if depois_de == "" or Mapa.feito.has(depois_de):
		return CHAMA
	return DORME


func _por(e: int) -> void:
	estado = e
	if _tw != null:
		_tw.kill()
	_spr.modulate.a = 1.0
	_quadro(_spr, 3 if e == SERENO else 0)
	_novo.visible = e == CHAMA
	_quadro(_novo, 1)
	texto_aviso = "↑ · Olhar" if e == DORME else "↑ · Rezar"


func _nome() -> String:
	return CONQUISTA.HABILIDADES.get(ensina, {}).get("nome", "")


func _pode() -> bool:
	return not rezando


func _usar() -> void:
	match estado:
		DORME:
			Sons.tocar("fStone1", 0.3, 40)
			get_tree().call_group("hud", "aviso", "O Buda dorme. A pedra está fria.")
		SERENO:
			Sons.tocar("iBell0", 0.45, 20)
			get_tree().call_group("hud", "aviso", "Bênção do Buda: %s" % _nome())
		CHAMA:
			rezando = true
			_t = 0.0
			_passo = 0
			_cena_aberta = false
			mk.abrir_bau(global_position.x)
			Sons.tocar("kCloth1", 0.4, 40, 0.9)
			# os fios de ouro, que pulsavam, acendem de vez
			_tw = create_tween()
			_tw.tween_property(_novo, "modulate:a", 1.0, T_DESPERTA)
			_tw.tween_callback(_trocar.bind(1))


func _viver(dt: float) -> void:
	_tempo += dt
	_camera()
	if rezando:
		_rezar(dt)
	else:
		var e := _qual()
		if e != estado:
			_por(e)
		if estado == CHAMA:
			_novo.modulate.a = 0.78 + 0.22 * sin(_tempo * 1.6)
	var k := 1.0 - exp(-dt * 3.0)
	_brilho = lerpf(_brilho, _brilho_alvo(), k)
	_lumes_f = lerpf(_lumes_f, 1.0 if rezando or estado == CHAMA else 0.0, k)
	_luz.modulate.a = _brilho
	_luz.scale = Vector2.ONE * (1.6 + 1.7 * _brilho)
	# a vela treme
	var acesa := estado == SERENO and not rezando
	_vela.modulate.a = move_toward(_vela.modulate.a, (0.42 + 0.1 * sin(_tempo * 9.0) * sin(_tempo * 5.3)) if acesa else 0.0, dt * 1.2)
	_lumes.queue_redraw()


func _brilho_alvo() -> float:
	if rezando:
		return 1.0 if _t >= T_BENCAO else 0.22 + 0.25 * clampf(_t / T_BENCAO, 0.0, 1.0)
	return 0.18 + 0.08 * sin(_tempo * 1.6) if estado == CHAMA else 0.0


func _rezar(dt: float) -> void:
	if mk.morto:      # não há inimigo nesta sala, mas a reza não pode ficar presa
		rezando = false
		_por(_qual())
		return
	# de joelhos (a pose do baú, parada no 4º quadro) e sem tomar dano, até a cena fechar
	mk.inv = maxf(mk.inv, 0.3)
	mk.bau_t = maxf(mk.bau_t, mk.BAU_T * AJOELHADO)
	if _cena_aberta:
		return
	_t += dt
	if _t >= T_DESPERTA and _t < T_DAR:
		Impacto.tremer(1.2 + 2.6 * (_t - T_DESPERTA) / (T_DAR - T_DESPERTA))
	if _passo == 0 and _t >= T_DESPERTA:
		_passo = 1
		Sons.tocar("impDeep", 0.8, 0.0, 0.6)
		Sons.tocar("fStone2", 0.45, 30, 0.8)
		Efeitos.de(self).faiscas(global_position + Vector2(0, -420), 14, OURO, 150.0, 0.9, 4.0, -220.0)
	if _passo == 1 and _t >= T_BENCAO:
		_passo = 2
		_passar(2, 0.7)
		Sons.tocar("iBell1", 0.65, 0.0, 0.8)
		Sons.tocar("impDeep", 0.6, 0.0, 0.5)
		Impacto.tremer(7.0)
		Impacto.clarao(Color("ffe9a0"), 0.3, 0.7)
		Efeitos.de(self).faiscas(global_position + NIMBO, 26, OURO, 260.0, 1.1, 4.0, -160.0)
	if _passo == 2 and _t >= T_DAR:
		_passo = 3
		_cena_aberta = true
		# o poder fica guardado na hora; a cena espera a vez dela (diálogo, pausa) e chama _depois quando fecha
		Progresso.poderes[ensina] = true
		Mapa.feito[_k] = true
		CONQUISTA.mostrar(self, ensina, _depois)


## a cena de conquista fechou: a luz se recolhe, fica a vela; a Hotaru comemora e o jogo salva
func _depois() -> void:
	rezando = false
	estado = SERENO
	texto_aviso = "↑ · Rezar"
	_passar(3, 1.0)
	Sons.tocar("iBell0", 0.45, 20)
	if is_instance_valid(mk):
		mk.bau_t = mk.BAU_T * 0.2      # os dois últimos quadros: ele se levanta
	var ho := get_tree().get_first_node_in_group("hotaru") as Node2D
	if ho != null:
		ho.comemorar()
		Efeitos.de(self).desenho("fx_vagalumes", ho.global_position, 1.0)
	Salvar.gravar()


## o quadro i aparece por cima do atual (os quadros estão alinhados: só a luz muda)
func _passar(i: int, tempo: float) -> void:
	if _tw != null:
		_tw.kill()
	_quadro(_novo, i)
	_novo.modulate.a = 0.0
	_novo.visible = true
	_tw = create_tween()
	_tw.tween_property(_novo, "modulate:a", 1.0, tempo)
	_tw.tween_callback(_trocar.bind(i))


func _trocar(i: int) -> void:
	_quadro(_spr, i)
	_novo.visible = false


## perto do Buda a câmera abre e sobe até a estátua caber inteira, com ele no meio
func _camera() -> void:
	var d := mk.global_position - global_position
	var w := 1.0 - smoothstep(CAM_PERTO, CAM_LONGE, absf(d.x))
	if w <= 0.0:
		if _pedi_camera:
			_pedi_camera = false
			mk.pede_zoom = 0.0
		return
	_pedi_camera = true
	mk.pede_foco = Vector2(0, -140).lerp(Vector2(-d.x, -CAM_MEIO - d.y), w)
	mk.pede_zoom = lerpf(1.0, CAM_ZOOM, w)


func _desenhar_lumes() -> void:
	if _lumes_f < 0.02:
		return
	var alto := 800.0
	for l in _voam:
		var sobe := fposmod(l.y * alto + _tempo * l.v, alto)
		var p := Vector2(l.x + sin(_tempo * 0.9 + l.f) * l.b, -20.0 - sobe)
		# nasce e some devagar nas pontas do caminho
		var ponta := minf(smoothstep(0.0, 90.0, sobe), 1.0 - smoothstep(alto - 160.0, alto, sobe))
		var pisca: float = (0.5 + 0.5 * sin(_tempo * 2.6 + l.f * 3.0)) * _lumes_f * ponta
		_lumes.draw_circle(p, l.r * 5.0, Color(LUME, 0.08 * pisca))
		_lumes.draw_circle(p, l.r * 2.4, Color(LUME, 0.22 * pisca))
		_lumes.draw_circle(p, l.r, Color(LUME.lightened(0.4), 0.95 * pisca))
