extends SceneTree
## Recorta folhas do Gemini (fundo magenta) em atlas para o Godot, no mesmo padrão
## de tools/sprites/cut.py + strips.py: tira o magenta com borda suave (despill),
## separa os quadros, iguala a escala do Mukuro e alinha os pés embaixo.
##
## Uso (sem Python, só o Godot):
##   Godot_console.exe --headless --script tools/sprites/recortar_godot.gd -- <pasta_das_folhas> <pasta_saida> [nome_do_atlas ...]
## Com nomes no fim, recorta só essas folhas.
## Saída: at_<nome>.webp, recortes.json (quadros: x, largura, altura, âncora) e previa.png.

const ALVO := 385.0     # altura do Mukuro em pé/guarda nos atlas atuais (NMid0, NMc5)
const REDUZ := 4        # resolução da máscara usada só para achar os quadros
# "corpo": altura do chapéu (primeira linha com 60 px de largura) até os pés, sem a arma.
# No NMid0 (Mukuro parado no jogo) essa medida dá 369.
const ALVO_CORPO := 369.0
const CORPO_LARG := 60
# armas no ar: mesma escala do golpe1 da arma (preenchida depois do 1º recorte)
const ESC_AR_KANABO := 1.017
const ESC_AR_YARI := 1.028
const ESC_AR_KUSARIGAMA := 0.896
const ESC_AR_NODACHI := 0.995
const ESC_AR_NAGINATA := 1.048
const ESC_AR_TESSEN := 0.767
const ESC_AR_TANTO := 0.872
const ESC_AR_YUMI := 0.907
const ESC_AR_KEKKAI := 0.898
# mini chefes de 24/12: escala que o andar de cada um recebeu (ataque e morte usam a mesma)
const ESC_BRU := 0.929
const ESC_VET := 0.715
const ESC_FAN := 0.806

# arquivo, nome do atlas, quadros por linha, quadro de referência da escala
# opções no fim: "figuras" = cada figura ligada fica inteira no seu quadro (espada que invade o vizinho);
# um número = altura alvo do quadro de referência, quando não é o Mukuro (padrão ALVO)
const FOLHAS := [
	["mk_kaeshi.jpeg", "NMkae", [6], 0],        # Kaeshi-waza
	["mk_kabuto.jpeg", "NMkab", [8], 7, "figuras"],  # Kabuto-wari
	["mk_senko.jpeg", "NMsen", [3, 3], 5],     # Senkō
	["mk_sombra.jpeg", "NMsom", [3, 3], 5],     # Corte-sombra
	["mk_contra.jpeg", "NMcon", [3, 3], 0],     # Contra-golpe
	["mk_onda.jpeg", "NMond", [3, 3], 5],     # Onda
	["mk_racha.jpeg", "NMrac", [3, 3], 5],     # Racha-terra
	["mk_corte_ar.jpeg", "NMcar", [3, 3], 5],     # Corte no ar
	["mk_kaiten.jpeg", "NMkai", [4, 4], 7],     # Kaiten-giri
	["mk_tsubame.jpeg", "NMtsu", [6], 5, "limpo"],        # Tsubame-gaeshi
	["mk_sobe.jpeg", "NMsob", [4, 4], 1, 419.0],  # alvo conta a espada acima do chapéu;       # corte que sobe (↑ + corte)
	["boneco_treino.jpeg", "boneco", [7], 0, 290.0],  # boneco de treino: bate no ombro do Mukuro
	["mk_parede.jpeg", "NMpar", [6], 5, 349.0],  # parede sem a coluna de pedra; escala pelo último quadro (o único sem parede na folha antiga)
	# barril do carregador (22/12): chão e meio fixos, para o nó da corda não levantar o barril
	["obj_barril.jpeg", "barril", [9], 0, "limpo", {"escala": 1.0, "chao": 392, "meios": [83, 248, 413, 579, 745, 911, 1078, 1244, 1409]}],
	# mobs novos (9 quadros por folha); alvo = altura do quadro 0 em pixels do atlas (o capanga tem ~333)
	["mob_rikishi_andar.webp", "NKw", [9], 0, 330.0],
	["mob_rikishi_ataque.jpeg", "NKa", [9], 0, 330.0],
	["mob_rikishi_morte.jpeg", "NKd", [9], 0, 330.0],
	# mobs por chefe (andar); alvo = altura de um quadro em pé, igual ao rikishi
	["mob_carregador_andar.jpeg", "Mcarw", [9], 0, "nucleos", 400.0],
	["mob_genin_andar.jpeg", "Mgenw", [9], 0, "nucleos", 330.0],
	["mob_kunoichi_andar.jpeg", "Mkunw", [9], 0, "limpo", 330.0, {"farelo": 8, "trocas": [[694, 726, 2], [1326, 718, 4], [1990, 722, 6]]}],
	["mob_rato_andar.jpeg", "Mratw", [9], 5, "nucleos", 300.0],
	["mob_gancho_andar.jpeg", "Mganw", [9], 0, "nucleos", 380.0],
	["mob_discipulo_andar.jpeg", "Mdisw", [9], 0, "nucleos", 330.0],
	["mob_naginata_andar.jpeg", "Mnagw", [9], 0, "nucleos", {"escala": 0.65}],   # mesma escala do ataque e da morte (1,3 na folha de meia resolução); com 330 de altura total a lâmina erguida encolhia o corpo
	["mob_monge_andar.jpeg", "Mmonw", [9], 0, "nucleos", 330.0],
	["mob_sombra_andar.jpeg", "Msomw", [9], 4, "nucleos", 340.0],
	# ataque e morte: mesma escala do andar (folhas de 1493x640 = dobro)
	["mob_carregador_morte.jpeg", "Mcard", [9], 0, "nucleos", {"escala": 1.5}],   # 22/12: ajustada para a altura do andar (o Jorge viu os mobs encolhendo ao morrer)
	["mob_genin_morte.jpeg", "Mgend", [9], 0, "nucleos", {"escala": 0.66}],
	["mob_kunoichi_morte.jpeg", "Mkund", [9], 0, "limpo", 330.0, {"farelo": 8, "trocas": [[910, 794, 2], [1214, 818, 3]]}],   # 22/12: ajustada para a altura do andar (o Jorge viu os mobs encolhendo ao morrer)
	["mob_rato_morte.jpeg", "Mratd", [9], 0, "nucleos", {"escala": 0.833}],
	["mob_gancho_ataque_sep.png", "Mgana", [9], 0, "contorno", {"escala": 1.226}],   # separado à mão (separar_naginata.gd, "gancho"): o gancho caía no quadro vizinho
	["mob_discipulo_ataque_sep.png", "Mdisa", [9], 0, "contorno", {"escala": 1.29}],   # 22/12: ajustada para a altura do andar (o Jorge viu os mobs encolhendo ao morrer)
	["mob_discipulo_morte.jpeg", "Mdisd", [9], 0, "limpo", {"escala": 1.31, "trocas": [[822, 470, 4]]}],   # 22/12: ajustada para a altura do andar (o Jorge viu os mobs encolhendo ao morrer)
	["mob_naginata_ataque_sep.png", "Mnaga", [9], 0, "contorno", {"escala": 1.3}],
	["mob_naginata_morte.jpeg", "Mnagd", [8], 0, "nucleos", {"escala": 1.3}],
	["mob_monge_ataque.jpeg", "Mmona", [9], 0, "nucleos", {"escala": 1.26}],
	["mob_monge_morte.jpeg", "Mmond", [9], 0, "nucleos", {"escala": 1.335}],   # 22/12: ajustada para a altura do andar (o Jorge viu os mobs encolhendo ao morrer)
	["mob_sombra_ataque.jpeg", "Msoma", [9], 0, "nucleos", {"escala": 1.35}],
	# folhas que faltavam (22/12), resolução cheia: mesma escala do andar de cada um
	["mob_carregador_ataque.jpeg", "Mcara", [9], 0, "nucleos", {"escala": 0.565}],
	["mob_genin_ataque.jpeg", "Mgena", [9], 0, "nucleos", {"escala": 0.66}],
	["mob_kunoichi_ataque.jpeg", "Mkuna", [9], 0, "limpo", {"escala": 0.66, "farelo": 8, "trocas": [[358, 694, 1], [1702, 566, 4]]}],
	["mob_rato_ataque.jpeg", "Mrata", [9], 0, "nucleos", {"escala": 0.833}],
	["mob_gancho_morte.jpeg", "Mgand", [9], 0, "nucleos", {"escala": 0.73}],   # 22/12: ajustada para a altura do andar (o Jorge viu os mobs encolhendo ao morrer)
	["mob_sombra_morte.jpeg", "Msomd", [9], 0, "nucleos", {"escala": 0.73}],   # 22/12: ajustada para a altura do andar (o Jorge viu os mobs encolhendo ao morrer)
	# chefes, folhas novas de 9 quadros; alvo = altura do quadro 0 de andar no atlas antigo
	["chefe_oiwa_andar.png", "NOw", [9], 0, "limpo", 493.0],
	["chefe_oiwa_ataque.png", "NOa", [9], 0, "limpo", {"escala": 0.948}],
	["chefe_oiwa_morte.png", "NOd", [9], 0, "limpo", {"escala": 0.948}],
	["chefe_oiwa_cabecada.png", "NOc", [9], 0, "limpo", {"escala": 0.948}],
	["chefe_oiwa_pisao.png", "NOp", [9], 0, "limpo", {"escala": 0.948}],
	["chefe_kagero_andar.png", "NNw", [9], 0, "limpo", 388.0, {"trocas": [[710, 558, 2], [714, 562, 2], [1026, 578, 3], [1030, 582, 3], [1978, 574, 6], [1982, 578, 6], [1990, 590, 6]]}],
	["chefe_kagero_ataque.png", "NNa", [9], 0, "limpo", {"escala": 0.98}],
	["chefe_kagero_morte.png", "NNd", [9], 0, "limpo", {"escala": 0.98, "cortes": [379, 664, 968, 1282, 1652, 2040, 2397, 2699]}],
	["chefe_kagero_fumaca.png", "NNf", [9], 0, "limpo", {"escala": 0.98}],
	["chefe_mukade_andar.png", "NAw", [9], 0, "limpo", 399.0],
	["chefe_mukade_ataque.png", "NAa", [9], 0, "limpo", {"escala": 0.959}],
	["chefe_mukade_morte.png", "NAd", [9], 0, "limpo", {"escala": 0.959}],
	["chefe_mukade_agarrao.png", "NAg", [9], 0, "limpo", {"escala": 0.959}],
	["chefe_ryuga_andar.png", "NRw", [9], 0, "limpo", 415.0],
	["chefe_ryuga_ataque_sep.png", "NRa", [9], 0, "contorno", {"escala": 0.817}],
	["chefe_ryuga_morte.png", "NRd", [9], 0, "limpo", {"escala": 0.817}],
	["chefe_ryuga_onda.png", "NRo", [9], 0, "limpo", {"escala": 0.817}],
	["chefe_ryuga_sobe.png", "NRs", [9], 0, "limpo", {"escala": 0.817}],
	["chefe_yomikage_andar.png", "NYw", [9], 0, "limpo", 441.0],
	["chefe_yomikage_ataque.png", "NYa", [9], 0, "limpo", {"escala": 0.766, "trocas": [[1670, 514, 4], [1674, 510, 4], [1674, 522, 4], [1682, 518, 4], [1982, 526, 5], [2002, 510, 5]]}],
	["chefe_yomikage_morte.png", "NYd", [9], 0, "limpo", {"escala": 0.766, "cortes": [338, 655, 987, 1335, 1674, 2003, 2323, 2668], "chao": 940, "meios": [162, 493, 829, 1165, 1496, 1833, 2157, 2488, 2819]}],
	["chefe_yomikage_orbes_v2.png", "NYo", [9], 0, "limpo", {"escala": 0.766, "roxo": [[577, 605, 27], [910, 580, 34], [1161, 370, 34], [1656, 494, 34]], "trocas": [[1656, 494, 4]]}],   # versão com a bola visível; roxo = círculos da bola [x, y, raio], que o recorte normal apagaria
	["chefe_yomikage_raios.png", "NYr", [9], 0, "limpo", {"escala": 0.766}],
	# mini chefes (23/12), folhas de 5632x704 em docs/gemini/mini_chefes (pasta de entrada), achatadas em magenta.
	# Camponês da kusarigama: ataque e morte foram gerados com a figura a 75% do andar (escala do andar / 0,75)
	# e mais escuros (as _claro são as mesmas com ganho R 1,18 G 1,24 B 1,27 no ffmpeg).
	["mini_vila/andar_mg.png", "Mkusw", [9], 0, "limpo", 400.0],
	["mini_vila/ataque_mg_claro.png", "Mkusa", [9], 0, "limpo", {"escala": 0.823}],
	["mini_vila/morte_mg_claro.png", "Mkusd", [9], 0, "limpo", {"escala": 0.823}],
	# Sōhei da naginata: as três folhas na mesma escala
	["mini_ponte/andar_mg.png", "Msohw", [9], 0, "limpo", 415.0],
	["mini_ponte/ataque_mg.png", "Msoha", [9], 0, "limpo", {"escala": 0.823}],
	["mini_ponte/morte_mg.png", "Msohd", [9], 0, "limpo", {"escala": 0.823}],
	# mini chefes de Osaka, Iwakuni e Miyajima (24/12): folhas do app Gemini com fundo azul ou verde liso.
	# Os *_mg.png são as mesmas folhas com o fundo trocado por magenta no ffmpeg (geq: k = quanto o azul/verde
	# passa dos outros canais; tira k do canal do fundo e soma k de magenta), para entrar no recorte de sempre.
	["mini_osaka/andar_mg.png", "Mbruw", [9], 0, "limpo", 520.0],
	["mini_osaka/ataque_mg.png", "Mbrua", [9], 0, "limpo", {"escala": ESC_BRU}],
	["mini_osaka/morte_mg.png", "Mbrud", [9], 0, "limpo", {"escala": ESC_BRU}],
	# Iwakuni: o ataque veio a 0,66 do andar e a morte a 0,75
	["mini_iwakuni/andar_mg.png", "Mvetw", [9], 0, "limpo", 455.0],
	["mini_iwakuni/ataque_mg.png", "Mveta", [9], 0, "limpo", {"escala": ESC_VET * 1.52}],
	["mini_iwakuni/morte_mg.png", "Mvetd", [9], 0, "limpo", {"escala": ESC_VET * 1.3}],
	["mini_miyajima/andar_mg.png", "Mfanw", [9], 0, "limpo", 490.0],
	["mini_miyajima/ataque_mg.png", "Mfana", [9], 0, "limpo", {"escala": ESC_FAN}],
	["mini_miyajima/morte_mg.png", "Mfand", [9], 0, "limpo", {"escala": ESC_FAN}],
	# armas do Mukuro (22/12): golpe1-3 e ar, 9 quadros. "corpo": escala pela altura do chapéu aos pés no quadro 8
	# (volta à guarda), sem contar a arma; alvo = a mesma medida no NMid0. O ar usa a escala do golpe1 da mesma arma.
	["arma_kanabo_golpe1.jpeg", "Wkanabo_a", [9], 8, "nucleos", "corpo", ALVO_CORPO],
	["arma_kanabo_golpe2.jpeg", "Wkanabo_b", [9], 8, "nucleos", "corpo", ALVO_CORPO],
	["arma_kanabo_golpe3.jpeg", "Wkanabo_c", [9], 8, "nucleos", "corpo", ALVO_CORPO],
	["arma_kanabo_ar.jpeg", "Wkanabo_ar", [9], 8, "nucleos", {"escala": ESC_AR_KANABO}],
	["arma_yari_golpe1.jpeg", "Wyari_a", [9], 8, "nucleos", "corpo", ALVO_CORPO],
	["arma_yari_golpe2.jpeg", "Wyari_b", [9], 8, "nucleos", "corpo", ALVO_CORPO],
	["arma_yari_golpe3.jpeg", "Wyari_c", [9], 8, "nucleos", "corpo", ALVO_CORPO],
	["arma_yari_ar.jpeg", "Wyari_ar", [9], 8, "nucleos", {"escala": ESC_AR_YARI}],
	["arma_kusarigama_golpe1.jpeg", "Wkusarigama_a", [9], 8, "corpo", ALVO_CORPO],
	["arma_kusarigama_golpe2.jpeg", "Wkusarigama_b", [9], 8, "corpo", ALVO_CORPO],
	["arma_kusarigama_golpe3.jpeg", "Wkusarigama_c", [9], 8, "corpo", ALVO_CORPO],
	["arma_kusarigama_ar.jpeg", "Wkusarigama_ar", [9], 8, "nucleos", {"escala": ESC_AR_KUSARIGAMA}],
	["arma_nodachi_golpe1.jpeg", "Wnodachi_a", [9], 8, "nucleos", "corpo", ALVO_CORPO],
	["arma_nodachi_golpe2.jpeg", "Wnodachi_b", [9], 8, "nucleos", "corpo", ALVO_CORPO],
	["arma_nodachi_golpe3.jpeg", "Wnodachi_c", [9], 8, "nucleos", "corpo", ALVO_CORPO],
	["arma_nodachi_ar.jpeg", "Wnodachi_ar", [9], 8, "nucleos", {"escala": ESC_AR_NODACHI}],
	["arma_naginata_golpe1.jpeg", "Wnaginata_a", [9], 8, "nucleos", "corpo", ALVO_CORPO],
	["arma_naginata_golpe2.jpeg", "Wnaginata_b", [9], 8, "nucleos", "corpo", ALVO_CORPO],
	["arma_naginata_golpe3.jpeg", "Wnaginata_c", [9], 8, "nucleos", "corpo", ALVO_CORPO],
	["arma_naginata_ar.jpeg", "Wnaginata_ar", [9], 8, "nucleos", {"escala": ESC_AR_NAGINATA}],
	["arma_tessen_golpe1.jpeg", "Wtessen_a", [9], 8, "nucleos", "corpo", ALVO_CORPO],
	["arma_tessen_golpe2.jpeg", "Wtessen_b", [9], 8, "nucleos", "corpo", ALVO_CORPO],
	["arma_tessen_golpe3.jpeg", "Wtessen_c", [9], 8, "nucleos", "corpo", ALVO_CORPO],
	["arma_tessen_ar.jpeg", "Wtessen_ar", [9], 8, "nucleos", {"escala": ESC_AR_TESSEN}],
	["arma_tanto_golpe1.jpeg", "Wtanto_a", [9], 8, "figuras", "corpo", ALVO_CORPO],
	["arma_tanto_golpe2.jpeg", "Wtanto_b", [9], 8, "figuras", "corpo", ALVO_CORPO],
	["arma_tanto_golpe3.jpeg", "Wtanto_c", [9], 8, "figuras", "corpo", ALVO_CORPO],
	["arma_tanto_ar.jpeg", "Wtanto_ar", [9], 8, "nucleos", {"escala": ESC_AR_TANTO}],
	["arma_yumi_golpe1.jpeg", "Wyumi_a", [9], 8, "nucleos", "corpo", ALVO_CORPO],
	["arma_yumi_golpe2.jpeg", "Wyumi_b", [9], 8, "nucleos", "corpo", ALVO_CORPO],
	["arma_yumi_golpe3.jpeg", "Wyumi_c", [9], 8, "nucleos", "corpo", ALVO_CORPO],
	["arma_yumi_ar.jpeg", "Wyumi_ar", [9], 8, "nucleos", {"escala": ESC_AR_YUMI}],
	["arma_kekkai_golpe1.jpeg", "Wkekkai_a", [9], 8, "nucleos", "corpo", ALVO_CORPO],
	["arma_kekkai_golpe2.jpeg", "Wkekkai_b", [9], 8, "nucleos", "corpo", ALVO_CORPO],
	["arma_kekkai_golpe3.jpeg", "Wkekkai_c", [9], 8, "nucleos", "corpo", ALVO_CORPO],
	["arma_kekkai_ar.jpeg", "Wkekkai_ar", [9], 8, "nucleos", {"escala": ESC_AR_KEKKAI}],
]

var meta := {}
var _contorno := false
# "limpo" (chefes, 22/12): cada pixel da folha tem um dono só, o corpo mais perto; nada do vizinho sobra no quadro.
var _limpo := false
var _lista := 6     # menor pedaço solto (em pontos da máscara) que aparece na listagem
var _farelo := 60   # pedaço menor que isso (px do atlas) é sujeira
var _trocas := []   # [x, y, quadro]: o pedaço solto que passa por esse ponto da folha vai para esse quadro
var _chao := 0      # y do chão na folha: quadros que flutuam ficam na altura desenhada (0 = pés embaixo)
var _meios := []    # x do meio do corpo de cada quadro na folha, no lugar do meio dos pés
var _roxo := []
var _cortes := []   # limites em x entre os quadros, para folhas de fumaça e cacos, que não têm um corpo só
var _corpo := false


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var ent: String = args[0]
	var sai: String = args[1]
	DirAccess.make_dir_recursive_absolute(sai)
	var previas: Array[Image] = []
	var so := args.slice(2)
	for f in FOLHAS:
		if not so.is_empty() and not so.has(f[1]):
			continue
		var opc: Array = f.slice(4)
		var alvo := ALVO
		var fixa := 0.0
		_trocas = []
		_cortes = []
		_chao = 0
		_farelo = 60
		_meios = []
		_roxo = []
		_limpo = opc.has("limpo")
		for o in opc:
			if o is float:
				alvo = o
			elif o is Dictionary:
				fixa = o.get("escala", fixa)
				_trocas = o.get("trocas", [])
				_cortes = o.get("cortes", [])
				_chao = o.get("chao", 0)
				_farelo = o.get("farelo", 60)
				_meios = o.get("meios", [])
				_roxo = o.get("roxo", [])
		_corpo = opc.has("corpo")
		_contorno = opc.has("contorno")
		previas.append(_folha(ent.path_join(f[0]), f[1], f[2], f[3], sai, 2 if opc.has("nucleos") or _limpo else (1 if opc.has("figuras") else 0), alvo, fixa))
	_previa(previas, sai.path_join("previa.png"))
	# junta com o que já havia na pasta de saída (recorte parcial não apaga os outros)
	var tabela := sai.path_join("recortes.json")
	var tudo := {}
	if FileAccess.file_exists(tabela):
		var velho = JSON.parse_string(FileAccess.get_file_as_string(tabela))
		if velho is Dictionary:
			tudo = velho
	tudo.merge(meta, true)
	var arq := FileAccess.open(tabela, FileAccess.WRITE)
	arq.store_string(JSON.stringify(tudo, "\t"))
	quit()


# --- magenta ---
static func _mg(c: Color) -> float:
	return (minf(c.r, c.b) - c.g) * 255.0


func _mascara(im: Image) -> Array:
	# máscara pequena (true = personagem) para achar os quadros
	var p := im.duplicate() as Image
	p.resize(im.get_width() / REDUZ, im.get_height() / REDUZ, Image.INTERPOLATE_BILINEAR)
	var w := p.get_width()
	var h := p.get_height()
	var m := []
	m.resize(w * h)
	for y in h:
		for x in w:
			m[y * w + x] = _mg(p.get_pixel(x, y)) < 60.0
			for c in _roxo:
				if Vector2(x * REDUZ - c[0], y * REDUZ - c[1]).length() < c[2]:
					m[y * w + x] = true
	return [m, w, h]


static func _trechos(proj: Array, n: int, minimo: int) -> Array:
	# faixas com conteúdo; junta as mais próximas ou divide a mais larga até ter n
	var seg := []
	var s := -1
	for i in proj.size():
		var on: bool = proj[i] > minimo
		if on and s < 0:
			s = i
		if not on and s >= 0:
			seg.append([s, i - 1])
			s = -1
	if s >= 0:
		seg.append([s, proj.size() - 1])
	seg = seg.filter(func(q): return q[1] - q[0] > 3)
	while seg.size() > n:
		var j := 0
		var menor := INF
		for i in seg.size() - 1:
			var g: float = seg[i + 1][0] - seg[i][1]
			if g < menor:
				menor = g
				j = i
		seg[j] = [seg[j][0], seg[j + 1][1]]
		seg.remove_at(j + 1)
	while seg.size() < n:
		var j := 0
		for i in seg.size():
			if seg[i][1] - seg[i][0] > seg[j][1] - seg[j][0]:
				j = i
		var a: int = seg[j][0]
		var b: int = seg[j][1]
		var lo := a + int((b - a) * 0.3)
		var hi := a + int((b - a) * 0.7)
		var c := lo
		for k in range(lo, hi):
			if proj[k] < proj[c]:
				c = k
		seg[j] = [a, c]
		seg.insert(j + 1, [c + 1, b])
	return seg


func _caixas(mk: Array, linhas: Array) -> Array:
	var m: Array = mk[0]
	var w: int = mk[1]
	var h: int = mk[2]
	var py := []
	py.resize(h)
	py.fill(0)
	for y in h:
		for x in w:
			if m[y * w + x]:
				py[y] += 1
	var faixas := _trechos(py, linhas.size(), 1)
	var caixas := []
	for li in linhas.size():
		var y0: int = faixas[li][0]
		var y1: int = faixas[li][1]
		var px := []
		px.resize(w)
		px.fill(0)
		for y in range(y0, y1 + 1):
			for x in w:
				if m[y * w + x]:
					px[x] += 1
		for c in _trechos(px, linhas[li], 0):
			# caixa justa dentro da célula
			var bx0 := w
			var bx1 := 0
			var by0 := h
			var by1 := 0
			for y in range(y0, y1 + 1):
				for x in range(c[0], c[1] + 1):
					if m[y * w + x]:
						bx0 = mini(bx0, x)
						bx1 = maxi(bx1, x)
						by0 = mini(by0, y)
						by1 = maxi(by1, y)
			caixas.append(Rect2i((bx0 - 1) * REDUZ, (by0 - 1) * REDUZ, (bx1 - bx0 + 3) * REDUZ, (by1 - by0 + 3) * REDUZ))
	return caixas


func _caixas_figuras(mk: Array, linhas: Array) -> Array:
	# quadros por colunas, mas cada figura ligada vai inteira para o quadro onde
	# está o centro dela (a espada que invade a coluna vizinha volta para o dono)
	var celulas := _caixas(mk, linhas)
	var m: Array = mk[0]
	var w: int = mk[1]
	var h: int = mk[2]
	var rot := []
	rot.resize(w * h)
	rot.fill(0)
	var figs := []  # [pixels, soma x, soma y]
	for i in w * h:
		if not m[i] or rot[i] != 0:
			continue
		var id := figs.size() + 1
		var pilha := [i]
		rot[i] = id
		var px := []
		var sx := 0.0
		var sy := 0.0
		var bb := [w, h, 0, 0]
		while not pilha.is_empty():
			var k: int = pilha.pop_back()
			px.append(k)
			sx += k % w
			sy += k / w
			bb = [mini(bb[0], k % w), mini(bb[1], k / w), maxi(bb[2], k % w), maxi(bb[3], k / w)]
			for v in [k - 1, k + 1, k - w, k + w]:
				if v >= 0 and v < w * h and m[v] and rot[v] == 0 and absi(v % w - k % w) <= 1:
					rot[v] = id
					pilha.append(v)
		figs.append([px, sx / px.size(), sy / px.size(), bb])
	var caixas := []
	var lim := []
	for c in celulas:
		lim.append([w, h, 0, 0])
	# Cada peça ligada da máscara:
	# - fica quase toda (70%+) numa coluna: vai inteira para ela (a arma que invade o vizinho volta);
	# - liga dois bonecos (brilho, corrente encostada): é cortada na divisa das colunas;
	# - é pequena (ponta de arma ou pé soltos): vai para a peça grande mais perto.
	var faixas := []
	for c in celulas:
		faixas.append([(c as Rect2i).position.x / REDUZ, (c as Rect2i).end.x / REDUZ])
	var coluna := func(x: int) -> int:
		var melhor := 0
		var d := INF
		for j in faixas.size():
			if x >= faixas[j][0] and x < faixas[j][1]:
				return j
			var dd := minf(absf(x - faixas[j][0]), absf(x - faixas[j][1]))
			if dd < d:
				d = dd
				melhor = j
		return melhor
	var maior := 0
	for f in figs:
		maior = maxi(maior, f[0].size())
	var donos := []   # -1 pequena, -2 cortada, >= 0 inteira
	donos.resize(figs.size())
	for i in figs.size():
		var f: Array = figs[i]
		if f[0].size() < maior * 0.12:
			donos[i] = -1
			continue
		var conta := {}
		for k in f[0]:
			var j: int = coluna.call(k % w)
			conta[j] = conta.get(j, 0) + 1
		var melhor := 0
		var n := 0
		for j in conta:
			if conta[j] > n:
				n = conta[j]
				melhor = j
		donos[i] = melhor if n >= f[0].size() * 0.7 else -2
	for i in figs.size():
		if donos[i] != -1:
			continue
		var b: Array = figs[i][3]
		var d := INF
		var achou := -1
		for j in figs.size():
			if donos[j] < 0:
				continue
			var c: Array = figs[j][3]
			var gx := maxi(0, maxi(c[0] - b[2], b[0] - c[2]))
			var gy := maxi(0, maxi(c[1] - b[3], b[1] - c[3]))
			var dd := float(gx * gx + gy * gy)
			if dd < d:
				d = dd
				achou = donos[j]
		donos[i] = achou if achou >= 0 else -2
	for i in figs.size():
		var f: Array = figs[i]
		for k in f[0]:
			var dono: int = donos[i] if donos[i] >= 0 else coluna.call(k % w)
			rot[k] = dono + 1
			lim[dono][0] = mini(lim[dono][0], k % w)
			lim[dono][1] = mini(lim[dono][1], k / w)
			lim[dono][2] = maxi(lim[dono][2], k % w)
			lim[dono][3] = maxi(lim[dono][3], k / w)
	for j in lim.size():
		var c: Array = lim[j]
		if c[2] < c[0]:
			push_warning("quadro %d ficou vazio: usando a coluna" % j)
			caixas.append(celulas[j])
			continue
		caixas.append(Rect2i((c[0] - 1) * REDUZ, (c[1] - 1) * REDUZ, (c[2] - c[0] + 3) * REDUZ, (c[3] - c[1] + 3) * REDUZ))
	return [caixas, rot]


## Uma fileira com n bonecos. Raspa a máscara (erosão) até sobrarem n corpos grossos:
## armas, correntes e brilhos finos que ligam um boneco ao outro somem na raspagem.
## Depois cada pixel da máscara vai para o corpo mais perto andando por dentro do desenho
## (a arma fica com quem a segura); pedaços soltos vão para o corpo mais perto em linha reta.
func _caixas_nucleos(mk: Array, n: int) -> Array:
	var m: Array = mk[0]
	var w: int = mk[1]
	var h: int = mk[2]
	if not _cortes.is_empty():
		return _caixas_cortes(m, w, h, n)
	var nuc := []
	for raio in range(1, 9):
		var er := _erodir(m, w, h, raio)
		var comps := _componentes(er, w, h)
		comps.sort_custom(func(a, b): return a.size() > b.size())
		var grandes := comps.filter(func(c): return c.size() >= comps[0].size() * 0.08)
		if grandes.size() == n:
			nuc = grandes
			print("  núcleos com raio ", raio)
			break
	if nuc.is_empty():
		push_warning("não achei %d corpos: voltando para colunas" % n)
		return _caixas_figuras(mk, [n])
	# ordem da esquerda para a direita
	var cx := []
	for c in nuc:
		var sx := 0.0
		for k in c:
			sx += k % w
		cx.append(sx / c.size())
	var ordem := range(n)
	ordem.sort_custom(func(a, b): return cx[a] < cx[b])
	var rot := []
	rot.resize(w * h)
	rot.fill(0)
	var fila := []
	for oi in n:
		for k in nuc[ordem[oi]]:
			rot[k] = oi + 1
			fila.append(k)
	# 1) por dentro do desenho, as partes grossas primeiro (inundação por espessura):
	# o ponto fino onde a lâmina de um encosta no pé do outro é o último a ser decidido
	var esp := _espessura(m, w, h)
	var maxe := 0
	for e in esp:
		maxe = maxi(maxe, e)
	var baldes := []
	for b in maxe + 1:
		baldes.append([])
	for k in fila:
		baldes[esp[k]].append(k)
	var nivel := maxe
	while nivel >= 0:
		if baldes[nivel].is_empty():
			nivel -= 1
			continue
		var k: int = baldes[nivel].pop_back()
		for v in [k - 1, k + 1, k - w, k + w]:
			if v >= 0 and v < w * h and absi(v % w - k % w) <= 1 and m[v] and rot[v] == 0:
				rot[v] = rot[k]
				baldes[mini(nivel, esp[v])].append(v)
	var i := 0
	# 2) pedaços soltos: pelo fundo, a partir de tudo que já tem dono
	var fundo := rot.duplicate()
	var f2 := []
	for k in w * h:
		if fundo[k] != 0:
			f2.append(k)
	i = 0
	while i < f2.size():
		var k: int = f2[i]
		i += 1
		for v in [k - 1, k + 1, k - w, k + w]:
			if v >= 0 and v < w * h and absi(v % w - k % w) <= 1 and fundo[v] == 0:
				fundo[v] = fundo[k]
				f2.append(v)
	# cada pedaço solto vai inteiro para quem chegou primeiro na maior parte dele
	for c in _componentes(m, w, h):
		if rot[c[0]] != 0:
			continue
		var voto := {}
		for k in c:
			voto[fundo[k]] = voto.get(fundo[k], 0) + 1
		var dono := 1
		var mx := -1
		for d in voto:
			if voto[d] > mx:
				mx = voto[d]
				dono = d
		for t in _trocas:
			if c.has(int(t[1] / REDUZ) * w + int(t[0] / REDUZ)):
				dono = t[2] + 1
		if _limpo and c.size() >= _lista:
			var b := [w, h, 0, 0]
			for k in c:
				b = [mini(b[0], k % w), mini(b[1], k / w), maxi(b[2], k % w), maxi(b[3], k / w)]
			print("  solto: x ", b[0] * REDUZ, "-", b[2] * REDUZ, " y ", b[1] * REDUZ, "-", b[3] * REDUZ, " n ", c.size(), " ponto ", [c[0] % w * REDUZ + 2, c[0] / w * REDUZ + 2], " -> quadro ", dono - 1)
		for k in c:
			rot[k] = dono
	if _limpo:
		return _dono_unico(rot, w, h, n)
	var lim := []
	for j in n:
		lim.append([w, h, -1, -1])
	for k in w * h:
		if rot[k] == 0:
			continue
		var c: Array = lim[rot[k] - 1]
		c[0] = mini(c[0], k % w)
		c[1] = mini(c[1], k / w)
		c[2] = maxi(c[2], k % w)
		c[3] = maxi(c[3], k / w)
	var caixas := []
	for c in lim:
		caixas.append(Rect2i((c[0] - 1) * REDUZ, (c[1] - 1) * REDUZ, (c[2] - c[0] + 3) * REDUZ, (c[3] - c[1] + 3) * REDUZ))
	return [caixas, rot]


## espalha os donos pelo fundo: cada pixel da folha fica com o desenho mais perto. As caixas ganham folga
## (o que sobra é aparado depois), para a borda clara dos dedos e a ponta fina da lâmina não ficarem de fora.
func _dono_unico(rot: Array, w: int, h: int, n: int) -> Array:
	var lim := []
	for j in n:
		lim.append([w, h, -1, -1])
	var fila := []
	for k in w * h:
		if rot[k] == 0:
			continue
		fila.append(k)
		var c: Array = lim[rot[k] - 1]
		c[0] = mini(c[0], k % w)
		c[1] = mini(c[1], k / w)
		c[2] = maxi(c[2], k % w)
		c[3] = maxi(c[3], k / w)
	var i := 0
	while i < fila.size():
		var k: int = fila[i]
		i += 1
		for v in [k - 1, k + 1, k - w, k + w]:
			if v >= 0 and v < w * h and absi(v % w - k % w) <= 1 and rot[v] == 0:
				rot[v] = rot[k]
				fila.append(v)
	var caixas := []
	for c in lim:
		caixas.append(Rect2i((c[0] - 1) * REDUZ, (c[1] - 1) * REDUZ, (c[2] - c[0] + 3) * REDUZ, (c[3] - c[1] + 3) * REDUZ))
	return [caixas, rot]


## folhas de fumaça e cacos: cada pedaço ligado vai inteiro para a faixa onde está o meio dele
func _caixas_cortes(m: Array, w: int, h: int, n: int) -> Array:
	var rot := []
	rot.resize(w * h)
	rot.fill(0)
	for c in _componentes(m, w, h):
		var sx := 0.0
		for k in c:
			sx += k % w
		var cx: float = sx / c.size() * REDUZ
		var dono := 0
		while dono < _cortes.size() and cx > _cortes[dono]:
			dono += 1
		for t in _trocas:
			if c.has(int(t[1] / REDUZ) * w + int(t[0] / REDUZ)):
				dono = t[2]
		for k in c:
			rot[k] = dono + 1
	return _dono_unico(rot, w, h, n)


static func _espessura(m: Array, w: int, h: int) -> Array:
	# distância até o fundo (quarteirão), em duas passadas
	var d := []
	d.resize(w * h)
	for k in w * h:
		d[k] = 9999 if m[k] else 0
	for y in h:
		for x in w:
			var k := y * w + x
			if d[k] == 0:
				continue
			var v := 9999
			if x > 0: v = mini(v, d[k - 1] + 1)
			else: v = 1
			if y > 0: v = mini(v, d[k - w] + 1)
			else: v = 1
			d[k] = mini(d[k], v)
	for y in range(h - 1, -1, -1):
		for x in range(w - 1, -1, -1):
			var k := y * w + x
			if d[k] == 0:
				continue
			if x < w - 1: d[k] = mini(d[k], d[k + 1] + 1)
			else: d[k] = 1
			if y < h - 1: d[k] = mini(d[k], d[k + w] + 1)
			else: d[k] = 1
	return d


static func _erodir(m: Array, w: int, h: int, r: int) -> Array:
	# erosão quadrada separável: primeiro em x, depois em y
	var a := []
	a.resize(w * h)
	for y in h:
		var corre := 0
		var linha := []
		linha.resize(w)
		for x in w:
			corre = corre + 1 if m[y * w + x] else 0
			linha[x] = corre
		for x in w:
			a[y * w + x] = x - r >= 0 and x + r < w and linha[x + r] >= 2 * r + 1
	var b := []
	b.resize(w * h)
	b.fill(false)
	for x in w:
		var corre := 0
		var col := []
		col.resize(h)
		for y in h:
			corre = corre + 1 if a[y * w + x] else 0
			col[y] = corre
		for y in range(r, h - r):
			b[y * w + x] = col[y + r] >= 2 * r + 1
	return b


static func _componentes(m: Array, w: int, h: int) -> Array:
	var vis := []
	vis.resize(w * h)
	vis.fill(false)
	var res := []
	for i in w * h:
		if not m[i] or vis[i]:
			continue
		var c := [i]
		vis[i] = true
		var j := 0
		while j < c.size():
			var k: int = c[j]
			j += 1
			for v in [k - 1, k + 1, k - w, k + w]:
				if v >= 0 and v < w * h and absi(v % w - k % w) <= 1 and m[v] and not vis[v]:
					vis[v] = true
					c.append(v)
		res.append(c)
	return res


func _so_a_figura(q: Image, r: Rect2i, escala: float, rot: Array, id: int, w: int, h: int) -> void:
	# apaga do quadro o que pertence a outra figura (espada do vizinho dentro da caixa)
	for y in q.get_height():
		for x in q.get_width():
			var sx := int((r.position.x + x / escala) / REDUZ)
			var sy := int((r.position.y + y / escala) / REDUZ)
			if sx < 0 or sy < 0 or sx >= w or sy >= h:
				continue
			if rot[sy * w + sx] == id:
				continue
			if _limpo:
				q.set_pixel(x, y, Color(0, 0, 0, 0))
				continue
			# só apaga perto de outra figura e longe da própria: a borda suave da própria fica intacta
			var propria := false
			var outra := false
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					var xx := sx + dx
					var yy := sy + dy
					if xx >= 0 and yy >= 0 and xx < w and yy < h:
						var v: int = rot[yy * w + xx]
						propria = propria or v == id
						outra = outra or (v != 0 and v != id)
			if propria:
				continue
			if outra:
				var c := q.get_pixel(x, y)
				c.a = 0.0
				q.set_pixel(x, y, c)


const EFEITOS := preload("recortar_efeitos.gd")


func _chave(im: Image, pos := Vector2.ZERO, escala := 1.0) -> void:
	# tira o magenta: duro some, borda fica com alfa parcial e sem rosa (como cut.py)
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			var bola := false
			for o in _roxo:
				bola = bola or (pos + Vector2(x, y) / escala).distance_to(Vector2(o[0], o[1])) < o[2]
			if bola:
				im.set_pixel(x, y, EFEITOS.tirar_fundo(c))
				continue
			var r := c.r * 255.0
			var g := c.g * 255.0
			var b := c.b * 255.0
			var mg := minf(r, b) - g
			var a := 1.0
			if mg > 90.0 and r > 150.0 and b > 130.0:
				a = 0.0
			elif mg > 35.0:
				a = 1.0 - clampf((mg - 35.0) / 55.0, 0.0, 1.0)
			if mg > 20.0:
				var lim := maxf(g, minf(r, b) - 35.0)
				var mn := minf(r, b)
				r = minf(r, lim + (r - mn))
				b = minf(b, lim + (b - mn))
			im.set_pixel(x, y, Color(r / 255.0, g / 255.0, b / 255.0, a))


## "contorno": no quadro recortado fica só o maior pedaço ligado (o personagem com a arma na mão);
## pontas de arma do quadro vizinho que entram na coluna somem (pedido do Jorge, 22/12)
func _so_o_maior(q: Image) -> void:
	var w := q.get_width()
	var h := q.get_height()
	var rot := PackedInt32Array()
	rot.resize(w * h)
	rot.fill(0)
	var tam := {}
	var id := 0
	for i in w * h:
		if rot[i] != 0 or q.get_pixel(i % w, i / w).a <= 0.16:
			continue
		id += 1
		var pilha := [i]
		rot[i] = id
		var n := 0
		while not pilha.is_empty():
			var p: int = pilha.pop_back()
			n += 1
			var px := p % w
			var py := p / w
			for dy in [-1, 0, 1]:
				for dx in [-1, 0, 1]:
					var nx: int = px + dx
					var ny: int = py + dy
					if nx < 0 or ny < 0 or nx >= w or ny >= h:
						continue
					var k := ny * w + nx
					if rot[k] == 0 and q.get_pixel(nx, ny).a > 0.16:
						rot[k] = id
						pilha.append(k)
		tam[id] = n
	var maior := 0
	for k in tam:
		if maior == 0 or tam[k] > tam[maior]:
			maior = k
	for i in w * h:
		if rot[i] != maior:
			q.set_pixel(i % w, i / w, Color(0, 0, 0, 0))


## some com pontinhos soltos (sujeira do fundo da folha do Gemini), menos os de até 60 px que são caco ou faísca maior
func _tirar_farelo(q: Image) -> void:
	var w := q.get_width()
	var h := q.get_height()
	var m := []
	m.resize(w * h)
	for i in w * h:
		m[i] = q.get_pixel(i % w, i / w).a > 0.04
	for c in _componentes(m, w, h):
		if c.size() < _farelo:
			for k in c:
				q.set_pixel(k % w, k / w, Color(0, 0, 0, 0))


static func _justo(im: Image) -> Image:
	var r := im.get_used_rect()
	return im.get_region(r) if r.size.x > 0 else im


func _folha(caminho: String, nome: String, linhas: Array, ref: int, sai: String, modo := 0, alvo := ALVO, fixa := 0.0) -> Image:
	var figuras := modo > 0
	var im := Image.load_from_file(caminho)
	im.convert(Image.FORMAT_RGBA8)
	var mk := _mascara(im)
	var rot := []
	var caixas: Array
	if figuras:
		var res := _caixas_nucleos(mk, linhas[0]) if modo == 2 else _caixas_figuras(mk, linhas)
		caixas = res[0]
		rot = res[1]
	else:
		caixas = _caixas(mk, linhas)
	var escala := fixa if fixa > 0.0 else alvo / float(caixas[ref].size.y)
	if _corpo and fixa <= 0.0:
		escala = alvo / _altura_corpo(im, caixas[ref], rot, ref + 1, mk[1])
	var quadros: Array[Image] = []
	var meios := []
	for cx in caixas:
		var r: Rect2i = (cx.grow(REDUZ * 4) if _limpo else cx).intersection(Rect2i(0, 0, im.get_width(), im.get_height()))
		var q := im.get_region(r)
		q.resize(maxi(1, roundi(r.size.x * escala)), maxi(1, roundi(r.size.y * escala)), Image.INTERPOLATE_LANCZOS)
		_chave(q, Vector2(r.position), escala)
		if _contorno:
			_so_o_maior(q)
		if figuras:
			_so_a_figura(q, r, escala, rot, quadros.size() + 1, mk[1], mk[2])
		if _limpo:
			_tirar_farelo(q)
		if _chao > 0:
			# completa embaixo até o chão e guarda onde ficou o meio do corpo
			var us := q.get_used_rect()
			var alto := maxi(us.end.y, roundi((_chao - r.position.y) * escala))
			var c := Image.create(us.size.x, alto - us.position.y, false, Image.FORMAT_RGBA8)
			c.blit_rect(q, us, Vector2i.ZERO)
			meios.append((_meios[quadros.size()] - r.position.x) * escala - us.position.x)
			quadros.append(c)
			continue
		q = _justo(q)
		quadros.append(q)
	# altura da caixa = maior quadro; pés embaixo; âncora = meio dos pés
	var caixa_h := 0
	var larg := 0
	for q in quadros:
		caixa_h = maxi(caixa_h, q.get_height())
		larg += q.get_width() + 6 + 2
	var atlas := Image.create(larg, caixa_h, false, Image.FORMAT_RGBA8)
	var x := 0
	for i in quadros.size():
		var q := quadros[i]
		var w := q.get_width() + 6
		atlas.blit_rect(q, Rect2i(Vector2i.ZERO, q.get_size()), Vector2i(x + 3, caixa_h - q.get_height()))
		# meio dos pés: pixels opacos nos 10% de baixo do quadro
		var x0 := -1
		var x1 := -1
		for yy in range(int(q.get_height() * 0.9), q.get_height()):
			for xx in q.get_width():
				if q.get_pixel(xx, yy).a > 0.16:
					if x0 < 0 or xx < x0:
						x0 = xx
					x1 = maxi(x1, xx)
		var ax := (x0 + x1) / 2.0 + 3.0 if x0 >= 0 else w / 2.0
		if not meios.is_empty():
			ax = meios[i] + 3.0
		meta[nome + str(i)] = {"atlas": "at_" + nome, "x": x, "w": w, "h": caixa_h, "ax": snappedf(ax, 0.1)}
		x += w + 2
	atlas.fix_alpha_edges()
	atlas.save_webp(sai.path_join("at_" + nome + ".webp"), false, 0.88)
	print(nome, ": ", quadros.size(), " quadros, escala ", snappedf(escala, 0.001), ", atlas ", atlas.get_size())
	return atlas


## altura do chapéu aos pés: do topo da primeira linha com CORPO_LARG px de desenho até a última linha com desenho
## (só os pixels da figura do quadro, quando há rótulos); a arma fina não conta
func _altura_corpo(im: Image, r: Rect2i, rot: Array, id: int, mw: int) -> float:
	var topo := -1
	var pe := -1
	var rr := r.intersection(Rect2i(0, 0, im.get_width(), im.get_height()))
	for y in range(rr.position.y, rr.end.y):
		var n := 0
		for x in range(rr.position.x, rr.end.x):
			if not rot.is_empty():
				var k := (y / REDUZ) * mw + x / REDUZ
				if k >= rot.size() or rot[k] != id:
					continue
			if _mg(im.get_pixel(x, y)) < 60.0:
				n += 1
		if n >= CORPO_LARG and topo < 0:
			topo = y
		if n > 0:
			pe = y
	print("  corpo: ", pe - topo, " px")
	return float(maxi(1, pe - topo))


func _previa(atlas: Array[Image], destino: String) -> void:
	# todas as folhas recortadas, uma por linha, sobre fundo escuro com a linha do chão
	var w := 0
	var h := 0
	for a in atlas:
		w = maxi(w, a.get_width())
		h += a.get_height() + 20
	var p := Image.create(w, h, false, Image.FORMAT_RGBA8)
	p.fill(Color(0.16, 0.16, 0.2))
	var y := 0
	for a in atlas:
		p.blend_rect(a, Rect2i(Vector2i.ZERO, a.get_size()), Vector2i(0, y))
		p.fill_rect(Rect2i(0, y + a.get_height(), w, 2), Color(0.9, 0.5, 0.2))
		y += a.get_height() + 20
	p.save_png(destino)
