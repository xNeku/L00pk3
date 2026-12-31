extends CanvasLayer
## Panel de pruebas: velocidad del arma y golpes, para ajustar las sensaciones.

@export var jugador: Jugador

var _mejor := 0

@onready var _vida: Label = %Vida
@onready var _barra: ProgressBar = %Barra
@onready var _velocidad: Label = %Velocidad
@onready var _estado: Label = %Estado
@onready var _golpes: Label = %Golpes


func _process(_delta: float) -> void:
	_vida.text = "Vida: %d" % jugador.vida
	var arma := jugador.arma
	_barra.value = arma.fuerza
	_estado.text = "Dash: %d / %d" % [jugador.dashes, jugador.dashes_maximos()]
	_estado.text += "    Movimiento: %d / %d" % [jugador.velocity.length(), jugador.datos.umbral_correr]
	if arma.datos.carga_por_golpe > 0.0:
		_estado.text += "    Carga: %d %%" % roundi(arma.carga * 100.0)
	if arma.datos.color_por_fuerza:
		_barra.modulate = arma.datos.color_por_fuerza.sample(arma.fuerza)
	_velocidad.text = "%s: %d px/s" % [arma.datos.nombre, arma.rapidez()]


func al_golpear(golpe: Golpe) -> void:
	_mejor = maxi(_mejor, golpe.dano)
	_golpes.text = "Último golpe: %d   Mejor: %d" % [golpe.dano, _mejor]
