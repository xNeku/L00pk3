extends Node2D
## Respuesta a cada impacto: número de daño, sacudida de cámara y pausa breve.

@export var numero_dano: PackedScene
@export var camara: Camara

@export_group("Pausa de impacto")
## Solo los golpes con al menos esta fuerza paran el juego un instante.
@export_range(0.0, 1.0) var fuerza_minima_pausa := 0.35
@export var pausa_maxima := 0.06
@export var ritmo_en_pausa := 0.05
## Tiempo real mínimo entre pausas, para que un barrido no vaya a tirones.
@export var descanso_entre_pausas := 0.18

var _proxima_pausa := 0.0


func _exit_tree() -> void:
	Engine.time_scale = 1.0


func al_golpear(golpe: Golpe) -> void:
	var numero := numero_dano.instantiate() as NumeroDano
	add_child(numero)
	numero.global_position = golpe.posicion + Vector2(randf_range(-14.0, 14.0), -30.0)
	numero.mostrar(golpe)
	camara.sacudir(golpe.fuerza)
	_pausar(golpe.fuerza)


func _pausar(fuerza: float) -> void:
	var ahora := Time.get_ticks_msec() / 1000.0
	if fuerza < fuerza_minima_pausa or ahora < _proxima_pausa:
		return
	_proxima_pausa = ahora + descanso_entre_pausas
	Engine.time_scale = ritmo_en_pausa
	# El último parámetro hace que la espera cuente en tiempo real.
	await get_tree().create_timer(pausa_maxima * fuerza, true, false, true).timeout
	Engine.time_scale = 1.0
