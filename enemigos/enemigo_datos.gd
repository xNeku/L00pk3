class_name EnemigoDatos
extends Resource
## Valores de un enemigo.

@export var nombre := ""
@export var vida := 30
@export var velocidad := 200.0
## Cuánto espacio ocupa: los demás enemigos se apartan a esta distancia.
@export var radio_cuerpo := 28.0
## Velocidad con la que se aparta de los demás cuando se pisan.
@export var fuerza_separacion := 420.0

@export_group("Ataque")
@export var dano := 10
## Empieza a atacar cuando el jugador está a esta distancia.
@export var distancia_ataque := 120.0
## Diferencia máxima de altura con el jugador para atacar. 0 = da igual.
@export var altura_ataque := 0.0
## Se coloca a este lado del jugador en vez de ir hacia él. 0 = va directo.
@export var desvio_lateral := 0.0
## Segundos entre un ataque y el siguiente.
@export var descanso := 1.0
## Mientras descansa se aleja del jugador hasta esta distancia. 0 = no se retira.
@export var distancia_retirada := 0.0

@export_group("Al recibir golpes")
## Parte de la velocidad del arma con la que sale empujado.
@export_range(0.0, 1.0) var empuje := 0.25
@export var recuperacion_empuje := 9.0

@export_group("Aspecto")
## Grados que se inclina a cada lado al andar.
@export var bamboleo := 0.0
@export var ritmo_bamboleo := 1.5
