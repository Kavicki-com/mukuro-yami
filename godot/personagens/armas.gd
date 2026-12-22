extends RefCounted
## Armas do Mukuro (WEAP e WSTAT no HTML). A katana usa o combo de sempre (CMB em mukuro.gd);
## cada arma nova troca os 3 cortes do combo e o corte no ar pelas próprias folhas de 9 quadros
## (docs/gemini/armas, recortadas em assets/mukuro/armas). Técnicas dos dojos e golpes de chefe
## continuam com a katana.
##
## Números do HTML (WSTAT): d dano, r alcance, v velocidade do golpe, f quanto gasta o fio.
## Efeitos do HTML: pull puxa o inimigo, kb empurra mais longe, parry aumenta a janela de aparar,
## stun atordoa no golpe pesado, shoot dispara flecha no 3º golpe.
## O Kekkai-maru (a ??? do HTML, d 1.2 r 1.2 v 1.1 f 1) ganhou do doc das armas a aura que deixa
## o Mukuro imune a projéteis. A naginata (no HTML só "pega dois inimigos") ganhou do doc o arco
## que acerta na frente e atrás.

const ORDEM := ["katana", "kanabo", "yari", "kusarigama", "nodachi", "naginata", "tessen", "tanto", "yumi", "kekkai"]

# folhas de 9 quadros: 0-3 preparo, 4-5 golpe, 6-8 volta (tempos meus, na faixa do combo da katana)
const D9 := [0.035, 0.035, 0.035, 0.035, 0.03, 0.05, 0.06, 0.07, 0.09]
const D9_PESADO := [0.04, 0.045, 0.045, 0.04, 0.03, 0.06, 0.07, 0.08, 0.1]
const ACT := [3, 4, 5]
# dano base de cada golpe: o mesmo da katana na mesma posição do combo e do corte no ar
const DANO := [20.0, 22.0, 32.0]
const DANO_AR := 22.0
const LUNGE := [170.0, 130.0, 330.0]

# arcos da lâmina [ângulo inicial, final, achatamento vertical] (0 = para a frente, 90 = para baixo).
# Estocada: ângulo quase fixo, a ponta vai reto para a frente. Giro: -90 a 270, pega a frente e as costas.
const RETO := [358.0, 362.0, 1.0]
const HORIZONTAL := [290.0, 410.0, 0.5]
const DESCE := [250.0, 430.0, 1.0]
const SOBE := [70.0, -80.0, 1.0]
const GIRO := [-90.0, 270.0, 0.7]
const DIAGONAL_BAIXO := [20.0, 40.0, 1.0]

const ARMAS := {
	"katana": {"nome": "Katana amaldiçoada", "d": 1.0, "r": 1.0, "v": 1.0, "f": 1.0,
		"txt": "Equilibrada. Perde o fio a cada golpe; descansar afia."},
	"kanabo": {"nome": "Kanabō", "d": 1.7, "r": 1.0, "v": 0.64, "f": 0.5, "stun": true,
		"txt": "Clava de ferro: quase não perde o fio e o golpe pesado atordoa.",
		"arcos": [HORIZONTAL, HORIZONTAL, DESCE], "ar": DESCE},
	"yari": {"nome": "Yari", "d": 0.9, "r": 1.45, "v": 0.92, "f": 0.9,
		"txt": "Estocada longa: alcança de longe.",
		"arcos": [RETO, SOBE, RETO], "ar": DIAGONAL_BAIXO},
	"kusarigama": {"nome": "Kusarigama", "d": 0.8, "r": 1.6, "v": 1.08, "f": 0.8, "pull": true,
		"txt": "Corrente: o golpe puxa o inimigo para perto.",
		"arcos": [DESCE, RETO, RETO], "ar": GIRO},
	"nodachi": {"nome": "Nodachi", "d": 1.45, "r": 1.25, "v": 0.74, "f": 1.25, "kb": 1.8,
		"txt": "Lâmina enorme: golpe pesado, empurra longe.",
		"arcos": [HORIZONTAL, SOBE, DESCE], "ar": DESCE},
	"naginata": {"nome": "Naginata", "d": 1.15, "r": 1.35, "v": 0.85, "f": 1.0,
		"txt": "Arco amplo: acerta na frente e atrás.",
		"arcos": [HORIZONTAL, [10.0, 190.0, 0.4], GIRO], "ar": GIRO},
	"tessen": {"nome": "Leque de ferro", "d": 0.7, "r": 0.85, "v": 1.35, "f": 0.6, "parry": 1.6,
		"txt": "Leque de ferro: aparar fica mais fácil (janela maior).",
		"arcos": [RETO, [410.0, 300.0, 1.0], HORIZONTAL], "ar": GIRO},
	"tanto": {"nome": "Tantō duplas", "d": 0.6, "r": 0.85, "v": 1.6, "f": 0.5,
		"txt": "Duas lâminas curtas: muito rápidas, gastam pouco fio.",
		# arcos medidos nas folhas: golpe1 de cima para a frente (a lâmina para no alto, não desce), golpe2 de trás para a frente
		"arcos": [[250.0, 345.0, 1.0], [200.0, 350.0, 0.45], GIRO], "ar": GIRO},
	# Yumi (regra do Jorge, 22/12): com flecha, todo ataque atira (no chão a folha do tiro, no ar a do ar);
	# sem flecha, pancada com o arco (golpe1 e golpe2). Flechas contadas em Progresso.
	"yumi": {"nome": "Yumi", "d": 0.75, "r": 1.0, "v": 1.0, "f": 0.7, "arco": true,
		"txt": "Arco: com flecha, cada ataque atira; sem flecha, bate com o arco.",
		"arcos": [RETO, HORIZONTAL, RETO], "ar": DIAGONAL_BAIXO},
	"kekkai": {"nome": "Kekkai-maru", "d": 1.2, "r": 1.2, "v": 1.1, "f": 1.0, "aura": true,
		"txt": "Aura de barreira: projéteis não ferem o Mukuro.",
		"arcos": [DESCE, SOBE, [20.0, 70.0, 1.0]], "ar": DESCE},
}


## Yumi com flecha: cada ataque é o tiro (folha do 3º golpe, a flecha sai no quadro 5)
static func yumi_tiro() -> Array:
	return [{"p": "Wyumi_c", "fr": range(9), "d": D9, "act": [5], "lunge": 0.0, "arc": RETO,
		"dmg": 0.0, "heavy": false, "tiro": true}]


## Yumi sem flecha: pancada com o arco, golpe1 e golpe2 alternados
static func yumi_pancada() -> Array:
	return combo("yumi").slice(0, 2)


## Yumi no ar: com flecha atira na diagonal (folha do ar); sem flecha, pancada (folha do golpe2)
static func yumi_ar(com_flecha: bool) -> Dictionary:
	if com_flecha:
		return corte_ar("yumi")
	var c: Dictionary = combo("yumi")[1]
	c.lunge = 0.0
	c.dmg = DANO_AR
	return c


## os 3 golpes do combo da arma, no formato do CMB do mukuro.gd
static func combo(k: String) -> Array:
	var a: Dictionary = ARMAS[k]
	var out := []
	for i in 3:
		out.append({"p": "W%s_%s" % [k, "abc"[i]], "fr": range(9), "d": (D9_PESADO if i == 2 else D9),
			"act": ACT, "lunge": LUNGE[i], "arc": a.arcos[i], "dmg": DANO[i], "heavy": i == 2,
			"tiro": false})
	return out


static func corte_ar(k: String) -> Dictionary:
	var a: Dictionary = ARMAS[k]
	return {"p": "W%s_ar" % k, "fr": range(9), "d": D9, "act": ACT, "lunge": 0.0, "arc": a.ar,
		"dmg": DANO_AR, "heavy": false, "tiro": a.has("arco")}


## Tsubame-gaeshi (4º golpe do combo) com a arma (pedido do Jorge, 22/12): folha do 2º golpe da arma,
## o golpe que volta no sentido contrário; dano, avanço e peso do Tsubame da katana.
static func tsubame(k: String) -> Dictionary:
	var a: Dictionary = ARMAS[k]
	return {"nome": "燕返し Tsubame-gaeshi", "p": "W%s_b" % k, "fr": range(9), "d": D9_PESADO, "act": ACT,
		"lunge": 120.0, "arc": a.arcos[1], "dmg": 30.0, "heavy": true, "tiro": false}


## golpe carregado (Battōjutsu) com a arma: quadros do 3º golpe a partir do fim do preparo,
## o golpe sai durante o disparo para a frente. Dano 50 como o da katana (vezes o d da arma).
static func batto(k: String) -> Dictionary:
	var a: Dictionary = ARMAS[k]
	return {"nome": "抜刀術 Battōjutsu", "p": "W%s_c" % k, "fr": [3, 4, 5, 5, 6, 7, 8],
		"d": [0.03, 0.07, 0.07, 0.08, 0.08, 0.1, 0.12], "act": [1, 2, 3], "lunge": 0.0,
		"arc": a.arcos[2], "dmg": 50.0, "heavy": true, "tiro": a.has("arco")}


# ---------- sons ----------
# Escolhidos pelo nome das amostras de assets/sons/sfx-samples.mp3 (tabela SMP do HTML: Kenney e Wyzowl),
# sem ouvir: o Jorge julga no jogo. Cada som: [amostra, volume, variação em cents, afinação].
# giro: a arma cortando o ar (golpe que errou); acerto: batendo no inimigo; pesado: a mais no golpe pesado.
const SONS := {
	"katana": {"giro": [["swMed", 0.7, 50, 1.0]], "giro_pesado": [["swHard", 0.85, 50, 0.88]],
		"acerto": [["kSlice", 0.5, 70, 1.15], ["impSoft", 0.72, 60, 1.0]]},
	# clava de madeira com ferro: assobio grave e lento; pancada de madeira e baque fundo
	"kanabo": {"giro": [["swSoft", 0.8, 40, 0.7]], "giro_pesado": [["swSoft", 0.9, 40, 0.6], ["kCloth3", 0.4, 40, 0.8]],
		"acerto": [["iWoodH0", 0.75, 50, 0.8], ["impHeavy", 0.7, 40, 0.9]], "pesado": [["slamBig", 0.55, 30, 1.0]]},
	# lança: estocada que zune; ponta que fura
	"yari": {"giro": [["zipMed", 0.6, 60, 1.1]], "giro_pesado": [["zipMed", 0.75, 50, 0.95]],
		"acerto": [["kSlice2", 0.45, 70, 1.35], ["impMed", 0.6, 60, 1.0]]},
	# corrente: elos tilintando ao lançar; metal batendo
	"kusarigama": {"giro": [["kCoins", 0.45, 80, 0.75], ["swipeFast", 0.5, 60, 1.0]], "giro_pesado": [["kBelt", 0.5, 60, 0.9], ["zipIn", 0.55, 50, 1.0]],
		"acerto": [["iMetM0", 0.55, 60, 1.0], ["kSlice", 0.4, 70, 1.2]]},
	# espada enorme: assobio grave; corte pesado
	"nodachi": {"giro": [["swHard", 0.8, 40, 0.78]], "giro_pesado": [["swHard", 0.95, 40, 0.68]],
		"acerto": [["kSlice2", 0.55, 60, 0.85], ["impHeavy", 0.65, 40, 1.0]]},
	# vara longa com lâmina: varrida longa
	"naginata": {"giro": [["swipeFast", 0.6, 50, 0.85], ["swSoft", 0.5, 50, 0.9]], "giro_pesado": [["swHard", 0.8, 50, 0.85]],
		"acerto": [["kSlice", 0.5, 70, 1.05], ["impMed", 0.6, 60, 1.0]]},
	# leque de ferro: abrir o leque; batida de metal leve
	"tessen": {"giro": [["kFlip", 0.55, 60, 1.2], ["swipeFast", 0.45, 60, 1.3]], "giro_pesado": [["kFlip", 0.65, 50, 1.0], ["swMed", 0.6, 50, 1.2]],
		"acerto": [["iMetM1", 0.6, 60, 1.1], ["impLight", 0.6, 60, 1.0]]},
	# adagas: corte curto e agudo
	"tanto": {"giro": [["swipeFast", 0.55, 60, 1.3]], "giro_pesado": [["swipeFast", 0.65, 50, 1.15], ["swipeFast", 0.5, 50, 1.4]],
		"acerto": [["kChop", 0.55, 70, 1.25], ["impLight", 0.6, 60, 1.0]]},
	# arco: golpe com a madeira; o tiro tem som próprio (tiro)
	"yumi": {"giro": [["swSoft", 0.55, 50, 1.1]], "giro_pesado": [["kCreak", 0.6, 40, 1.1]],
		"acerto": [["iWoodM0", 0.6, 60, 1.1], ["impLight", 0.5, 60, 1.0]], "tiro": [["zipIn", 0.7, 40, 1.0]]},
	# espada enrolada em pano: assobio abafado; pancada abafada
	"kekkai": {"giro": [["swMed", 0.6, 50, 0.85], ["kCloth1", 0.35, 50, 1.0]], "giro_pesado": [["swHard", 0.75, 50, 0.8], ["kCloth1", 0.4, 50, 0.9]],
		"acerto": [["iSoftH0", 0.6, 60, 1.0], ["impMed", 0.6, 60, 0.9]]},
}


static func tocar(k: String, qual: String) -> void:
	var s: Dictionary = SONS.get(k, SONS.katana)
	for m in s.get(qual, []):
		Sons.tocar(m[0], m[1], m[2], m[3])
