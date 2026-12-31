class_name GuadanaDatos
extends ArmaDatos
## La carga de la guadaña es tamaño: crece al pegar y encoge al dejar de hacerlo.

@export_group("Tamaño")
## Tamaño máximo, con la carga llena. Las mejoras podrán subirlo.
@export var tamano_con_carga := 1.4
## Rapidez con la que se ve crecer y encoger.
@export var rapidez_tamano := 8.0
