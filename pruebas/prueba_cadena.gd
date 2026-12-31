extends SceneTree
## Pruebas de la física de la cadena, sin ventana:
##   godot --headless --path . -s res://pruebas/prueba_cadena.gd

const TICKS := 120
const SEGUNDOS := 6.0

var _fallos := 0


func _init() -> void:
	for arma: String in ["espada", "guadana", "kunai"]:
		_probar(load("res://armas/%s/%s.tres" % [arma, arma]))
	print("FALLOS: %d" % _fallos if _fallos else "TODO BIEN")
	quit(1 if _fallos else 0)


func _probar(datos: ArmaDatos) -> void:
	print("\n== %s" % datos.nombre)
	var recta := _simular(datos, func(_t: float) -> Vector2: return Vector2.RIGHT)
	var circulos := _simular(datos, func(t: float) -> Vector2: return Vector2.from_angle(t * 5.0))
	var amplios := _simular(datos, func(t: float) -> Vector2: return Vector2.from_angle(t * -2.5))
	# Círculo con teclado: ocho direcciones a saltos.
	var teclado := _simular(datos, func(t: float) -> Vector2:
		return Vector2.from_angle(floorf(t / 0.16) * PI / 4.0))
	var zigzag := _simular(datos, func(t: float) -> Vector2:
		return Vector2(1.0 if fmod(t, 0.8) < 0.4 else -1.0, 0.35).normalized())
	var esquinas := _simular(datos, func(t: float) -> Vector2:
		return Vector2.from_angle(floorf(t / 0.35) * PI / 2.0))
	var azar := _simular(datos, func(t: float) -> Vector2:
		return Vector2.from_angle(float(hash(floori(t / 0.1)) % 628) / 100.0))

	print("caso       media  pico   estirón máx.")
	for caso: Array in [["recta", recta], ["círculos", circulos], ["amplios", amplios],
			["teclado", teclado], ["zigzag", zigzag],
			["esquinas", esquinas], ["azar", azar]]:
		var r: Dictionary = caso[1]
		print("%-9s %6d %6d   %.3f" % [caso[0], r.media, r.pico, r.estiron])
		_comprobar(r.estiron < 1.05, "%s: la cadena se estira" % caso[0])
		_comprobar(is_finite(r.pico), "%s: la simulación explota" % caso[0])
	_comprobar(datos.dano(datos.fuerza(0.0)) > 0, "parada también debe dañar")
	_comprobar(circulos.media > recta.final * 2.0, "en círculos debería pegar bastante más que en recta")
	_comprobar(teclado.media > recta.final * 2.0,
			"en círculos con teclado debería pegar bastante más que en recta")
	_comprobar(datos.dano(1.0) > datos.dano(0.5) and datos.dano(0.5) > datos.dano(0.0),
			"más velocidad debe dar más daño")


func _comprobar(correcto: bool, mensaje: String) -> void:
	if not correcto:
		_fallos += 1
		printerr("FALLO  " + mensaje)


func _simular(datos: ArmaDatos, direccion: Callable) -> Dictionary:
	var jugador: JugadorDatos = load("res://jugador/jugador_datos.tres")
	var cadena := SimuladorCadena.new()
	var ancla := Vector2.ZERO
	var velocidad := Vector2.ZERO
	var delta := 1.0 / TICKS
	var h := delta / datos.subpasos
	var suma := 0.0
	var pico := 0.0
	var estiron := 0.0
	var total := int(SEGUNDOS * TICKS)
	cadena.iniciar(ancla, datos)
	for tick in total:
		velocidad = velocidad.move_toward(
				direccion.call(tick * delta) * jugador.velocidad_maxima, jugador.aceleracion * delta)
		cadena.impulsar(velocidad, delta, datos)
		for i in datos.subpasos:
			ancla += velocidad * h
			cadena.paso(ancla, h, datos)
		var rapidez := cadena.velocidad_cabeza().length()
		suma += rapidez
		pico = maxf(pico, rapidez)
		var largo := 0.0
		for i in datos.eslabones:
			largo += cadena.puntos[i].distance_to(cadena.puntos[i + 1])
		estiron = maxf(estiron, largo / datos.largo)
	return {media = suma / total, pico = pico, estiron = estiron,
			final = cadena.velocidad_cabeza().length()}
