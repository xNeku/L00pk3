class_name ArmaEncadenada
extends Node2D
## Base de todas las armas: mueve la cadena, detecta golpes y la dibuja.
## Cada arma es una escena heredada de arma_encadenada.tscn con su ArmaDatos.
## La zona que golpea es la línea que une, en orden, los Marker2D de Cabeza/Filo.

signal golpe_dado(golpe: Golpe)
## El arma pide que el jugador corra más durante un rato.
signal velocidad_concedida(multiplicador: float, duracion: float)

## Velocidad de giro (px/s) a partir de la que la hoja se da la vuelta.
const VELOCIDAD_VOLTEO := 300.0
const DURACION_VOLTEO := 0.1
## El tirón del dash se recorta a esta velocidad para que la cadena no se descontrole.
const VELOCIDAD_ANCLA_MAXIMA := 900.0

@export var datos: ArmaDatos

## Punto (global) del que se ve salir la cadena. La física usa la posición de este nodo.
var mano := Vector2.INF
## Fuerza actual, de 0 a 1.
var fuerza := 0.0
## De 0 a 1: sube al pegar y se pierde al dejar de hacerlo.
var carga := 0.0

var _cadena := SimuladorCadena.new()
var _ancla := Vector2.ZERO
var _velocidad_ancla := Vector2.ZERO
var _angulo := 0.0
var _reloj := 0.0
var _lado := 1.0
var _volteo := 1.0
var _tamano := 1.0
var _sin_pegar := 0.0
## Golpeable (id) -> momento en que se le puede volver a dar.
var _esperas: Dictionary[int, float] = {}
var _esperas_filo: Dictionary[int, float] = {}

@onready var _contorno: Line2D = $Contorno
@onready var _eslabones: Line2D = $Eslabones
@onready var _estela: Line2D = $Estela
@onready var _cabeza: Node2D = $Cabeza
@onready var _filo: Node2D = $Cabeza/Filo
@onready var _ancho_estela := _estela.width


func _ready() -> void:
	_ancla = global_position
	_cadena.iniciar(_ancla, datos)
	_angulo = Vector2.DOWN.angle()


func rapidez() -> float:
	return _cadena.velocidad_cabeza().length()


func _physics_process(delta: float) -> void:
	if _cadena.puntos.size() != datos.eslabones + 1:
		_cadena.iniciar(global_position, datos)

	var ancla_anterior := _ancla
	_ancla = global_position
	_velocidad_ancla = (_ancla - ancla_anterior) / delta
	_actualizar_carga(delta)
	_preparar(delta)
	_cadena.impulsar(_velocidad_ancla.limit_length(VELOCIDAD_ANCLA_MAXIMA), delta, datos)

	var objetivos := get_tree().get_nodes_in_group(Golpeable.GRUPO)
	var h := delta / datos.subpasos
	for i in datos.subpasos:
		_reloj += h
		_cadena.paso(ancla_anterior.lerp(_ancla, float(i + 1) / datos.subpasos), h, datos)
		_orientar(h)
		_buscar_golpes(objetivos)

	fuerza = datos.fuerza(rapidez())
	if datos.voltear_con_giro:
		_voltear(delta)
	_cabeza.scale = Vector2(_tamano, _tamano * _volteo)
	_dibujar()


## Antes de cada tick de física: aquí cada arma aplica su efecto.
func _preparar(_delta: float) -> void:
	pass


## Después de cada golpe.
func _tras_golpe(_golpe: Golpe, _objetivo: Golpeable) -> void:
	pass


## Hacia dónde apunta la hoja. Por defecto, sigue a la cadena.
func _direccion_hoja() -> Vector2:
	return _cadena.cabeza() - _cadena.puntos[maxi(0, _cadena.puntos.size() - 4)]


func _actualizar_carga(delta: float) -> void:
	_sin_pegar += delta
	if _sin_pegar > datos.espera_carga:
		carga = move_toward(carga, 0.0, datos.perdida_carga * delta)


func _orientar(h: float) -> void:
	var brazo := _direccion_hoja()
	if brazo.length_squared() > 16.0:
		_angulo = lerp_angle(_angulo, brazo.angle(), 1.0 - exp(-datos.giro_hoja * h))
	_cabeza.global_position = _cadena.cabeza()
	_cabeza.rotation = _angulo - global_rotation


func _voltear(delta: float) -> void:
	var brazo := (_cadena.cabeza() - _ancla).normalized()
	var giro := brazo.cross(_cadena.velocidad_cabeza() - _velocidad_ancla)
	if absf(giro) > VELOCIDAD_VOLTEO:
		_lado = signf(giro)
	_volteo = move_toward(_volteo, _lado, 2.0 * delta / DURACION_VOLTEO)


## Puntos del filo en coordenadas del mundo.
func _puntos_filo() -> PackedVector2Array:
	var puntos := PackedVector2Array()
	for marca: Node2D in _filo.get_children():
		puntos.append(marca.global_position)
	return puntos


func _contacto_mas_cercano(puntos: PackedVector2Array, centro: Vector2) -> Vector2:
	var mejor := puntos[0]
	for i in puntos.size() - 1:
		var punto := Geometry2D.get_closest_point_to_segment(centro, puntos[i], puntos[i + 1])
		if punto.distance_squared_to(centro) < mejor.distance_squared_to(centro):
			mejor = punto
	return mejor


func _buscar_golpes(objetivos: Array[Node]) -> void:
	# Con los subpasos la hoja avanza pocos píxeles cada vez: no se salta a nadie.
	var todo := _puntos_filo()
	# El primer tramo (Enganche -> Base) es el mango; el resto, el filo.
	var filo := todo.slice(1)
	var hay_mango := datos.multiplicador_filo != 1.0
	for nodo in objetivos:
		var objetivo := nodo as Golpeable
		if objetivo == null:
			continue
		var centro := objetivo.global_position
		var alcance := objetivo.radio + datos.grosor_filo * _tamano
		var en_filo := true
		var contacto := _contacto_mas_cercano(filo if hay_mango else todo, centro)
		if hay_mango and contacto.distance_to(centro) > alcance:
			en_filo = false
			contacto = _contacto_mas_cercano(todo, centro)
		if contacto.distance_to(centro) > alcance:
			continue
		# Un toque con el mango no impide que el filo pegue justo después.
		var esperas := _esperas_filo if en_filo else _esperas
		if esperas.get(objetivo.get_instance_id(), 0.0) > _reloj:
			continue
		_golpear(objetivo, contacto, _cadena.velocidad_cabeza() - objetivo.velocidad, en_filo)


func _golpear(objetivo: Golpeable, contacto: Vector2, velocidad: Vector2, en_filo: bool) -> void:
	var id := objetivo.get_instance_id()
	if not _esperas.has(id):
		objetivo.tree_exited.connect(_olvidar.bind(id), CONNECT_ONE_SHOT)
	_esperas[id] = _reloj + datos.espera_por_objetivo
	if en_filo:
		_esperas_filo[id] = _esperas[id]

	var golpe := Golpe.new()
	golpe.velocidad = velocidad
	golpe.fuerza = datos.fuerza(velocidad.length())
	golpe.dano = datos.dano(golpe.fuerza)
	if en_filo:
		golpe.dano = roundi(golpe.dano * datos.multiplicador_filo)
	golpe.posicion = contacto
	golpe.critico = en_filo and _es_critico(objetivo)
	if golpe.critico:
		golpe.dano = roundi(golpe.dano * datos.multiplicador_critico)
	_cadena.frenar_cabeza(datos.perdida_por_golpe / datos.peso)
	objetivo.recibir(golpe)
	carga = minf(1.0, carga + datos.carga_por_golpe)
	_sin_pegar = 0.0
	_tras_golpe(golpe, objetivo)
	golpe_dado.emit(golpe)


func _es_critico(objetivo: Golpeable) -> bool:
	if datos.radio_critico <= 0.0:
		return false
	var punta := _puntos_filo()[-1]
	return punta.distance_to(objetivo.global_position) < objetivo.radio + datos.radio_critico * _tamano


func _olvidar(id: int) -> void:
	_esperas.erase(id)
	_esperas_filo.erase(id)


func _dibujar() -> void:
	# La cadena nace en la mano y se junta con la física a lo largo de los primeros eslabones.
	var desfase := mano - _ancla if mano.is_finite() else Vector2.ZERO
	var ultimo := _cadena.puntos.size() - 1
	var trazo := PackedVector2Array()
	trazo.resize(ultimo + 1)
	for i in ultimo + 1:
		var peso_mano := 1.0 - float(i) / ultimo
		trazo[i] = to_local(_cadena.puntos[i] + desfase * peso_mano * peso_mano)
	_contorno.points = trazo
	_eslabones.points = trazo

	if datos.color_por_fuerza:
		_cabeza.modulate = datos.color_por_fuerza.sample(fuerza)
	_dibujar_estela()
	# Delante o detrás del jugador según qué lado ocupe el arma.
	z_index = 1 if _cadena.cabeza().y > _ancla.y else -1


func _dibujar_estela() -> void:
	# El nodo Estela es top_level: sus puntos están en coordenadas del mundo.
	var filo := _puntos_filo()
	_estela.add_point(filo[-2].lerp(filo[-1], 0.6))
	while _estela.get_point_count() > datos.puntos_estela:
		_estela.remove_point(0)
	_estela.width = _ancho_estela * _tamano
	_estela.modulate = Color(_cabeza.modulate, fuerza)
