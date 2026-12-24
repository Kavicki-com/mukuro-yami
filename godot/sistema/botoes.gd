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


## o aviso de interação mostra o botão do controle no lugar da seta, quando há controle ligado
static func aviso(txt: String) -> String:
	if Input.get_connected_joypads().is_empty():
		return txt
	return txt.replace("↑ ·", nomes().direita + " ·")
