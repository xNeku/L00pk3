extends Enemigo
## Se pone al lado del jugador y da un tajo hacia delante.

## Alcance del tajo alrededor del marcador Visual/Tajo.
@export var alcance := 52.0

@onready var _tajo: Marker2D = $Visual/Tajo


func _golpear() -> void:
	if _tajo.global_position.distance_to(_jugador.global_position) < alcance:
		_jugador.recibir_dano(datos.dano)
