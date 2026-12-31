extends Node2D
## Al morir, vuelta a empezar.


func _on_jugador_murio() -> void:
	get_tree().reload_current_scene.call_deferred()
