extends RefCounted
## A letra das telas, embutida no jogo para ser igual em qualquer computador: Tinos Bold (livre, com o
## mesmo desenho da serifada que o inventário mostrava) e, para kanji e kana, a Shippori Mincho.

const LATINA := preload("res://assets/fontes/Tinos-Bold.ttf")
const JAPONESA := preload("res://assets/fontes/ShipporiMinchoB1-SemiBold.ttf")
static var _f: FontVariation


static func tela() -> Font:
	if _f == null:
		_f = FontVariation.new()
		_f.base_font = LATINA
		_f.fallbacks = [JAPONESA]
	return _f
