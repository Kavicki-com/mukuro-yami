extends Node
## Jogo salvo em arquivo (user://mukuro.save). Grava ao descansar, ao trocar de sala e ao sair pela pausa.
## Continuar volta sempre para a última lanterna (Mapa.descanso), como depois de morrer.

const ARQUIVO := "user://mukuro.save"
const VERSAO := 1
const DE_PROGRESSO := ["liberados", "equipados", "onigiri", "poderes", "armas", "arma", "flechas", "flechas_max", "vida_extra", "amuletos", "usados", "fragmentos", "onigiri_max", "tempera"]

var mortes := 0      # quantas vezes o Mukuro morreu (o Yomikage pergunta)
var _novo := {}      # como o Progresso estava ao abrir o jogo


func _ready() -> void:
	for k in DE_PROGRESSO:
		_novo[k] = _copia(Progresso.get(k))


func _copia(v: Variant) -> Variant:
	return v.duplicate(true) if v is Array or v is Dictionary else v


func existe() -> bool:
	return FileAccess.file_exists(ARQUIVO)


func gravar() -> void:
	if Mapa.descanso.is_empty() or not Mapa.SALAS.has(Mapa.descanso.sala):
		return
	# sessão aberta direto na sala de teste (todas as armas e técnicas liberadas): não vai para o jogo salvo
	if Progresso.teste:
		return
	# teste automático (headless ou --script) nunca escreve o save: em 23/12/2026 um teste apagou o do Jorge.
	# Quem precisa testar a gravação aponta APPDATA para uma pasta temporária E define MUKURO_TESTE_SAVE=1.
	if (DisplayServer.get_name() == "headless" or "--script" in OS.get_cmdline_args() or "-s" in OS.get_cmdline_args()) \
			and not OS.has_environment("MUKURO_TESTE_SAVE"):
		return
	var d := {"versao": VERSAO, "mortes": mortes, "prata": Mapa.prata, "alma": Mapa.alma, "feito": Mapa.feito,
		"sala": Mapa.descanso.sala, "x": Mapa.descanso.pos.x, "y": Mapa.descanso.pos.y, "progresso": {}}
	for k in DE_PROGRESSO:
		d.progresso[k] = Progresso.get(k)
	# escreve ao lado e troca no fim: se o jogo fechar no meio, o arquivo antigo continua inteiro
	var f := FileAccess.open(ARQUIVO + ".tmp", FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(d))
	f.close()
	DirAccess.rename_absolute(ARQUIVO + ".tmp", ARQUIVO)


## lê o arquivo para o Mapa e o Progresso. Falso se não há jogo salvo ou se ele não abre.
func ler() -> bool:
	if not existe():
		return false
	var d = JSON.parse_string(FileAccess.get_file_as_string(ARQUIVO))
	if not d is Dictionary or not d.has("sala") or not Mapa.SALAS.has(d.sala):
		return false
	novo()
	mortes = int(d.get("mortes", 0))
	Mapa.prata = int(d.get("prata", 0))
	Mapa.feito = d.get("feito", {})
	var al = d.get("alma", {})
	if al is Dictionary and al.has("sala") and Mapa.SALAS.has(al.sala):
		Mapa.alma = {"sala": al.sala, "x": float(al.x), "y": float(al.y), "prata": int(al.prata)}
	Mapa.descanso = {"sala": d.sala, "pos": Vector2(d.x, d.y)}
	var p: Dictionary = d.get("progresso", {})
	for k in DE_PROGRESSO:
		if not p.has(k):
			continue
		var v = p[k]
		if typeof(_novo[k]) == TYPE_INT:
			v = int(v)   # o JSON devolve os números como fração
		elif k == "fragmentos":
			for q in v:
				v[q] = int(v[q])
		Progresso.set(k, v)
	if not p.has("usados"):   # jogo salvo antes dos espaços de amuleto: leva os 3 primeiros
		Progresso.usados = Progresso.amuletos.slice(0, Progresso.MAX_AMULETOS)
	# jogo salvo de quando as dez armas vinham liberadas: o arquivo já traz a lista e ela fica como está
	# (ninguém perde arma). Se o arquivo for de antes de a lista existir, valia o mesmo: todas, e 3 flechas.
	if not p.has("armas"):
		Progresso.armas = Progresso.ARMAS.ORDEM.duplicate()
		if not p.has("flechas"):
			Progresso.flechas = Progresso.flechas_max
	Progresso.conferir_heranca()  # golpe de chefe só de chefe vencido
	return true


## tudo como no começo do jogo
func novo() -> void:
	mortes = 0
	Mapa.prata = 0
	Mapa.alma = {}
	Mapa.feito = {}
	Mapa.descanso = {}
	Mapa.carpa = true
	Mapa.esquecer_vencidos()
	Progresso.teste = false   # jogo novo ou continuar a partir do título: volta a gravar
	for k in DE_PROGRESSO:
		Progresso.set(k, _copia(_novo[k]))
