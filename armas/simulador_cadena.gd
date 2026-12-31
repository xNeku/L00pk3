class_name SimuladorCadena
extends RefCounted
## Física de la cadena, sin nodos ni joints.
## El punto 0 es el enganche al jugador y el último es el arma.
## Cada tramo limita la distancia máxima, así que la cadena puede ir floja pero no estirarse.

const VELOCIDAD_MINIMA_GIRO := 40.0

var puntos := PackedVector2Array()
var velocidades := PackedVector2Array()

# Efectos temporales de cada arma sobre la física.
var multiplicador_giro := 1.0
var multiplicador_rozamiento := 1.0
## El arma sigue girando sola al menos a este ritmo (rad/s), aunque el jugador no gire.
var giro_sostenido := 0.0
## Cadena que se suelta de más, por ejemplo al lanzar el arma.
var largo_extra := 0.0

var _previos := PackedVector2Array()
var _velocidad_ancla := Vector2.ZERO
## Ritmo (rad/s, suavizado) al que el jugador está curvando su recorrido.
var _giro := 0.0


func iniciar(ancla: Vector2, datos: ArmaDatos) -> void:
	var total := datos.eslabones + 1
	puntos.resize(total)
	velocidades.resize(total)
	velocidades.fill(Vector2.ZERO)
	for i in total:
		puntos[i] = ancla + Vector2.DOWN * (datos.largo * 0.6 * i / datos.eslabones)
	_previos = puntos.duplicate()
	_velocidad_ancla = Vector2.ZERO
	_giro = 0.0


func cabeza() -> Vector2:
	return puntos[-1]


func velocidad_cabeza() -> Vector2:
	return velocidades[-1]


func acelerar_cabeza(cantidad: float) -> void:
	velocidades[-1] += velocidades[-1].normalized() * cantidad


func fijar_velocidad_cabeza(velocidad: Vector2) -> void:
	velocidades[-1] = velocidad


func frenar_cabeza(parte: float) -> void:
	velocidades[-1] *= 1.0 - clampf(parte, 0.0, 1.0)


## Una vez por tick, antes de los pasos: convierte el movimiento del jugador en impulso.
func impulsar(velocidad_ancla: Vector2, delta: float, datos: ArmaDatos) -> void:
	var anterior := _velocidad_ancla
	_velocidad_ancla = velocidad_ancla
	_medir_giro(anterior, velocidad_ancla, delta, datos)
	var brazo := cabeza() - puntos[0]
	if brazo.length() < 1.0:
		return
	_aplicar_latigazo(velocidad_ancla - anterior, brazo, datos)
	_aplicar_giro(brazo, delta, datos)


func _medir_giro(antes: Vector2, ahora: Vector2, delta: float, datos: ArmaDatos) -> void:
	var medido := 0.0
	if antes.length() > VELOCIDAD_MINIMA_GIRO and ahora.length() > VELOCIDAD_MINIMA_GIRO:
		medido = antes.angle_to(ahora) / delta
	_giro = lerpf(_giro, medido, 1.0 - exp(-datos.respuesta_giro * delta))
	_giro = clampf(_giro, -datos.giro_maximo, datos.giro_maximo)


## Refuerza el tirón lateral al cambiar de velocidad, solo con la cadena tensa.
func _aplicar_latigazo(cambio: Vector2, brazo: Vector2, datos: ArmaDatos) -> void:
	var tension := clampf(brazo.length() / datos.largo, 0.0, 1.0)
	var lateral := cambio - cambio.project(brazo)
	velocidades[-1] -= lateral * datos.latigazo * tension * tension


## Correr en curva hace girar el arma en el mismo sentido y la empuja hacia fuera.
func _aplicar_giro(brazo: Vector2, delta: float, datos: ArmaDatos) -> void:
	var fuera := brazo.normalized()
	var relativa := velocidades[-1] - _velocidad_ancla
	var giro := _giro
	if absf(giro) < giro_sostenido:
		giro = giro_sostenido * (1.0 if fuera.cross(relativa) >= 0.0 else -1.0)
	var tangente := fuera.orthogonal() * -signf(giro)
	var actual := relativa.dot(tangente)
	var deseada := absf(giro) * datos.largo * datos.ganancia_giro * multiplicador_giro
	if actual < deseada:
		velocidades[-1] += tangente * (deseada - actual) * (1.0 - exp(-datos.agarre_giro * delta))
	velocidades[-1] += fuera * giro * giro * datos.largo * delta


func paso(ancla: Vector2, h: float, datos: ArmaDatos) -> void:
	var ultimo := puntos.size() - 1
	var tramo := (datos.largo + largo_extra) / ultimo
	var freno_eslabon := exp(-datos.rozamiento_eslabones * h)
	var freno_arma := exp(-datos.rozamiento * multiplicador_rozamiento / datos.peso * h)

	_previos[0] = puntos[0]
	puntos[0] = ancla
	for i in range(1, ultimo + 1):
		_previos[i] = puntos[i]
		puntos[i] += velocidades[i] * (freno_arma if i == ultimo else freno_eslabon) * h

	var inverso_eslabon := 1.0 / datos.peso_eslabon
	var inverso_arma := 1.0 / datos.peso
	for _iteracion in datos.iteraciones:
		# Ningún punto puede alejarse del enganche más que su trozo de cadena.
		for i in range(1, ultimo + 1):
			puntos[i] = ancla + (puntos[i] - ancla).limit_length(tramo * i)
		for i in ultimo:
			var separacion := puntos[i + 1] - puntos[i]
			var distancia := separacion.length()
			if distancia <= tramo:
				continue
			var inverso_a := 0.0 if i == 0 else inverso_eslabon
			var inverso_b := inverso_arma if i + 1 == ultimo else inverso_eslabon
			var ajuste := separacion * ((distancia - tramo) / distancia / (inverso_a + inverso_b))
			puntos[i] += ajuste * inverso_a
			puntos[i + 1] -= ajuste * inverso_b

	for i in range(ultimo + 1):
		velocidades[i] = (puntos[i] - _previos[i]) / h
	velocidades[-1] = velocidades[-1].limit_length(datos.velocidad_tope)
