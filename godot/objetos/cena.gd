extends Node2D
## Cena do roteiro (docs/enredo-roteiro.md) posta na sala. Toca uma vez só: a chave "cena/<id>" fica em Mapa.feito.
## falas: uma por linha, "Quem: fala" (sem nome, é narração). Ver interface/dialogo.gd, ler().
## Gatilhos:
##   entrar        ao carregar a sala (se "chave" está preenchida, só se ela já está em Mapa.feito)
##   apos          assim que "chave" aparece em Mapa.feito, mesmo com o Mukuro já na sala
##   passar        quando o Mukuro cruza o x deste nó, ou chega a menos de "raio" dele (com "chave", só depois dela)
##   chefe_antes   quando o Mukuro chega a menos de "raio" do chefe; até lá e durante a conversa o chefe espera parado.
##                 "chave" é a da Luta (chefe_oiwa…)
##   chefe_depois  quando a Luta de "chave" acaba, antes do prêmio (quem chama é objetos/luta.gd)
## cutscene: id de interface/cutscenes_dados.gd. Preenchido, o gatilho toca a cutscene em tela cheia no lugar da conversa.

@export var id := ""
@export_enum("entrar", "apos", "passar", "chefe_antes", "chefe_depois") var gatilho := "passar"
@export var chave := ""
@export_multiline var falas := ""
@export var cutscene := ""
## passar: 0 = só ao cruzar o x. chefe_antes: distância até o chefe.
@export var raio := 0.0
## passar: nome de um nó da sala que precisa estar visível na tela (a fala sobre alguém só sai com ele à vista)
@export var alvo := ""
## outra chave gravada em Mapa.feito junto com a cena (a fita de cabelo)
@export var marca := ""

const CORPO_CAI := 1.8      # o chefe leva 1,6 s para cair (inimigo.gd, _morrer): a conversa espera o corpo no chão
const PERTO_DO_CHEFE := 640.0

var _pediu := false
var _lado := 0
var _depois := Callable()
var _depois_t := -1.0
var _chefes: Array = []


func _ready() -> void:
	add_to_group("cenas")
	if Dialogo.feita(id):
		if gatilho != "chefe_depois":
			queue_free()
		return
	match gatilho:
		"entrar":
			if chave == "" or Mapa.feito.has(chave):
				_pedir()
			else:
				queue_free()
		"chefe_antes":
			if Mapa.feito.has(chave):
				queue_free()
			else:
				_segurar.call_deferred()
		"chefe_depois":
			# a luta acabou numa visita anterior e a cutscene ficou sem tocar (o Mukuro caiu junto com o chefe)
			if cutscene != "" and Mapa.feito.has(chave):
				_pedir()


## os chefes da sala esperam a conversa (inimigos/chefe.gd, espera_cena)
func _segurar() -> void:
	_chefes = get_tree().get_nodes_in_group("chefes")
	for c in _chefes:
		c.espera_cena = true


func pendente() -> bool:
	return not Dialogo.feita(id) and not _pediu


## a luta de "k" acabou e a conversa de depois ainda não: os portões esperam (objetos/portao.gd)
func segura(k: String) -> bool:
	return gatilho == "chefe_depois" and chave == k and _depois.is_valid()


func _pedir() -> void:
	_pediu = true
	if not Dialogo.cena(id, falas, self, _acabou, cutscene, marca):
		_acabou(false)


func _acabou(_completa: bool) -> void:
	for c in _chefes:
		if is_instance_valid(c):
			c.soltar_cena()
	var volta := _depois
	_depois = Callable()
	if volta.is_valid():
		volta.call()
	set_process(false)
	if gatilho != "chefe_depois":
		queue_free()


## a Luta acabou: conversa primeiro, portões e recados depois (a chave e o poder a Luta já guardou).
## Se o Mukuro cair junto, o resto sai sem a conversa.
func depois(volta: Callable) -> void:
	_depois = volta
	_depois_t = CORPO_CAI


## o alvo está inteiro dentro da câmera? Se ele já caiu ou não veio no sorteio, vale qualquer inimigo de pé à vista.
func _na_tela() -> bool:
	var tela := get_viewport().get_visible_rect().grow(-90.0)
	var um := get_parent().get_node_or_null(alvo)
	var quem: Array = [um] if um != null and um.is_in_group("alvos") else get_tree().get_nodes_in_group("inimigos")
	for n: Node2D in quem:
		if n.is_visible_in_tree() and n.is_in_group("alvos") and tela.has_point(n.get_global_transform_with_canvas() * Vector2(0, -120)):
			return true
	return false


func _process(delta: float) -> void:
	var mk := get_tree().get_first_node_in_group("mukuro") as Node2D
	if mk == null:
		return
	if _pediu:
		# a conversa de depois ainda espera na fila do Dialogo (ele no ar, agarrado) e o Mukuro caiu
		if _depois.is_valid() and mk.morto:
			_acabou(false)
		return
	if _depois_t >= 0.0:
		if mk.morto:
			_depois_t = -1.0
			_acabou(false)
			return
		_depois_t -= delta
		if _depois_t < 0.0:
			_pedir()
		return
	match gatilho:
		"apos":
			if Mapa.feito.has(chave):
				_pedir()
		"passar":
			if chave != "" and not Mapa.feito.has(chave):
				_lado = 0
				return
			if alvo != "":
				if global_position.x < mk.global_position.x and _na_tela():
					_pedir()
				return
			var d := mk.global_position.x - global_position.x
			var lado := 1 if d >= 0.0 else -1
			if absf(d) < raio or (_lado != 0 and lado != _lado):
				_pedir()
			_lado = lado
		"chefe_antes":
			var r := raio if raio > 0.0 else PERTO_DO_CHEFE
			for c in _chefes:
				if is_instance_valid(c) and absf(c.global_position.x - mk.global_position.x) < r and absf(c.global_position.y - mk.global_position.y) < 400.0:
					_pedir()
					return
