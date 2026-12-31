class_name EspadaDatos
extends ArmaDatos
## La carga de la espada es impulso: cuanto más pega, más rápido y más fácil gira.

@export_group("Impulso")
## Velocidad que gana con cada golpe.
@export var empuje_por_golpe := 110.0
## Con la carga llena, multiplica lo que gira al correr en curva.
@export var giro_con_carga := 1.5
## Con la carga llena, parte del rozamiento que le queda.
@export_range(0.0, 1.0) var rozamiento_con_carga := 0.35
## Con la carga llena, sigue girando sola a este ritmo (rad/s).
@export var giro_sostenido := 4.0

@export_group("Al matar")
@export var velocidad_al_matar := 1.25
@export var duracion_velocidad := 2.0
