class_name NumeroDano
extends Node2D
## Número que salta al golpear. La animación está en su AnimationPlayer.

@export var escala_minima := 0.7
@export var escala_maxima := 2.0
@export var color_por_fuerza: Gradient
@export var color_critico := Color(1.0, 0.25, 0.85)
@export var escala_critico := 1.35

@onready var _texto: Label = $Movimiento/Texto


func mostrar(golpe: Golpe) -> void:
	_texto.text = str(golpe.dano)
	scale = Vector2.ONE * lerpf(escala_minima, escala_maxima, golpe.fuerza)
	modulate = color_por_fuerza.sample(golpe.fuerza)
	if golpe.critico:
		_texto.text += "!"
		scale *= escala_critico
		modulate = color_critico
