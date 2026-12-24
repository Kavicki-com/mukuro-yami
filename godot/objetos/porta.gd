extends Node2D
## Saída da sala: um retângulo invisível. Encostou, troca de sala.

@export var destino := ""
@export var entrada := ""
@export var tamanho := Vector2(60, 700)
## se a sala de destino ainda não existe, mostra isto no lugar
@export var aviso := ""

var _dentro := false


func _physics_process(_dt: float) -> void:
	var mk := get_tree().get_first_node_in_group("mukuro") as Node2D
	if mk == null or Mapa.trocando or Mapa.chegou_t > 0.0:
		return
	var r := Rect2(global_position - tamanho / 2.0, tamanho)
	var d := r.has_point(mk.global_position)
	if d and not _dentro:
		if destino != "":
			Mapa.ir(destino, entrada)
		elif aviso != "":
			get_tree().call_group("hud", "mensagem", aviso, 2.5)
	_dentro = d and destino == ""
