extends Object
## Vozes em japonês: uma fala por arquivo em assets/sons/vozes (cortadas por tools/cortar_vozes.js).
## Uso: VOZES.falar(self, "mukuro", "ataque", 0.6)  -> 60% de chance de gritar.
## Cada personagem tem uma boca só: morte cala tudo, dor corta o ataque, e um grito igual não corta o outro.

const PASTA := "res://assets/sons/vozes/"
# quantas gravações há de cada fala
const FALAS := {
	"mukuro": {"ataque": 1, "forte": 1, "dor": 3, "morte": 1},
	"hotaru": {"mukuro": 1, "cuidado": 1, "riso": 2, "susto": 1, "consegui": 1, "choro": 4},
	"inimigo": {"ataque": 3, "dor": 2, "morte": 1},
	"grande": {"ataque": 3, "dor": 2, "morte": 1},
	"kunoichi": {"ataque": 3, "dor": 2, "morte": 1},
	"fantasma": {"ataque": 2, "dor": 2, "morte": 1},
	"sumo": {"entrada": 1, "ataque": 2, "dor": 1, "morte": 1},
	"assassino": {"entrada": 1, "ataque": 2, "dor": 1, "morte": 1},
	"rival": {"entrada": 1, "ataque": 2, "dor": 1, "morte": 1},
	"feiticeiro": {"entrada": 1, "ataque": 2, "dor": 1, "morte": 1},
	"ninja": {"entrada": 1, "ataque": 2, "dor": 1, "morte": 1},
}
## gravações que o Jorge tirou (29/12): número contado a partir de 0
const FORA := {"mukuro_forte": [0], "fantasma_ataque": [0], "fantasma_dor": [1], "feiticeiro_ataque": [1],
	"kunoichi_ataque": [2], "grande_ataque": [0], "grande_dor": [1]}
## uma gravação no lugar de outra: a 2ª dor do inimigo grande virou a morte dele
const EM_VEZ := {"grande_morte_0": "grande_dor_1"}
const PESO := {"riso": 0, "ataque": 1, "cuidado": 2, "dor": 3, "susto": 3, "forte": 4, "consegui": 4, "mukuro": 4, "choro": 4, "entrada": 5, "morte": 6}
# volume de cada um, em dB
const VOLUME := {"mukuro": -8.0, "hotaru": -9.0, "inimigo": -11.0, "grande": -9.0, "kunoichi": -11.0, "fantasma": -9.0}
const VOLUME_CHEFE := -6.0
const COMUNS := ["inimigo", "grande", "kunoichi", "fantasma"]
const ENTRE_GRITOS := 250   # ms: num bando, dois inimigos não gritam no mesmo instante

static var _ultimo_grito := -10000


static func falar(no: Node2D, quem: String, fala: String, chance := 1.0, qual := -1) -> bool:
	var fora: Array = FORA.get(quem + "_" + fala, [])
	if fora.size() >= FALAS[quem][fala]:
		return false
	if randf() >= chance or not no.is_inside_tree():
		return false
	var p := no.get_node_or_null("Voz") as AudioStreamPlayer2D
	if p == null:
		p = AudioStreamPlayer2D.new()
		p.name = "Voz"
		p.bus = &"Efeitos"
		p.position = Vector2(0, -150)
		p.max_distance = 2600.0
		p.panning_strength = 0.5
		# cada inimigo do bando tem um tom um pouco diferente
		p.set_meta("tom", randf_range(0.9, 1.1) if quem in COMUNS else 1.0)
		no.add_child(p)
	if p.playing and p.get_meta("peso", 0) >= PESO[fala]:
		return false
	if quem in COMUNS and fala == "ataque":
		if Time.get_ticks_msec() - _ultimo_grito < ENTRE_GRITOS:
			return false
		_ultimo_grito = Time.get_ticks_msec()
	var n: int = FALAS[quem][fala]
	var i := qual if qual >= 0 else randi() % n
	if qual < 0 and n > 1 and i == p.get_meta(fala, -1):
		i = (i + 1) % n
	while i in fora:
		i = (i + 1) % n
	p.set_meta(fala, i)
	p.set_meta("peso", PESO[fala])
	var nome := "%s_%s_%d" % [quem, fala, i]
	p.stream = load(PASTA + EM_VEZ.get(nome, nome) + ".wav")
	p.volume_db = VOLUME.get(quem, VOLUME_CHEFE)
	p.pitch_scale = p.get_meta("tom") * randf_range(0.98, 1.02)
	p.play()
	return true


static func falando(no: Node2D) -> bool:
	var p := no.get_node_or_null("Voz") as AudioStreamPlayer2D
	return p != null and p.playing


static func calar(no: Node2D) -> void:
	var p := no.get_node_or_null("Voz") as AudioStreamPlayer2D
	if p != null:
		p.stop()
