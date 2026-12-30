extends CharacterBody2D
## Mukuro: andar, pular, agachar, combo, esquiva, aparar, técnicas, vida, dano, morte e o especial da Hotaru.
## Os números vêm de game/index.html (updPlayer, CMB, startAtk, atkStep, playerFrame e SFX).
## No HTML o eixo Y sobe; no Godot ele desce, por isso os sinais do Y estão trocados.

const VOZ := preload("res://sistema/vozes.gd")

# --- movimento (HTML) ---
const RUN := 560.0          # velocidade de corrida
const JV := 1500.0          # velocidade do pulo
const GUP := 3000.0         # gravidade subindo com o botão de pulo segurado
const GUP_SOLTO := GUP * 2.6  # gravidade subindo depois de soltar o botão (pulo curto)
const GDN := 4700.0         # gravidade caindo
const MAXF := 1850.0        # velocidade máxima de queda
const COY := 0.09           # pulo atrasado na borda (coyote)
const DESCE := 6.0          # quanto entra na plataforma para passar por ela (↓ + pulo)
const BUF := 0.12           # pulo antecipado (buffer)
const ACC_CHAO := 60.0      # aceleração no chão
const ACC_AR := 46.0        # aceleração no ar

# --- esquiva (HTML: DASH_T, DASH_V) ---
const DASH_T := 0.2
const DASH_V := 1380.0
const DASH_ESPERA := 0.16   # intervalo depois da esquiva antes de poder esquivar de novo

# --- combo (CMB no HTML) ---
# p: atlas, fr: quadros, d: tempo de cada quadro, act: quadros que cortam, lunge: avanço,
# arc: arco da lâmina [ângulo inicial, ângulo final, achatamento vertical], dmg: dano, heavy: golpe pesado
const CMB := [
	# ordem pedida pelo Jorge: desce, sobe, desce pesado (no HTML era NMa, NMb, NMc).
	# Desenho, quadros e arco trocaram de lugar; avanço e dano ficam por posição no combo.
	{"p": "NMb", "fr": [0, 1, 2, 3, 4, 5, 6, 7], "d": [0.02, 0.025, 0.03, 0.03, 0.035, 0.03, 0.06, 0.09], "act": [3, 4, 5], "lunge": 170.0, "arc": [290.0, 430.0, 1.0], "dmg": 20.0, "heavy": false},
	{"p": "NMa", "fr": [0, 1, 2, 3, 4, 5, 6, 7], "d": [0.03, 0.04, 0.04, 0.035, 0.03, 0.03, 0.06, 0.09], "act": [3, 4, 5], "lunge": 130.0, "arc": [195.0, 355.0, 0.38], "dmg": 22.0, "heavy": false},
	{"p": "Mc", "fr": [0, 1, 2, 3, 4, 5, 6, 7], "d": [0.035, 0.05, 0.06, 0.04, 0.03, 0.03, 0.13, 0.1], "act": [3, 4, 5], "lunge": 330.0, "arc": [235.0, 440.0, 1.0], "dmg": 32.0, "heavy": true},
]
# técnicas dos dojos (TECH no HTML), com os quadros das folhas novas.
# No HTML elas são aprendidas nos dojos; aqui ficam todas liberadas.
const TECH := {
	# depois do 3º corte, ataque de novo: corte que sobe de baixo para cima
	"tsubame": {"nome": "燕返し Tsubame-gaeshi", "p": "NMtsu", "fr": [0, 1, 2, 3, 4, 5], "d": [0.04, 0.04, 0.035, 0.04, 0.06, 0.09], "act": [2, 3, 4], "lunge": 120.0, "arc": [70.0, -80.0, 1.0], "dmg": 30.0, "heavy": true},
	# ataque durante a esquiva: estocada que atravessa, intocável
	"senko": {"nome": "閃光 Senkō", "p": "NMsen", "fr": [1, 2, 3, 3, 4, 5], "d": [0.03, 0.04, 0.06, 0.06, 0.06, 0.08], "act": [1, 2, 3, 4], "lunge": 1100.0, "arc": [300.0, 420.0, 0.6], "dmg": 34.0, "heavy": true},
	# logo depois de aparar, ataque: contra-ataque pesado
	"kaeshi": {"nome": "返し技 Kaeshi-waza", "p": "NMkae", "fr": [0, 1, 2, 3, 4, 5], "d": [0.03, 0.03, 0.025, 0.04, 0.06, 0.1], "act": [2, 3, 4], "lunge": 260.0, "arc": [235.0, 440.0, 1.0], "dmg": 70.0, "heavy": true},
	# ataque no ar, bem alto: mergulha com a lâmina e racha o chão
	# (mergulho: quadro que fica parado até tocar o chão)
	"kabuto": {"nome": "兜割り Kabuto-wari", "p": "NMkab", "fr": [0, 1, 2, 3, 4, 5, 6, 7], "d": [0.05, 0.05, 0.05, 0.12, 0.06, 0.08, 0.08, 0.1], "act": [3], "lunge": 0.0, "arc": [260.0, 100.0, 1.0], "dmg": 36.0, "heavy": true, "mergulho": 3},
	# segure o ataque meio segundo e solte: carrega parado na pose normal, dispara para a frente na pose de ataque
	# e corta (pedido do Jorge, não existe no HTML; quadros de saque da folha do Senkō). Números meus: dano 50,
	# disparo de 1500 por 0,2 s (uns 300 px).
	"batto": {"nome": "抜刀術 Battōjutsu", "p": "NMsen", "fr": [1, 2, 3, 3, 4, 5], "d": [0.03, 0.07, 0.07, 0.08, 0.08, 0.12], "act": [1, 2, 3], "lunge": 0.0, "arc": [300.0, 420.0, 0.6], "dmg": 50.0, "heavy": true},
	# ↑ + corte: salta subindo com a lâmina de baixo para cima (pedido do Jorge, não existe no HTML; números meus).
	# topo: quadro que espera começar a cair; cai: quadro que espera tocar o chão.
	"sobe": {"nome": "登り龍 Nobori-ryū", "p": "NMsob", "fr": [0, 1, 2, 3, 4, 5, 6, 7], "d": [0.03, 0.04, 0.05, 0.05, 0.08, 0.07, 0.08, 0.12], "act": [1, 2, 3], "lunge": 220.0, "arc": [60.0, -95.0, 1.0], "dmg": 30.0, "heavy": true, "topo": 4, "cai": 6},
	# giro de 360°: sem comando (no HTML: segurar o ataque, que aqui virou o Battōjutsu; no fim do combo o Jorge não gostou).
	# corte do véu (Mukade, Onomichi): carregar o ataque e soltar com ↑ segurado; rasga maldição roxa (docs/mapa/mecanicas_poderes.csv)
	"veu": {"nome": "帳斬り Tobari-giri", "p": "NMsen", "fr": [1, 2, 3, 3, 4, 5], "d": [0.03, 0.07, 0.07, 0.08, 0.08, 0.12], "act": [1, 2, 3], "lunge": 160.0, "arc": [300.0, 420.0, 0.6], "dmg": 55.0, "heavy": true},
	"kaiten": {"nome": "回転斬り Kaiten-giri", "p": "NMkai", "fr": [0, 1, 2, 3, 4, 5, 6, 7], "d": [0.04, 0.04, 0.04, 0.04, 0.04, 0.04, 0.05, 0.09], "act": [1, 2, 3, 4, 5, 6], "lunge": 60.0, "arc": [-90.0, 270.0, 0.7], "dmg": 28.0, "heavy": true},
}
# corte no ar (não existe no HTML, lá o combo normal sai no ar; folha mk_corte_ar)
const CORTE_AR := {"p": "NMcar", "fr": [0, 1, 2, 3, 4, 5], "d": [0.03, 0.04, 0.035, 0.035, 0.06, 0.08], "act": [2, 3, 4], "lunge": 0.0, "arc": [250.0, 420.0, 1.0], "dmg": 22.0, "heavy": false}
const BATTO_V := 1500.0     # disparo do Battōjutsu
const BATTO_T := 0.2
const SOBE_V := 1500.0      # impulso do Nobori-ryū (igual ao pulo)
const MERGULHO_V := 1900.0  # velocidade do mergulho do Kabuto-wari
const KABUTO_ALTURA := 140.0  # altura mínima do chão para sair o Kabuto-wari
const CARGA := 0.5          # tempo segurando o ataque para o golpe carregado (Battōjutsu)
const DOURADO := Color("ffd36b")
const VERDE_AGUA := Color("9fd3cf")

# --- aparar (HTML: parryT, pcd, parP, parOk, ripT) ---
const APARAR_JANELA := 0.24  # tempo em que um golpe recebido é aparado
const APARAR_ESPERA := 0.6
const APARAR_POSE := 0.34
const KAESHI_JANELA := 0.8   # depois de aparar, ataque dentro deste tempo = Kaeshi-waza

# --- vida, dano e especial (HTML: P.hp, hurtPlayer, die, spAdd, tryGhost) ---
var VIDA_MAX := 100.0       # sobe com o Omamori (aplicar_amuletos)
# fôlego (useSt no HTML): golpe 12, técnica 14, esquiva 18 (25 no ar), pulo da parede 10, golpe de chefe 25.
# Abaixo de 4 não faz nada; volta 45 por segundo, 0,6 s depois do último gasto.
var FOLEGO_MAX := 100.0       # sobe com os fragmentos de fôlego
const FOLEGO_VOLTA := 45.0
const FOLEGO_ESPERA := 0.6
const FOLEGO_ACERTO := 5.0
const FERIDO_T := 0.3
var lancado := false         # subindo pelo impulso do toldo: a altura não depende de segurar o pulo
const MORTE_T := 2.6
const BAU_T := 1.26           # abrindo o baú: 9 quadros
const BAU_LONGE := 95.0       # distância do baú em que as mãos alcançam a tampa
const VELHO_Q := 0.2          # tempo de cada quadro envelhecendo
const FANTASMA_T := 2.6     # GH_T: duração do especial da Hotaru
const VERMELHO := Color("d2452b")
const LILAS := Color("d9c2ff")

# --- onigiri, parede, esquiva no ar, golpes de chefe, finalizador e descanso (HTML) ---
const CURA_T := 0.55        # tempo comendo o onigiri (healT)
const CURA := 0.45          # cura 45% da vida
const PAREDE_QUEDA := 260.0 # escorregando na parede cai no máximo a isto
const PAREDE_PULO := 1380.0
const PAREDE_EMPURRA := 640.0
const PAREDE_T := 0.36      # wallJT
const VEU_CD := 2.0          # espera entre dois cortes do véu
const PULO2_V := 1150.0     # Pulo do vaga-lume: 220 px de altura (docs/mapa/mecanicas_poderes.csv)
const BM_ESPERA := 3.0      # golpe de chefe recarregando
const KAGERO_T := 0.3
const KAGERO_V := 1650.0
const MUKADE_T := 0.75
# animação de cada golpe de chefe (folhas mk_sombra, mk_contra, mk_onda, mk_racha).
# ev: quadro em que o efeito sai (o corte que solta a onda, a espada batendo no chão...). Tempos meus.
const BM_ANIM := {
	"kagero": {"p": "NMsom", "fr": [0, 1, 2, 3, 3, 4, 5], "d": [0.05, 0.06, 0.06, 0.06, 0.06, 0.08, 0.1], "ev": 1},
	"ryuga": {"p": "NMond", "fr": [0, 1, 2, 3, 4, 5], "d": [0.08, 0.08, 0.05, 0.06, 0.1, 0.12], "ev": 3},
	"oiwa": {"p": "NMrac", "fr": [0, 1, 2, 3, 4, 5], "d": [0.07, 0.09, 0.07, 0.06, 0.14, 0.14], "ev": 3},
	"mukade": {"p": "NMcon", "fr": [2, 3, 4, 5], "d": [0.05, 0.05, 0.07, 0.14], "ev": -1},  # revide depois de aparar
}
const FIN_LENTO := 0.3      # câmera lenta do finalizador (G.slow)
const SENTAR_T := 0.8       # ajoelhando (NMk0-2)
const LEVANTAR_T := 0.5     # levantando (NMk4-5)
const KAESHI_VIDA := 0.4    # regra do Jorge: Kaeshi-waza só com o inimigo a 40% da vida ou menos

const ALCANCE := 250.0      # raio do arco da lâmina (RR no HTML)
const RECUO_V := 260.0      # recuo ao acertar
const BRANCO := Color(1, 1, 1)
const AZUL := Color("7fd8ff")
const COMBO_JANELA := 0.32  # tempo depois de um corte para o próximo continuar o combo
const PAUSA_TSUBAME := 0.35 # depois do Tsubame-gaeshi o combo fecha: sem atacar por um tempo (pedido do Jorge)
const ATRASO_PESADO := 0.08 # golpe pesado (3º do combo e Tsubame) segura o quadro antes de cortar (pedido do Jorge)

const ESCALA := 0.75
const ZOOM := 0.86           # câmera mais longe: os personagens ocupam menos da tela (QA, item 11)
const ESCALA_RASTRO := 0.60891

const TEX := {
	"NMid": preload("res://assets/mukuro/at_NMid.webp"),
	"NMr": preload("res://assets/mukuro/at_NMr.webp"),
	"NMps": preload("res://assets/mukuro/at_NMps.webp"),   # começa a correr (0-2) e freia (3-5)
	"NMj": preload("res://assets/mukuro/at_NMj.webp"),
	"NMa": preload("res://assets/mukuro/at_NMa.webp"),
	"NMb": preload("res://assets/mukuro/at_NMb.webp"),
	"Mc": preload("res://assets/mukuro/at_Mc.webp"),  # 3º corte
	"NMd": preload("res://assets/mukuro/at_NMd.webp"),
	"NMtsu": preload("res://assets/mukuro/at_NMtsu.webp"),
	"NMsen": preload("res://assets/mukuro/at_NMsen.webp"),
	"NMkab": preload("res://assets/mukuro/at_NMkab.webp"),
	"NMkai": preload("res://assets/mukuro/at_NMkai.webp"),
	"NMcar": preload("res://assets/mukuro/at_NMcar.webp"),
	"NMsob": preload("res://assets/mukuro/at_NMsob.webp"),
	"NMkae": preload("res://assets/mukuro/at_NMkae.webp"),
	"NMp": preload("res://assets/mukuro/at_NMp.webp"),
	"NMcro": preload("res://assets/mukuro/at_NMcro.webp"),
	"NMh": preload("res://assets/mukuro/at_NMh.webp"),
	"NMx": preload("res://assets/mukuro/at_NMx.webp"),
	"Mt": preload("res://assets/mukuro/at_Mt.webp"),
	"NMair": preload("res://assets/mukuro/at_NMair.webp"),
	"NMpar": preload("res://assets/mukuro/at_NMpar.webp"),
	"NMz": preload("res://assets/mukuro/at_NMz.webp"),
	"NMpow": preload("res://assets/mukuro/at_NMpow.webp"),
	"NMk": preload("res://assets/mukuro/at_NMk.webp"),
	"NMsom": preload("res://assets/mukuro/at_NMsom.webp"),
	"NMcon": preload("res://assets/mukuro/at_NMcon.webp"),
	"NMond": preload("res://assets/mukuro/at_NMond.webp"),
	"NMrac": preload("res://assets/mukuro/at_NMrac.webp"),
	"NMbau": preload("res://assets/mukuro/at_NMbau.webp"),
	"NMvel": preload("res://assets/mukuro/at_NMvel.webp"),
	"NMafu": preload("res://assets/mukuro/at_NMafu.webp"),
}
const ONDA := preload("res://objetos/onda.tscn")
const ARMAS := preload("res://personagens/armas.gd")
const FLECHA := preload("res://objetos/flecha_mukuro.gd")
const RECORTES_ARMAS := "res://assets/mukuro/armas/recortes_armas.json"
# fio da lâmina (P.sharp no HTML): cada acerto gasta 0,012 × f da arma; nunca abaixo de 40%;
# o dano é multiplicado pelo fio; descansar afia de novo
const FIO_GASTO := 0.012
const FIO_MIN := 0.4
# quadros das folhas novas (recortadas das imagens do Gemini)
const RECORTES := "res://assets/mukuro/recortes_golpes.json"
const TEX_RASTRO := {
	"mk8": preload("res://assets/mukuro/mk8.webp"),
	"mk9": preload("res://assets/mukuro/mk9.webp"),
	"mk10": preload("res://assets/mukuro/mk10.webp"),
	"mk11": preload("res://assets/mukuro/mk11.webp"),
}
const RASTRO_ANCORA := {"mk8": 258.9, "mk9": 193.7, "mk10": 132.1, "mk11": 175.5}

# recortes dos atlases (META no HTML): [x no atlas, largura, altura, âncora x]
const QUADROS := {
"NMid0": [0, 191, 388, 93.6], "NMid1": [193, 203, 388, 104.6], "NMid2": [398, 194, 388, 96.5], "NMid3": [594, 191, 388, 93.3], "NMid4": [787, 190, 388, 92.7], "NMid5": [979, 203, 388, 104.1], "NMid6": [1184, 194, 388, 96.8], "NMid7": [1380, 191, 388, 92.7],
	"NMr0": [0, 321, 383, 171.0], "NMr1": [323, 297, 383, 160.0], "NMr2": [622, 303, 383, 159.4], "NMr3": [927, 307, 383, 161.8], "NMr4": [1236, 324, 383, 172.5], "NMr5": [1562, 302, 383, 163.0], "NMr6": [1866, 303, 383, 156.3], "NMr7": [2171, 326, 383, 176.6],
	"NMps0": [0, 210, 381, 112.9], "NMps1": [212, 284, 381, 146.1], "NMps2": [498, 321, 381, 179.7], "NMps3": [821, 283, 381, 132.2], "NMps4": [1106, 261, 381, 142.9], "NMps5": [1369, 210, 381, 117.0],
	"NMj0": [0, 256, 401, 142], "NMj1": [258, 243, 401, 125], "NMj2": [503, 255, 401, 141.4], "NMj3": [760, 282, 401, 153.5],
	"NMj4": [1044, 277, 401, 157.8], "NMj5": [1323, 240, 401, 140.8], "NMj6": [1565, 263, 401, 139.6], "NMj7": [1830, 248, 401, 144.5],
	"NMa0": [0, 340, 468, 133.4], "NMa1": [342, 267, 468, 144.8], "NMa2": [611, 382, 468, 247.5], "NMa3": [995, 397, 468, 157.1],
	"NMa4": [1394, 399, 468, 172.2], "NMa5": [1795, 388, 468, 157.2], "NMa6": [2185, 277, 468, 142.9], "NMa7": [2464, 301, 468, 120.5],
	"NMb0": [0, 379, 456, 148.2], "NMb1": [381, 297, 456, 155.5], "NMb2": [680, 342, 456, 190], "NMb3": [1024, 404, 456, 164.1],
	"NMb4": [1430, 410, 456, 181.5], "NMb5": [1842, 399, 456, 174.7], "NMb6": [2243, 406, 456, 171.8], "NMb7": [2651, 378, 456, 147.4],
	# 3º corte (at_Mc, o corte de cima para baixo de 8 quadros do HTML antigo)
	"Mc0": [0, 377, 467, 140], "Mc1": [379, 295, 467, 143.7], "Mc2": [676, 341, 467, 178.4], "Mc3": [1019, 331, 467, 168],
	"Mc4": [1352, 436, 467, 170.1], "Mc5": [1790, 410, 467, 179], "Mc6": [2202, 403, 467, 168.3], "Mc7": [2607, 377, 467, 140.5],
	"NMd0": [0, 332, 367, 166.1], "NMd1": [334, 334, 367, 164.3], "NMd2": [670, 343, 367, 196.8], "NMd3": [1015, 278, 367, 156.8],
	"NMd4": [1295, 278, 367, 156.8], "NMd5": [1575, 312, 367, 180.3], "NMd6": [1889, 288, 367, 156.6], "NMd7": [2179, 276, 367, 146.8],
	"NMp0": [0, 319, 434, 121.4], "NMp1": [321, 309, 434, 138.7], "NMp2": [632, 247, 434, 139.1], "NMp3": [881, 267, 434, 144.5],
	"NMp4": [1150, 281, 434, 146.2], "NMp5": [1433, 306, 434, 153.4], "NMp6": [1741, 391, 434, 153.7], "NMp7": [2134, 318, 434, 120.9],
	"NMcro0": [0, 214, 386, 118.2], "NMcro1": [216, 234, 386, 118.9], "NMcro2": [452, 234, 386, 119.8], "NMcro3": [688, 251, 386, 137.7],
	"NMcro4": [941, 253, 386, 137.9], "NMcro5": [1196, 253, 386, 137.7], "NMcro6": [1451, 227, 386, 122.2], "NMcro7": [1680, 215, 386, 119.4],
	"NMh0": [0, 289, 405, 145], "NMh1": [291, 315, 405, 152.2], "NMh2": [608, 308, 405, 164.9], "NMh3": [918, 283, 405, 146.6],
	"NMh4": [1203, 283, 405, 143.8], "NMh5": [1488, 284, 405, 149.1], "NMh6": [1774, 299, 405, 162.9], "NMh7": [2075, 287, 405, 142.6],
	# morte
	"NMx0": [0, 299, 387, 150.7], "NMx1": [301, 411, 387, 230.6], "NMx2": [714, 337, 387, 193.2],
	"NMx3": [1053, 400, 387, 181.4], "NMx4": [1455, 399, 387, 185.6], "NMx5": [1856, 397, 387, 184.9],
	# finalizador e Corte-sombra de Kagerō
	"Mt0": [0, 312, 400, 99.0], "Mt1": [314, 254, 384, 120.8], "Mt2": [570, 438, 365, 158.5],
	"Mt3": [1010, 492, 343, 174.4], "Mt4": [1504, 482, 344, 171.9], "Mt5": [1988, 264, 390, 130.0],
	# esquiva no ar
	"NMair0": [0, 248, 388, 124.7], "NMair1": [250, 308, 388, 147.5], "NMair2": [560, 306, 388, 145.9], "NMair3": [868, 402, 388, 200.2],
	"NMair4": [1272, 314, 388, 150.4], "NMair5": [1588, 277, 388, 139.4], "NMair6": [1867, 236, 388, 110.4], "NMair7": [2105, 211, 388, 103.9],
	# parede: 2-3 agarrado, 4-5 pulando dela
	# folha nova sem a coluna de pedra (mk_parede); nos quadros agarrado a âncora deixa a mão e o pé
	# 68 px antes da borda direita, onde a parede ficava na folha antiga
	"NMpar0": [0, 295, 353, 227.2], "NMpar1": [297, 234, 353, 166.2], "NMpar2": [533, 281, 353, 212.7], "NMpar3": [816, 279, 353, 210.8],
	"NMpar4": [1097, 329, 353, 193.3], "NMpar5": [1428, 359, 353, 223.5], "NMpar6": [1789, 273, 353, 138.7], "NMpar7": [2064, 303, 353, 161.2],
	# descanso: ajoelha (NMz0, NMcro1, NMpow0, NMz5)
	"NMz0": [0, 199, 387, 101.5], "NMz5": [1097, 199, 387, 101.4], "NMpow0": [0, 228, 387, 109.2],
	# descanso (at_NMk: em pé, ajoelhando, seiza, seiza, levantando, em pé). Sem META no HTML: recorte e âncora meus.
	"NMk0": [3, 192, 387, 96.0], "NMk1": [203, 197, 387, 98.5], "NMk2": [408, 193, 387, 96.5],
	"NMk3": [609, 193, 387, 96.5], "NMk4": [810, 192, 387, 96.0], "NMk5": [1010, 193, 387, 96.5],
	# abre o baú, envelhece (a Hotaru morreu) e afunda na água: tools/sprites/recortar_transparente.gd
	"NMbau0": [0, 200, 392, 126.2], "NMbau1": [204, 206, 392, 109.9], "NMbau2": [414, 211, 392, 105.9], "NMbau3": [629, 219, 392, 111.9], "NMbau4": [852, 220, 392, 111.3], "NMbau5": [1076, 236, 392, 107.5], "NMbau6": [1316, 238, 392, 115.9], "NMbau7": [1558, 190, 392, 101.0], "NMbau8": [1752, 199, 392, 126.2],
	"NMvel0": [0, 186, 394, 100.6], "NMvel1": [190, 185, 394, 97.9], "NMvel2": [379, 186, 394, 99.7], "NMvel3": [569, 190, 394, 105.1], "NMvel4": [763, 197, 394, 107.4], "NMvel5": [964, 182, 394, 75.0], "NMvel6": [1150, 179, 394, 75.9], "NMvel7": [1333, 180, 394, 75.5], "NMvel8": [1517, 182, 394, 87.6],
	"NMafu0": [0, 230, 406, 124.0], "NMafu1": [234, 240, 406, 126.1], "NMafu2": [478, 253, 406, 130.1], "NMafu3": [735, 261, 406, 136.0], "NMafu4": [1000, 264, 406, 124.7], "NMafu5": [1268, 275, 406, 126.5], "NMafu6": [1547, 288, 406, 135.1], "NMafu7": [1839, 302, 406, 143.9], "NMafu8": [2145, 311, 406, 153.5],
}

@onready var sprite: Sprite2D = $Sprite
@onready var camera: Camera2D = $Camera
@onready var rastros: Node2D = $Rastros

var lado := 1               # 1 = direita, -1 = esquerda
var coy := 0.0
var buf := 0.0
var jt := 0.0               # quadro de impulso logo depois do pulo
var pouso := 0.0            # quadro de aterrissagem
var dist := 0.0             # distância andada (quadro da corrida e passos)
var passo_n := 0
var tempo := 0.0

# combo
var atk = null              # golpe atual: {c, n, i, t, el, snd, som, hit, tec}  (null = sem golpe)
var atk_fila := false       # apertou de novo durante o golpe
var cmb_t := 0.0
var pausa_golpe := 0.0      # fim do combo depois do Tsubame: não ataca
var cmb_n := 0
var recoil := 0.0           # recuo depois de acertar
var usar_quadro := -10      # último quadro em que havia algo para usar por perto (objetos/interacao.gd)
var _apertos := {}          # botões apertados guardados até o próximo quadro sem pausa
var quadros := QUADROS.duplicate()
var nome_ant := ""          # desenho mostrado no quadro anterior
var corria := false
var corre_ini := -9.0       # quando começou a correr
var corre_dist := 0.0       # distância em que a corrida entrou
var arranca := false        # saiu do parado: passa pelos desenhos de arrancada
var freia_ini := -9.0       # quando parou de correr
var tex := TEX.duplicate()   # + atlas das armas, carregados no _ready
var fio := 1.0
var aura: Sprite2D             # aura do Kekkai-maru
const AURA_ESCALA := Vector2(0.75, 0.48)
var mergulho := false       # Kabuto-wari descendo
var sobe_usado := false     # Nobori-ryū: uma vez por pulo
var batto_t := 0.0          # Battōjutsu disparando para a frente
var segurar := 0.0          # tempo segurando o ataque (Kaiten-giri)
var carga_som := false
var carga: Sprite2D

# aparar e agachar
var agachado := false
var vento := 0.0            # empurrão da rajada neste quadro (objetos/vento.gd)
var agachar_t := 0.0
var levanta_ini := -9.0   # quando soltou o agachar
var parede_ini := -9.0    # quando encostou na parede
var parry_t := 0.0          # janela de aparar aberta
var pcd := 0.0              # espera para aparar de novo
var par_p := 0.0            # pose de aparar
var par_ok := 0.0           # pose de aparou com sucesso
var rip_t := 0.0            # janela do Kaeshi-waza

# vida e especial
var vida := VIDA_MAX
var afogo := 0.0            # quanto já afundou (0 a 1)
var bau_t := 0.0            # abrindo o baú
var bau_x := 0.0
var velho := false          # a Hotaru morreu: ele envelhece em pé, não cai
var afogando := false       # caiu na água: afunda na pose de ferido (objetos/agua.gd)
var ferido := 0.0           # recuo de levar golpe (sem controle)
var morto := false
var folego := 100.0
var folego_t := 0.0         # espera para o fôlego voltar
var sem_folego := 0.0       # a barra pisca quando falta fôlego
var especial := 0           # barra especial: 3 combos completos acertando sem levar dano
var corrente = null         # quais cortes do combo atual acertaram [1º, 2º, 3º]
var fantasma := 0.0         # especial da Hotaru em andamento
var inicio := Vector2.ZERO

# onigiri, parede, esquiva no ar, golpes de chefe, finalizador, descanso
var cura_t := 0.0
var parede := 0             # lado da parede em que está agarrado (0 = nenhuma)
var parede_t := 0.0         # pulando da parede
var ar_disp := true         # esquiva no ar disponível (uma por pulo)
var dash_ar := false
var pulo2 := true           # segundo pulo no ar disponível (um por pulo)
var bm_t := 0.0             # Corte-sombra de Kagerō avançando
var bm_hit: Array = []
var bm_cd := 0.0
var bm_anim = null          # {k, i, t, feito}: animação do golpe de chefe
var veu_cd := 0.0
var carpa := true           # Carpa dourada: a Hotaru ainda pode puxar o Mukuro de volta (uma vez por descanso)
var ctr := 0.0              # Contra-golpe de Mukade esperando
var fin = null              # finalizador: {e, t, feito}
var descanso_t := 0.0       # ajoelhando
var sentado := false        # sentado no descanso até andar, pular ou atacar
var levantar_t := 0.0
var morto_t := 0.0
var agarrado = null         # agarrado pelo Mukade: {t, n, e} (P.grab no HTML)

# esquiva
var dash := 0.0
var dcd := 0.0
var inv := 0.0              # invulnerável (usado quando houver dano)


## entra no grupo antes do _ready de todos: quem vem antes na sala (guardas da Luta) já o encontra
func _enter_tree() -> void:
	add_to_group("mukuro")
	carpa = Mapa.carpa


func _ready() -> void:
	add_to_group("reinicia")
	inicio = global_position
	var tabela = JSON.parse_string(FileAccess.get_file_as_string(RECORTES))
	for k in tabela:
		var q: Dictionary = tabela[k]
		quadros[k] = [q.x, q.w, q.h, q.ax]
	var armas = JSON.parse_string(FileAccess.get_file_as_string(RECORTES_ARMAS))
	for k in armas:
		var q: Dictionary = armas[k]
		quadros[k] = [q.x, q.w, q.h, q.ax]
		if not tex.has(q.atlas.substr(3)):
			tex[q.atlas.substr(3)] = load("res://assets/mukuro/armas/%s.webp" % q.atlas)
	# Kabuto-wari no ar (pulo, giro, mergulho): o Mukuro não está de pé, centraliza o quadro
	for i in 4:
		quadros["NMkab%d" % i][3] = quadros["NMkab%d" % i][1] / 2.0
	_criar_carga()
	_criar_aura()
	_limitar_camera()
	aplicar_amuletos()
	_mostrar("NMid0")


## brilho no peito enquanto segura o ataque (drawCharge no HTML)
func _criar_carga() -> void:
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = 128
	t.height = 128
	carga = Sprite2D.new()
	carga.texture = t
	carga.position = Vector2(30, -150)
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	carga.material = m
	carga.visible = false
	add_child(carga)


func _limitar_camera() -> void:
	# a câmera não sai da sala: usa o retângulo das peças do TileMap da sala
	var sala := get_parent()
	if sala == null:
		return
	for n in sala.get_children():
		if n is TileMapLayer:
			var r: Rect2i = n.get_used_rect()
			var t: Vector2i = n.tile_set.tile_size
			var larg := r.end.x * t.x - maxi(0, r.position.x) * t.x
			# sala da largura de uma tela só (poços, dojo): a câmera fica onde era, senão mostraria o lado de fora
			_zoom_sala = clampf(1536.0 / larg, ZOOM, 1.0)
			camera.zoom = Vector2.ONE * _zoom_sala
			var visao := Vector2i((Vector2(1536, 864) / _zoom_sala).ceil())
			var esq := maxi(0, r.position.x) * t.x   # a ponta de algumas peças passa uma coluna para fora da sala
			camera.limit_left = esq
			# o Godot soma o deslocamento da câmera (_foco) depois do limite; desconta aqui para não mostrar fora da sala
			# sala mais baixa que a tela: o chão fica no pé e sobra em cima (salas/sala.gd completa o desenho)
			var topo := mini(r.position.y * t.y, r.end.y * t.y - visao.y)
			camera.limit_top = topo + 140
			camera.limit_right = r.end.x * t.x
			camera.limit_bottom = r.end.y * t.y + 140
			_sala_y = Vector2i(topo, r.end.y * t.y)
			return


## perto de algo que se usa, o A do controle confirma (fala, abre, reza) em vez de esquivar
func _a_interage() -> bool:
	if Engine.get_physics_frames() - usar_quadro > 3 or not Input.is_action_pressed("confirmar"):
		return false
	_apertos.erase("esquiva")
	return true


func _physics_process(delta: float) -> void:
	# guarda os apertos; na pausa de impacto nada se move, mas o aperto não se perde
	for a in ["pular", "golpe", "esquiva", "aparar", "fantasma", "curar"]:
		if Input.is_action_just_pressed(a):
			_apertos[a] = true
	var dt := Impacto.dt(delta)
	if dt <= 0.0:
		return
	tempo += dt
	if fin != null:
		# o finalizador corre em tempo real; o resto do mundo fica em câmera lenta
		_finalizador(dt / Impacto.lento)
		_apertos.clear()
		_mostrar(_quadro())
		_atualizar_rastros(dt)
		return
	if agarrado != null:
		_agarrado(dt)
		_apertos.clear()
		_mostrar(_quadro())
		return
	var no_chao := is_on_floor()
	if no_chao:
		ar_disp = true
		pulo2 = true
	morto_t += dt
	folego_t -= dt
	if folego_t <= 0.0:
		folego = minf(FOLEGO_MAX, folego + FOLEGO_VOLTA * (1.4 if Progresso.usa("contas") else 1.0) * dt)
	sem_folego = maxf(0.0, sem_folego - dt)
	parede_t = maxf(0.0, parede_t - dt)
	bm_cd = maxf(0.0, bm_cd - dt)
	ctr = maxf(0.0, ctr - dt)
	if descanso_t > 0.0:
		descanso_t -= dt
		if descanso_t <= 0.0:
			descanso_t = 0.0
			sentado = true
			get_tree().call_group("arvore", "abrir")
	levantar_t = maxf(0.0, levantar_t - dt)
	bau_t = maxf(0.0, bau_t - dt) if ferido <= 0.0 and not morto else 0.0
	if sentado:
		_sentado()

	jt = maxf(0.0, jt - dt)
	pouso = maxf(0.0, pouso - dt)
	inv = maxf(0.0, inv - dt)
	dcd = maxf(0.0, dcd - dt)
	cmb_t = maxf(0.0, cmb_t - dt)
	pausa_golpe = maxf(0.0, pausa_golpe - dt)
	recoil = maxf(0.0, recoil - dt)
	parry_t = maxf(0.0, parry_t - dt)
	pcd = maxf(0.0, pcd - dt)
	par_p = maxf(0.0, par_p - dt)
	par_ok = maxf(0.0, par_ok - dt)
	rip_t = maxf(0.0, rip_t - dt)
	ferido = maxf(0.0, ferido - dt)
	if fantasma > 0.0:
		fantasma -= dt
		if fantasma <= 0.0:
			fantasma = 0.0
			inv = 0.4
	# sem controle: morto, levando golpe ou durante o especial da Hotaru
	if bm_anim != null:
		_bm_animar(dt)
	var controla := not morto and ferido <= 0.0 and fantasma <= 0.0 and descanso_t <= 0.0 and not sentado and levantar_t <= 0.0 and bm_anim == null and ctr <= 0.0 and bau_t <= 0.0
	if not controla:
		_apertos.clear()
		segurar = 0.0
	# agachar: segurando baixo no chão, sem golpe nem esquiva
	var estava_agachado := agachado
	agachado = controla and Input.is_action_pressed("baixo") and no_chao and atk == null and dash <= 0.0
	if agachado and not estava_agachado:
		Sons.cena("agacha")
	agachar_t = agachar_t + dt if agachado else 0.0
	coy = COY if no_chao else maxf(0.0, coy - dt)
	buf = BUF if _apertos.has("pular") else maxf(0.0, buf - dt)

	var eixo := Input.get_axis("esquerda", "direita") if controla else 0.0
	var mv := 0
	if eixo > 0.3:
		mv = 1
	elif eixo < -0.3:
		mv = -1

	# movimento horizontal
	if bm_t > 0.0:
		_kagero(dt)
	elif dash > 0.0:
		dash -= dt
		velocity.x = lado * DASH_V * (1.2 if Progresso.usa("onda") else 1.0) * (1.0 if dash > 0.05 else 0.5)
		velocity.y = 0.0
		if randf() < 0.7:
			var k := int(minf(4.0, floorf((1.0 - dash / DASH_T) * 5.0)))
			_rastro("mk%d" % [8, 9, 10, 10, 11][k])
	elif bau_t > 0.0:
		# ajeita a distância enquanto se abaixa
		velocity.x = clampf((bau_x - global_position.x) * 10.0, -420.0, 420.0) if bau_t > BAU_T * 0.66 else 0.0
	elif ferido > 0.0 or morto or descanso_t > 0.0 or sentado or levantar_t > 0.0 or bm_anim != null or ctr > 0.0:
		velocity.x *= pow(0.02, dt)   # arremessado pelo golpe, sem controle
	else:
		var alvo := mv * RUN
		if agachado or _carregando():
			alvo = 0.0   # agachado ou carregando o saque: não anda, só vira
			if mv != 0:
				lado = mv
		if atk != null and no_chao:
			alvo *= 0.45
		if cura_t > 0.0:
			alvo *= 0.3
		# andar depois dos quadros que cortam interrompe o golpe
		if atk != null and mv != 0 and atk.i > atk.c.act[-1] and not mergulho and no_chao:
			_parar_golpe(true)
		var acc := ACC_CHAO if no_chao else ACC_AR
		# logo depois de pular da parede o empurrão manda (senão segurar para a parede anula o pulo)
		if parede_t < PAREDE_T - 0.18:
			velocity.x += (alvo - velocity.x) * minf(1.0, dt * acc)
		if recoil > 0.0:
			velocity.x = -lado * RECUO_V
		# Battōjutsu: dispara para a frente e atravessa (o recuo do acerto não para o disparo)
		if batto_t > 0.0:
			batto_t -= dt
			velocity.x = lado * BATTO_V
			if randf() < 0.5:
				_rastro("mk%d" % [9, 10][randi() % 2])
		if mv != 0 and atk == null:
			lado = mv

	# pulo da parede (garra do corvo)
	if buf > 0.0 and parede != 0 and not no_chao and dash <= 0.0 and controla and _gastar(10.0):
		_pular_parede()
	elif buf > 0.0 and coy <= 0.0 and pulo2 and not no_chao and dash <= 0.0 and controla and not mergulho and Progresso.poderes.get("pulo_duplo", false):
		_pular_de_novo()
	# pulo (antecipado + atrasado na borda)
	# perto de algo que interage, ↑ (W) é interagir, não pular (Espaço e A continuam pulando)
	var interagindo := Input.is_action_pressed("cima") and _perto_de_interacao()
	if interagindo:
		buf = 0.0   # senão o pulo guardado sai quando o ↑ é solto (toque curto) ou quando a conversa fecha
	# ↓ + pulo: desce da plataforma em que está
	if buf > 0.0 and no_chao and dash <= 0.0 and controla and Input.is_action_pressed("baixo") and em_plataforma():
		buf = 0.0
		coy = 0.0
		if atk != null:
			_parar_golpe(false)
		agachado = false
		global_position.y += DESCE
		velocity.y = maxf(velocity.y, 200.0)
		no_chao = false
	if buf > 0.0 and coy > 0.0 and dash <= 0.0 and controla and not interagindo:
		if atk != null:
			_parar_golpe(true)
		velocity.y = -JV
		coy = 0.0
		buf = 0.0
		jt = 0.07
		Sons.cena("pulo")

	# esquiva: no chão, ou uma vez no ar com a esquiva aérea
	var no_ar_ok: bool = not no_chao and ar_disp and Progresso.poderes.get("ar", false)
	if _apertos.has("esquiva") and not _a_interage() and dash <= 0.0 and dcd <= 0.0 and (no_chao or no_ar_ok) and bm_t <= 0.0 and _gastar((18.0 if no_chao else 25.0) * (0.75 if Progresso.usa("onda") else 1.0)):
		if mv != 0:
			lado = mv
		dash_ar = not no_chao
		if dash_ar:
			ar_disp = false
		parede = 0
		_parar_cura()
		dash = DASH_T
		dcd = dash + DASH_ESPERA
		inv = dash + 0.02
		_parar_golpe(false)
		Sons.cena("esq")

	# aparar
	if _apertos.has("aparar") and dash <= 0.0 and pcd <= 0.0:
		parry_t = APARAR_JANELA * Progresso.arma_stat().get("parry", 1.0) + (0.04 if Progresso.usa("lua") else 0.0)
		pcd = APARAR_ESPERA
		par_p = APARAR_POSE
		_parar_golpe(false)
		Sons.tocar("kLatch", 0.55, 40, 0.9)
		Sons.tocar("kCloth3", 0.3, 40, 1.1)

	# onigiri
	if _apertos.has("curar") and atk == null and dash <= 0.0 and cura_t <= 0.0:
		_comer_onigiri()
	if cura_t > 0.0:
		_comendo(dt)
	# golpe: apertar durante um corte deixa o próximo na fila
	if _apertos.has("golpe") and agachado and atk == null and Progresso.golpe_chefe() != "":
		_golpe_chefe(Progresso.golpe_chefe())   # ↓ + J
	elif _apertos.has("golpe") and dash > 0.0 and atk == null:
		if Progresso.tem("senko"):
			_iniciar_tecnica("senko", true)   # ataque durante a esquiva
	elif _apertos.has("golpe") and dash <= 0.0:
		if atk != null:
			atk_fila = true
		else:
			_comecar_golpe(mv, no_chao)
	# especial da Hotaru
	if _apertos.has("fantasma") and atk == null and dash <= 0.0 and no_chao:
		_chamar_hotaru()
	if controla:
		_carga(dt)
	if atk != null:
		_avancar_golpe(dt)

	# gravidade com integração de meio passo (mesma altura em qualquer FPS)
	var v1 := velocity.y
	if mergulho:
		velocity.y = MERGULHO_V
		v1 = MERGULHO_V
	elif dash <= 0.0:
		var g := GDN
		if velocity.y < 0.0:
			var subindo_golpe: bool = atk != null and atk.tec == "sobe"
			g = GUP if Input.is_action_pressed("pular") or subindo_golpe or lancado else GUP_SOLTO
		else:
			lancado = false
		var v0 := velocity.y
		v1 = minf(MAXF, velocity.y + g * dt)
		velocity.y = (v0 + v1) * 0.5
	# rajada (objetos/vento.gd): empurra sem entrar na velocidade dele
	var sopro := vento if dash <= 0.0 and not morto else 0.0
	vento = 0.0
	velocity.x += sopro
	move_and_slide()
	velocity.x -= sopro if not is_on_wall() else 0.0
	_parede(mv)
	if is_on_floor():
		if not no_chao:
			var forte := v1 > 900.0
			pouso = 0.16 if forte else 0.1
			_som_pouso(forte)
			if mergulho:
				_mergulho_pousou()
			sobe_usado = false
			# Nobori-ryū: ao tocar o chão vai para o quadro do pouso
			if atk != null and atk.c.has("cai") and atk.i <= atk.c.cai:
				atk.i = atk.c.cai + 1
				atk.t = 0.0
		velocity.y = 0.0
	elif is_on_ceiling() and v1 < 0.0:
		velocity.y = 0.0
	else:
		velocity.y = minf(v1, PAREDE_QUEDA) if parede != 0 else v1

	if is_on_floor():
		var antes := dist
		dist += absf(velocity.x) * dt
		if floorf(antes / 150.0) != floorf(dist / 150.0) and absf(velocity.x) > 60.0:
			_som_passo()

	_apertos.clear()
	_mostrar(_quadro())
	_atualizar_rastros(dt)


# ---------- combo ----------

func _comecar_golpe(mv: int, no_chao: bool) -> void:
	if pausa_golpe > 0.0:
		return
	if mv != 0:
		lado = mv
	# técnicas primeiro (techStart no HTML)
	# ↑ + corte: no chão, ou logo depois de pular enquanto ainda sobe (W é cima e pulo ao mesmo tempo)
	# finalizador: inimigo atordoado bem na frente (startAtk no HTML)
	var e := _atordoado_na_frente()
	if e != null:
		_comecar_finalizador(e)
		return
	if Progresso.tem("sobe") and Input.is_action_pressed("cima") and not sobe_usado and (no_chao or velocity.y < 0.0):
		if not _iniciar_tecnica("sobe", false):
			return
		sobe_usado = true
		velocity.x = lado * TECH.sobe.lunge
		velocity.y = -SOBE_V
		Sons.cena("pulo")
		return
	if rip_t > 0.0 and Progresso.tem("kaeshi"):
		rip_t = 0.0
		_iniciar_tecnica("kaeshi", no_chao)
		return
	if Progresso.tem("kabuto") and not no_chao and _altura_do_chao() > KABUTO_ALTURA:
		_iniciar_tecnica("kabuto", no_chao)
		return
	# 4º golpe do combo: Tsubame-gaeshi (o Jorge testou o giro do Kaiten aqui e preferiu o Tsubame)
	if Progresso.tem("tsubame") and cmb_t > 0.0 and cmb_n == 2:
		cmb_n = -1
		_iniciar_tecnica("tsubame", no_chao)
		return
	if not _gastar(12.0):
		return
	if not no_chao:
		_iniciar(_corte_ar(), 1)
		return
	var cmb := _cmb()
	var n := (cmb_n + 1) % cmb.size() if cmb_t > 0.0 else 0
	cmb_n = n
	_iniciar(_com_atraso(cmb[n]) if cmb[n].heavy else cmb[n], n)
	atk.n = n
	if n == 0:
		corrente = [false, false, false]
	velocity.x = lado * cmb[n].lunge * (1.0 if n == 2 else 0.8)


## som: qual som de corte usar (0 leve, 1 médio, 2 pesado)
func _iniciar(c: Dictionary, som: int) -> void:
	# o som do corte sai um pouco antes do primeiro quadro que corta
	var snd := 0.03
	for j in c.act[0]:
		snd += c.d[j]
	# golpe da arma (folhas W...): usa velocidade, alcance, dano e efeitos dela; técnicas são da katana
	var ak := Progresso.arma if str(c.p).begins_with("W") else "katana"
	var w: Dictionary = ARMAS.ARMAS[ak]
	snd /= w.v
	atk = {"c": c, "n": -1, "i": 0, "t": 0.0, "el": 0.0, "snd": snd, "som": som, "hit": [], "tec": "", "w": w, "arma": ak, "tiro": c.get("tiro", false)}
	atk_fila = false
	if not atk.tiro:
		VOZ.falar(self, "mukuro", "ataque", 0.8 if som == 2 else 0.45)


func _iniciar_tecnica(k: String, no_chao: bool) -> bool:
	if not _gastar(14.0):
		return false
	var c: Dictionary = TECH[k]
	# golpe carregado e Tsubame-gaeshi saem com a arma equipada (pedidos do Jorge); as outras técnicas são da katana
	if k == "tsubame" and Progresso.arma != "katana":
		c = ARMAS.tsubame(Progresso.arma)
	if k == "batto" and Progresso.arma != "katana":
		c = ARMAS.batto(Progresso.arma)
		c.tiro = c.tiro and Progresso.flechas > 0
	if k == "tsubame":
		c = _com_atraso(c)
	_iniciar(c, 2)
	atk.tec = k
	if k in ["batto", "kabuto"]:
		VOZ.falar(self, "mukuro", "forte")
	if no_chao:
		velocity.x = lado * c.lunge
	if k == "senko":
		inv = maxf(inv, 0.35)
		dash = 0.0
	if k == "kabuto":
		mergulho = true
	if k == "batto":
		batto_t = BATTO_T
	Efeitos.de(self).numero(global_position + Vector2(0, -330), c.nome, DOURADO)
	return true


## golpe pesado: o quadro antes do corte dura ATRASO_PESADO a mais
func _com_atraso(c: Dictionary) -> Dictionary:
	var r := c.duplicate()
	r.d = c.d.duplicate()
	r.d[c.act[0] - 1] += ATRASO_PESADO
	return r


## ---------- armas ----------

## combo de 3 cortes da arma equipada (a katana usa o CMB de sempre)
func _cmb() -> Array:
	if Progresso.arma == "yumi":
		return ARMAS.yumi_tiro() if Progresso.flechas > 0 else ARMAS.yumi_pancada()
	return CMB if Progresso.arma == "katana" else ARMAS.combo(Progresso.arma)


func _corte_ar() -> Dictionary:
	if Progresso.arma == "yumi":
		return ARMAS.yumi_ar(Progresso.flechas > 0)
	return CORTE_AR if Progresso.arma == "katana" else ARMAS.corte_ar(Progresso.arma)


## efeitos da arma no acerto (hitEnemy no HTML): corrente puxa, nodachi empurra mais,
## kanabō atordoa no golpe pesado. Puxar e atordoar não valem contra chefe.
func _efeito_arma(alvo: Node2D, w: Dictionary, pesado: bool) -> void:
	var chefe := alvo.is_in_group("chefes")
	if not "kb" in alvo:
		return
	if w.get("pull", false) and not chefe:
		alvo.kb = -lado * 520.0
	if w.has("kb"):
		alvo.kb *= w.kb
	if w.get("stun", false) and pesado and not chefe and alvo.has_method("atordoar") and alvo.get("estado") not in ["morto", "atordoado"]:
		alvo.atordoar(0.8)


## flecha da Yumi (weapShoot no HTML); no ar sai na diagonal para baixo. Gasta uma flecha.
func _disparar(no_ar: bool) -> void:
	if Progresso.flechas <= 0:
		return
	Progresso.flechas -= 1
	var f := Node2D.new()
	f.set_script(FLECHA)
	f.vel = Vector2(lado * 1400.0, 0.0) if not no_ar else Vector2(lado * 1150.0, 800.0)
	# sai da mão do arco no quadro do tiro (medido nas folhas Wyumi_c e Wyumi_ar, quadro 5)
	f.global_position = global_position + (Vector2(lado * 125.0, -158.0) if no_ar else Vector2(lado * 135.0, -209.0))
	get_parent().add_child(f)
	Sons.cena("w_yumi")


## Kekkai-maru: a aura deixa o Mukuro imune a projéteis (flechas, lanças, shuriken, orbes e onda)
func imune_projeteis() -> bool:
	return Progresso.arma_stat().get("aura", false) and not morto


func _unhandled_input(e: InputEvent) -> void:
	# F3 troca a arma sem abrir o inventário
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_F3:
		var k := Progresso.proxima_arma()
		Efeitos.de(self).numero(global_position + Vector2(0, -360), ARMAS.ARMAS[k].nome, DOURADO)
		Sons.cena("troca")
		trocou_arma()


## a arma mudou (F3 ou inventário): o combo recomeça
func trocou_arma() -> void:
	cmb_n = 0
	cmb_t = 0.0


## aura do Kekkai-maru: chama roxa atrás do Mukuro (fx_aura_kekkai; o meio da folha é claro, na frente cobriria ele)
func _criar_aura() -> void:
	aura = Sprite2D.new()
	aura.texture = QuadrosEfeitos.FX.aura_kekkai.tex
	aura.centered = false
	aura.region_enabled = true
	aura.show_behind_parent = true
	aura.z_index = -1
	aura.scale = AURA_ESCALA
	aura.modulate.a = 0.85
	aura.visible = false
	add_child(aura)


## gasta fôlego; abaixo de 4 não dá (useSt no HTML)
func _gastar(n: float) -> bool:
	if folego < 4.0:
		sem_folego = 0.5
		return false
	folego = maxf(0.0, folego - n)
	folego_t = FOLEGO_ESPERA
	return true


## um golpe inimigo chegou: se a janela de aparar está aberta, apara (tryParry no HTML).
## Quem ataca chama isto e, se voltar true, o golpe não machuca.
func aparar_golpe(quem: Node2D = null) -> bool:
	if parry_t <= 0.0:
		return false
	# Contra-golpe de Mukade: aparece atrás de quem atacou e revida
	if ctr > 0.0 and quem != null:
		ctr = 0.0
		var sd := int(signf(global_position.x - quem.global_position.x))
		if sd == 0:
			sd = lado
		global_position.x = quem.global_position.x - sd * 130.0
		reset_physics_interpolation()
		lado = sd
		Efeitos.de(self).desenho("fx_fumaca_sombra", global_position, 0.65)
		Efeitos.de(self).numero(global_position + Vector2(0, -360), "Contra-golpe!", Color("d8b4ff"))
		Sons.cena("contra")
		quem.levar_golpe(80.0, lado, true, quem.global_position + Vector2(0, -150))
		bm_anim = {"k": "mukade", "i": 0, "t": 0.0, "feito": true}
		if quem.vida <= 0.0:
			return true
	# Kaeshi-waza só se quem atacou estiver com 40% da vida ou menos
	rip_t = KAESHI_JANELA if quem != null and quem.vida <= quem.VIDA_MAX * KAESHI_VIDA else 0.0
	parry_t = 0.0
	pcd = 0.0
	par_p = 0.4
	par_ok = 0.4
	Impacto.pausar(0.2)
	Impacto.tremer(12.0)
	Impacto.clarao(BRANCO, 0.35, 0.1)
	var faisca := global_position + Vector2(lado * 90, -180)
	var fx := Efeitos.de(self)
	fx.desenho("aparar", faisca, 0.65)
	fx.numero(global_position + Vector2(0, -330), "Aparado!", VERDE_AGUA)
	Sons.cena("aparar")
	return true


## Golpe inimigo chegou no Mukuro (strike no HTML). mv: {"hv": pesado, "lg": estocada}.
## Volta "aparado", "abaixou", "esquiva" ou "dano".
func receber_golpe(dano: float, dir: int, mv: Dictionary) -> String:
	if morto:
		return "nada"
	if agachado and not mv.get("hv", false) and not mv.get("lg", false) and not mv.get("chefe", false):
		Efeitos.de(self).numero(global_position + Vector2(0, -250), "Abaixou!", VERDE_AGUA)
		return "abaixou"
	if aparar_golpe(mv.get("quem")):
		return "aparado"
	if inv > 0.0:
		if dash > 0.0:
			Efeitos.de(self).numero(global_position + Vector2(0, -300), "Esquiva", VERDE_AGUA)
		return "esquiva"
	ferir(dano, dir)
	if mv.has("empurra"):
		velocity.x = dir * mv.empurra   # investida do grandalhão arremessa longe
		if mv.empurra > 1000.0:
			ferido = maxf(ferido, 0.45)   # empurrão forte: voa mais tempo sem controle
	return "dano"


## Mukade agarrou: 3 s apertando qualquer botão; 12 apertos soltam (updGrab no HTML)
func agarrar(quem: Node2D) -> void:
	agarrado = {"t": 3.0, "n": 0, "e": quem}
	atk = null
	velocity = Vector2.ZERO
	Efeitos.de(self).numero(global_position + Vector2(0, -330), "Agarrado! Aperte rápido!", Color("ff6a5a"))
	Sons.cena("agarrado")


func _agarrado(dt: float) -> void:
	if not is_instance_valid(agarrado.e) or agarrado.e.estado == "morto":
		agarrado = null
		return
	agarrado.t -= dt
	for a in ["golpe", "esquerda", "direita", "pular", "esquiva"]:
		if Input.is_action_just_pressed(a):
			agarrado.n += 1
			Impacto.tremer(3.0)
			Efeitos.de(self).faiscas(global_position + Vector2(0, -150), 3, Color.WHITE, 200, 0.2, 3, 0)
	if agarrado.n >= 12:
		agarrado = null
		inv = 0.8
		velocity = Vector2(0, -300)


## pisão do Ōiwa: quem está no chão tropeça (oiwaQuake no HTML); no ar escapa
func tropecar(dir: int, no_alto: bool) -> void:
	if morto or agarrado != null or not is_on_floor():
		return
	atk = null
	ferido = maxf(ferido, 0.35 if no_alto else 0.5)
	velocity.x = dir * 260.0
	Efeitos.de(self).numero(global_position + Vector2(0, -330), "O chão tremeu!" if no_alto else "Tropeçou!", Color("ff9b7a"))


## golpe de chefe (hitP no HTML): não dá para agachar; quem=null não pode ser aparado
func golpe_chefe(dano: float, dir: int, quem: Node2D) -> bool:
	if morto or agarrado != null:
		return false
	if quem != null and aparar_golpe(quem):
		if quem.has_method("_aparado"):
			quem._aparado()
		return false
	if inv > 0.0:
		if dash > 0.0:
			Efeitos.de(self).numero(global_position + Vector2(0, -300), "Esquiva", VERDE_AGUA)
		return false
	ferir(roundf(dano), dir)
	Impacto.tremer(26.0)
	Impacto.pausar(0.12)
	return true


## no meio de um corte (para rebater flecha e lança)
func cortando() -> bool:
	return atk != null and atk.c.act.has(atk.i)


## levar dano (hurtPlayer no HTML)
func ferir(dano: float, dir: int) -> void:
	if especial > 0:
		# cada golpe recebido apaga uma chama (QA, item 13); com o Tsuru dourado nenhuma se apaga
		if not Progresso.usa("tsuru"):
			especial -= 1
			Efeitos.de(self).numero(global_position + Vector2(0, -330), "Especial: %d/3" % especial, Color("b48cff"))
	corrente = null
	if cura_t > 0.0:
		_parar_cura()
		Efeitos.de(self).numero(global_position + Vector2(0, -360), "Onigiri perdido", Color("ff9b7a"))
	parede = 0
	bm_t = 0.0
	ctr = 0.0
	bm_anim = null
	vida -= dano
	sentado = false
	ferido = FERIDO_T
	velocity = Vector2(dir * 520.0, -420.0)
	inv = 0.7
	atk = null
	atk_fila = false
	dash = 0.0
	batto_t = 0.0
	mergulho = false
	Impacto.tremer(16.0)
	Impacto.pausar(0.07)
	Impacto.clarao(VERMELHO, 0.3, 0.3)
	Efeitos.de(self).desenho("fx_sangue_sombra", global_position + Vector2(0, -150), 0.6, 1 if dir >= 0 else -1)
	Sons.cena("apanha")
	VOZ.falar(self, "mukuro", "dor", 0.85)
	if vida <= 0.0:
		morrer("mukuro")


## amuletos que mudam o corpo: Omamori +25 de vida máxima
func aplicar_amuletos() -> void:
	FOLEGO_MAX = 100.0 + 25.0 * (Progresso.fragmentos.folego / 4)
	var m: float = 100.0 + Progresso.vida_extra + 25.0 * (Progresso.fragmentos.vida / 4) + (25.0 if Progresso.usa("omamori") else 0.0)
	vida += m - VIDA_MAX
	VIDA_MAX = m


## morte (die no HTML): mensagem e volta ao início da sala
func morrer(quem: String) -> void:
	if morto:
		return
	if quem == "mukuro" and carpa and Progresso.usa("carpa"):
		carpa = false
		Mapa.carpa = false
		vida = roundf(VIDA_MAX * 0.3)
		inv = 2.0
		Impacto.clarao(DOURADO, 0.4, 0.6)
		Sons.tocar("iBell1", 0.6, 20)
		Efeitos.de(self).desenho("fx_luz_ouro", global_position + Vector2(0, -150), 1.4)
		get_tree().call_group("hud", "mensagem", "A carpa dourada brilha, e a Hotaru puxa você de volta.", 3.0)
		return
	morto = true
	velho = quem == "hotaru"
	if not velho:
		Salvar.mortes += 1
	# a prata fica no último chão firme da sala (ele pode ter morrido num buraco ou na água)
	var sala_no := get_tree().current_scene
	var firme: Vector2 = sala_no._firme if sala_no != null and "_firme" in sala_no and sala_no._firme != Vector2.INF else global_position
	var tinha := Mapa.prata
	Mapa.deixar_alma(firme)
	VOZ.falar(self, "mukuro", "dor" if velho else "morte", 1.0, 1 if velho else -1)
	morto_t = 0.0
	vida = maxf(vida, 0.0)
	fantasma = 0.0
	atk = null
	var txt := "Hotaru se desfez em vaga-lumes… e a maldição a trouxe de volta." if quem == "hotaru" else "“Achei você, tio. Vem.”"
	if tinha > 0 and not Mapa.alma.is_empty():
		txt += "\nSua prata ficou onde você caiu. Passe pela alma para pegar de volta."
	get_tree().call_group("hud", "mensagem", txt, MORTE_T)
	await get_tree().create_timer(MORTE_T).timeout
	if Mapa.voltar_ao_descanso():
		return   # nas salas do mapa volta para a última lanterna
	get_tree().call_group("reinicia", "reiniciar")


func reiniciar() -> void:
	VOZ.calar(self)
	carpa = true
	Mapa.carpa = true
	global_position = inicio
	velocity = Vector2.ZERO
	reset_physics_interpolation()
	vida = VIDA_MAX
	folego = FOLEGO_MAX
	fio = 1.0   # descansar afia a lâmina
	Progresso.encher_aljava()   # descanso ou morte na lanterna: flechas até o máximo
	morto = false
	velho = false
	bau_t = 0.0
	ferido = 0.0
	inv = 1.0
	especial = 0
	corrente = null
	lado = 1
	cura_t = 0.0
	descanso_t = 0.0
	sentado = false
	levantar_t = 0.0
	bm_t = 0.0
	fin = null
	Impacto.lento = 1.0
	bm_cd = 0.0


func _especial_mais() -> void:
	if especial >= 3:
		return
	especial += 1
	Sons.cena("chama", 1.0, 0.8 + especial * 0.2)
	Efeitos.de(self).numero(global_position + Vector2(0, -330), "Especial pronto!" if especial >= 3 else "Chama %d/3" % especial, LILAS)


## L / C: a Hotaru vira fantasma gigante (tryGhost no HTML)
func _chamar_hotaru() -> void:
	var ho := get_tree().get_first_node_in_group("hotaru")
	if ho == null:
		return
	if especial < 3:
		Efeitos.de(self).numero(global_position + Vector2(0, -300), "Faltam chamas: %d/3" % especial, Color("b48cff"))
		return
	especial = 0
	fantasma = FANTASMA_T
	inv = FANTASMA_T + 0.2
	atk = null
	velocity.x = 0.0
	ho.transformar()


## distância até o chão logo abaixo (para o Kabuto-wari precisar de altura)
func _altura_do_chao() -> float:
	var q := PhysicsRayQueryParameters2D.create(global_position, global_position + Vector2(0, 3000))
	q.collision_mask = 1
	q.exclude = [get_rid()]
	var r := get_world_2d().direct_space_state.intersect_ray(q)
	return 3000.0 if r.is_empty() else r.position.y - global_position.y


## segurar o ataque meio segundo e soltar: Battōjutsu (no HTML era o Kaiten-giri, techUpd)
func _carga(dt: float) -> void:
	veu_cd = maxf(0.0, veu_cd - dt)
	var tem_veu: bool = Progresso.poderes.get("veu", false)
	if Input.is_action_pressed("golpe") and (Progresso.tem("batto") or tem_veu):
		segurar += dt
		if segurar > CARGA and not carga_som:
			carga_som = true
			Sons.cena("carga")
	else:
		if segurar >= CARGA and tem_veu and veu_cd <= 0.0 and Input.is_action_pressed("cima") and not morto:
			_cortar_veu()
		elif segurar >= CARGA and Progresso.tem("batto") and not (atk != null and atk.tec != ""):
			_iniciar_tecnica("batto", is_on_floor())
			Sons.cena("batto")
		segurar = 0.0
		carga_som = false
	carga.visible = segurar > 0.2
	carga.position.x = 30.0 * lado
	if carga.visible:
		var k := minf(1.0, (segurar - 0.2) / 0.3)
		carga.scale = Vector2.ONE * (60.0 + k * 90.0) * 2.0 / 128.0
		carga.modulate = Color(1, 0.86, 0.55, 0.25 + k * 0.45) if k >= 1.0 else Color(1, 0.78, 0.47, 0.25 + k * 0.45)


## Corte do véu: rasga a maldição roxa que estiver na frente (ou embaixo dos pés)
func _cortar_veu() -> void:
	atk = null
	mergulho = false
	if not _iniciar_tecnica("veu", is_on_floor()):
		return
	veu_cd = VEU_CD
	Sons.variacao("kDraw", 3, 0.9, 30, 1.15)
	var fx := Efeitos.de(self)
	fx.desenho("corte_impacto", global_position + Vector2(lado * 150, -160), 1.1, lado)
	fx.faiscas(global_position + Vector2(lado * 150, -160), 26, Color("b06bff"), 620, 0.6, 6, 0)
	fx.faiscas(global_position + Vector2(lado * 90, -160), 16, Color("c8ff8a"), 420, 0.7, 5, -80)
	for v in get_tree().get_nodes_in_group("veus"):
		if v.alcanca(global_position, lado):
			v.rasgar()
	for o in get_tree().get_nodes_in_group("orbes"):   # orbes de maldição também se desfazem
		var d: Vector2 = o.global_position - global_position - Vector2(0, -160)
		if absf(d.y) < 260.0 and d.x * lado > -120.0 and d.x * lado < 460.0:
			o.desfazer()


## o chão embaixo dos pés é todo de plataforma, das que se atravessa por baixo?
func em_plataforma() -> bool:
	if not is_on_floor():
		return false
	var achou := false
	for dx in [-32.0, 0.0, 32.0]:
		var de := global_position + Vector2(dx, -8)
		var q := PhysicsRayQueryParameters2D.create(de, de + Vector2(0, 24), collision_mask, [get_rid()])
		var r := get_world_2d().direct_space_state.intersect_ray(q)
		if r.is_empty():
			continue
		var c: Object = r.collider
		var uma := false
		if c is TileMapLayer:
			# pelo ponto, não pelo corpo: o Godot junta as peças vizinhas num corpo só
			var d: TileData = c.get_cell_tile_data(c.local_to_map(c.to_local(r.position + Vector2(0, 4))))
			uma = d != null and d.get_collision_polygons_count(0) > 0 and d.is_collision_polygon_one_way(0, 0)
		elif c is CollisionObject2D:
			uma = c.is_shape_owner_one_way_collision_enabled(c.shape_find_owner(r.shape))
		if not uma:
			return false
		achou = true
	return achou


func _carregando() -> bool:
	return segurar > 0.2 and atk == null and dash <= 0.0 and is_on_floor()


## o Kabuto-wari tocou o chão: racha o chão e acerta quem estiver perto (plungeLand no HTML)
func _mergulho_pousou() -> void:
	mergulho = false
	if atk != null and atk.tec == "kabuto":
		atk.i = atk.c.mergulho + 1
		atk.t = 0.0
	Impacto.tremer(20.0)
	Impacto.pausar(0.08)
	Sons.cena("mergulho")
	var fx := Efeitos.de(self)
	fx.desenho("poeira", global_position, 1.1)
	for alvo in get_tree().get_nodes_in_group("alvos"):
		var d: Vector2 = alvo.global_position - global_position
		if absf(d.x) < 260.0 and absf(d.y) < 120.0:
			alvo.levar_golpe(40.0, int(signf(d.x)) if d.x != 0.0 else lado, true, alvo.global_position + Vector2(0, -60))


func _parar_golpe(abre_combo: bool) -> void:
	if atk == null:
		return
	var fecha: bool = atk.tec == "tsubame"
	atk = null
	atk_fila = false
	mergulho = false
	batto_t = 0.0
	if fecha:
		pausa_golpe = PAUSA_TSUBAME
		cmb_t = 0.0
	elif abre_combo:
		cmb_t = COMBO_JANELA


func _avancar_golpe(dt: float) -> void:
	var c: Dictionary = atk.c
	atk.t += dt * atk.w.v   # atkStep no HTML: a.t += dt * WS().v
	atk.el += dt
	if atk.snd >= 0.0 and atk.el >= atk.snd:
		atk.snd = -1.0
		# errou: som do corte no ar; acertou: só o impacto
		if atk.hit.is_empty():
			_som_corte(atk.som)
	while atk.t >= c.d[atk.i]:
		# Kabuto-wari: o quadro do mergulho espera o chão
		if mergulho and c.has("mergulho") and atk.i >= c.mergulho:
			atk.t = c.d[atk.i]
			break
		# Nobori-ryū: o topo espera começar a cair, a queda espera o chão
		if (c.has("topo") and atk.i == c.topo and velocity.y < 0.0) or (c.has("cai") and atk.i == c.cai and not is_on_floor()):
			atk.t = c.d[atk.i]
			break
		atk.t -= c.d[atk.i]
		atk.i += 1
		if atk.i >= c.fr.size():
			var fila := atk_fila
			_parar_golpe(true)
			if fila:
				_comecar_golpe(0, is_on_floor())
			return
		if atk_fila and atk.i > c.act[-1] and atk.tec != "tsubame":
			_parar_golpe(true)
			_comecar_golpe(0, is_on_floor())
			return
	if c.act.has(atk.i):
		_acertar(c)
	# Yumi: a flecha sai no quadro do golpe (5)
	if atk.tiro and atk.i >= 5:
		atk.tiro = false
		_disparar(not is_on_floor())


## ponta da lâmina: varre o arco do golpe durante os quadros que cortam (atkStep no HTML)
func _ponta(c: Dictionary, pivo: Vector2) -> Vector2:
	var tot := 0.0
	var el := 0.0
	for j in c.act:
		tot += c.d[j]
		if j < atk.i:
			el += c.d[j]
	if c.act.has(atk.i):
		el += minf(atk.t, c.d[atk.i])
	elif atk.i > c.act[-1]:
		el = tot
	var u := minf(1.0, el / tot)
	var an := deg_to_rad(c.arc[0] + (c.arc[1] - c.arc[0]) * u)
	var rr: float = ALCANCE * atk.w.r   # RR = 250 * WS().r no HTML
	return pivo + Vector2(lado * rr * cos(an), rr * c.arc[2] * sin(an))


func _acertar(c: Dictionary) -> void:
	if c.dmg <= 0.0:
		return   # tiro da Yumi: quem acerta é a flecha
	var pivo := global_position + Vector2(lado * 14, -172)
	var ponta := _ponta(c, pivo)
	for alvo in get_tree().get_nodes_in_group("alvos"):
		if atk.hit.has(alvo):
			continue
		var base: Vector2 = alvo.global_position
		var q := 0.35
		while q <= 1.001:
			var h := pivo + (ponta - pivo) * q
			if absf(h.x - base.x) < 60.0 and h.y > base.y - alvo.altura and h.y < base.y + 20.0:
				atk.hit.append(alvo)
				if atk.hit.size() == 1:
					# golpe que acerta devolve parte do fôlego (gasta 12 a 14): uma vez por corte, não por inimigo
					folego = minf(FOLEGO_MAX, folego + FOLEGO_ACERTO)
				var w: Dictionary = atk.w
				Sons.golpe_de = atk.arma
				alvo.levar_golpe(c.dmg * w.d * fio * Progresso.dano_amuletos(fio) * Progresso.dano_ferreiro(), lado, c.heavy, h)
				Sons.golpe_de = ""
				fio = maxf(FIO_MIN, fio - FIO_GASTO * w.f * (0.7 if Progresso.usa("pente") else 1.0))
				_efeito_arma(alvo, w, c.heavy)
				Impacto.pausar(0.085 if c.heavy else 0.05)
				Impacto.tremer(14.0 if c.heavy else 7.0)
				recoil = 0.08
				# combo completo acertando (1º, 2º e 3º) enche 1/3 da barra especial
				if atk.n >= 0 and corrente != null:
					corrente[atk.n] = true
					if atk.n == 2 and corrente[0] and corrente[1]:
						corrente = null
						_especial_mais()
				break
			q += 0.13


# ---------- onigiri (tryHeal no HTML) ----------

func _comer_onigiri() -> void:
	var fx := Efeitos.de(self)
	if Progresso.onigiri <= 0:
		fx.numero(global_position + Vector2(0, -330), "Sem onigiri", Color("ff9b7a"))
		return
	if vida >= VIDA_MAX:
		fx.numero(global_position + Vector2(0, -330), "Vida cheia", Color("c9ff8a"))
		return
	Progresso.onigiri -= 1
	cura_t = CURA_T
	velocity.x *= 0.3
	Sons.cena("onigiri")


func _comendo(dt: float) -> void:
	cura_t -= dt
	if randf() < 0.5:
		Efeitos.de(self).faiscas(global_position + Vector2(randf_range(-40, 40), -60 - randf() * 180), 1, Color(0.79, 1, 0.54, 0.8), 40, 0.6, 6, -150)
	if cura_t <= 0.0:
		cura_t = 0.0
		var h := roundf(VIDA_MAX * CURA * (1.5 if Progresso.usa("cabaca") else 1.0))
		vida = minf(VIDA_MAX, vida + h)
		var fx := Efeitos.de(self)
		fx.numero(global_position + Vector2(0, -320), "+%d" % h, Color("c9ff8a"))
		fx.desenho("espirito_verde", global_position, 0.5)
		Sons.cena("cura")


func _parar_cura() -> void:
	cura_t = 0.0


# ---------- parede (garra do corvo) ----------

## agarra a parede no ar segurando para o lado dela; escorrega devagar
func _parede(mv: int) -> void:
	parede = 0
	if not Progresso.poderes.get("parede", false) or is_on_floor() or atk != null or dash > 0.0 or ferido > 0.0 or morto:
		return
	if not is_on_wall():
		return
	var lado_parede := int(-signf(get_wall_normal().x))
	if lado_parede == 0 or mv != lado_parede:
		return
	parede = lado_parede
	lado = lado_parede
	ar_disp = true
	pulo2 = true
	if velocity.y > PAREDE_QUEDA:
		velocity.y = PAREDE_QUEDA
	if randf() < 0.25:
		Efeitos.de(self).faiscas(global_position + Vector2(parede * 40, -120), 1, Color("d8c8a8"), 60, 0.4, 4, 60)


func _pular_parede() -> void:
	var s := parede
	buf = 0.0
	parede = 0
	parede_t = PAREDE_T
	velocity = Vector2(-s * PAREDE_EMPURRA, -PAREDE_PULO)
	lado = -s
	jt = 0.07
	Sons.cena("parede")
	Efeitos.de(self).desenho("poeira", global_position + Vector2(s * 40, -60), 0.4, 1, -s * PI / 2.0)


## Pulo do vaga-lume. Quase tocando o chão ele não gasta: o aperto fica guardado para o pulo normal.
func _pular_de_novo() -> void:
	if velocity.y > 0.0 and _altura_do_chao() < 70.0:
		return
	if atk != null:
		_parar_golpe(true)
	pulo2 = false
	buf = 0.0
	velocity.y = -PULO2_V
	jt = 0.07
	Sons.cena("pulo2")
	var fx := Efeitos.de(self)
	fx.desenho("fx_pulo2", global_position + Vector2(0, -6), 0.65)


# ---------- golpes de chefe: ↓ + J (tryBM no HTML) ----------

func _golpe_chefe(k: String) -> void:
	var fx := Efeitos.de(self)
	if bm_cd > 0.0:
		fx.numero(global_position + Vector2(0, -330), "Ōgi recarregando", Color("b48cff"))
		return
	if not _gastar(25.0):
		return
	bm_cd = BM_ESPERA
	agachado = false
	VOZ.falar(self, "mukuro", "forte")
	fx.numero(global_position + Vector2(0, -340), Progresso.ARVORE[k].nome, Color("d8b4ff"))
	if k == "mukade":
		_bm_efeito(k)   # a postura de espera começa na hora
	else:
		bm_anim = {"k": k, "i": 0, "t": 0.0, "feito": false}
		Sons.tocar("kCloth3", 0.35, 60, 1.0)


func _bm_animar(dt: float) -> void:
	var a: Dictionary = BM_ANIM[bm_anim.k]
	bm_anim.t += dt
	while bm_anim.t >= a.d[bm_anim.i]:
		bm_anim.t -= a.d[bm_anim.i]
		bm_anim.i += 1
		if bm_anim.i >= a.fr.size():
			bm_anim = null
			return
	if not bm_anim.feito and bm_anim.i >= a.ev:
		bm_anim.feito = true
		_bm_efeito(bm_anim.k)


func _bm_efeito(k: String) -> void:
	var fx := Efeitos.de(self)
	match k:
		"kagero":
			bm_t = KAGERO_T
			inv = maxf(inv, 0.4)
			bm_hit = []
			Sons.tocar("kCloth3", 0.45, 60, 1.15)
			Sons.tocar("swipeFast", 0.5, 60, 0.9)
		"mukade":
			ctr = MUKADE_T
			parry_t = MUKADE_T
			par_p = MUKADE_T
			pcd = 0.9
			Sons.tocar("kLatch", 0.55, 40, 0.9)
			Sons.tocar("kCloth3", 0.3, 40, 1.1)
			fx.desenho("fx_fumaca_sombra", global_position, 0.45)
		"ryuga":
			var o := ONDA.instantiate()
			o.lado = lado
			get_parent().add_child(o)
			o.global_position = global_position + Vector2(lado * 120, 0)
			o.reset_physics_interpolation()   # sem isto o 1º quadro sai do canto da tela
			Impacto.tremer(8.0)
			Sons.tocar("swipeFast", 0.6, 40, 0.6)
			Sons.tocar("swHard", 0.5, 40, 0.7)
		"oiwa":
			Impacto.tremer(24.0)
			Impacto.pausar(0.08)
			Sons.tocar("slamBig", 0.75, 30)
			fx.onda_terra(global_position, 480.0, 0.65)   # 480 = até onde o golpe acerta
			for a in get_tree().get_nodes_in_group("alvos"):
				var d: Vector2 = a.global_position - global_position
				if absf(d.x) < 480.0 and absf(d.y) < 120.0:
					a.levar_golpe(45.0, int(signf(d.x)) if d.x != 0.0 else lado, true, a.global_position + Vector2(0, -100))
					if a.has_method("atordoar"):
						a.atordoar(0.8)


## Corte-sombra de Kagerō: atravessa como relâmpago, cortando quem estiver no caminho
func _kagero(dt: float) -> void:
	bm_t -= dt
	velocity.x = lado * KAGERO_V * (1.0 if bm_t > 0.06 else 0.35)
	velocity.y = 0.0
	_rastro("mk10")
	for a in get_tree().get_nodes_in_group("alvos"):
		if bm_hit.has(a):
			continue
		var d: Vector2 = a.global_position - global_position
		if absf(d.x) < 120.0 and absf(d.y) < 160.0:
			bm_hit.append(a)
			a.levar_golpe(40.0, lado, true, a.global_position + Vector2(0, -150))
			Impacto.pausar(0.05)


# ---------- finalizador (startFinisher / updFinisher no HTML) ----------

func _atordoado_na_frente() -> Node2D:
	for a in get_tree().get_nodes_in_group("alvos"):
		if not a.has_method("pode_finalizar") or not a.pode_finalizar():
			continue
		var d: Vector2 = a.global_position - global_position
		if d.x * lado > -60.0 and d.x * lado < 320.0 and absf(d.y) < 200.0:
			return a
	return null


func _comecar_finalizador(e: Node2D) -> void:
	fin = {"e": e, "t": 0.0, "feito": false}
	atk = null
	e.prender()
	VOZ.falar(self, "mukuro", "forte")
	inv = 2.0
	velocity = Vector2.ZERO
	Impacto.lento = FIN_LENTO
	Sons.cena("fim1")


func _finalizador(rdt: float) -> void:
	fin.t += rdt
	var e: Node2D = fin.e
	if fin.t > 0.3 and not fin.feito and is_instance_valid(e):
		var tx := e.global_position.x + lado * 190.0
		global_position.x += (tx - global_position.x) * minf(1.0, rdt * 16.0)
		_rastro("mk10")
		if fin.t > 0.5:
			fin.feito = true
			Impacto.pausar(0.16)
			Impacto.tremer(26.0)
			Impacto.sequencia([[Color.WHITE, 1.0, 0.05, false], [null, 0.0, 0.04, false], [Color.WHITE, 1.0, 0.05, false],
				[null, 0.0, 0.04, false], [VERMELHO, 0.55, 0.28, true]])
			Efeitos.de(self).desenho("fx_sangue_sombra", e.global_position + Vector2(0, -150), 1.4, lado)
			Sons.cena("fim2")
			e.finalizar(lado)
	if fin.t > 1.25:
		fin = null
		Impacto.lento = 1.0
		inv = 0.3


# ---------- descanso na lanterna (rest no HTML) ----------

func pode_descansar() -> bool:
	return not morto and is_on_floor() and atk == null and dash <= 0.0 and ferido <= 0.0 and fantasma <= 0.0 and descanso_t <= 0.0 and not sentado and levantar_t <= 0.0 and fin == null and bau_t <= 0.0


## ajoelha de frente para o baú e levanta a tampa (objetos/bau.gd). Fica do lado em que já está,
## a menos que ali falte chão ou espaço.
func abrir_bau(x: float) -> void:
	var s := lado if absf(x - global_position.x) < 12.0 else int(signf(x - global_position.x))
	for d in [s, -s]:
		var alvo: float = x - d * BAU_LONGE
		var anda := Vector2(alvo - global_position.x, 0)
		var de := Vector2(alvo, global_position.y - 20.0)
		var q := PhysicsRayQueryParameters2D.create(de, de + Vector2(0, 45))
		q.collision_mask = 1
		q.exclude = [get_rid()]
		if not test_move(global_transform.translated(Vector2(0, -4)), anda) and not get_world_2d().direct_space_state.intersect_ray(q).is_empty():
			lado = d
			bau_x = alvo
			bau_t = BAU_T
			return
	lado = s
	bau_x = global_position.x
	bau_t = BAU_T


func descansar(lanterna: Node2D) -> void:
	carpa = true
	Mapa.carpa = true
	descanso_t = SENTAR_T
	velocity = Vector2.ZERO
	vida = VIDA_MAX
	folego = FOLEGO_MAX
	fio = 1.0   # descansar afia a lâmina
	Progresso.encher_aljava()   # descanso ou morte na lanterna: flechas até o máximo
	_parar_cura()
	inicio = Vector2(lanterna.global_position.x + 90.0, global_position.y)
	Mapa.descanso = {"sala": Mapa.sala(), "pos": inicio}
	var ho := get_tree().get_first_node_in_group("hotaru")
	if ho != null:
		ho.vida = ho.VIDA_MAX
	Progresso.onigiri = Progresso.onigiri_max   # a lanterna enche os onigiri
	Mapa.esquecer_vencidos()
	Salvar.gravar()   # depois de encher: o save guarda os onigiri cheios
	get_tree().call_group("inimigos", "reiniciar")
	get_tree().call_group("dormindo", "acordar")
	Impacto.clarao(DOURADO, 0.3, 0.6)
	Sons.cena("descanso")
	Efeitos.de(self).desenho("fx_luz_ouro", lanterna.global_position + Vector2(0, -120), 0.9)


func _perto_de_interacao() -> bool:
	for l in get_tree().get_nodes_in_group("lanternas"):
		if l.aviso.visible:
			return true
	return false


## sentado no descanso: E reabre a árvore; andar, pular ou atacar levanta
func _sentado() -> void:
	if Input.is_action_just_pressed("usar") or Input.is_action_just_pressed("cima") or Input.is_action_just_pressed("confirmar"):
		get_tree().call_group("arvore", "abrir")
		return
	var mexeu := absf(Input.get_axis("esquerda", "direita")) > 0.3
	for a in ["pular", "golpe"]:
		if Input.is_action_just_pressed(a) and not Input.is_action_pressed("cima"):
			mexeu = true
	if mexeu:
		sentado = false
		levantar_t = LEVANTAR_T
		_apertos.clear()
		Sons.tocar("kCloth1", 0.3, 40, 1.0)


# ---------- sons (SFX no HTML) ----------

func _som_corte(n: int) -> void:
	var pesado := n == 2
	if atk != null and atk.arma != "katana":
		if atk.arma == "yumi":   # pancada com o arco: não estava na página de escolhas
			ARMAS.tocar(atk.arma, "giro_pesado" if pesado else "giro")
		else:
			Sons.cena(Sons.ID_ARMA[atk.arma][0], 1.15 if pesado else 1.0, 0.9 if pesado else 1.0)
		return
	Sons.cena("katar" if not is_on_floor() else ["kat1", "kat2", "kat3"][n])


func _som_passo() -> void:
	var correndo := absf(velocity.x) > 380.0
	Sons.passo(1.4 if correndo else 1.0, 1.08 if correndo else 1.0)
	if correndo:
		passo_n += 1
		if passo_n % 2 == 0:
			Sons.tocar("kCloth1" if randf() < 0.5 else "kCloth3", 0.18, 60, 1.2)


func _som_pouso(forte: bool) -> void:
	Sons.cena("pousof" if forte else "pouso")


# ---------- visual ----------

func _quadro() -> String:
	if morto and velho:
		var i := int(morto_t / VELHO_Q)
		return "NMvel%d" % (i if i < 6 else [6, 7, 6, 8][int((morto_t - 6 * VELHO_Q) / 0.35) % 4])
	if morto:
		var t := morto_t
		if t < 0.15: return "NMx0"
		if t < 0.35: return "NMx1"
		if t < 0.6: return "NMx2"
		if t < 0.9: return "NMx3"
		return "NMx%d" % (4 + int(tempo * 5.0) % 2)
	if descanso_t > 0.0:
		return "NMk%d" % mini(2, int((SENTAR_T - descanso_t) / SENTAR_T * 3.0))
	if sentado:
		return "NMk%d" % (2 + int(tempo * 1.2) % 2)
	if levantar_t > 0.0:
		return "NMk4" if levantar_t > LEVANTAR_T / 2.0 else "NMk5"
	if fin != null:
		var t: float = fin.t
		return "Mt1" if t < 0.2 else "Mt2" if t < 0.3 else "Mt3" if t < 0.45 else "Mt4" if t < 0.6 else "Mt5"
	if agarrado != null:
		return "NMh%d" % (1 + int(tempo * 10.0) % 2)
	if afogando:
		return "NMafu%d" % mini(7, int(afogo * 8.0))   # no 9º quadro da folha falta a espada
	if bau_t > 0.0:
		return "NMbau%d" % clampi(int((1.0 - bau_t / BAU_T) * 9.0), 0, 8)
	if ferido > 0.0:
		return "NMh%d" % clampi(int((FERIDO_T - ferido) / FERIDO_T * 8.0), 0, 7)
	if bm_anim != null:
		var a: Dictionary = BM_ANIM[bm_anim.k]
		return a.p + str(a.fr[bm_anim.i])
	if ctr > 0.0:
		return "NMcon%d" % (int(tempo * 4.0) % 2)   # postura de espera do Mukade
	if dash > 0.0:
		var u := clampf(1.0 - dash / DASH_T, 0.0, 0.999)
		return "NMair%d" % int(u * 8.0) if dash_ar else "NMd%d" % [0, 1, 2, 3, 5, 6, 7][int(u * 7.0)]   # o 5º desenho repete o 4º
	if parede_t > 0.0:
		return "NMpar%d" % clampi(4 + int((1.0 - parede_t / PAREDE_T) * 4.0), 4, 7)
	if parede != 0 and not is_on_floor() and atk == null:
		if not nome_ant.begins_with("NMpar"):
			parede_ini = tempo
		return "NMpar0" if tempo - parede_ini < 0.09 else "NMpar%d" % [1, 2, 3, 2][int(tempo * 4.0) % 4]
	if atk != null:
		var c: Dictionary = atk.c
		return c.p + str(c.fr[atk.i])
	if par_p > 0.0:
		if par_ok > 0.0:
			return "NMp4" if par_p > 0.2 else "NMp5" if par_p > 0.13 else "NMp6" if par_p > 0.06 else "NMp7"
		return "NMp0" if par_p > 0.3 else "NMp1" if par_p > 0.25 else "NMp2" if par_p > 0.12 else "NMp3"
	if not is_on_floor():
		var vy := -velocity.y  # positivo = subindo, como no HTML
		if jt > 0.0 or vy > 700.0:
			return "NMj1"
		if vy > 250.0:
			return "NMj2"
		if vy > -150.0:
			return "NMj3"
		return "NMj4" if vy > -600.0 else "NMj5"
	if pouso > 0.0:
		return "NMj6" if pouso > 0.05 else "NMj7"
	if agachado:
		return "NMcro1" if agachar_t < 0.05 else "NMcro2" if agachar_t < 0.1 else "NMcro%d" % [3, 4, 5, 4][int(tempo * 3.0) % 4]
	if nome_ant.begins_with("NMcro") and nome_ant != "NMcro6":
		levanta_ini = tempo
	if tempo - levanta_ini < 0.09 and absf(velocity.x) <= 40.0:
		return "NMcro6"
	return _correr_ou_parar()


## arranca do parado (NMps0-2), corre, freia (NMps3-5) e volta a respirar
func _correr_ou_parar() -> String:
	if absf(velocity.x) > 40.0:
		if not corria:
			corria = true
			corre_ini = tempo
			corre_dist = 0.0
			arranca = nome_ant.begins_with("NMid") or nome_ant.begins_with("NMps")
		var d := tempo - corre_ini
		if arranca and d < 0.17:
			corre_dist = dist - 52.0   # entra na corrida pelo segundo desenho
			return "NMps0" if d < 0.05 else "NMps1" if d < 0.11 else "NMps2"
		return "NMr%d" % (int((dist - corre_dist) / 52.0) % 8)
	if corria:
		corria = false
		# só freia quem vinha correndo; virar de lado passa por aqui sem frear
		var virando := Input.is_action_pressed("esquerda") or Input.is_action_pressed("direita")
		freia_ini = tempo if nome_ant.begins_with("NMr") and tempo - corre_ini > 0.25 and not virando else -9.0
	var f := tempo - freia_ini
	if f < 0.36:
		return "NMps3" if f < 0.10 else "NMps4" if f < 0.23 else "NMps5"
	return "NMid%d" % (int(tempo * 5.0) % 8)


func _mostrar(nome: String) -> void:
	nome_ant = nome
	var q: Array = quadros[nome]
	sprite.texture = tex[nome.rstrip("0123456789")]
	sprite.region_rect = Rect2(q[0], 0, q[1], q[2])
	sprite.offset = Vector2(-q[3], -q[2])  # pés na origem do personagem
	sprite.scale = Vector2(ESCALA * lado, ESCALA)
	# brilho azul na esquiva (#7fd8ff a 30%) e branco ao acertar (15%), como no HTML
	var m := sprite.material as ShaderMaterial
	if dash > 0.0:
		m.set_shader_parameter("cor", AZUL)
		m.set_shader_parameter("quanto", 0.3)
	elif atk != null and not atk.hit.is_empty() and recoil > 0.0:
		m.set_shader_parameter("cor", BRANCO)
		m.set_shader_parameter("quanto", 0.15)
	else:
		m.set_shader_parameter("quanto", 0.0)


var _foco := Vector2(0, -140)
## um objeto da sala pede a câmera enquanto o Mukuro está perto dele (objetos/buda.gd, a cada quadro):
## deslocamento a partir do Mukuro e zoom. Zoom 0 = ninguém pede.
var pede_foco := Vector2.ZERO
var pede_zoom := 0.0
var _zoom_sala := ZOOM          # distância da câmera nesta sala
var _sala_y := Vector2i.ZERO    # alto e fundo da sala, em pixels (_limitar_camera)
var _pediram := false           # nesta sala alguém já pediu a câmera


func _process(_dt: float) -> void:
	aura.visible = imune_projeteis()
	if aura.visible:
		Efeitos.por_quadro(aura, "aura_kekkai", int(tempo * QuadrosEfeitos.FX.aura_kekkai.fps) % 8)   # o 9º quadro repete o 1º
	# tremor de tela (tempo real, continua durante a pausa de impacto)
	var foco := Vector2(0, -140)
	var zoom := _zoom_sala
	var ho := get_tree().get_first_node_in_group("hotaru")
	if fin != null and is_instance_valid(fin.e):
		foco = Vector2((fin.e.global_position.x - global_position.x) / 2.0, -150)
		zoom = 1.75
	elif fantasma > 0.0 and ho != null:
		# câmera de cinema no especial: entre os dois, um pouco aberta (cineTarget no HTML)
		foco = Vector2((ho.global_position.x - global_position.x) / 2.0 + lado * 160.0, -260)
		zoom = maxf(0.8, _zoom_sala - 0.08)
	elif pede_zoom > 0.0:
		foco = pede_foco
		zoom = pede_zoom
		_pediram = true
	var k := 1.0 - exp(-_dt * 5.0)
	_foco = _foco.lerp(foco, k)
	if _pediram:
		# os limites de cima e de baixo descontam o deslocamento (ver _limitar_camera): com o foco pedido ele muda
		camera.limit_top = _sala_y.x - roundi(_foco.y)
		camera.limit_bottom = _sala_y.y - roundi(_foco.y)
	camera.zoom = camera.zoom.lerp(Vector2.ONE * zoom, k)
	camera.offset = _foco + Impacto.deslocamento()


func _rastro(nome: String) -> void:
	var s := Sprite2D.new()
	s.texture = TEX_RASTRO[nome]
	s.centered = false
	s.offset = Vector2(-RASTRO_ANCORA[nome], -s.texture.get_height())
	s.scale = Vector2(ESCALA_RASTRO * lado, ESCALA_RASTRO)
	s.global_position = global_position
	s.material = CanvasItemMaterial.new()
	(s.material as CanvasItemMaterial).blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	s.set_meta("a", 0.55)
	s.modulate.a = 0.55 * 0.6
	rastros.add_child(s)


func _atualizar_rastros(dt: float) -> void:
	for s in rastros.get_children():
		var a: float = s.get_meta("a") - dt * 2.4
		if a <= 0.0:
			s.queue_free()
		else:
			s.set_meta("a", a)
			s.modulate.a = a * 0.6
