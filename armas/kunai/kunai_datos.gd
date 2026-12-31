class_name KunaiDatos
extends ArmaDatos
## Al impactar puede salir lanzado a por el siguiente enemigo.

@export_group("Lanzamiento")
@export_range(0.0, 1.0) var probabilidad := 0.35
@export var velocidad_lanzado := 1900.0
@export var velocidad_vuelta := 2200.0
## Distancia máxima al jugador.
@export var alcance := 620.0
## Busca al siguiente enemigo en este ángulo a cada lado de la dirección del golpe.
@export_range(0.0, 180.0, 1.0, "degrees") var angulo_busqueda := 40.0
## Enemigos que atraviesa antes de volver.
@export var perforaciones := 0
