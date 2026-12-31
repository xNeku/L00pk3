class_name JugadorDatos
extends Resource
## Valores de movimiento del jugador.

@export var velocidad_maxima := 480.0
@export var aceleracion := 4200.0
@export var frenado := 3600.0
## Fracción de la velocidad máxima a partir de la que corre en vez de andar.
@export_range(0.0, 1.0) var umbral_correr := 0.55
## Velocidad (px/s) a la que cada animación se ve a ritmo normal.
@export var ritmo_andar := 200.0
@export var ritmo_correr := 480.0

@export_group("Vida")
@export var vida_maxima := 100
## Segundos sin poder recibir otro golpe.
@export var invulnerable := 0.6
## Tamaño del cuerpo para los proyectiles.
@export var radio_cuerpo := 24.0
