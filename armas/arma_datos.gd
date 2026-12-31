class_name ArmaDatos
extends Resource
## Todos los valores de un arma encadenada. Se pueden cambiar con el juego en marcha.

@export var nombre := ""

@export_group("Cadena")
@export_range(40.0, 800.0, 1.0, "suffix:px") var largo := 230.0
@export_range(2, 40) var eslabones := 12
@export_range(0.01, 2.0) var peso_eslabon := 0.1
## Freno de los eslabones sueltos, por segundo.
@export var rozamiento_eslabones := 4.0

@export_group("Peso y latigazo")
## Más peso: conserva mejor la velocidad y los golpes la frenan menos.
@export_range(0.1, 10.0) var peso := 1.0
## Freno del arma por segundo, repartido entre el peso.
@export var rozamiento := 0.9
## Empuje extra de lado cuando el jugador cambia de velocidad o dirección. 0 = física pura.
@export_range(0.0, 3.0) var latigazo := 0.6
@export var velocidad_tope := 2600.0
## Rapidez con la que la hoja se alinea con la cadena.
@export var giro_hoja := 30.0
## Para hojas con un solo lado: les da la vuelta para que el filo vaya siempre por delante.
@export var voltear_con_giro := false

@export_group("Giro")
## Correr en curva hace girar el arma. Vueltas del arma por cada vuelta del jugador.
@export_range(0.0, 3.0) var ganancia_giro := 1.2
## Rapidez con la que el arma coge ese giro. 0 = física pura.
@export var agarre_giro := 5.0
## Rapidez con la que se nota que el jugador empieza o deja de girar.
@export var respuesta_giro := 6.0
@export var giro_maximo := 9.0

@export_group("Daño")
## Cualquier contacto daña. Hasta esta velocidad hace el daño mínimo.
@export var velocidad_minima := 250.0
## A partir de esta velocidad hace el daño máximo.
@export var velocidad_maxima := 1900.0
@export var dano_minimo := 5.0
@export var dano_maximo := 100.0
## El filo multiplica el daño por esto; el mango hace el daño normal. 1 = pega igual en todas partes.
@export var multiplicador_filo := 1.0
## Reparto del daño entre la velocidad mínima (0) y la máxima (1).
@export var curva_dano: Curve
@export var grosor_filo := 12.0
## Segundos hasta poder golpear otra vez al mismo objetivo.
@export var espera_por_objetivo := 0.25
## Parte de la velocidad que se pierde en cada golpe, repartida entre el peso.
@export_range(0.0, 1.0) var perdida_por_golpe := 0.06

@export_group("Crítico")
## Distancia a la punta en la que el golpe es crítico. 0 = el arma no hace críticos.
@export var radio_critico := 0.0
@export var multiplicador_critico := 2.0

@export_group("Carga")
## Cuánto se carga el arma con cada golpe, de 0 a 1. Cada arma usa la carga a su manera.
@export_range(0.0, 1.0) var carga_por_golpe := 0.0
## Segundos sin pegar hasta que empieza a perderla.
@export var espera_carga := 1.5
## Carga que pierde por segundo.
@export var perdida_carga := 0.25

@export_group("Jugador")
## Dashes de más que da llevar esta arma.
@export var dash_extra := 0

@export_group("Aspecto")
## Color de la hoja según la fuerza (0 a 1).
@export var color_por_fuerza: Gradient
@export var puntos_estela := 14
@export_group("Simulación")
@export_range(1, 16) var subpasos := 4
@export_range(1, 20) var iteraciones := 6


## Fuerza de 0 a 1 para una velocidad.
func fuerza(rapidez: float) -> float:
	return clampf(inverse_lerp(velocidad_minima, velocidad_maxima, rapidez), 0.0, 1.0)


func dano(fuerza_golpe: float) -> int:
	var reparto := curva_dano.sample(fuerza_golpe) if curva_dano else fuerza_golpe
	return roundi(lerpf(dano_minimo, dano_maximo, reparto))
