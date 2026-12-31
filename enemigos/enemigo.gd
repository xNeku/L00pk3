class_name Enemigo
extends Node2D
## Base de los enemigos: persigue al jugador, avisa, golpea y muere.
## Cada enemigo es una escena heredada de enemigo.tscn y define su golpe en _golpear().
## Los tiempos de aviso y golpe son los de la animación "atacar" de su SpriteFrames.

signal murio

const GRUPO := &"enemigos"
const FRAME_GOLPE := 1
## Cada cuántos ticks se recalcula la separación con los demás.
const TICKS_SEPARACION := 6

@export var datos: EnemigoDatos

var vida := 0
var velocidad := Vector2.ZERO
## Zona de la que no puede salir. Vacía = sin límite.
var zona := Rect2()

var _jugador: Jugador
var _direccion_ataque := Vector2.RIGHT
var _atacando := false
var _muerto := false
var _descanso := 0.0
var _empuje := Vector2.ZERO
var _separacion := Vector2.ZERO
var _tiempo := randf() * TAU
var _tick := randi() % TICKS_SEPARACION

@onready var _visual: Node2D = $Visual
@onready var _cuerpo: Node2D = $Visual/Cuerpo
@onready var _sprite: AnimatedSprite2D = $Visual/Cuerpo/Sprite
@onready var _golpeable: Golpeable = $Golpeable
@onready var _animacion: AnimationPlayer = $Animacion


func _ready() -> void:
	add_to_group(GRUPO)
	vida = datos.vida
	_jugador = get_tree().get_first_node_in_group(Jugador.GRUPO) as Jugador
	_sprite.play(&"mover")
	# Cada uno empieza en un frame distinto para que la horda no bote a la vez.
	_sprite.set_frame_and_progress(randi() % _sprite.sprite_frames.get_frame_count(&"mover"), randf())


func _physics_process(delta: float) -> void:
	if _muerto or _jugador == null:
		return
	_tick += 1
	if _tick % TICKS_SEPARACION == 0:
		_separacion = _calcular_separacion()

	_descanso = maxf(0.0, _descanso - delta)
	if _atacando:
		velocidad = _velocidad_atacando()
	else:
		velocidad = _velocidad_persiguiendo()
		if _puede_atacar():
			_empezar_ataque()
	_empuje *= exp(-datos.recuperacion_empuje * delta)
	position += (velocidad + _empuje) * delta
	if zona.has_area():
		position = position.clamp(zona.position, zona.end)
	_golpeable.velocidad = velocidad + _empuje
	_bambolear(delta)


## Lo que hace en el frame de golpe. Lo define cada enemigo.
func _golpear() -> void:
	pass


## Velocidad durante el aviso y el golpe. Por defecto se queda quieto.
func _velocidad_atacando() -> Vector2:
	return Vector2.ZERO


func _velocidad_persiguiendo() -> Vector2:
	var hacia := _jugador.global_position - global_position
	_mirar(hacia.x)
	var destino := _jugador.global_position
	destino.x -= signf(hacia.x) * datos.desvio_lateral
	var camino := destino - global_position
	var marcha := Vector2.ZERO
	if hacia.length() > datos.distancia_ataque or datos.altura_ataque > 0.0:
		marcha = camino.limit_length(1.0)
	if _descanso > 0.0 and hacia.length() < datos.distancia_retirada:
		marcha = -hacia.normalized()
		_mirar(marcha.x * 5.0)
	return marcha * datos.velocidad + _separacion * datos.fuerza_separacion


func _puede_atacar() -> bool:
	var hacia := _jugador.global_position - global_position
	if _descanso > 0.0 or hacia.length() > datos.distancia_ataque:
		return false
	return datos.altura_ataque <= 0.0 or absf(hacia.y) <= datos.altura_ataque


func _empezar_ataque() -> void:
	_atacando = true
	_direccion_ataque = global_position.direction_to(_jugador.global_position)
	_mirar(_direccion_ataque.x)
	_sprite.play(&"atacar")


func _en_golpe() -> bool:
	return _atacando and _sprite.frame == FRAME_GOLPE


func _mirar(x: float) -> void:
	if absf(x) > 4.0 or (_atacando and x != 0.0):
		_visual.scale.x = signf(x)


func _calcular_separacion() -> Vector2:
	var total := Vector2.ZERO
	for nodo in get_tree().get_nodes_in_group(GRUPO):
		var otro := nodo as Enemigo
		if otro == null or otro == self:
			continue
		var hueco := global_position - otro.global_position
		var minimo := datos.radio_cuerpo + otro.datos.radio_cuerpo
		var distancia := hueco.length()
		if distancia < minimo:
			var fuera := hueco / distancia if distancia > 0.1 else Vector2.from_angle(randf() * TAU)
			total += fuera * (1.0 - distancia / minimo) * 2.0
	return total.limit_length(1.0)


func _bambolear(delta: float) -> void:
	if datos.bamboleo == 0.0:
		return
	_tiempo += delta * datos.ritmo_bamboleo * TAU
	var inclinacion := 0.0 if _atacando else sin(_tiempo) * deg_to_rad(datos.bamboleo)
	_cuerpo.rotation = lerp_angle(_cuerpo.rotation, inclinacion, 1.0 - exp(-12.0 * delta))


func _on_sprite_frame_changed() -> void:
	if not _muerto and _sprite.animation == &"atacar" and _en_golpe():
		_golpear()


func _on_sprite_animation_finished() -> void:
	if _muerto:
		return
	_atacando = false
	_descanso = datos.descanso
	_sprite.play(&"mover")


func _on_golpeable_golpeado(golpe: Golpe) -> void:
	if _muerto:
		return
	vida -= golpe.dano
	_empuje = golpe.velocidad * datos.empuje
	if vida > 0:
		_animacion.stop()
		_animacion.play(&"herido")
		return
	golpe.mortal = true
	_muerto = true
	remove_from_group(GRUPO)
	_golpeable.remove_from_group(Golpeable.GRUPO)
	_sprite.pause()
	# "morir" libera la escena al terminar.
	_animacion.play(&"morir")
	murio.emit()
