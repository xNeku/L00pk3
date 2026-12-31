class_name Golpe
extends RefCounted
## Datos de un impacto, para quien lo recibe y para los efectos.

var dano := 0
## De 0 (apenas daña) a 1 (velocidad máxima del arma).
var fuerza := 0.0
var velocidad := Vector2.ZERO
var posicion := Vector2.ZERO
var critico := false
## Lo marca quien recibe el golpe si muere con él.
var mortal := false
