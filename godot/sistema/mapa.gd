extends CanvasLayer
## Troca de sala e o que fica guardado entre as salas (enquanto o jogo está aberto; salvar em arquivo vem depois):
## vida, fio, barra especial, prata, o que já foi aberto ou vencido e a última lanterna.

const SALAS := ["ky1", "ky2", "ky3", "ky4", "ky5", "ky6", "ky7", "bb1", "bb2", "bb3", "bb4", "bb5", "bb6", "bb7", "vi1", "vi2", "vi3", "vi4", "vi5", "vi6", "vi7", "vi8", "ch1", "ch2", "ch3", "ch4", "ch5", "ch6", "ch7", "ch10", "po1", "po2", "po3", "po4", "po5", "po6", "po7", "os1", "os2", "os3", "os4", "os5", "os6", "os7", "os8", "os9", "os10", "os12", "ko1", "ko2", "ko3", "ko4", "ko5", "ko6", "ko7", "ko8", "ko12", "ko9", "ko10", "on1", "on2", "on3", "on4", "on5", "on6", "on7", "on8", "on13", "on9", "on10", "iw1", "iw2", "iw3", "iw4", "iw5", "iw6", "iw7", "iw11", "iw8", "iw9", "mi1", "mi2", "mi3", "mi4", "mi5", "mi6", "mi7", "mi8", "fu1", "fu2", "fu3", "fu4", "fu5", "fu6", "fu7", "fu8", "fu9", "fu10", "ky8", "ky9", "ky10", "bb9", "bb8", "vi9", "vi10", "ch9", "ch8", "po9", "po8", "os11", "ko11", "on12", "on11", "iw10", "mi10", "mi9", "fu12", "fu11"]
const ESCURECE := 0.18

var carpa := true            # amuleto da Carpa ainda não usado desde o último descanso
var feito := {}             # "ky3/Bau": true
var prata := 0              # 1 de ouro = 100 de prata
var alma := {}              # {sala, x, y, prata}: a prata que ficou onde o Mukuro morreu (objetos/alma.gd)
var vencidos := {}          # inimigos vencidos desde o último descanso: não voltam até lá
var sorteadas := {}         # salas que já sortearam os inimigos desde o último descanso
var _sobra := 0.0           # fração do bônus da Ema
var descanso := {}          # {sala, pos}: última lanterna (ou o começo do jogo)
var trocando := false
var chegou_t := 0.0         # logo que chega, as portas esperam um pouco
var _tela: ColorRect
var menu_areas: CanvasLayer
var inventario: CanvasLayer


func _ready() -> void:
	preload("res://sistema/botoes.gd").menus()   # A confirma e B cancela em todos os menus
	layer = 90
	_tela = ColorRect.new()
	_tela.color = Color(0, 0, 0, 0)
	_tela.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_tela)
	# só para testar: F4 abre o menu de áreas
	var menu := preload("res://interface/menu_areas.gd").new()
	menu.mapa = self
	add_child(menu)
	menu_areas = menu
	var pausa := preload("res://interface/pausa.gd").new()
	pausa.mapa = self
	add_child(pausa)
	# inventário: I, Tab ou o botão − do controle
	inventario = preload("res://interface/inventario.gd").new()
	inventario.mapa = self
	add_child(inventario)
	add_child(preload("res://interface/mapa_tela.gd").new())   # mapa: M ou R3 (fica em Mapa/MapaTela)
	add_child(preload("res://interface/loja.gd").new())        # loja do cartógrafo e do ferreiro (Mapa/Loja)


func _process(delta: float) -> void:
	chegou_t = maxf(0.0, chegou_t - delta)


func sala() -> String:
	var c := get_tree().current_scene
	return "" if c == null else c.scene_file_path.get_file().get_basename()


## nome de um objeto desta sala, para lembrar que já foi usado
## altura em que quem caiu num buraco já saiu da sala (as salas têm alturas diferentes)
func fundo() -> float:
	var a = get_tree().current_scene.get("_area") if get_tree().current_scene != null else null
	return maxf(2500.0, a.end.y + 500.0) if a is Rect2 else 2500.0


func chave(no: Node) -> String:
	return sala() + "/" + str(no.name)


func ganhar_prata(n: int) -> void:
	_sobra += n * 0.2 if Progresso.usa("ema") else 0.0
	prata += n + int(_sobra)
	_sobra -= int(_sobra)


## morreu: a prata fica numa alma no lugar (dropSoul no HTML). Sem prata não fica nada, e a alma
## que já existia continua lá; com prata, a nova toma o lugar da antiga, que se perde.
func deixar_alma(pos: Vector2) -> void:
	if prata <= 0 or not SALAS.has(sala()):
		return
	alma = {"sala": sala(), "x": pos.x, "y": pos.y, "prata": prata}
	prata = 0


## descansou ou morreu: os inimigos voltam e cada sala sorteia de novo
func esquecer_vencidos() -> void:
	vencidos.clear()
	sorteadas.clear()


## vai para outra sala e chega no marcador pedido (vazio = onde o Mukuro está na cena)
func ir(nome: String, entrada: String) -> void:
	if trocando:
		return
	var mk := get_tree().get_first_node_in_group("mukuro")
	var ho := get_tree().get_first_node_in_group("hotaru")
	if mk == null or mk.morto or mk.fin != null or mk.agarrado != null:
		return
	var leva := {"vida": mk.vida, "folego": mk.folego, "fio": mk.fio, "especial": mk.especial, "lado": mk.lado, "ho": ho.vida if ho != null else 3}
	await _trocar(nome, entrada, Vector2.INF, leva)


## menu de teste: vai para a sala; quem morrer lá volta para o começo dela
func ir_teste(nome: String) -> void:
	# no meio de um finalizador ou agarrão a troca espera acabar
	for i in 240:
		await ir(nome, "")
		if sala() == nome and not trocando:
			var mk := get_tree().get_first_node_in_group("mukuro")
			descanso = {"sala": nome, "pos": mk.global_position}
			return
		await get_tree().process_frame


## tela de título: entra no jogo (pos INF = onde o Mukuro está na cena)
func comecar(nome: String, pos: Vector2) -> void:
	if not trocando:
		_trocar(nome, "", pos, {})


## morreu: volta para a última lanterna. Falso quando a sala não faz parte do mapa (sala de teste).
func voltar_ao_descanso() -> bool:
	if descanso.is_empty() or not SALAS.has(sala()):
		return false
	carpa = true
	Progresso.onigiri = Progresso.onigiri_max
	esquecer_vencidos()
	_trocar(descanso.sala, "", descanso.pos, {})
	return true


func _trocar(nome: String, entrada: String, pos: Vector2, leva: Dictionary) -> void:
	trocando = true
	var velho := get_tree().get_first_node_in_group("mukuro")
	if velho != null:
		velho.set_physics_process(false)
	var tw := create_tween()
	tw.tween_property(_tela, "color:a", 1.0, ESCURECE)
	await tw.finished
	Impacto.lento = 1.0
	get_tree().change_scene_to_file("res://salas/%s.tscn" % nome)
	await get_tree().scene_changed
	var mk := get_tree().get_first_node_in_group("mukuro")
	var ho := get_tree().get_first_node_in_group("hotaru")
	if entrada != "":
		pos = get_tree().current_scene.get_node("Entradas/" + entrada).global_position
	if pos != Vector2.INF:
		mk.global_position = pos
		mk.inicio = pos
		mk.reset_physics_interpolation()
	if not leva.is_empty():
		mk.vida = minf(leva.vida, mk.VIDA_MAX)
		mk.folego = leva.folego
		mk.fio = leva.fio
		mk.especial = leva.especial
		mk.lado = leva.lado
		if ho != null:
			ho.vida = leva.ho
	if ho != null:
		ho.global_position = mk.global_position + Vector2(-110 * mk.lado, -18)
	await get_tree().physics_frame
	mk.camera.reset_smoothing()
	chegou_t = 0.35
	trocando = false
	Salvar.gravar()
	tw = create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)   # clareia mesmo com a pausa ou o inventário abertos
	tw.tween_property(_tela, "color:a", 0.0, ESCURECE * 1.5)
