# 71 · Animación pulida (game feel, parte 2)

**Pedido:** pulir la animación, solo en la imagen (nada de `src/sim`): trabajos que se lean (talar, picar, construir, cosechar, juntar, pescar) con la carga de cada recurso al volver; el golpe y el tiro de la animación en el momento en que la simulación pega; mezclas entre estados, giro suave con la velocidad en datos y dos o tres quietos elegidos con el id (sin azar, para que la repetición se vea igual); la obra de los edificios locales en tres etapas, humo y fuego con el daño, derrumbe con polvo y escombros; cuerpos que quedan y se desvanecen, y montados que caen bien; y los seis animales que el proceso 63 dejó en cola para el pipeline local.

**Estado:** hecho. Hash de la simulación igual (3617052205).

## 1. Trabajos y cargas

El paquete completo de KayKit (161 animaciones) no está en el disco: el repositorio guarda solo el glTF con las 29 que se usan (`tools/kaykit_extraer.py`). Bajarlo de nuevo no se pudo desde acá (ver tropiezos), así que los clips que faltaban se **arman en el juego** sobre las que hay: `AldeanoAnimado._clips_propios` lee `data/arte_animaciones.json → clips_propios` y arma cada clip con una animación de base (entera, un tramo o de ida y vuelta) y capas de rotación por hueso en los ejes del cuerpo («la cabeza 38° a la izquierda»), unidas con una curva suave. Se arman una vez en la plantilla y se retargetean a los modelos de Meshy como el resto.

| Estado | Antes | Ahora |
|---|---|---|
| juntar (arbustos, yerbal) | `Working_A` (manos al frente, de pie) | **Juntar**: el tramo de agacharse de `PickUp`, de ida y vuelta, con el cesto a la cadera |
| carnear | `Working_A` | **Carnear**: agachado (pose de `PickUp`) cortando con el cuchillo |
| pescar | no había | **Pescar**: caña a dos manos (`Melee_2H_Idle`) con un lance cada 5 s. La simulación todavía no tiene pesca: queda lista en `acciones.pescar` para cuando la haya |
| talar, picar, construir, cosechar | KayKit | igual (se leen bien) |
| caminar con carga | igual que sin carga | **Walking_carga**: inclinado hacia adelante, sin trote |

**Cargas a la espalda** (`cargas`, `AldeanoAnimado._carga_recurso`), con dos correas por delante: atado de leña, piedras en un armazón de palos, cesto con comida y bolsa de la riqueza con lo que brilla en la boca. Antes era una caja del color del recurso.

![Talar y volver con la leña](img/trabajo_madera.jpg)
![Picar y volver con piedra o riqueza](img/trabajo_piedra.jpg)
![Juntar, cosechar, carnear y volver con el cesto](img/trabajo_alimento.jpg)
![Construir y pescar](img/construir_pescar.jpg)

## 2. Sincronía del golpe

La simulación (`sim.gd`, `_do_attack`) no tiene preparación: pega cuando su `cooldown` llega a cero y vuelve a la cadencia; el tiro (la flecha que se ve) sale en ese mismo evento. Antes, cada golpe llevaba la animación al momento del impacto y el ciclo corría con la cadencia. Ahora el reloj del ataque **se adelanta leyendo cuánto le falta al cooldown** (más la fracción del tick que ya pasó, `AldeanoAnimado.alfa`), así el momento del impacto cae en el cuadro del golpe; las diferencias chicas se corrigen de a poco (`sincronia.correccion_s`) y las grandes saltan. Lo mismo para el ataque del animal en los montados (`juego.ataque_impacto_pct` en `arte_cuadrupedos.json`): el encabritado arranca antes y la mano cae con el golpe.

Medido con `tools/animacion_pulida.gd --modo=ataque` (error en el golpe, en ms de juego; [pruebas](pruebas/)):

| Tipo | Antes | Ahora |
|---|---|---|
| arquero guaraní (`hondero`) | mediana 45, p90 740 (con los tres tipos juntos) | mediana 1, p90 2 |
| guerrero | 46 | 1 (máx. 2) |
| lancero | 4 | 0 |

Quedaba un adelanto parejo de unos 40 ms en casi todos los tipos (el lancero no lo tiene), así que el desfase por tipo en datos (`sincronia.desfase_ms`: `"_": -40, "lancero": 0`) lo corrige. El primer golpe al llegar no tiene preparación (la simulación pega al llegar), así que ese salta al impacto, como antes.

Tira de un tiro: a 300, 200 y 100 ms del golpe, en el cuadro del golpe y después (los arqueros tensan, sueltan en el golpe y vuelven a cargar):

![Tiro sincronizado](img/tiro_sincronizado.jpg)

## 3. Suavidad

- **Mezclas por transición** (`mezclas`: «de>a», con «golpe» para cualquier ataque): quieto→caminar 0,16 s, caminar→quieto 0,28, caminar↔correr 0,3, a golpe 0,1, de golpe 0,25, de un quieto a otro 0,5. Sin entrada, `mezcla_s`.
- **Giro suave** (`Pulido.girar`, `data/arte_pulido.json → giro`): frena al llegar y tiene tope de grados por segundo (540 la gente, 320 los montados, 170 los elefantes). Antes era un `lerp_angle` fijo.
- **Tres quietos** (`acciones.quieto.variantes`: `Idle_A` dos veces, **Idle_mirar** y **Idle_peso**): en cada vuelta del ciclo se elige la siguiente con el id de la unidad. También salen del id el tono de la figura, la fase y el momento del ciclo (antes `randf`), así una repetición se ve igual.

![Quietos](img/quietos.jpg)

## 4. Edificios

**Obra en tres etapas sobre los modelos locales** (`Pulido.obra`, `data/arte_pulido.json → obra`): antes, la obra se dibujaba siempre con la maqueta cortada aunque el edificio tuviera modelo local. Ahora, con modelo:

1. **Cimiento** (menos del 33 %): zanja oscura por el borde, estacas y cuerda; el modelo asoma hasta el 9 % de su alto.
2. **Andamio con telas** (33–100 %): postes, travesaños, tablones de andar y diagonales del lado de la cámara, y paños de tela en los dos lados de atrás (no tapan lo que se levanta).
3. **Terminado.**

El modelo se muestra **hasta la altura de lo construido** con `shaders/obra_revelar.gdshader`, que toma su textura, su color y la máscara del equipo, y deja una franja clara de material nuevo en el borde. El corte va por instancia (`corte_y`) y se mueve cada cuadro con el porcentaje de obra; los materiales se convierten una vez por material. Sirve para cualquier modelo local y cualquier huella; las piezas con otro shader (los recintos) aparecen enteras cuando la obra llega a su base.

![Kancha inca en obra](img/obra_kancha.jpg)
![Cuartel etíope: obra, humo y fuego](img/obra_cuartel_etiope.jpg)

**Daño** (`Pulido.danio`): humo con menos del 66 % de vida y fuego con humo negro con menos del 33 %, en uno a tres puntos del techo según el tamaño (partículas de GPU; se arman o se quitan solo al cambiar de nivel). **Derrumbe** (`Pulido.derrumbe`): el edificio se hunde y se ladea en 2,4 s levantando dos tandas de polvo, y queda un montón de escombros (piedras y vigas, con el id de semilla) que dura 30 s y se desvanece.

![Daño y derrumbe](img/danio_derrumbe.jpg)

## 4b. Muertes

El cuerpo cae con su animación, **queda 7 s** en el suelo (9 s el animal con su jinete) y se desvanece y hunde en 1,6 s (`muertes`). El disco del equipo, el anillo y la carga se van al morir. El animal cae de costado con el jinete sentado.

![Muertes: aldeano, soldados y färäsäñña](img/muertes.jpg)

## 5. Animales del pipeline local

Las seis piezas de `data/gen3d_piezas.json` (FLUX + Hunyuan3D-2mini + Paint + rig de cuadrúpedo del proceso 63), de a una y con la GPU libre: **elefante de guerra, llama, buey, venado, cabra y cerdo** (350–470 KB cada GLB, en `assets/generados/modelos/local/animal_*.glb`).

![Animales del pipeline](img/animales_pipeline.jpg)

Conectados en `data/arte_cuadrupedos.json`: modelos `*_local` y especies (llama, chilihueque y guanaco; cabra y walia; búfalo, cebú y vaca; cerdo y pecarí; venado, taruka, huemul, bushbuck y sambar), con tinte para las que comparten malla. El chang suek pasa al elefante del pipeline (`montados.unidades.chang_suek`), con la manta del equipo, el howdah, el mahout y el ngao. `tools/montados.gd --modo=paso`: peor patinada 0,0 %. Quedan en la silueta: oveja, tapir, órix. Los caballos por pueblo (etíope enjaezado, mapuche con apero) no estaban en la cola: siguen con el criollo.

![Elefantes de guerra en el juego](img/elefantes_locales.jpg)

## Tropiezos

- **El paquete de KayKit no está en el disco** y el intento de bajarlo de un espejo de GitHub fue rechazado por el permiso automático. Se resolvió armando los clips en el juego sobre las 29 animaciones que ya están (`clips_propios`); si el autor baja el paquete, `tools/kaykit_extraer.py` puede sumar `Idle_B`, `Fishing_*` o `Sit_*` y reemplazar los armados.
- **Las cargas parecían ir adelante** en la primera vista de tres cuartos; de costado se vio que iban a la espalda pero despegadas: se acercaron al cuerpo.
- **El derrumbe no se veía** en la herramienta: el evento `died` que se agrega fuera del tick se borra en el siguiente; la herramienta llama a `WorldView._on_died` directo.
- **El humo no se veía** con colores claros sobre el suelo; más oscuro y más grande. El fuego aditivo se lavaba sobre los techos de paja: ahora es de mezcla con un poco de brillo.
- **El polvo del derrumbe eran discos marrones** de 2 casillas; más chico y en más nubes.
- **Desfase parejo de 40 ms** en la sincronía de casi todos los tipos; corregido en datos, sin encontrar la causa en el orden del tick (el lancero no lo tiene).
- **Hunyuan3D-Paint se quedó sin VRAM** en el cerdo mientras corrían ventanas del juego (de esta etapa y de otros agentes); se volvió a correr solo el cerdo, con la caché de los pasos hechos.
- **Autotest de mapuches:** la primera corrida falló una sola comprobación de movimiento («el escolta va con la patrulla», de la simulación, no de esta etapa); la segunda, OK. Las dos salidas en [pruebas](pruebas/).

## Pruebas

| Prueba | Resultado |
|---|---|
| `tests/test_determinism.gd` | OK, hash **3617052205**, el mismo ([salida](pruebas/determinismo.txt)) |
| `tests/civ_smoke.gd` | sin errores ([salida](pruebas/civ_smoke.txt)) |
| `tests/iconos.gd` | OK, 780 grillas ([salida](pruebas/iconos.txt)) |
| `tests/grilla.gd` | OK ([salida](pruebas/grilla.txt)) |
| Autotest con ventana, mapuches en llano | 1.ª: una falla de movimiento; 2.ª: AUTOTEST: OK ([1](pruebas/autotest_mapuches.txt), [2](pruebas/autotest_mapuches_2.txt)) |
| Sincronía (`tools/animacion_pulida.gd --modo=ataque`) | error mediano 0–1 ms ([pruebas](pruebas/)) |
| FPS, 200 aldeanos trabajando (`tools/aldeanos_animados.gd --modo=fps --trabajando`) | **27,0** fps contra **27,1** antes, con los mismos archivos de antes ([ahora](pruebas/fps_200_trabajando.txt), [antes](pruebas/fps_200_trabajando_antes.txt)); el cuadro lo marca la simulación (60 ms de proceso con otros agentes corriendo al lado), no la vista (10 ms) |
| Paso de los animales nuevos (`tools/montados.gd --modo=paso`) | peor patinada 0,0 % |

Herramienta nueva: `tools/animacion_pulida.gd` (modos `clips`, `ataque`, `edificio`, `muerte`).

## Archivos

- `src/game/aldeano_animado.gd`: clips propios, cargas, quietos, mezclas, sincronía, id sin azar.
- `src/game/pulido.gd` (nuevo), `src/game/shaders/obra_revelar.gdshader` (nuevo), `data/arte_pulido.json` (nuevo).
- `src/game/world_view.gd`: los ganchos (giro, muertes, derrumbe, obra local, daño, `alfa`).
- `src/game/cuadrupedo_animado.gd`: ataque del animal sincronizado y tinte del modelo.
- `data/arte_animaciones.json`, `data/arte_cuadrupedos.json`, `assets/generados/modelos/local/animal_*.glb`.

## Commits

- este: animación pulida, obra local, daño, derrumbe, muertes, animales del pipeline, proceso, índice y estado.
