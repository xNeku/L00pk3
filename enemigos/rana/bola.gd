class_name Bola
extends Node2D
## Proyectil de la rana. Golpearlo con el arma lo destruye.

@export var velocidad := 420.0
@export var radio := 12.0
@export var duracion := 3.0
@export var vueltas_por_segundo := 1.5

var _direccion := Vector2.RIGHT
var _dano := 0
var _jugador: Jugador

@onready var _sprite: Sprite2D = $Sprite
@onready var _golpeable: Golpeable = $Golpeable


func lanzar(desde: Vector2, hacia: Vector2, dano: int) -> void:
	global_position = desde
	_direccion = desde.direction_to(hacia)
	_dano = dano
	_jugador = get_tree().get_first_node_in_group(Jugador.GRUPO) as Jugador
	_golpeable.velocidad = _direccion * velocidad


func _physics_process(delta: float) -> void:
	position += _direccion * velocidad * delta
	_sprite.rotation += vueltas_por_segundo * TAU * delta
	duracion -= delta
	if duracion <= 0.0:
		queue_free()
	elif _jugador and global_position.distance_to(_jugador.centro()) < radio + _jugador.datos.radio_cuerpo:
		_jugador.recibir_dano(_dano)
		queue_free()


func _on_golpeable_golpeado(_golpe: Golpe) -> void:
	queue_free()
