class_name GeneradorEnemigos
extends Node
## Mantiene unos cuantos enemigos vivos para probar. No son las oleadas definitivas.

@export var enemigos: Array[PackedScene]
## Nodo (con y-sort) donde aparecen.
@export var destino: Node2D
@export var jugador: Jugador
@export var maximo := 14
@export var intervalo := 0.9
@export var distancia_minima := 650.0
@export var zona := Rect2(-1560, -940, 3120, 1890)

var _espera := 1.5


func _physics_process(delta: float) -> void:
	_espera -= delta
	if _espera > 0.0 or enemigos.is_empty():
		return
	_espera = intervalo
	if get_tree().get_node_count_in_group(Enemigo.GRUPO) < maximo:
		_crear()


func _crear() -> void:
	var lugar := Vector2.ZERO
	for _intento in 12:
		lugar = zona.position + Vector2(randf(), randf()) * zona.size
		if lugar.distance_to(jugador.global_position) >= distancia_minima:
			break
	var enemigo := enemigos.pick_random().instantiate() as Enemigo
	enemigo.position = lugar
	enemigo.zona = zona
	destino.add_child(enemigo)
