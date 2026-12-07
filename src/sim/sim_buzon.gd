class_name SimBuzon
extends RefCounted
## --- simulación en hilo (proceso/79) --- Buzón de comandos para cuando la simulación avanza en
## otro hilo. Mientras está cerrado, un comando que llega desde el hilo principal (la entrada, la
## interfaz) no toca la simulación: espera acá, en orden de llegada, y se entrega con
## `Sim.push_command` cuando el hilo termina sus ticks. Así recibe el mismo tick que en un solo
## hilo (el de después de los pasos del cuadro) y el mismo orden; las repeticiones y el lockstep
## no cambian. Lo que se ordena desde adentro del paso (la IA, el lockstep) va directo.
## No es estado de la partida: no entra en el hash ni en las fotos.

var abierto := true
var _mutex := Mutex.new()
var _cola: Array = [] # [comando, retardo]


## ¿Se queda con el comando? Solo si está cerrado y lo manda el hilo principal.
func desviar(cmd: Dictionary, delay: int) -> bool:
	if abierto or OS.get_thread_caller_id() != OS.get_main_thread_id():
		return false
	_mutex.lock()
	_cola.append([cmd, delay])
	_mutex.unlock()
	return true


## Abre el buzón y entrega lo juntado, en orden (desde el hilo principal, con la simulación quieta).
func abrir(sim: Sim) -> void:
	_mutex.lock()
	abierto = true
	var cola := _cola
	_cola = []
	_mutex.unlock()
	for c: Array in cola:
		sim.push_command(c[0], c[1])


func cerrar() -> void:
	abierto = false
