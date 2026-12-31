class_name KunaiDatos
extends ArmaDatos
## Al impactar puede salir disparado un kunai extra. El de la cadena no se suelta.

@export_group("Kunai extra")
@export_range(0.0, 1.0) var probabilidad := 0.35
@export var velocidad_extra := 1500.0
## Distancia que recorre antes de desaparecer.
@export var alcance_extra := 700.0
## Parte del daño del golpe que lo ha disparado.
@export var dano_extra := 1.0
## Busca al siguiente enemigo en este ángulo a cada lado de la dirección del golpe.
@export_range(0.0, 180.0, 1.0, "degrees") var angulo_busqueda := 40.0
## Enemigos que atraviesa antes de desaparecer.
@export var perforaciones := 0
