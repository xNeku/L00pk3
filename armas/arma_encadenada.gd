class_name ArmaEncadenada
extends Node2D
## Base de todas las armas: mueve la cadena, detecta golpes y la dibuja.
## Cada arma es una escena heredada de arma_encadenada.tscn con su ArmaDatos.

signal golpe_dado(golpe: Golpe)

@export var datos: ArmaDatos

## Punto (global) del que se ve salir la cadena. La física usa la posición de este nodo.
var mano := Vector2.INF
## Fuerza actual, de 0 a 1.
var fuerza := 0.0

var _cadena := SimuladorCadena.new()
var _ancla := Vector2.ZERO
var _angulo := 0.0
var _reloj := 0.0
## Golpeable (id) -> momento en que se le puede volver a dar.
var _esperas: Dictionary[int, float] = {}

@onready var _contorno: Line2D = $Contorno
@onready var _eslabones: Line2D = $Eslabones
@onready var _estela: Line2D = $Estela
@onready var _cabeza: Node2D = $Cabeza
@onready var _filo_base: Marker2D = $Cabeza/FiloBase
@onready var _filo_punta: Marker2D = $Cabeza/FiloPunta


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
	_cadena.impulsar((_ancla - ancla_anterior) / delta, delta, datos)

	var objetivos := get_tree().get_nodes_in_group(Golpeable.GRUPO)
	var h := delta / datos.subpasos
	for i in datos.subpasos:
		_reloj += h
		_cadena.paso(ancla_anterior.lerp(_ancla, float(i + 1) / datos.subpasos), h, datos)
		_orientar(h)
		_buscar_golpes(objetivos)

	fuerza = datos.fuerza(rapidez())
	_dibujar()


func _orientar(h: float) -> void:
	var desde := _cadena.puntos[maxi(0, _cadena.puntos.size() - 4)]
	var brazo := _cadena.cabeza() - desde
	if brazo.length_squared() > 16.0:
		_angulo = lerp_angle(_angulo, brazo.angle(), 1.0 - exp(-datos.giro_hoja * h))
	_cabeza.global_position = _cadena.cabeza()
	_cabeza.global_rotation = _angulo


func _buscar_golpes(objetivos: Array[Node]) -> void:
	# Con los subpasos la hoja avanza pocos píxeles cada vez: no se salta a nadie.
	var base := _filo_base.global_position
	var punta := _filo_punta.global_position
	for nodo in objetivos:
		var objetivo := nodo as Golpeable
		if objetivo == null:
			continue
		var centro := objetivo.global_position
		var contacto := Geometry2D.get_closest_point_to_segment(centro, base, punta)
		var alcance := objetivo.radio + datos.grosor_filo
		if contacto.distance_squared_to(centro) > alcance * alcance:
			continue
		if _esperas.get(objetivo.get_instance_id(), 0.0) > _reloj:
			continue
		var velocidad := _cadena.velocidad_cabeza() - objetivo.velocidad
		if velocidad.length() < datos.velocidad_minima:
			continue
		_golpear(objetivo, contacto, velocidad)


func _golpear(objetivo: Golpeable, contacto: Vector2, velocidad: Vector2) -> void:
	var id := objetivo.get_instance_id()
	if not _esperas.has(id):
		objetivo.tree_exited.connect(_olvidar.bind(id), CONNECT_ONE_SHOT)
	_esperas[id] = _reloj + datos.espera_por_objetivo

	var golpe := Golpe.new()
	golpe.velocidad = velocidad
	golpe.fuerza = datos.fuerza(velocidad.length())
	golpe.dano = datos.dano(golpe.fuerza)
	golpe.posicion = contacto
	_cadena.frenar_cabeza(datos.perdida_por_golpe / datos.peso)
	objetivo.recibir(golpe)
	golpe_dado.emit(golpe)


func _olvidar(id: int) -> void:
	_esperas.erase(id)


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
	_estela.add_point(_filo_base.global_position.lerp(_filo_punta.global_position, 0.6))
	while _estela.get_point_count() > datos.puntos_estela:
		_estela.remove_point(0)
	_estela.modulate = Color(_cabeza.modulate, fuerza)
