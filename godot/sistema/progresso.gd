extends Node
## O que o Mukuro já aprendeu e está usando: técnicas, golpes de chefe, onigiri e poderes.
## Regra do Jorge: no máximo 2 golpes especiais equipados ao mesmo tempo, trocados só no descanso.

const MAX_EQUIPADOS := 2
const ONIGIRI_MAX := 3

# árvore de habilidades. pai: galho que precisa vir antes. preco em prata (100 = 1 ouro), igual ao HTML.
# Battōjutsu e Nobori-ryū não existem no HTML: valem o preço do golpe que lá usava o mesmo comando
# (Kaiten-giri, segurar e soltar: 600; Take-wari, ↑ + ataque: 200).
# Kaeshi-waza fica na árvore mas não ocupa espaço (sempre ativo, só contra inimigo com 40% da vida ou menos).
const ARVORE := {
	"tsubame": {"nome": "Tsubame-gaeshi", "kj": "燕返し", "tipo": "dojo", "pai": "", "preco": 150, "como": "J depois do 3º corte", "desc": "Um quarto corte que sobe, como a andorinha que dá a volta no ar."},
	"sobe": {"nome": "Nobori-ryū", "kj": "登り龍", "tipo": "dojo", "pai": "tsubame", "preco": 200, "como": "↑ + J", "desc": "Um corte que sobe com o corpo inteiro e leva o inimigo junto."},
	"senko": {"nome": "Senkō", "kj": "閃光", "tipo": "dojo", "pai": "tsubame", "preco": 250, "como": "J durante a esquiva", "desc": "Um corte-relâmpago que atravessa o inimigo. Nada acerta você durante o golpe."},
	"kabuto": {"nome": "Kabuto-wari", "kj": "兜割り", "tipo": "dojo", "pai": "sobe", "preco": 300, "como": "J no alto do pulo", "desc": "Cai do céu com a lâmina e racha o chão: acerta quem estiver perto."},
	"batto": {"nome": "Battōjutsu", "kj": "抜刀術", "tipo": "dojo", "pai": "senko", "preco": 600, "como": "segure J e solte", "desc": "O saque: a lâmina dispara para a frente e corta tudo no caminho."},
	"kaeshi": {"nome": "Kaeshi-waza", "kj": "返し技", "tipo": "livre", "pai": "senko", "preco": 400, "como": "J logo depois de aparar (inimigo com 40% da vida ou menos)", "desc": "O contra-ataque: pune quem acabou de ser aparado."},
	"kagero": {"nome": "Corte-sombra de Kagerō", "kj": "陽炎", "tipo": "chefe", "pai": "", "preco": 0, "como": "↓ + J: avança cortando tudo"},
	"mukade": {"nome": "Contra-golpe de Mukade", "kj": "百足", "tipo": "chefe", "pai": "", "preco": 0, "como": "↓ + J: espera o golpe e aparece atrás"},
	"ryuga": {"nome": "Onda de Ryūga", "kj": "龍牙", "tipo": "chefe", "pai": "", "preco": 0, "como": "↓ + J: onda pelo chão"},
	"oiwa": {"nome": "Racha-terra de Ōiwa", "kj": "大岩", "tipo": "chefe", "pai": "", "preco": 0, "como": "↓ + J: racha o chão em volta"},
}

# as técnicas de dojo são compradas do sensei (VI8). Os golpes de chefe ainda vêm liberados.
# Na sala de teste vale tudo.
var liberados: Array = ARVORE.keys().filter(func(k): return ARVORE[k].tipo == "chefe")
var equipados: Array = []
var onigiri := ONIGIRI_MAX
# poderes do mapa (HTML: air = esquiva aérea, wall = garra do corvo); liberados na sala de teste.
# pulo_duplo: a Hotaru ensina depois dos guardas da Casa de chá (CH6)
# ar: o Ōiwa ensina em Osaka (OS9). parede: Himeji. O menu do F4 liga e desliga os três para testar.
var poderes := {}
# arma equipada (G.wsel no HTML). Sala de teste: todas liberadas; F3 troca.
const ARMAS := preload("res://personagens/armas.gd")
var armas: Array = ARMAS.ORDEM.duplicate()
var arma := "katana"


# flechas da Yumi (regra do Jorge, 22/12): o jogo começa sem arco e com 0 flechas; pegar o arco dá 3.
# O máximo começa em 3 e sobe até 5 com itens achados pelo mapa (aumentar_aljava). Descansar ou morrer
# na lanterna enche até o máximo atual. As flechas caem de inimigos.
# Sala de teste: arco liberado, já com 3.
const FLECHAS_LIMITE := 5
var flechas := 3
var flechas_max := 3
var vida_extra := 0            # vida máxima achada em baús


# amuletos achados em baús (docs/mapa/itens_amuletos.csv). Escolher quais usar vem com a UI; por ora valem todos.
const AMULETOS := {
	"omamori": {"nome": "Omamori vermelho", "efeito": "+25 de vida máxima"},
	"magatama": {"nome": "Magatama de jade", "efeito": "+15% de dano com o fio acima de 50%"},
	"onda": {"nome": "Onda de Hokusai", "efeito": "Esquiva 20% mais longa e com 25% menos fôlego"},
	"kitsune": {"nome": "Máscara de kitsune", "efeito": "Inimigos demoram a notar você. Golpe em inimigo distraído: +50% de dano"},
	"sino": {"nome": "Sino do santuário", "efeito": "O sino avisa a Hotaru: a cada 20 segundos, um golpe não a acerta"},
	"ema": {"nome": "Ema da fortuna", "efeito": "Toda prata que você ganha vale 20% a mais"},
	"contas": {"nome": "Contas de oração", "efeito": "O fôlego volta 40% mais rápido"},
	"cabaca": {"nome": "Cabaça do monge", "efeito": "O onigiri cura 50% a mais"},
	"pente": {"nome": "Pente de tartaruga", "efeito": "O fio da espada desgasta 30% mais devagar"},
	"tsuru": {"nome": "Tsuru dourado", "efeito": "Levar dano tira só 1 parte da barra especial, em vez de zerar"},
	"vagalume": {"nome": "Lanterna de vaga-lume", "efeito": "A Hotaru aguenta 1 golpe a mais"},
	"sakura": {"nome": "Pétala de sakura", "efeito": "A Hotaru recupera 1 de vida a cada 3 minutos sem levar golpe"},
	"lua": {"nome": "Lua cheia de prata", "efeito": "Mais tempo para aparar"},
	"carpa": {"nome": "Carpa dourada", "efeito": "Ao morrer, a Hotaru puxa você de volta uma vez. Recarrega na lanterna"},
}
var amuletos: Array = []
# fragmentos achados em baús (docs/mapa/itens_progresso.csv): 4 de vida = +25 de vida; 4 de fôlego = +25 de fôlego
var fragmentos := {"vida": 0, "folego": 0}


## guarda o fragmento e devolve a mensagem para a tela
func ganhar_fragmento(k: String) -> String:
	fragmentos[k] += 1
	var nm := "vida" if k == "vida" else "fôlego"
	if fragmentos[k] % 4 == 0:
		return "Fragmento de %s: completou os 4\nO máximo de %s aumentou em 25" % [nm, nm]
	return "Fragmento de %s  %d/4\nJunte 4 para aumentar o máximo" % [nm, fragmentos[k] % 4]


func ganhar_amuleto(k: String) -> void:
	if not amuletos.has(k):
		amuletos.append(k)


func dano_amuletos(fio: float) -> float:
	return 1.15 if amuletos.has("magatama") and fio > 0.5 else 1.0


func tem_arco() -> bool:
	return armas.has("yumi")


## arco recém-conquistado (quando houver progressão): aljava de 3, cheia
func ganhar_arco() -> void:
	if not armas.has("yumi"):
		armas.append("yumi")
	flechas_max = maxi(flechas_max, 3)
	flechas = flechas_max


## item achado pelo mapa: +1 no máximo (até 5) e já vem cheia
func aumentar_aljava() -> void:
	flechas_max = mini(FLECHAS_LIMITE, flechas_max + 1)
	flechas = flechas_max


## flecha caída de inimigo; false se a aljava já está cheia
func pegar_flecha() -> bool:
	if not tem_arco() or flechas >= flechas_max:
		return false
	flechas += 1
	return true


## descanso ou morte na lanterna
func encher_aljava() -> void:
	if tem_arco():
		flechas = flechas_max


## próxima arma liberada (F3 na sala de teste)
func proxima_arma() -> String:
	var i := armas.find(arma)
	arma = armas[(i + 1) % armas.size()]
	return arma


func arma_stat() -> Dictionary:
	return ARMAS.ARMAS[arma]


func tem(k: String) -> bool:
	if k == "kaeshi":
		return liberados.has(k)
	return equipados.has(k)


func _ready() -> void:
	await get_tree().process_frame
	if get_tree().current_scene != null and get_tree().current_scene.scene_file_path.ends_with("sala_teste.tscn"):
		liberar_tudo(true)
		equipados = ["batto", "sobe"]


## só para testar (sala de teste e menu do F4)
func liberar_tudo(liga: bool) -> void:
	liberados = ARVORE.keys().filter(func(k): return liga or ARVORE[k].tipo == "chefe")
	equipados = equipados.filter(func(k): return liberados.has(k))


## por que não dá para aprender agora ("" = dá)
func falta_para_aprender(k: String) -> String:
	var a: Dictionary = ARVORE[k]
	if liberados.has(k):
		return "Você já sabe esta técnica"
	if a.pai != "" and not liberados.has(a.pai):
		return "Aprenda antes: " + ARVORE[a.pai].nome
	if Mapa.prata < a.preco:
		return "Faltam " + dinheiro(a.preco - Mapa.prata)
	return ""


## paga e aprende; se há lugar, já sai equipada
func aprender(k: String) -> String:
	var falta := falta_para_aprender(k)
	if falta != "":
		return falta
	Mapa.prata -= int(ARVORE[k].preco)
	liberados.append(k)
	alternar(k)
	return ""


func dinheiro(v: int) -> String:
	var o := v / 100
	var p := v % 100
	if o == 0:
		return "%d prata" % p
	return "%d ouro" % o + (" e %d prata" % p if p > 0 else "")


func golpe_chefe() -> String:
	for k in equipados:
		if ARVORE[k].tipo == "chefe":
			return k
	return ""


## liga/desliga um golpe. Volta uma mensagem se não deu.
func alternar(k: String) -> String:
	var a: Dictionary = ARVORE[k]
	if not liberados.has(k):
		return "Ainda não aprendido"
	if a.tipo == "livre":
		return "Sempre ativo: não ocupa espaço"
	if equipados.has(k):
		equipados.erase(k)
		return ""
	if equipados.size() >= MAX_EQUIPADOS:
		return "Máximo de 2 golpes: tire um antes"
	if a.tipo == "chefe" and golpe_chefe() != "":
		return "Só 1 golpe de chefe por vez (↓ + J)"
	equipados.append(k)
	return ""
