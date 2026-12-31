class_name Jugador
extends CharacterBody2D
## Mueve al personaje y elige su animación. El arma se mueve sola a partir de esto.

signal golpe_dado(golpe: Golpe)

const VELOCIDAD_PARADO := 15.0

@export var datos: JugadorDatos
## Armas entre las que se puede cambiar. La primera es la que ya está en la escena.
@export var armas: Array[PackedScene]

var _indice_arma := 0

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


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed(&"arma_siguiente"):
		_cambiar_arma(1)
	elif evento.is_action_pressed(&"arma_anterior"):
		_cambiar_arma(-1)


func _cambiar_arma(paso: int) -> void:
	if armas.is_empty():
		return
	_indice_arma = wrapi(_indice_arma + paso, 0, armas.size())
	var nueva := armas[_indice_arma].instantiate() as ArmaEncadenada
	nueva.position = arma.position
	nueva.golpe_dado.connect(_on_arma_golpe_dado)
	arma.queue_free()
	arma = nueva
	add_child(nueva)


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
