extends Node
## Sons do jogo. Toca trechos do mesmo arquivo do HTML (assets/sons/sfx-samples.mp3),
## com o início e a duração de cada som copiados da tabela SMP de game/index.html.
## Uso: Sons.tocar("jump", 0.35, 50)  -> volume 0,35 e variação de afinação de ±50 cents.

const ARQUIVO := preload("res://assets/sons/sfx-samples.mp3")

# nome: [início em segundos, duração em segundos]  (SMP no HTML)
const SMP := {
	"jump": [1.579, 0.417],
	"land": [2.087, 0.336],
	"impSoft": [3.081, 0.379],
	"swHard": [5.333, 0.175],
	"swMed": [5.657, 0.201],
	"swipeFast": [13.089, 0.199],
	"kCloth3": [14.47, 0.477],
	"kCloth1": [22.725, 0.661],
	"kSlice": [24.4, 0.6],
	"kSlice2": [49.838, 0.569],
	"kLatch": [20.592, 0.261],
	"iSoftM0": [30.667, 0.115],
	"iBell0": [47.138, 1.2],
	"iBell1": [48.488, 1.2],
	"iSoftM1": [30.932, 0.18],
	"iSoftM2": [31.263, 0.132],
	"impMed": [8.849, 0.162],
	"slamBig": [10.411, 1.2],
	"kDraw0": [16.672, 0.477],
	"kDraw1": [50.948, 0.4],
	"kDraw2": [51.497, 0.446],
	"kPot": [15.096, 0.938],
	"iMetH0": [33.178, 0.165],
	"iMetH1": [33.493, 0.356],
	"iMetH2": [33.999, 0.114],
	"fStone0": [45.852, 0.103],
	"fStone1": [46.105, 0.105],
	"fStone2": [46.36, 0.11],
	"fStone3": [46.619, 0.108],
	"fStone4": [46.877, 0.111],
	# armas (22/12): mesmos trechos da tabela SMP do HTML
	"impMetal": [2.513, 0.18],
	"impWood": [2.783, 0.208],
	"swSoft": [6.008, 0.223],
	"zipIn": [6.381, 0.284],
	"zipMed": [6.814, 0.349],
	"impHeavy": [7.313, 0.3],
	"impDeep": [7.763, 0.7],
	"impLight": [8.613, 0.087],
	"drumBig": [9.161, 1.1],
	"metalBig": [11.761, 0.9],
	"woodTouch": [12.811, 0.128],
	"kBeltH": [13.437, 0.477],
	"kCoins": [16.184, 0.338],
	"kFlip": [19.097, 0.43],
	"kCreak": [19.677, 0.338],
	"kBelt": [21.822, 0.753],
	"iSoftH0": [28.552, 0.527],
	"iSoftH1": [29.229, 0.569],
	"iMetM0": [31.545, 0.269],
	"iMetM1": [31.964, 0.141],
	"iMetM3": [32.521, 0.251],
	"iWoodM0": [36.455, 0.33],
	"iWoodM1": [36.934, 0.33],
	"iWoodH0": [37.894, 0.31],
	"iWoodH1": [38.354, 0.31],
	"iPunch2": [26.634, 0.457],
	"kChop": [50.557, 0.24],
	# opções da página de escolhas (29/12)
	"kDraw": [16.672, 0.477],
	"iPunch3": [27.242, 0.474],
	"iPunch1": [25.948, 0.536],
	"iPlate0": [34.264, 0.609],
	"iPlate1": [35.023, 0.616],
	"iPlate2": [35.789, 0.515],
	"clash6": [4.188, 0.341],
	"iWoodM2": [37.414, 0.33],
	"clash1": [3.55, 0.548],
	"clash10": [4.619, 0.474],
	"iMetM4": [32.922, 0.107],
	"iPunch0": [25.149, 0.649],
	"iMetM2": [32.255, 0.116],
	"iPunch4": [27.866, 0.536],
	"iSoftH2": [29.948, 0.569],
	"iGenL0": [38.814, 0.161],
	"fWood0": [39.701, 0.271],
	"fWood1": [40.122, 0.249],
	"fWood2": [40.521, 0.248],
	"fWood3": [40.92, 0.249],
	"fWood4": [41.318, 0.245],
	"kStep0": [18.287, 0.249],
	"kStep2": [17.895, 0.242],
	"kStep5": [21.004, 0.276],
	"kStep6": [21.429, 0.242],
	"fGrass0": [41.713, 0.775],
	"fGrass1": [42.638, 0.671],
	"fGrass2": [43.459, 0.69],
	"fGrass3": [44.298, 0.666],
	"fGrass4": [45.114, 0.587],
	"iGenL1": [39.125, 0.115],
	"iGenL2": [39.39, 0.161],
	"kDoor": [23.536, 0.714],
	"coin1": [0, 0.161],
	"coin2": [0.251, 0.339],
	"coin3": [0.679, 0.398],
	"coin4": [1.167, 0.322],
	"kClick": [17.299, 0.446],
}
const VOZES := 24   # um som pode ter quatro camadas
const CENAS := preload("res://sistema/cenas_de_som.gd").CENAS
## arma: [som no ar, som acertando]
const ID_ARMA := {"kanabo": ["w_kanabo", "wa_kanabo"], "yari": ["w_yari", "wa_yari"], "kusarigama": ["w_kusa", "wa_kusa"],
	"nodachi": ["w_nodachi", "wa_nodachi"], "naginata": ["w_nagi", "wa_nagi"], "tessen": ["w_tessen", "wa_tessen"],
	"tanto": ["w_tanto", "wa_tanto"], "kekkai": ["w_kekkai", "wa_kekkai"]}
## chão de cada região (o que não está aqui é pedra)
const CHAO := {"ch": "p_mad", "po": "p_mad", "mi": "p_mad", "bb": "p_mato", "vi": "p_mato", "iw": "p_mato"}
const ARMAS := preload("res://personagens/armas.gd")

# arma do golpe do Mukuro que está acertando agora ("" = katana / técnica; "flecha" = flecha da Yumi)
var golpe_de := ""

var _players: Array[AudioStreamPlayer] = []
var _fim: Array[float] = []
var _ultima := {}

# efeitos gravados em arquivo próprio (assets/sons/efeitos/nome_0.wav...), cortados por tools/cortar_efeitos.js
const EFEITOS := {"agua_cai": 2, "agua_afunda": 1, "agua_passo": 5, "barril_quebra": 3}
var _gravacoes := {}
var _livres: Array[AudioStreamPlayer] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in VOZES:
		var p := AudioStreamPlayer.new()
		p.stream = ARQUIVO
		p.bus = &"Efeitos"
		add_child(p)
		_players.append(p)
		_fim.append(0.0)
	for base in EFEITOS:
		_gravacoes[base] = []
		for i in EFEITOS[base]:
			_gravacoes[base].append(load("res://assets/sons/efeitos/%s_%d.wav" % [base, i]))
	for i in 8:
		var p := AudioStreamPlayer.new()
		p.bus = &"Efeitos"
		add_child(p)
		_livres.append(p)


func _process(_dt: float) -> void:
	# cada voz para no fim do seu trecho (+0,05 s, como no HTML)
	for i in VOZES:
		var p := _players[i]
		if p.playing and p.get_playback_position() >= _fim[i]:
			p.stop()


## som de um golpe acertando (levar_golpe dos inimigos, chefes e boneco)
## material: "ac_arma" (armadura) ou "ac_mad" (madeira); vazio = carne
func acerto(pesado: bool, material := "") -> void:
	if golpe_de == "flecha":
		cena("wa_yumi")
	elif golpe_de == "" or golpe_de == "katana":
		if material != "":
			cena(material, 1.18 if pesado else 1.0)
		else:
			cena("ac_pesado" if pesado else "ac_carne")
	elif ID_ARMA.has(golpe_de):
		cena(ID_ARMA[golpe_de][1], 1.18 if pesado else 1.0)
	else:
		ARMAS.tocar(golpe_de, "acerto")
		if pesado:
			ARMAS.tocar(golpe_de, "pesado")


## Som de um momento do jogo, como o Jorge escolheu (cenas_de_som.gd). Com mais de uma opção, alterna sem repetir.
func cena(id: String, volume := 1.0, afinacao := 1.0) -> void:
	var ops: Array = CENAS[id]
	if ops.is_empty():
		return
	var i := randi() % ops.size()
	if ops.size() > 1 and i == _ultima.get("cena/" + id, -1):
		i = (i + 1) % ops.size()
	_ultima["cena/" + id] = i
	for c: Array in ops[i]:
		var nomes: Array = c[0]
		var k := randi() % nomes.size()
		var chave: String = nomes[0]
		if nomes.size() > 1 and k == _ultima.get("camada/" + chave, -1):
			k = (k + 1) % nomes.size()
		_ultima["camada/" + chave] = k
		if c[3] > 0.0:
			# o atraso da camada é de relógio: a câmera lenta não o estica
			get_tree().create_timer(c[3], true, false, true).timeout.connect(_camada.bind(nomes[k], c[1] * volume, c[2] * afinacao, c[4]))
		else:
			_camada(nomes[k], c[1] * volume, c[2] * afinacao, c[4])


func _camada(nome: String, volume: float, afinacao: float, corte: float) -> void:
	if SMP.has(nome):
		tocar(nome, volume, 50, afinacao, _canal(corte))
	else:
		var p := nome.rfind("_")
		_gravado(_gravacoes[nome.left(p)][int(nome.substr(p + 1))], volume, 50.0, afinacao)


## canal com os agudos cortados, criado na primeira vez que é preciso
func _canal(corte: float) -> StringName:
	if corte <= 0.0:
		return &"Efeitos"
	var nome := StringName("Efeitos%d" % int(corte))
	if AudioServer.get_bus_index(nome) < 0:
		AudioServer.add_bus()
		var i := AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, nome)
		AudioServer.set_bus_send(i, &"Efeitos")
		var f := AudioEffectLowPassFilter.new()
		f.cutoff_hz = corte
		AudioServer.add_bus_effect(i, f)
	return nome


## passo no chão da região da sala
func passo(volume := 1.0, afinacao := 1.0) -> void:
	var sala := get_tree().current_scene
	cena(CHAO.get(sala.scene_file_path.get_file().left(2), "p_pedra") if sala != null else "p_pedra", volume, afinacao)


## volume linear (como o gain do HTML); cents = variação aleatória de afinação (sP no HTML)
func tocar(nome: String, volume: float, cents := 70.0, afinacao := 1.0, canal := &"Efeitos") -> void:
	var m: Array = SMP[nome]
	var i := _voz_livre()
	var p := _players[i]
	p.bus = canal
	p.volume_db = linear_to_db(volume)
	p.pitch_scale = afinacao * pow(2.0, randf_range(-cents, cents) / 1200.0)
	_fim[i] = m[0] + m[1] + 0.05
	p.play(m[0])


## uma das variações gravadas (base0..baseN), sem repetir a última (sVar no HTML)
func variacao(base: String, n: int, volume: float, cents := 70.0, afinacao := 1.0) -> void:
	var i := randi() % n
	if n > 1 and i == _ultima.get(base, -1):
		i = (i + 1) % n
	_ultima[base] = i
	tocar(base + str(i), volume, cents, afinacao)


## efeito gravado em arquivo: sorteia a variação sem repetir a última
func efeito(base: String, volume: float, cents := 60.0) -> void:
	var g: Array = _gravacoes[base]
	var i := randi() % g.size()
	if g.size() > 1 and i == _ultima.get(base, -1):
		i = (i + 1) % g.size()
	_ultima[base] = i
	_gravado(g[i], volume, cents)


func _gravado(som: AudioStream, volume: float, cents := 60.0, afinacao := 1.0) -> void:
	var p: AudioStreamPlayer = _livres.pop_front()   # o usado há mais tempo
	_livres.append(p)
	p.stream = som
	p.volume_db = linear_to_db(volume)
	p.pitch_scale = afinacao * pow(2.0, randf_range(-cents, cents) / 1200.0)
	p.play()


func _voz_livre() -> int:
	for i in VOZES:
		if not _players[i].playing:
			return i
	# todas ocupadas: usa a que está mais perto de acabar
	var melhor := 0
	var resta := INF
	for i in VOZES:
		var r := _fim[i] - _players[i].get_playback_position()
		if r < resta:
			resta = r
			melhor = i
	return melhor
