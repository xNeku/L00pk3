extends Enemigo
## Embiste en línea recta hacia donde estaba el jugador al avisar.

@export var velocidad_embestida := 800.0
@export var alcance := 42.0

var _ha_dado := false


func _golpear() -> void:
	_ha_dado = false


func _velocidad_atacando() -> Vector2:
	if not _en_golpe():
		return Vector2.ZERO
	if not _ha_dado and global_position.distance_to(_jugador.global_position) < alcance:
		_ha_dado = true
		_jugador.recibir_dano(datos.dano)
	return _direccion_ataque * velocidad_embestida
