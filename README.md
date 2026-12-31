# Proyecto Cadena

Godot 4.7.2. Abre `project.godot` y pulsa F5. Se mueve con WASD, flechas o el stick izquierdo; no hay botón de ataque. Espacio o A hacen dash, Shift anda y Q/E o LB/RB cambian de arma.

## Dónde se toca cada cosa

- **Sensación y daño de cada arma:** `armas/espada/espada.tres`, `armas/guadana/guadana.tres` y `armas/kunai/kunai.tres`
- **Movimiento:** `jugador/jugador_datos.tres`
- **Pausa y sacudida al golpear:** nodo `EfectosGolpe` de `mundo/mapa_pruebas.tscn` y nodo `Camara` de `jugador/jugador.tscn`
- **Arma nueva:** escena heredada de `armas/arma_encadenada.tscn` con su propio `ArmaDatos`; la zona que golpea son los `Marker2D` de `Cabeza/Filo`. Añádela a la lista `armas` de `jugador/jugador.tscn`
- **Vida, daño y ritmo de cada enemigo:** `enemigos/rata/rata.tres`, `rana.tres` y `gato.tres`; sus alcances están en la raíz de cada escena
- **Cuántos enemigos salen:** nodo `GeneradorEnemigos` de `mundo/mapa_pruebas.tscn`
- **Enemigo nuevo:** escena heredada de `enemigos/enemigo.tscn` con su `EnemigoDatos` y un script que defina `_golpear()`
- **Algo golpeable:** añade `combate/golpeable.tscn` a su escena y conecta la señal `golpeado`

## Cambiar los sprites

Sustituye `jugador/sprites/chico.png` o `chica.png` por una hoja con el mismo formato: 8 columnas de 340×320, filas idle, andar y correr, y pies en (160, 302). Si cambia el formato, edita el `SpriteFrames` (`.tres`). Para jugar con la chica, asigna `chica.tres` al nodo `Visual/Sprite` del jugador.

## Prueba de la cadena

    godot --headless --path . -s res://pruebas/prueba_cadena.gd
