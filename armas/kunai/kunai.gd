extends ArmaEncadenada
## Al impactar, a veces dispara un kunai extra en la dirección del golpe.

@export var kunai_extra: PackedScene


func _tras_golpe(golpe: Golpe, objetivo: Golpeable) -> void:
	var valores := datos as KunaiDatos
	if golpe.velocidad.is_zero_approx() or randf() >= valores.probabilidad:
		return
	var extra := kunai_extra.instantiate() as KunaiExtra
	# Junto al jugador, no dentro: así no le arrastra el movimiento.
	get_parent().add_sibling(extra)
	extra.golpe_dado.connect(golpe_dado.emit)
	extra.disparar(golpe, _apuntar(golpe, objetivo), objetivo, valores)


## Dirección del golpe, corregida hacia el enemigo más cercano que tenga delante.
func _apuntar(golpe: Golpe, golpeado: Golpeable) -> Vector2:
	var valores := datos as KunaiDatos
	var direccion := golpe.velocidad.normalized()
	var mejor := direccion
	var mas_cerca := valores.alcance_extra
	for nodo in get_tree().get_nodes_in_group(Golpeable.GRUPO):
		var candidato := nodo as Golpeable
		if candidato == null or candidato == golpeado:
			continue
		var hacia := candidato.global_position - golpe.posicion
		if absf(direccion.angle_to(hacia)) > deg_to_rad(valores.angulo_busqueda):
			continue
		if hacia.length() < mas_cerca:
			mas_cerca = hacia.length()
			mejor = hacia.normalized()
	return mejor
