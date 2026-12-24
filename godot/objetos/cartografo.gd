extends Interacao
## Cartógrafo: há um em cada região. Vende o mapa da região onde está e a bolsa de onigiri maior
## (interface/loja.gd). O de KY3 tem a primeira conversa do roteiro; os outros abrem a loja direto.

const TEX := preload("res://assets/cenario/at_NCart.webp")
const QUADROS := [[0,137,82.5],[139,134,81.5],[275,138,82],[415,156,84],[573,159,83],[734,152,82.5]]
const FALAS := [
	"Caminhante! Estou desenhando esta estrada, passo por passo.",
	"Depois da ponte fica o Portão de Kyoto. Vi gente armada lá.",
	"Há uma trilha de lápides aqui em cima. O portão dela só abre pelo outro lado.",
]

# primeira conversa (roteiro, KY3). O roteiro não põe nome antes das falas 1 e 3: pelo contexto são dele.
const ROTEIRO := "Cartógrafo: Viajando sozinho, senhor?\nMukuro: Somos dois.\nCartógrafo: …Claro. Dois."

# o que ele diz ao fechar a loja, fora de KY3 (as FALAS de cima falam da estrada de Kyoto)
const FALAS_DE_LOJA := [
	"Boa estrada, caminhante.",
	"Eu desenho o que vejo. O que se esconde fica por sua conta.",
	"Volte quando a bolsa pesar.",
]
const FALA_COMPROU := "Está tudo aí, passo por passo."

var q: Array = []
var n := 0
var t := 0.0
var spr: Sprite2D


func _pronto() -> void:
	texto_aviso = "↑ · Falar com o cartógrafo"
	altura_aviso = 285.0
	z_index = -1
	spr = Sprite2D.new()
	spr.texture = TEX
	spr.centered = false
	spr.region_enabled = true
	spr.scale = Vector2.ONE * 0.75
	add_child(spr)


func _viver(dt: float) -> void:
	t += dt
	var f: Array = QUADROS[int(t * 3.0) % QUADROS.size()]
	# vira para o lado do Mukuro, como o ferreiro (o desenho olha para a direita)
	var lado := -1.0 if mk != null and mk.global_position.x < global_position.x else 1.0
	spr.scale = Vector2(0.75 * lado, 0.75)
	spr.region_rect = Rect2(f[0], 0, f[1], 360)
	spr.offset = Vector2(-f[2], -360)


func _usar() -> void:
	Sons.tocar("kFlip", 0.4, 40)
	var em_kyoto := Mapa.sala() == "ky3"
	if em_kyoto and not Dialogo.feita("ky3_cartografo"):
		Dialogo.cena("ky3_cartografo", ROTEIRO, self)
		return
	var loja := Mapa.get_node_or_null("Loja")
	if loja != null and loja.abrir("cartografo"):
		loja.fechou.connect(_depois, CONNECT_ONE_SHOT)


## fechou a loja: uma fala curta
func _depois(comprou: Array) -> void:
	var falas: Array = FALAS if Mapa.sala() == "ky3" else FALAS_DE_LOJA
	if comprou.any(func(c): return str(c).begins_with("mapa_")):
		dizer(FALA_COMPROU, 4.0)
		return
	dizer(falas[n % falas.size()], 4.0)
	n += 1
