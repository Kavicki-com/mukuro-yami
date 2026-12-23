extends RefCounted
## Nome escrito em cada botão do controle ligado. O jogo liga os comandos pela posição:
## no Nintendo A/B e X/Y ficam trocados em relação ao Xbox, então o nome na tela muda.

const XBOX := {"baixo": "A", "direita": "B", "esquerda": "X", "cima": "Y", "l": "LB", "r": "RB", "zl": "LT", "start": "Start", "menos": "Back"}
const NINTENDO := {"baixo": "B", "direita": "A", "esquerda": "Y", "cima": "X", "l": "L", "r": "R", "zl": "ZL", "start": "+", "menos": "−"}


static func nomes() -> Dictionary:
	for j in Input.get_connected_joypads():
		var n := Input.get_joy_name(j).to_lower()
		return NINTENDO if n.contains("nintendo") or n.contains("switch") or n.contains("joy-con") else XBOX
	return XBOX
