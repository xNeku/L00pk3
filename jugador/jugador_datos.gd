class_name JugadorDatos
extends Resource
## Valores de movimiento del jugador.

@export var velocidad_maxima := 480.0
@export var aceleracion := 4200.0
@export var frenado := 3600.0
## Por encima de esta velocidad (px/s) corre; por debajo, anda.
@export var umbral_correr := 330.0
## Margen para que no salte de una animación a otra justo en el umbral.
@export var margen_umbral := 30.0
## Velocidad al mantener pulsado andar.
@export var velocidad_andar := 210.0
## Velocidad (px/s) a la que cada animación se ve a ritmo normal.
@export var ritmo_andar := 200.0
@export var ritmo_correr := 480.0

@export_group("Dash")
@export var dash_distancia := 300.0
@export var dash_duracion := 0.07
@export var dash_cargas := 1
## Segundos para recuperar cada dash.
@export var dash_recarga := 2.5
## Segundos sin recibir daño después del dash.
@export var dash_invulnerable := 0.12
## Copias del personaje que deja por el camino.
@export var dash_fantasmas := 5

@export_group("Vida")
@export var vida_maxima := 100
## Segundos sin poder recibir otro golpe.
@export var invulnerable := 0.6
## Tamaño del cuerpo para los proyectiles.
@export var radio_cuerpo := 24.0
