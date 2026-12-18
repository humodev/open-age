# 126 · Cámara con peso, agua y orillas

**Pedido:** los puntos 8 («Cámara con peso») y 10 («Agua y orillas») de `docs/analisis/brecha-aaa.md`, con el equipo de arte técnico e interfaz y los veteranos del AoE4. Solo imagen e interfaz: el hash no cambia.

**Estado:** código hecho; pruebas y tomas en cola (ver «Tropiezos»).

## Cámara con peso (A8)

Todo en `src/game/rts_camera.gd`, con los números en `data/interfaz.json → camara.peso`.

| Qué | Cómo | Dato |
|---|---|---|
| Paneo con aceleración y frenado cortos (flechas y borde) | la velocidad va hacia la pedida con una constante de tiempo; al soltar, frena con otra | `acel_s` 0,09 · `freno_s` 0,07 |
| Zoom hacia el cursor | al girar la rueda se guarda el suelo bajo el mouse; en cada cuadro del zoom se corre el foco para que ese suelo quede bajo el mouse | `zoom_al_cursor`, `zoom_rapidez` 11 |
| Inclinación que se abre al alejar | desde el zoom 30 hasta el máximo la cámara se para hasta 6° (mira más desde arriba: lo lejano no se aplasta). Con el zoom de fábrica (24) no cambia nada | `inclinacion_desde`, `inclinacion_lejos_deg` |
| Vista panorámica (opcional) | Opciones → Cámara → «Vista panorámica»: zoom máximo 70 → 90 y hasta 10° | `panoramica_zoom_max`, `panoramica_inclinacion_deg` |
| Doble toque de Espacio | una vez: el último ataque (como antes); dos veces dentro de `teclas.doble_toque_ms` (350 ms): el último aviso con lugar, del tipo que sea. Con suavizado, la cámara vuela corto en vez de saltar | `vuelo_s` 0,12 |
| Seguir lo elegido | tecla nueva **L** («Cámara: seguir lo elegido», reasignable): la cámara sigue el centro de lo elegido con suavidad; otra vez L, o mover la cámara, la suelta | `seguir_s` 0,25 |
| Mareo | Opciones → Cámara → «Suavizado de cámara» (prendido de fábrica): apagado, la cámara arranca, frena, salta y sigue en seco; quedan la inclinación y el zoom al cursor | `opciones.cfg [camara] suavizado, panoramica` |

**Autotest y capturas:** `RtsCamera.peso` solo se prende en las partidas de verdad (sin `--shot`, `--autotest`, `--captura`, `--graficos`, `--cine`); las tomas, las mediciones y el autotest, que apunta con el mouse cuadro a cuadro, siguen con la cámara seca de antes. `--camara-peso=1` la prende en una captura, `--suavizado=0|1` y `--panoramica=0|1` fijan las opciones sin guardarlas.

**Cómo se siente** (nota para el autor, que lo tiene que probar a mano): el arranque llega al 90 % de la velocidad en unos 0,2 s y frena en unos 0,15 s: se nota el peso sin que la cámara «patine» al soltar la flecha. El zoom hacia el cursor es lo que más cambia la mano: se acerca a lo que se mira sin tener que centrar antes. La inclinación es leve a propósito (6°): al alejar del todo se ve más mapa arriba; con la vista panorámica, 10° y un 30 % más de alto.

## Agua y orillas (A10)

`src/game/shaders/water.gdshader`, `src/game/agua_vista.gd` (nuevo: pasa los datos al material), `src/game/ondas_agua.gd`, `src/game/detalle_suelo.gd`, `world_view.gd` (detalle de la orilla), `ground.gdshader` (franja húmeda). Datos por bioma en `data/ambiente.json → agua` y `detalle` (`_doc_agua` en `base`); reflejos por preset en `data/graficos.json → efectos.*.agua`.

| Qué | Cómo |
|---|---|
| Bajío claro | el agua de menos de `bajio_hondo_cm` toma el color `bajio` en `bajio_pct`: turquesa claro en islas (75 %), delta (40), selva (35); verde azulado más apagado en el valle, el altiplano, la montaña y el bosque templado (25–30). Lo hondo de los fríos pasa a azul verdoso (`hondo`) |
| Espuma fina que respira | una línea por espesor de agua que sube y se retira por la orilla cada ~5,5 s, con un desfase que corre a lo largo de la costa (no late toda junta); la espuma de borde de antes se angosta (`espuma_orilla`) |
| Ondas en los vados | dos anillos que se abren y se apagan alrededor de cada uno que cruza, más fuertes al caminar que quieto (`OndasAgua` pasa cuánto se mueve cada uno; `ondas`) |
| Juncos y nenúfares | hojas de nenúfar con muesca y una flor, en el agua quieta a una o dos casillas de la orilla y lejos de la corriente (`nenufares_pct`: delta 40, selva 30, bosque templado 15, río 15, valle 10); una segunda fila de juncos o totora a dos casillas del agua (`juncos_densos_pct`: delta 45, altiplano 40, selva 35…). Con la niebla y el viento del detalle del suelo |
| Arena mojada o barro | la franja húmeda del suelo toma el color del bioma (`orilla`): arena clara en las islas, barro oscuro en la selva, el delta y el bosque templado, limo gris en el altiplano; más ancha en las islas |
| Reflejos por preset | bajos: sin reflejo en pantalla y cielo al 85 %; medios: reflejo en pantalla de 10 pasos (antes, nada); altos: 24 pasos como antes; ultra: 36 pasos más largos y algo más de cielo |

## Antes y después

Tomas con `tools/agua_fotos.gd` (busca el tramo de orilla con más agua, tierra y vados, despeja los árboles y pone aldeanos cruzando), semilla 7, sin niebla. «Antes» es el código de `main`.

*(pendientes: ver «Tropiezos»)*

## Pruebas

*(pendientes)*

## Tropiezos

- Las tomas de «antes» se empezaron con el sombreador nuevo a medio escribir: se volvió el sombreador y `ambiente.json` a los de `main`, y después se decidió tomarlas con la carpeta del repo (`godot --path <repo> -s <worktree>/tools/agua_fotos.gd`), que es `main` sin tocar.
- El tope de instancias (menos de 3 de prueba aparte del menú) estuvo ocupado por los torneos y las pruebas de mapas de las otras etapas durante horas; el lanzador privado (`lanzar_126.sh`, no se commitea) espera lugar y 6 GB libres antes de cada Godot.
- El parche de `graficos.json` metió el `agua` de ultra en `sombras.ultra` (buscaba «Ultra» desde el primer «efectos» del texto): corregido a mano.

## Commits

- `Proceso 126: arranque` (vacío, para que la limpieza no se lleve la copia).
- `Proceso 126: cámara con peso, agua y orillas (código)`.
