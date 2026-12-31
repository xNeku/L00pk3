class_name Camara
extends Camera2D
## Cámara del jugador con sacudida al golpear.

@export var sacudida_maxima := 14.0
## Cuánta sacudida se pierde por segundo.
@export var recuperacion := 5.0

var _intensidad := 0.0


func sacudir(intensidad: float) -> void:
	_intensidad = clampf(maxf(_intensidad, intensidad), 0.0, 1.0)


func _process(delta: float) -> void:
	_intensidad = move_toward(_intensidad, 0.0, recuperacion * delta)
	var alcance := sacudida_maxima * _intensidad * _intensidad
	offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * alcance
