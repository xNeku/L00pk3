extends ArmaEncadenada
## Crece cuanto más pega seguido. El pico hace crítico (ver Crítico en sus datos).


func _preparar(delta: float) -> void:
	var valores := datos as GuadanaDatos
	var objetivo := lerpf(1.0, valores.tamano_con_carga, carga)
	_tamano = lerpf(_tamano, objetivo, 1.0 - exp(-valores.rapidez_tamano * delta))
