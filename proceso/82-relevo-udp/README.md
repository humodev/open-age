# 82 · Relevo por UDP

## Pedido

C-123, opción a) (por defecto, tras la explicación al autor): pasar el relevo a UDP para que un paquete perdido no frene todo lo que viene atrás. Hoy, a 300 ms y 5 % de pérdida, el relevo por TCP tiene tirones de hasta 2,7 s (`proceso/70`).

- Un relevo UDP con la misma ráfaga que ENet directo: cada paquete reenvía los últimos turnos. Se mantienen el código de la sala y la llave para volver.
- El relevo TCP queda como reserva, elegido por el cliente o automático si el UDP no pasa (redes que lo bloquean).
- Actualizar la unidad de systemd, el Dockerfile y la guía del VPS de `proceso/44`, con el puerto UDP abierto.
- Medir con `tools/red_netem.sh` a 150 y 300 ms y 2 y 5 % de pérdida, con una caída y vuelta, comparando directo, relevo TCP y relevo UDP. Sin desincronizaciones.
- Que sigan andando los avisos de versión distinta.

> **Autor:** se aplicó la a) de C-123 sin esperar tu respuesta, porque era la opción por defecto y ya tenías la explicación. Si preferías la b) (dejar TCP), alcanza con `"udp": false` en `data/red.json → relevo` o con arrancar el relevo con `--sin-udp`: todo vuelve a ir por TCP como antes.

## Resumen

| 1200 ticks a velocidad real (2 min) | Directo (ENet) | Relevo TCP (antes) | **Relevo UDP** |
|---|---|---|---|
| 150 ms, 2 % | 0,0 s en 1 tramo (peor 41 ms) | 1,6 s en 29 (peor 179 ms) | **0,0 s en 0** |
| 300 ms, 5 % | 2,5 s en 4 (peor 2.381 ms: ENet cortó y reconectó) | 6,4 s en 70 (peor 455 ms); ping medido 462 ms | **0,1 s en 3 (peor 55 ms)**; ping 311 ms |
| 150 ms, 2 %, caída en el tick 400 | 2,9 s en 2 (peor 2.894 ms) | 4,6 s en 30 (peor 2.331 ms) | **2,3 s en 1** (la caída misma) |
| 300 ms, 5 %, caída en el tick 400 | 4,0 s en 6 (peor 3.876 ms) | 7,5 s en 54 (peor 2.738 ms) | **2,7 s en 15** (peor 2.508 ms: la caída) |
| 300 ms, 5 %, relevo sin UDP (red que lo bloquea) | — | — | sigue por TCP solo: 6,6 s en 68 (peor 518 ms), como el relevo TCP |
| Desincronizaciones | 0 | 0 | 0 |

«Frenado» es el tiempo con ticks pendientes que el lockstep no dejó dar; los tramos de 2,3 a 2,9 s con caída son la caída misma (1,5 s afuera, reconexión y foto). Por el relevo UDP la partida corre igual que directo, o mejor: a 300 ms y 5 % ya no hay tirones, y el ping que mide el juego es el real (311 ms) y no el de TCP con reenvíos (462 ms), así que el retardo de entrada no sube.

Salidas: [pruebas/red_resumen.txt](pruebas/red_resumen.txt) y una por caso (`pruebas/red_<caso>.txt`).

## Diseño

**TCP para lo confiable, UDP para la ráfaga.** No se reescribió el relevo entero sobre UDP:

- Lo que frena es el turno que se pierde. Directo, ENet también lo reenvía por el canal confiable y también tarda; lo que dejó parejo el juego en `proceso/70` fue la **ráfaga sin reenvío** con los últimos 4 turnos, que llega por otro lado. Por el relevo pasa lo mismo: si la ráfaga llega por UDP, el turno perdido por TCP ya no hace falta.
- Lo confiable (la sala, los turnos, los hashes, la foto de 400 KB de un 4v4 al reconectar) necesita reenvío, orden y partir en pedazos. TCP ya lo hace. Hacerlo sobre UDP propio (o con ENet en el servidor) era repetir ENet en GDScript o en Python.
- ENet en el servidor descartado: `pyenet` es una extensión en C que hay que compilar en cada servidor (el relevo dejaría de ser «Python sin dependencias») y un servidor de Godot sin ventana pesa 100 MB y otra versión que mantener. Con UDP pelado y un marco de un byte, el relevo sigue siendo un solo archivo de Python sin dependencias, con unos 100 renglones más.

**Cómo anda** (`server/relevo.py`, `src/net/relevo.gd`):

1. El cliente entra por TCP como siempre y recibe código y llave.
2. Abre un `PacketPeerUDP` al mismo puerto del relevo y manda `UNIR {codigo, llave}` cada 250 ms hasta que el relevo contesta `UNIDO`; después, una vez por segundo como latido (y para que el NAT de la casa no cierre el puerto).
3. El relevo solo acepta el `UNIR` de quien está en la sala por TCP y con la llave de su lugar, y anota la dirección UDP de ese lado. Si la dirección cambia (otro puerto tras un NAT o una reconexión), la reemplaza. A los 15 s sin `UNIR` la olvida.
4. Por TCP avisa a cada uno si el otro tiene UDP (marco 7). `enviar_rapido()` usa UDP solo si los dos lo tienen; si no, devuelve falso como antes y la ráfaga no sale (el turno ya fue por TCP) y el ping va confiable.
5. Los `DATOS` por UDP se reenvían tal cual a la dirección UDP del otro, sin mirarlos. Lo que llega pasa por `RedValidar` como lo de ENet. Tope de 1.200 bytes por datagrama: una ráfaga más grande no sale por UDP (el turno ya fue por TCP).

**Reserva por TCP:**

- **Automática:** si el relevo no contesta por UDP en 3 s (`udp_espera_ms`), el cliente imprime `relevo: sin respuesta por UDP: todo por TCP` y sigue como antes. Si el UDP deja de contestar en medio de la partida (9 s), vuelve a probar y, si no, lo cierra.
- **Elegida:** `data/red.json → relevo.udp: false` para todos, o `[relevo] udp=false` en `user://red.cfg` para un jugador. En el servidor, `--sin-udp`.
- Un cliente viejo (sin UDP) ignora el marco 7, pero igual no entra: la versión cambia con `data/red.json`.

Código de sala, llave, rechazos por versión y avisos en la sala no cambiaron. `tests/red_relevo.gd` lo prueba igual que antes.

## Paso a paso

1. Leídas `proceso/37` (lockstep), `44` (relevo y guía), `70` (netem, ráfaga) y C-123.
2. `server/relevo.py`: canal UDP en el mismo puerto (`asyncio.DatagramProtocol`), marcos `UNIR`/`UNIDO`/`DATOS`, marco TCP 7 con el estado UDP del otro, limpieza de direcciones al irse, al callar y al cerrar la sala. Opciones `--sin-udp`, `--max-udp` y `--silencio-udp-s`.
3. `src/net/relevo.gd`: `PacketPeerUDP`, prueba y latido, `enviar_rapido()` por UDP, `udp_estado` (probando, ok, bloqueado, apagado) y contadores.
4. `src/net/sesion_red.gd → usar_relevo()`: lee `relevo.udp*` de `data/red.json` y `[relevo] udp` de `user://red.cfg`.
5. `data/red.json`: `relevo.udp`, `udp_espera_ms`, `udp_latido_ms` y `udp_max_bytes`, con su `_doc_relevo_udp`.
6. Pruebas: `tests/red_relevo.gd` exige que la ráfaga haya ido por UDP y prueba un UDP sin respuesta (otro puerto) que queda `bloqueado` y sigue por TCP. `tests/red_condiciones.gd` toma `--relevo=tcp` y `--relevo=bloqueado`, y `tools/red_condiciones.sh` tiene la tabla de arriba (con `SOLO=regex` para correr una parte).
7. Despliegue: `server/Dockerfile` (`EXPOSE 47900/udp` y `-p 47900:47900/udp`), comentario en `server/raices-relevo.service` y la guía de `proceso/44` con el UDP abierto en el router, ufw, Oracle (consola e iptables), Hetzner y Docker, y cómo ver si el UDP pasa.

## Pruebas

| Prueba | Resultado |
|---|---|
| `tests/red_relevo.gd` | **OK**: 1.200 ticks con caída en el 400, hash igual (3640118275); 1.208 ráfagas recibidas por UDP; UDP sin respuesta → `bloqueado` y sala por TCP; otra versión, código falso y mensaje gigante rechazados; el aviso «Tu amigo tiene otra versión del juego…» llega a la sala. [pruebas/red_relevo.txt](pruebas/red_relevo.txt) |
| `tests/red.gd` (ENet directo, sin cambios) | **OK**, los nueve casos (en la segunda corrida; ver tropiezos). [pruebas/red.txt](pruebas/red.txt) |
| `tests/red_condiciones.gd` (13 casos con netem) | **13 de 13 OK, hash igual en todos**. [pruebas/red_resumen.txt](pruebas/red_resumen.txt) |
| `tests/test_determinism.gd` | **OK**. [pruebas/test_determinism.txt](pruebas/test_determinism.txt) |

## Tropiezos

- La copia de trabajo no tenía `.godot/`: los scripts no encontraban `RedRelevo` ni `SesionRed`. Alcanzó con copiar `global_script_class_cache.cfg` y `uid_cache.bin` del repositorio principal, sin reimportar el arte.
- En la primera corrida de `tests/red.gd` fallaron `reconexion` y `anfitrion_no_vuelve` («el cliente no llegó a la sala» en 30 s), con un perfil de 4v4 de otro agente corriendo al lado. Solos dieron OK, y la corrida completa repetida con la máquina más libre también ([red_reconexion.txt](pruebas/red_reconexion.txt), [red_anfitrion_no_vuelve.txt](pruebas/red_anfitrion_no_vuelve.txt)). Es ENet directo, que esta etapa no toca.
- **Directo a 300 ms y 5 %** hubo un tirón de 2,4 s que en `proceso/70` no estaba: ENet dio por muerto al otro (`timeout_min_ms` 3 s) y reconectó. Además, ENet avisa que una ráfaga de 1.400 bytes pasa el MTU (1.392). Son cosas de ENet directo, no del relevo; quedan anotadas para la próxima etapa de red (subir el tiempo de corte con pérdida alta y partir la ráfaga si pasa el MTU).
- El relevo TCP de esta medida dio peor tirón de 455 ms sin caída y 2,7 s con caída; el 2,7 s de `proceso/70` era con caída. El problema de TCP se ve más en el total: 6,4 s frenado en 70 tirones contra 0,1 s por UDP.
- netem en `lo` cuenta cada paso: por el relevo un paquete pasa dos veces, por eso la demora y la pérdida van a la mitad (75 ms y 2,5 % dan unos 300 ms de ping y casi 5 % de punta a punta).

## Commits

- Relevo UDP: canal de la ráfaga, reserva por TCP, pruebas, despliegue y guía (este).
