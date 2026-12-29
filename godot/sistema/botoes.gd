extends RefCounted
## Nome escrito em cada botão do controle ligado. O jogo liga os comandos pela posição:
## no Nintendo A/B e X/Y ficam trocados em relação ao Xbox, então o nome na tela muda.

const XBOX := {"baixo": "A", "direita": "B", "esquerda": "X", "cima": "Y", "l": "LB", "r": "RB", "zl": "LT", "start": "Start", "menos": "Back"}
const NINTENDO := {"baixo": "B", "direita": "A", "esquerda": "Y", "cima": "X", "l": "L", "r": "R", "zl": "ZL", "start": "+", "menos": "−"}


static func nomes() -> Dictionary:
	# procura em todos: um aparelho sem mapa pode aparecer na frente do controle de verdade
	var xbox := false
	for j in Input.get_connected_joypads():
		var n := Input.get_joy_name(j).to_lower()
		if n.contains("nintendo") or n.contains("switch") or n.contains("joy-con"):
			return NINTENDO
		if n.contains("xbox") or n.contains("xinput"):
			xbox = true
	return XBOX if xbox else NINTENDO   # sem controle, vale a regra do jogo: A confirma, B cancela


## Nos menus o botão da direita (A da Nintendo) sempre confirma e o de baixo (B) sempre cancela.
## O Godot vem com o contrário (ui_accept no de baixo), então a troca é feita aqui, ao abrir o jogo.
static func menus() -> void:
	for par in [["ui_accept", JOY_BUTTON_B], ["ui_cancel", JOY_BUTTON_A]]:
		for ev in InputMap.action_get_events(par[0]):
			if ev is InputEventJoypadButton:
				InputMap.action_erase_event(par[0], ev)
		var e := InputEventJoypadButton.new()
		e.device = -1
		e.button_index = par[1]
		InputMap.action_add_event(par[0], e)
	# os mesmos dois botões, só do controle, para quem está no jogo (falar, abrir, rezar): A confirma, B cancela
	for par in [["confirmar", JOY_BUTTON_B], ["cancelar", JOY_BUTTON_A]]:
		if not InputMap.has_action(par[0]):
			InputMap.add_action(par[0])
			var e := InputEventJoypadButton.new()
			e.device = -1
			e.button_index = par[1]
			InputMap.action_add_event(par[0], e)


## As dicas mostram sempre os dois, a tecla e o botão do controle, com ou sem controle ligado (pedido do Jorge).

## aviso de interação: "↑ · Rezar" vira "↑ / A · Rezar"
static func aviso(txt: String) -> String:
	return txt.replace("↑ ·", "↑ / %s ·" % nomes().direita)


## o que passa a fala nas conversas
static func continuar() -> String:
	return "J ou clique  ·  controle: %s" % nomes().direita


## frase escrita com o J do corte: "J (controle: Y) no alto do pulo"
static func frase(txt: String) -> String:
	var r := RegEx.create_from_string("\\bJ\\b")
	return r.sub(txt, "J (controle: %s)" % botao("golpe"))


## "J / Y"
static func tecla(acao: String) -> String:
	var b := botao(acao)
	return so_tecla(acao) if b == "" else "%s / %s" % [so_tecla(acao), b]


static func so_tecla(acao: String) -> String:
	const SETAS := {KEY_UP: "↑", KEY_DOWN: "↓", KEY_LEFT: "←", KEY_RIGHT: "→", KEY_SPACE: "Espaço"}
	var letra := ""
	for e in InputMap.action_get_events(acao):
		if e is InputEventKey:
			var k: int = e.physical_keycode
			# o pulo tem W, seta e Espaço: na tela vai o Espaço, que não se confunde com o ↑
			if letra == "" or k == KEY_SPACE:
				letra = SETAS.get(k, OS.get_keycode_string(k))
	return letra


## nome do botão do controle ligado a um comando ("" se não houver)
static func botao(acao: String) -> String:
	const DIRECIONAL := {JOY_BUTTON_DPAD_UP: "↑", JOY_BUTTON_DPAD_DOWN: "↓", JOY_BUTTON_DPAD_LEFT: "←", JOY_BUTTON_DPAD_RIGHT: "→"}
	var n := nomes()
	var botoes := {JOY_BUTTON_A: n.baixo, JOY_BUTTON_B: n.direita, JOY_BUTTON_X: n.esquerda, JOY_BUTTON_Y: n.cima,
		JOY_BUTTON_LEFT_SHOULDER: n.l, JOY_BUTTON_RIGHT_SHOULDER: n.r}
	botoes.merge(DIRECIONAL)
	for e in InputMap.action_get_events(acao):
		if e is InputEventJoypadButton and botoes.has(e.button_index):
			return botoes[e.button_index]
		if e is InputEventJoypadMotion and e.axis == JOY_AXIS_TRIGGER_LEFT:
			return n.zl
	return ""
