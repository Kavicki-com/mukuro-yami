extends Object
## Botão dos menus (título e pausa), com a arte da interface (ui_button).

const DOURADO := Color("ffd36b")


## no controle, o botão da direita (A da Nintendo) confirma; o de baixo (B) cancela (ver botoes.gd)
static func confirma(no: Node, e: InputEvent) -> bool:
	if not (e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_B):
		return false
	var b := no.get_viewport().gui_get_focus_owner() as Button
	if b == null:
		return false
	b.pressed.emit()
	no.get_viewport().set_input_as_handled()
	return true


static func botao(pai: Node, texto: String, ao_apertar: Callable) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size = Vector2(460, 72)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.add_theme_font_size_override("font_size", 28)
	b.add_theme_color_override("font_color", Color("cfc6b4"))
	b.add_theme_color_override("font_focus_color", DOURADO)
	b.add_theme_color_override("font_hover_color", DOURADO)
	var tex: Texture2D = load("res://assets/interface/ui_button.webp")
	for estado in ["normal", "hover", "pressed", "focus"]:
		var s := StyleBoxTexture.new()
		s.texture = tex
		s.modulate_color = Color.WHITE if estado != "normal" else Color(0.72, 0.72, 0.78)
		b.add_theme_stylebox_override(estado, s)
	b.pressed.connect(ao_apertar)
	b.focus_entered.connect(func(): Sons.tocar("kCloth1", 0.2, 60, 1.4))
	pai.add_child(b)
	return b
