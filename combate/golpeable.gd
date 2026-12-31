class_name Golpeable
extends Node2D
## Componente: añádelo a cualquier escena que un arma pueda golpear.

signal golpeado(golpe: Golpe)

const GRUPO := &"golpeables"

@export var radio := 30.0

## La actualiza el dueño si se mueve: el daño usa la velocidad relativa.
var velocidad := Vector2.ZERO


func _enter_tree() -> void:
	add_to_group(GRUPO)


func recibir(golpe: Golpe) -> void:
	golpeado.emit(golpe)
