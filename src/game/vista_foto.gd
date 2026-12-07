class_name VistaFoto
extends RefCounted
## --- simulación en hilo (proceso/79) --- Lo poco de la simulación que el dibujo de cada cuadro
## necesita fuera de cada unidad, copiado cuando la simulación está quieta: mientras el hilo de la
## simulación avanza, WorldView.render y las figuras animadas (AldeanoAnimado, CuadrupedoAnimado)
## leen esto en lugar de `sim`. Tiene los mismos nombres que usan de Sim (`by_id`, `groups.groups`,
## `tick_ms`) para que esas funciones no cambien.

## Sombras de los blancos de las unidades (id -> SimEntity con `cat` y `type`).
var by_id := {}
## Sin grupos: la velocidad del grupo ya viene puesta en la sombra de cada unidad.
var groups := Grupos.new()
var tick_ms := 100


class Grupos:
	var groups := {}
