class_name Jugador
extends CharacterBody2D
## Mueve al personaje y elige su animación. El arma se mueve sola a partir de esto.

signal golpe_dado(golpe: Golpe)
signal murio
signal dash_hecho(desde: Vector2, direccion: Vector2)

const GRUPO := &"jugador"
const VELOCIDAD_PARADO := 15.0

@export var datos: JugadorDatos
## Armas entre las que se puede cambiar. La primera es la que ya está en la escena.
@export var armas: Array[PackedScene]
## Copia que se desvanece al hacer dash.
@export var fantasma: PackedScene

var vida := 0
var dashes := 0

var _indice_arma := 0
var _invulnerable := 0.0
var _tween_herido: Tween
var _corriendo := false
var _boost := 1.0
var _tiempo_boost := 0.0
var _direccion_dash := Vector2.RIGHT
var _tiempo_dash := 0.0
var _recarga_dash := 0.0
var _proximo_fantasma := 0.0

@onready var _visual: Node2D = $Visual
@onready var _sprite: AnimatedSprite2D = $Visual/Sprite
## Un Marker2D por animación, con el mismo nombre que ella.
@onready var _manos: Node2D = $Visual/Manos
@onready var _camara: Camara = $Camara
@onready var arma: ArmaEncadenada = $Arma


func _ready() -> void:
	vida = datos.vida_maxima
	dashes = dashes_maximos()


func _physics_process(delta: float) -> void:
	_invulnerable = maxf(0.0, _invulnerable - delta)
	var direccion := Input.get_vector(
			&"mover_izquierda", &"mover_derecha", &"mover_arriba", &"mover_abajo")
	_tiempo_boost = maxf(0.0, _tiempo_boost - delta)
	_recargar_dash(delta)
	if _tiempo_dash > 0.0:
		_avanzar_dash(delta, direccion)
	else:
		var cambio := datos.frenado if direccion.is_zero_approx() else datos.aceleracion
		velocity = velocity.move_toward(direccion * velocidad_tope(), cambio * delta)
		move_and_slide()
	_animar(direccion)


## Velocidad máxima ahora mismo, con boosts y modo andar.
func velocidad_tope() -> float:
	if Input.is_action_pressed(&"andar"):
		return datos.velocidad_andar
	return datos.velocidad_maxima * (_boost if _tiempo_boost > 0.0 else 1.0)


func dashes_maximos() -> int:
	return datos.dash_cargas + arma.datos.dash_extra


func _recargar_dash(delta: float) -> void:
	if dashes >= dashes_maximos():
		_recarga_dash = 0.0
		return
	_recarga_dash += delta
	if _recarga_dash >= datos.dash_recarga:
		_recarga_dash = 0.0
		dashes += 1


func _empezar_dash() -> void:
	if dashes <= 0 or _tiempo_dash > 0.0:
		return
	dashes -= 1
	var direccion := Input.get_vector(
			&"mover_izquierda", &"mover_derecha", &"mover_arriba", &"mover_abajo")
	_direccion_dash = direccion.normalized() if direccion else Vector2(_visual.scale.x, 0.0)
	_tiempo_dash = datos.dash_duracion
	_proximo_fantasma = 0.0
	_invulnerable = maxf(_invulnerable, datos.dash_duracion + datos.dash_invulnerable)
	dash_hecho.emit(global_position, _direccion_dash)


func _avanzar_dash(delta: float, direccion: Vector2) -> void:
	_proximo_fantasma -= delta
	if _proximo_fantasma <= 0.0:
		_proximo_fantasma += datos.dash_duracion / datos.dash_fantasmas
		_dejar_fantasma()
	# El último tick recorre solo lo que falta, para clavar la distancia.
	var parte := minf(delta, _tiempo_dash) / delta
	velocity = _direccion_dash * datos.dash_distancia / datos.dash_duracion * parte
	move_and_slide()
	_tiempo_dash -= delta
	if _tiempo_dash <= 0.0:
		velocity = direccion * velocidad_tope()


func _dejar_fantasma() -> void:
	var copia := fantasma.instantiate() as Sprite2D
	copia.texture = _sprite.sprite_frames.get_frame_texture(_sprite.animation, _sprite.frame)
	copia.offset = _sprite.offset
	copia.scale = _sprite.scale * _visual.scale
	copia.position = position
	add_sibling(copia)


## Centro del cuerpo, a la altura del enganche de la cadena.
func centro() -> Vector2:
	return arma.global_position


func recibir_dano(dano: int) -> void:
	if vida <= 0 or _invulnerable > 0.0:
		return
	vida = maxi(0, vida - dano)
	_invulnerable = datos.invulnerable
	_camara.sacudir(0.7)
	if _tween_herido:
		_tween_herido.kill()
	_visual.modulate = Color(1.0, 0.25, 0.25)
	_tween_herido = create_tween()
	_tween_herido.tween_property(_visual, ^"modulate", Color.WHITE, datos.invulnerable)
	if vida == 0:
		murio.emit()


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed(&"dash"):
		_empezar_dash()
	elif evento.is_action_pressed(&"arma_siguiente"):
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
	nueva.velocidad_concedida.connect(_on_arma_velocidad_concedida)
	arma.queue_free()
	arma = nueva
	add_child(nueva)
	dashes = mini(dashes, dashes_maximos())


func _animar(direccion: Vector2) -> void:
	if absf(direccion.x) > 0.1:
		_visual.scale.x = signf(direccion.x)

	var rapidez := velocity.length()
	var ritmo := 1.0
	var animacion := &"idle"
	var umbral := datos.umbral_correr + (-datos.margen_umbral if _corriendo else 0.0)
	_corriendo = rapidez > umbral
	if _corriendo:
		animacion = &"correr"
		ritmo = rapidez / datos.ritmo_correr
	elif rapidez > VELOCIDAD_PARADO:
		animacion = &"andar"
		ritmo = rapidez / datos.ritmo_andar
	if _tiempo_dash <= 0.0:
		_sprite.play(animacion, ritmo)

	var mano := _manos.get_node_or_null(NodePath(animacion)) as Marker2D
	if mano:
		arma.mano = mano.global_position


func _on_arma_golpe_dado(golpe: Golpe) -> void:
	golpe_dado.emit(golpe)


func _on_arma_velocidad_concedida(multiplicador: float, duracion: float) -> void:
	_boost = multiplicador
	_tiempo_boost = duracion
