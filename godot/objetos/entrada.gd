extends Interacao
## Porta de uma construção, no meio da sala: ↑ entra em outra sala.

@export var destino := ""
@export var entrada := ""


func _pronto() -> void:
	texto_aviso = "↑ · Entrar"
	altura_aviso = 270.0


func _usar() -> void:
	Sons.tocar("kCreak", 0.5, 30, 0.9)
	Mapa.ir(destino, entrada)
