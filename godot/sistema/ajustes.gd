extends Node
## Configurações do jogador (user://ajustes.cfg): volumes, tremor, clarões e tela cheia.
## Fica fora do jogo salvo: vale para qualquer partida. A tela é interface/ajustes_tela.gd.

const ARQUIVO := "user://ajustes.cfg"

var musica := 1.0
var efeitos := 1.0
var tremor := 1.0              # 0 = a tela nunca treme (sistema/impacto.gd)
var menos_clarao := false      # clarões quase apagados
var tela_cheia := false


func _enter_tree() -> void:
	# os canais existem antes de qualquer som nascer
	for nome in [&"Musica", &"Efeitos"]:
		if AudioServer.get_bus_index(nome) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, nome)
	var c := ConfigFile.new()
	if c.load(ARQUIVO) == OK:
		musica = clampf(float(c.get_value("som", "musica", 1.0)), 0.0, 1.0)
		efeitos = clampf(float(c.get_value("som", "efeitos", 1.0)), 0.0, 1.0)
		tremor = clampf(float(c.get_value("tela", "tremor", 1.0)), 0.0, 1.0)
		menos_clarao = bool(c.get_value("tela", "menos_clarao", false))
		tela_cheia = bool(c.get_value("tela", "cheia", false))
	aplicar()
	if tela_cheia:
		aplicar_tela()


func _ready() -> void:
	get_window().size_changed.connect(_peso_da_tela)
	_peso_da_tela()


## Em tela maior que 1080p (4K) o jogo é desenhado no tamanho dele (1536x864) e a imagem pronta é ampliada:
## desenhar tudo em 4K dava 26 a 34 quadros por segundo na placa integrada; assim passa de 55.
func _peso_da_tela() -> void:
	var j := get_window()
	var modo := Window.CONTENT_SCALE_MODE_VIEWPORT if j.size.y > 1100 else Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	if j.content_scale_mode != modo:
		j.content_scale_mode = modo


func aplicar() -> void:
	for par in [[&"Musica", musica], [&"Efeitos", efeitos]]:
		var i := AudioServer.get_bus_index(par[0])
		AudioServer.set_bus_mute(i, par[1] <= 0.001)
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(par[1], 0.001)))


func aplicar_tela() -> void:
	if DisplayServer.get_name() == "headless":
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if tela_cheia else DisplayServer.WINDOW_MODE_WINDOWED)


func gravar() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var c := ConfigFile.new()
	c.set_value("som", "musica", musica)
	c.set_value("som", "efeitos", efeitos)
	c.set_value("tela", "tremor", tremor)
	c.set_value("tela", "menos_clarao", menos_clarao)
	c.set_value("tela", "cheia", tela_cheia)
	c.save(ARQUIVO)
