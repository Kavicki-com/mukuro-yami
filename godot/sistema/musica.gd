extends Node
## Música do jogo: a do HTML (musTick/musStep de game/index.html), rendida em arquivo por tools/musica.js.
## Cada tema é um laço de 8 compassos em assets/sons/musica; o zumbido grave contínuo (drone) fica em arquivo
## próprio e toca por baixo de todos. O tema é escolhido sozinho, como no musCtx do HTML: título, região da
## sala, batalha (inimigo atrás do Mukuro), chefe e o tema do Yomikage.
## Uso (só para cenas que querem mandar na música): Musica.tocar("ky"), Musica.parar(), Musica.soltar().

const PASTA := "res://assets/sons/musica/"
## volume geral. Os arquivos já saem com o volume do HTML (MUS_VOL .11, eco .22, master .9): 0 dB = igual ao HTML
const MINI := preload("res://inimigos/mini_chefe.gd")
const VOLUME_DB := 0.0
## as músicas novas saem todas em -18 LUFS (tools/musicas.js); aqui descem para perto do volume das antigas (-27 a -30),
## senão cobrem os efeitos. O zumbido novo desce até o nível do antigo (-39 e -52).
const NOVA_DB := -8.0
const ZUMBIDO_NOVO_DB := -21.0
const SOMBRIO_NOVO_DB := -30.0
const ABAFADO_DB := -8.0       # quanto desce com abafar(true). No HTML a pausa não mexia na música
const TROCA := 1.5             # troca de tema em segundos (no HTML o peso de cada trilha anda 10% a cada 90 ms)
const CALA := 0.1              # a abertura cala a música de uma vez (HTML l.1243: ganho a 0 com constante de .03 s)
const PERTO_CHEFE := 1600.0   # musCtx: chefe vivo a menos de 1600 px
const PERTO_LUTA := 1150.0     # musCtx: inimigo atacando a menos de 1150 px
## estados do inimigo que contam como luta (chase, windup, strike, charge e aim do HTML)
const LUTANDO := ["persegue", "prepara", "golpe", "investida", "mira"]
## prefixo da sala -> tema de batalha. Batalha e chefe usam a escala da região (MU_REG): regiões de escala
## igual dividem o arquivo (Casa de chá com Kyoto, Kobe com a Vila, Iwakuni com a Ponte).
const BATALHA := {
	"ky": "batalha_ky", "bb": "batalha_bb", "vi": "batalha_vi", "ch": "batalha_ky", "po": "batalha_po",
	"os": "batalha_os", "ko": "batalha_vi", "on": "batalha_on", "iw": "batalha_po", "mi": "batalha_mi",
	"fu": "batalha_fu",
}
## músicas novas, com instrumentos (docs/sons/musicas_gemini): <tema>.ogg ganha do .wav antigo. Pedido do Jorge (29/12):
## todos os chefes com o mesmo tema ("chefe"), todos os subchefes com outro ("subchefe") e o Yomikage com o dele ("yomikage").
## Enquanto o arquivo novo não existe, toca o antigo.
## tema de chefe antigo: só existe para as regiões que têm chefe; nas outras (sala de teste) vale o de Osaka
const CHEFE := {"os": "chefe_os", "ko": "chefe_ko", "on": "chefe_on", "iw": "chefe_iw"}
## zumbido (drone do HTML): nível por situação; os arquivos foram gravados no nível .04 (e .045 × .35 o sombrio)
const ZUMBIDO := {"final": 0.065, "chefe": 0.052, "fu": 0.045, "ch": 0.022, "titulo": 0.035, "resto": 0.04}

var _vozes: Array = []        # temas tocando: {tema, p: player, v: peso 0..1, alvo: 0 ou 1, dur: segundos da troca}
var _tema := ""               # tema pedido agora ("" = silêncio)
var _regiao := "ky"           # prefixo da sala atual
var _manual := false          # alguém chamou tocar/parar: vale até a cena mudar ou soltar()
var _dono := 0                # cena em que o pedido manual vale (0 = a que estiver aberta no próximo quadro)
var _abafado := false
var _abafa := 1.0
var _baixa_t := 0.0           # G.duck do HTML: segundos de música baixa
var _baixa := 1.0
var _g := 0.0                 # nível do zumbido
var _eg := 0.0                # parte sombria do zumbido (final e Fukuoka)
var _zumbido: AudioStreamPlayer
var _sombrio: AudioStreamPlayer
var _arquivos := {}
var _onde := {}                # música nova: ponto em que cada tema parou, para continuar dali


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_zumbido = _player("drone")
	_sombrio = _player("drone_sombrio")
	for p: AudioStreamPlayer in [_zumbido, _sombrio]:
		if p != null:
			p.play()


## ao fechar o jogo: para tudo, senão o Godot acusa os arquivos de música "ainda em uso"
func _exit_tree() -> void:
	for c in get_children():
		if c is AudioStreamPlayer:
			c.stop()
			c.stream = null
	_vozes.clear()
	_arquivos.clear()
	OS.delay_msec(250)  # tempo para o áudio soltar os arquivos (ele larga em outra linha de execução)


## Toca um tema (nome do arquivo sem .wav) e segura até a cena mudar ou alguém chamar soltar().
func tocar(tema: String, fade := TROCA) -> void:
	_manual = true
	_dono = 0
	_trocar(tema, fade)


## Silêncio (como na abertura do HTML), até a cena mudar ou alguém chamar soltar().
func parar(fade := TROCA) -> void:
	_manual = true
	_dono = 0
	_trocar("", fade)


## Devolve a escolha do tema para a música.
func soltar() -> void:
	_manual = false


## Abaixa a música uns dB (jogo pausado, menu por cima).
func abafar(liga: bool) -> void:
	_abafado = liga


## sDuck do HTML: música a 30% por alguns segundos depois de um golpe forte.
## (No HTML só a parte seca abaixava; aqui o eco está no mesmo arquivo e abaixa junto.)
func abaixar(segundos: float) -> void:
	_baixa_t = maxf(_baixa_t, segundos)


func tema_atual() -> String:
	return _tema


func tocando() -> bool:
	for v: Dictionary in _vozes:
		if v.alvo > 0.0 and v.p.playing:
			return true
	return false


func _process(delta: float) -> void:
	var cena := get_tree().current_scene
	if _manual and cena != null:
		# o pedido fica preso à cena aberta no primeiro quadro depois dele: assim vale o tocar/parar que a
		# cena chama no próprio _ready (este _process só vê a cena nova depois que o _ready dela rodou)
		if _dono == 0:
			_dono = cena.get_instance_id()
		elif cena.get_instance_id() != _dono:
			_manual = false
	if not _manual and cena != null:
		if _na_abertura(cena):
			parar(CALA)
		else:
			_trocar(_escolher(cena), TROCA)
	# volume geral: constante × abafado × baixa (constante de tempo .15 s, como no HTML)
	_baixa_t = maxf(0.0, _baixa_t - delta)
	var k := 1.0 - exp(-delta / 0.15)
	_baixa += ((0.3 if _baixa_t > 0.0 else 1.0) - _baixa) * k
	_abafa += ((db_to_linear(ABAFADO_DB) if _abafado else 1.0) - _abafa) * k
	var geral := db_to_linear(VOLUME_DB) * _abafa * _baixa
	for i in range(_vozes.size() - 1, -1, -1):
		var v: Dictionary = _vozes[i]
		v.v = move_toward(v.v, v.alvo, delta / maxf(v.dur, 0.01))
		v.p.volume_linear = v.v * geral * _ajuste(v.tema, NOVA_DB)
		if v.alvo <= 0.0 and v.v <= 0.0:
			_onde[v.tema] = v.p.get_playback_position()
			v.p.stop()
			v.p.queue_free()
			_vozes.remove_at(i)
	_zumbir(delta, geral)


## 'intro' do musCtx (HTML l.1223): a cutscene de abertura, que o Dialogo abre por cima do título, cala a
## música e o zumbido. O silêncio vale até a cena mudar; o tema da sala entra então do começo do laço, como
## no endIntro (MU.step=0). Nas outras cutscenes a música da região segue, como no final do HTML.
func _na_abertura(cena: Node) -> bool:
	return cena.scene_file_path.get_file().get_basename() == "titulo" and Dialogo.aberto and Dialogo.get("_cut") != null


## musCtx do HTML: título, chefe (o Yomikage tem tema próprio), batalha, exploração.
func _escolher(cena: Node) -> String:
	var nome := cena.scene_file_path.get_file().get_basename()
	if nome == "titulo":
		_regiao = "ky"       # no título o HTML toca a região 0 (Kyoto) a 84 bpm, com taiko
		return "titulo"
	var mk := get_tree().get_first_node_in_group("mukuro") as Node2D
	if mk == null:
		return ""            # cena sem o Mukuro: silêncio
	_regiao = nome.left(2) if BATALHA.has(nome.left(2)) else "ky"
	for c in get_tree().get_nodes_in_group("chefes"):
		if c is Node2D and c.get("estado") != "morto" and absf(c.global_position.x - mk.global_position.x) < PERTO_CHEFE:
			if c.get("tipo") == "feiticeiro":
				return "yomikage" if _nova("yomikage") else "final"
			return "chefe" if _nova("chefe") else String(CHEFE.get(_regiao, "chefe_os"))
	if _nova("subchefe"):
		for e in get_tree().get_nodes_in_group("inimigos"):
			if e is Node2D and e.get_script() == MINI and not (e.get("estado") in ["parado", "morto"]) and absf(e.global_position.x - mk.global_position.x) < PERTO_CHEFE:
				return "subchefe"
	if not get_tree().paused:   # na pausa a batalha volta para a exploração (HTML: fight && !G.paused)
		for e in get_tree().get_nodes_in_group("inimigos"):
			if e is Node2D and e.get("estado") in LUTANDO and absf(e.global_position.x - mk.global_position.x) < PERTO_LUTA:
				return BATALHA[_regiao]
	return _regiao


## troca cruzada: o tema novo entra no mesmo ponto do laço em que o antigo estava (no HTML o contador de
## passos é um só para todas as trilhas)
func _trocar(tema: String, fade: float) -> void:
	if tema == _tema:
		return
	_tema = tema
	var ponto := 0.0
	for v: Dictionary in _vozes:
		if v.alvo > 0.0 and v.p.playing and v.p.stream.get_length() > 0.0:
			ponto = fmod(v.p.get_playback_position(), v.p.stream.get_length()) / v.p.stream.get_length()
		v.alvo = 0.0
		v.dur = fade
	if tema == "":
		return
	if tema == "abertura":
		ponto = 0.0          # a música do vídeo original entra sempre do começo
	# o tema ainda está saindo (luta que vai e volta): ele mesmo sobe de novo, sem tocar duas vezes
	for v: Dictionary in _vozes:
		if v.tema == tema:
			v.alvo = 1.0
			return
	var p := _player(tema)
	if p == null:
		return
	p.volume_linear = 0.0
	# as novas não têm o mesmo compasso: a da região continua de onde parou, as de luta entram do começo
	if _nova(tema):
		p.play(_onde.get(tema, 0.0) if BATALHA.has(tema) else 0.0)
	else:
		p.play(ponto * p.stream.get_length())
	_vozes.append({"tema": tema, "p": p, "v": 0.0 if fade > 0.0 else 1.0, "alvo": 1.0, "dur": fade})


func _ajuste(tema: String, db: float) -> float:
	return db_to_linear(db) if _nova(tema) else 1.0


func _nova(tema: String) -> bool:
	return ResourceLoader.exists(PASTA + tema + ".ogg")


func _player(tema: String) -> AudioStreamPlayer:
	if not _arquivos.has(tema):
		var caminho := PASTA + tema + (".ogg" if _nova(tema) else ".wav")
		_arquivos[tema] = load(caminho) if ResourceLoader.exists(caminho) else null
		if _arquivos[tema] == null:
			push_warning("Musica: não achei " + caminho)
	if _arquivos[tema] == null:
		return null
	var p := AudioStreamPlayer.new()
	p.stream = _arquivos[tema]
	p.volume_linear = 0.0
	p.bus = &"Musica"
	add_child(p)
	return p


## drone do HTML (l.673-678 e 1245-1246): nunca para, só muda de nível (constante de tempo 1,5 s); a parte
## sombria entra no final e em Fukuoka (2 s). No silêncio (abertura) desliga.
func _zumbir(delta: float, geral: float) -> void:
	var nivel: float = ZUMBIDO.resto
	if _tema == "" or _tema == "abertura":
		nivel = 0.0
	elif _tema == "final" or _tema == "yomikage":
		nivel = ZUMBIDO.final
	elif _tema.begins_with("chefe") or _tema == "subchefe":
		nivel = ZUMBIDO.chefe
	elif _regiao == "fu" or _regiao == "ch":
		nivel = ZUMBIDO[_regiao]
	elif _tema == "titulo":
		nivel = ZUMBIDO.titulo
	var sombrio := _tema == "final" or _tema == "yomikage" or (_tema != "" and _regiao == "fu")
	_g += (nivel - _g) * (1.0 - exp(-delta / 1.5))
	_eg += ((1.0 if sombrio else 0.0) - _eg) * (1.0 - exp(-delta / 2.0))
	if _zumbido != null:
		_zumbido.volume_linear = _g / 0.04 * geral * _ajuste("drone", ZUMBIDO_NOVO_DB)
	if _sombrio != null:
		_sombrio.volume_linear = _g / 0.045 * _eg * geral * _ajuste("drone_sombrio", SOMBRIO_NOVO_DB)
