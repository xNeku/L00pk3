extends ArmaEncadenada
## Cuanto más impacta, más se impulsa. Matar da velocidad al jugador.


func _preparar(_delta: float) -> void:
	var valores := datos as EspadaDatos
	_cadena.multiplicador_giro = lerpf(1.0, valores.giro_con_carga, carga)
	_cadena.multiplicador_rozamiento = lerpf(1.0, valores.rozamiento_con_carga, carga)
	_cadena.giro_sostenido = valores.giro_sostenido * carga


func _tras_golpe(golpe: Golpe, _objetivo: Golpeable) -> void:
	var valores := datos as EspadaDatos
	_cadena.acelerar_cabeza(valores.empuje_por_golpe)
	if golpe.mortal:
		velocidad_concedida.emit(valores.velocidad_al_matar, valores.duracion_velocidad)
