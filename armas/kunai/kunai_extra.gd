class_name KunaiExtra
extends Node2D
## Kunai suelto: vuela recto, da al siguiente enemigo y desaparece.

signal golpe_dado(golpe: Golpe)

@export var radio := 14.0

var _direccion := Vector2.RIGHT
var _velocidad := 0.0
var _recorrido := 0.0
var _dano := 0
var _fuerza := 0.0
var _perforaciones := 0
## Ids de los que ya no puede golpear, empezando por el que lo ha disparado.
var _golpeados: Array[int] = []

@onready var _punta: Marker2D = $Punta


func disparar(origen: Golpe, direccion: Vector2, golpeado: Golpeable, valores: KunaiDatos) -> void:
	global_position = origen.posicion
	rotation = direccion.angle()
	_direccion = direccion
	_velocidad = valores.velocidad_extra
	_recorrido = valores.alcance_extra
	_dano = roundi(origen.dano * valores.dano_extra)
	_fuerza = origen.fuerza
	_perforaciones = valores.perforaciones
	_golpeados = [golpeado.get_instance_id()]


func _physics_process(delta: float) -> void:
	var antes := global_position
	position += _direccion * _velocidad * delta
	_recorrido -= _velocidad * delta
	for nodo in get_tree().get_nodes_in_group(Golpeable.GRUPO):
		var objetivo := nodo as Golpeable
		if objetivo == null or objetivo.get_instance_id() in _golpeados:
			continue
		var contacto := Geometry2D.get_closest_point_to_segment(
				objetivo.global_position, antes, _punta.global_position)
		if contacto.distance_to(objetivo.global_position) > objetivo.radio + radio:
			continue
		_golpear(objetivo, contacto)
		if _perforaciones < 0:
			break
	if _perforaciones < 0 or _recorrido <= 0.0:
		queue_free()


func _golpear(objetivo: Golpeable, contacto: Vector2) -> void:
	_golpeados.append(objetivo.get_instance_id())
	_perforaciones -= 1
	var golpe := Golpe.new()
	golpe.dano = _dano
	golpe.fuerza = _fuerza
	golpe.velocidad = _direccion * _velocidad
	golpe.posicion = contacto
	objetivo.recibir(golpe)
	golpe_dado.emit(golpe)
