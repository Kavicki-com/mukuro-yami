extends CanvasLayer
## HUD provisório (desenhado com retângulos, sem arte): vida do Mukuro, barra especial,
## vida da Hotaru e a mensagem de morte. A arte do HUD do HTML entra depois.

const VERMELHO := Color("d2452b")
const LILAS := Color("b48cff")
const VERDE := Color("c9ff8a")

@onready var painel: Control = $Painel
@onready var msg: Label = $Mensagem

var _msg_t := 0.0
var _vida_vista := 100.0


func _ready() -> void:
	add_to_group("hud")
	msg.visible = false
	painel.draw.connect(_desenhar)


func mensagem(txt: String, tempo: float) -> void:
	msg.text = txt
	msg.visible = true
	_msg_t = tempo


## nome da sala, no alto da tela, na primeira visita
func titulo(txt: String) -> void:
	var l := Label.new()
	l.text = txt
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	l.offset_top = 70.0
	l.add_theme_font_size_override("font_size", 38)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 10)
	l.modulate.a = 0.0
	add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "modulate:a", 1.0, 0.4)
	tw.tween_interval(1.8)
	tw.tween_property(l, "modulate:a", 0.0, 0.6)
	tw.tween_callback(l.queue_free)


func _process(dt: float) -> void:
	if _msg_t > 0.0:
		_msg_t -= dt
		if _msg_t <= 0.0:
			msg.visible = false
	var mk := get_tree().get_first_node_in_group("mukuro")
	if mk != null:
		_vida_vista = move_toward(_vida_vista, mk.vida, dt * 60.0)
	painel.queue_redraw()


func _desenhar() -> void:
	var mk := get_tree().get_first_node_in_group("mukuro")
	var ho := get_tree().get_first_node_in_group("hotaru")
	if mk == null:
		return
	var f := ThemeDB.fallback_font
	# vida do Mukuro: barra com o resto que cai devagar
	var x := 24.0
	var y := 24.0
	var w := 320.0
	painel.draw_rect(Rect2(x - 3, y - 3, w + 6, 24), Color(0, 0, 0, 0.6))
	painel.draw_rect(Rect2(x, y, w * _vida_vista / mk.VIDA_MAX, 18), Color(1, 0.85, 0.7, 0.5))
	painel.draw_rect(Rect2(x, y, w * maxf(0.0, mk.vida) / mk.VIDA_MAX, 18), VERMELHO)
	painel.draw_string(f, Vector2(x + w + 12, y + 16), "Mukuro %d" % maxi(0, roundi(mk.vida)), HORIZONTAL_ALIGNMENT_LEFT, -1, 18)
	# fôlego: barra fina azul embaixo da vida; pisca quando falta
	y += 28.0
	var wf := 240.0
	painel.draw_rect(Rect2(x - 2, y - 2, wf + 4, 12), Color(0, 0, 0, 0.6))
	var cf := Color("78e6ff")
	if mk.sem_folego > 0.0 and int(mk.sem_folego * 12.0) % 2 == 0:
		cf = Color("ff9b7a")
	painel.draw_rect(Rect2(x, y, wf * mk.folego / mk.FOLEGO_MAX, 8), cf)
	painel.draw_string(f, Vector2(x + wf + 12, y + 9), "Fôlego", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.75, 0.9, 0.95))
	# barra especial: 3 partes
	y += 24.0
	for i in ho.VIDA_MAX:
		var r := Rect2(x + i * 70.0, y, 62, 12)
		painel.draw_rect(r.grow(2), Color(0, 0, 0, 0.6))
		painel.draw_rect(r, LILAS if i < mk.especial else Color(0.25, 0.2, 0.3))
	painel.draw_string(f, Vector2(x + 222, y + 12), "Especial (L / C)" if mk.especial >= 3 else "Especial", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, LILAS if mk.especial >= 3 else Color(0.8, 0.8, 0.8))
	# vida da Hotaru: 3 luzes
	if ho != null:
		y += 26.0
		for i in 3:
			var c := Vector2(x + 9 + i * 26.0, y + 9)
			painel.draw_circle(c, 10, Color(0, 0, 0, 0.6))
			painel.draw_circle(c, 7, VERDE if i < ho.vida else Color(0.2, 0.25, 0.2))
		painel.draw_string(f, Vector2(x + 8 + 26.0 * ho.VIDA_MAX, y + 15), "Hotaru", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, VERDE)
	# onigiri e golpes equipados
	y += 30.0
	painel.draw_string(f, Vector2(x, y + 15), "Onigiri: %d  (R)    Ouro: %d   Prata: %d" % [Progresso.onigiri, Mapa.prata / 100, Mapa.prata % 100], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 0.95, 0.85))
	y += 24.0
	var eq := []
	for k in Progresso.equipados:
		eq.append(Progresso.ARVORE[k].nome)
	painel.draw_string(f, Vector2(x, y + 15), "Golpes: " + (", ".join(eq) if eq.size() > 0 else "nenhum (aprenda com o sensei)"), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("ffd36b"))
	# arma e fio (Fio % no HTML: avermelha abaixo de 70%)
	y += 24.0
	var fio_c := Color("ff9b7a") if mk.fio < 0.7 else Color(0.85, 0.9, 0.95)
	painel.draw_string(f, Vector2(x, y + 15), "Arma: %s (F3)   Fio %d%%" % [Progresso.arma_stat().nome, roundi(mk.fio * 100.0)], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, fio_c)
	if Progresso.tem_arco():
		y += 24.0
		var fl := ""
		for i in Progresso.flechas_max:
			fl += "| " if i < Progresso.flechas else ". "
		painel.draw_string(f, Vector2(x, y + 15), "Flechas %d/%d  %s" % [Progresso.flechas, Progresso.flechas_max, fl], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("ffd36b") if Progresso.flechas > 0 else Color("ff9b7a"))
	if mk.bm_cd > 0.0:
		painel.draw_string(f, Vector2(x, y + 39), "Golpe de chefe: %.1f s" % mk.bm_cd, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("d8b4ff"))
