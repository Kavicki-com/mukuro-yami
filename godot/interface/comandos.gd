extends CanvasLayer
## Lista de comandos no canto da tela. Começa escondida; F1 mostra/esconde.
## Só entra aqui o que já funciona no jogo; cada golpe novo é acrescentado quando for ligado.

const BOTOES := preload("res://sistema/botoes.gd")
const TEXTO := """COMANDOS  (F1 esconde)
Andar: A / D  ou  ← →      Agachar: S ou ↓
Descer da plataforma: ↓ + pulo
Pular: W, ↑ ou Espaço  (segure = mais alto)
Corte: J ou X  (aperte de novo = combo de 3)
Esquiva: K, Z ou Shift  (no ar, depois de Osaka)
Parede (depois de Himeji): no ar, segure para o lado dela; pule para sair
Aparar: Q, H ou U  (na hora do golpe do samurai)
Onigiri (cura): R ou O      Hotaru (3 chamas): L ou C
Descansar: ↑ ou E perto da lanterna (troca os golpes)
Finalizador: J no inimigo atordoado (Hotaru ou Racha-terra)

GOLPES ESPECIAIS: aprenda com o sensei (sala VI8).
  Só os 2 equipados funcionam; no controle, J = {esquerda}
Tsubame-gaeshi: J de novo depois do 3º corte
Senkō: J durante a esquiva
Kabuto-wari: J no alto do pulo
Battōjutsu: segure J meio segundo e solte
Nobori-ryū: ↑ + J
Ōgi, o golpe herdado de um chefe (1 por vez): ↓ + J
Kaeshi-waza (sempre): J logo depois de aparar,
  só com o inimigo a 40% da vida ou menos

Controle: {baixo} pular  {esquerda} corte  {direita}/{r} esquiva  {l} aparar
{cima} Hotaru  {zl} onigiri  ↑ descansar

ARMA: F3 ou o inventário troca (a arma muda o combo e o corte no ar;
  técnicas e ōgi seguem com a katana)
Fio: cada acerto gasta; descansar na lanterna afia
Yumi: com flecha, J atira; sem flecha, bate com o arco.
  Flechas caem de inimigos; a lanterna enche a aljava

INVENTÁRIO (armas, amuletos, itens): I ou Tab (controle: {menos})
  Os amuletos trocam só descansando numa lanterna
MAPA: M (controle: R3, o clique do analógico direito)
PAUSA: Esc (controle: {start})    ESCOLHER ÁREA: F4
INVOCAR INIMIGO: F2 (ou pela pausa)
Cor antes do golpe do inimigo:
amarelo rápido, vermelho pesado, azul estocada,
lilás alto (agache para passar por baixo)"""

@onready var painel: PanelContainer = $Painel


func _ready() -> void:
	painel.visible = false
	_escrever()
	Input.joy_connection_changed.connect(func(_j, _l): _escrever())


func _escrever() -> void:
	var t := TEXTO
	if not OS.is_debug_build():
		t = t.replace("    ESCOLHER ÁREA: F4", "").replace("INVOCAR INIMIGO: F2 (ou pela pausa)\n", "")
	($Painel/Texto as Label).text = t.format(BOTOES.nomes())


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_F1:
		painel.visible = not painel.visible
