extends ArmaEncadenada
## Al impactar puede lanzarse en la dirección del golpe, dar al siguiente y volver.

enum Estado { COLGANDO, LANZADO, VOLVIENDO }

const VELOCIDAD_AL_LLEGAR := 0.4

var _estado := Estado.COLGANDO
var _direccion := Vector2.RIGHT
var _dados := 0


func _preparar(delta: float) -> void:
	var valores := datos as KunaiDatos
	match _estado:
		Estado.LANZADO:
			_cadena.fijar_velocidad_cabeza(_direccion * valores.velocidad_lanzado)
			# Suelta la cadena justa para que vaya siempre tensa.
			var distancia := _cadena.cabeza().distance_to(_ancla)
			_cadena.largo_extra = maxf(_cadena.largo_extra,
					distancia + valores.velocidad_lanzado * delta - datos.largo)
			if distancia >= valores.alcance:
				_estado = Estado.VOLVIENDO
		Estado.VOLVIENDO:
			_cadena.largo_extra = move_toward(
					_cadena.largo_extra, 0.0, valores.velocidad_vuelta * delta)
			if _cadena.largo_extra == 0.0:
				_estado = Estado.COLGANDO
				_cadena.frenar_cabeza(1.0 - VELOCIDAD_AL_LLEGAR)


func _tras_golpe(golpe: Golpe, objetivo: Golpeable) -> void:
	var valores := datos as KunaiDatos
	if _estado == Estado.LANZADO:
		_dados += 1
		if _dados > valores.perforaciones:
			_estado = Estado.VOLVIENDO
	elif _estado == Estado.COLGANDO and randf() < valores.probabilidad:
		_lanzar(golpe.velocidad.normalized(), objetivo)


func _lanzar(direccion: Vector2, golpeado: Golpeable) -> void:
	if direccion.is_zero_approx():
		return
	var valores := datos as KunaiDatos
	_estado = Estado.LANZADO
	_dados = 0
	_direccion = direccion
	# El que acaba de recibir no cuenta como siguiente.
	var id := golpeado.get_instance_id()
	_esperas[id] = _reloj + valores.alcance / valores.velocidad_lanzado
	_esperas_filo[id] = _esperas[id]

	var mas_cerca := valores.alcance
	for nodo in get_tree().get_nodes_in_group(Golpeable.GRUPO):
		var candidato := nodo as Golpeable
		if candidato == null or candidato == golpeado:
			continue
		var hacia := candidato.global_position - _cadena.cabeza()
		if candidato.global_position.distance_to(_ancla) > valores.alcance:
			continue
		if absf(direccion.angle_to(hacia)) > deg_to_rad(valores.angulo_busqueda):
			continue
		if hacia.length() < mas_cerca:
			mas_cerca = hacia.length()
			_direccion = hacia.normalized()


func _direccion_hoja() -> Vector2:
	return _direccion * 100.0 if _estado == Estado.LANZADO else super()
