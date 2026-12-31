extends Node2D
## Muñeco de entrenamiento: no se mueve ni muere, solo acusa el golpe.

@export var inclinacion_maxima := 55.0
@export var recuperacion := 0.7

var _tween: Tween

@onready var _cuerpo: Node2D = $Cuerpo


func _on_golpeable_golpeado(golpe: Golpe) -> void:
	if _tween:
		_tween.kill()
	var lado := signf(golpe.velocidad.x) if golpe.velocidad.x != 0.0 else 1.0
	_cuerpo.rotation_degrees = lado * lerpf(12.0, inclinacion_maxima, golpe.fuerza)
	_cuerpo.modulate = Color(2.2, 2.2, 2.2)
	_tween = create_tween().set_parallel()
	_tween.tween_property(_cuerpo, ^"rotation", 0.0, recuperacion) \
			.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	_tween.tween_property(_cuerpo, ^"modulate", Color.WHITE, 0.15)
