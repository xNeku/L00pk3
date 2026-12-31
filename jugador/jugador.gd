class_name Jugador
extends CharacterBody2D
## Mueve al personaje y elige su animación. El arma se mueve sola a partir de esto.

signal golpe_dado(golpe: Golpe)

const VELOCIDAD_PARADO := 15.0

@export var datos: JugadorDatos

@onready var _visual: Node2D = $Visual
@onready var _sprite: AnimatedSprite2D = $Visual/Sprite
## Un Marker2D por animación, con el mismo nombre que ella.
@onready var _manos: Node2D = $Visual/Manos
@onready var arma: ArmaEncadenada = $Arma


func _physics_process(delta: float) -> void:
	var direccion := Input.get_vector(
			&"mover_izquierda", &"mover_derecha", &"mover_arriba", &"mover_abajo")
	var cambio := datos.frenado if direccion.is_zero_approx() else datos.aceleracion
	velocity = velocity.move_toward(direccion * datos.velocidad_maxima, cambio * delta)
	move_and_slide()
	_animar(direccion)


func _animar(direccion: Vector2) -> void:
	if absf(direccion.x) > 0.1:
		_visual.scale.x = signf(direccion.x)

	var rapidez := velocity.length()
	var ritmo := 1.0
	var animacion := &"idle"
	if rapidez > datos.velocidad_maxima * datos.umbral_correr:
		animacion = &"correr"
		ritmo = rapidez / datos.ritmo_correr
	elif rapidez > VELOCIDAD_PARADO:
		animacion = &"andar"
		ritmo = rapidez / datos.ritmo_andar
	_sprite.play(animacion, ritmo)

	var mano := _manos.get_node_or_null(NodePath(animacion)) as Marker2D
	if mano:
		arma.mano = mano.global_position


func _on_arma_golpe_dado(golpe: Golpe) -> void:
	golpe_dado.emit(golpe)
