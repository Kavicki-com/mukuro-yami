extends CanvasLayer
## Fim do jogo: vencido o Yomikage, toca a cutscene do final (interface/cutscenes_dados.gd) e depois mostra
## o encerramento. Final verdadeiro com os 11 Jizōs rezados; senão, o comum. Um botão devolve o controle.

@export var chave := ""
@export var espera := 5.0
@export var titulo := "Fim da estrada"
@export_multiline var texto := ""

var _t := 0.0
var _tela: Control
var _pronto := false
var _pediu := false
var _qual := ""

const JIZOS := 11       # os do roteiro: dez de objetos/jizo.gd e o de FU2, que se conserta (objetos/jizo_quebrado.gd)


func _ready() -> void:
	layer = 70
	process_mode = Node.PROCESS_MODE_ALWAYS
	# o final já foi visto. Quem viu só o comum e depois rezou nos 11 Jizōs ainda vê o verdadeiro ao voltar aqui
	if Dialogo.feita("final_verdadeiro") or (Dialogo.feita("final") and final() != "final_verdadeiro"):
		queue_free()


func _process(dt: float) -> void:
	if _tela == null:
		if not _pediu and not get_tree().paused and Mapa.feito.has(chave):
			_t += dt
			if _t >= espera:
				_pediu = true
				_qual = final()
				if _qual == "final_verdadeiro":
					Musica.tocar("abertura", 2.0)   # a música do vídeo de abertura do HTML (pedido do Jorge)
				Dialogo.cutscene(_qual, self, _mostrar)
		return
	if _pronto and (Input.is_action_just_pressed("ui_accept") or Input.is_action_just_pressed("golpe")):
		_pronto = false
		get_tree().paused = false
		Musica.soltar()
		var tw := create_tween()
		tw.tween_property(_tela, "modulate:a", 0.0, 0.8)
		tw.tween_callback(queue_free)


## qual final: conta os Jizōs rezados (chaves "jizo/..." de objetos/jizo.gd e jizo_quebrado.gd)
func final() -> String:
	var n := 0
	for c in Mapa.feito:
		if str(c).begins_with("jizo/"):
			n += 1
	return "final_verdadeiro" if n >= JIZOS else "final_comum"


func _mostrar(_completa := true) -> void:
	Mapa.feito["cena/final"] = true
	if _qual == "final_verdadeiro":
		Mapa.feito["cena/final_verdadeiro"] = true
	get_tree().paused = true
	_tela = ColorRect.new()
	_tela.color = Color(0.02, 0.015, 0.03)
	_tela.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_tela)     # já escura: o preto da cutscene se desfaz em cima dela
	var caixa := VBoxContainer.new()
	caixa.set_anchors_preset(Control.PRESET_FULL_RECT)
	caixa.alignment = BoxContainer.ALIGNMENT_CENTER
	caixa.add_theme_constant_override("separation", 28)
	_tela.add_child(caixa)
	for l in [[titulo, 64, Color("f3e6c8")], [texto, 28, Color("cfc6d8")], ["Enter / %s · voltar ao castelo" % preload("res://sistema/botoes.gd").nomes().direita, 22, Color("8f86a0")]]:
		if l[0] == "":
			continue
		var r := Label.new()
		r.text = l[0]
		r.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		r.add_theme_font_size_override("font_size", l[1])
		r.add_theme_color_override("font_color", l[2])
		caixa.add_child(r)
	Sons.tocar("iBell0", 0.6, 20)
	var tw := create_tween()
	tw.tween_interval(1.6)
	tw.tween_callback(func(): _pronto = true)
