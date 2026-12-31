extends Enemigo
## Se queda lejos y escupe una bola desde la punta de la lengua.

@export var bola: PackedScene

@onready var _boca: Marker2D = $Visual/Boca


func _golpear() -> void:
	var nueva := bola.instantiate() as Bola
	add_sibling(nueva)
	nueva.lanzar(_boca.global_position, _jugador.centro(), datos.dano)
