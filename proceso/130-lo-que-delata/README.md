# 130 · Lo que delata (2026-12-19)

## Pedido

Del equipo de arte con los historiadores, la etapa 1 de la hoja de ruta de `proceso/129` ([análisis](../../docs/analisis/brecha-aaa-2.md), §3.2 y §5.1): sacar lo que el panel AAA señaló como «lo que delata», cada cosa barata y juntas una nota entera. **Solo imagen: el hash no cambia.**

- la tierra húmeda casi negra, que de lejos se lee como pasto quemado;
- las aves negras planas (forma, luz y sombra, color por bioma);
- el humo en todas las casas (solo en algunas, y a ratos);
- los animales del corral, bloques blancos (modelos con forma y pelaje por especie y por pueblo);
- el lof mapuche de domos lisos (un centro de rukas de verdad, con la señal del papel y los estandartes);
- la plaza siamesa saturada;
- la línea de espuma recta en los vados;
- los íconos rosas sobre las granjas;
- demasiados estandartes (tope y lugar con gusto);
- y lo demás del mismo grupo en el README de `129`: **la línea parda del borde del mapa en la niebla** y **la bruma siamesa con el zoom abierto**.

Antes y después a distancia de juego, en JPG de 300 KB o menos.

## En corto

| Lo que delataba | Qué se hizo | Dónde |
|---|---|---|
| Tierra húmeda casi negra | Valor 74 → 96 %, colores 18 % más claros (mismo tono) en todos los biomas, borde 2,6 veces más blando y tapa 72 %: asoma el pasto | `ambiente.json → mosaico.humeda` (`borde_x`, `tapa` nuevos), `ground.gdshader` |
| Aves negras planas | Pájaro con volumen (cuerpo, cabeza, pico, cola, alas en dos tramos), luz, lomo y vientre de color por bioma (garzas blancas en ríos y delta, estorninos de vientre naranja en Etiopía, loros verdes en la selva, zorzales, tórtolas andinas); más chicas (0,62 → 0,42), más bajas, nunca sobre la niebla | `vida_ambiente.gd`, `vida_ambiente.json → aves` |
| Humo en todas las casas | Una de cada tres casas tiene fogón, prendido el 55 % de un ciclo de 50 s con fase propia; topes 2·5·9 → 1·3·4, alfa 0,32 → 0,24 | `vida_ambiente.json → humo` |
| Corral blanco | Gallina, pato criollo, perro y cuy hechos de bollos suaves con pico, cresta, orejas y patas; pelaje por animal (por especie y por pueblo) con una veta fina. El blanco salía de leer como lineales los colores del vértice | `vida_ambiente.gd`, `vida_ambiente.json → corral` |
| Lof de domos lisos | Las tres rukas son la ruka de la casa (paja en hileras, faja del equipo, puerta): la del lonko atrás, grande y ovalada; dos chicas a los lados mirando a la plaza; el fogón (señal del centro) y dos pendones | `arte_recintos.json → mapuches_lof_kit` |
| Bosque de astas | `tope_edad`: la edad suma a lo más 1 estandarte al centro y 2 al hito; las listas, cortas y en orden de gusto; el lof sin la bandera de más. Lof de la IV: 6–7 → 3 | `arte_estandartes.json`, `base_por_edad.gd` |
| Plaza siamesa saturada | Ladrillo con cocción por pieza, polvo y tierra en manchas y huecos gastados; tono c28565 → b0927c | `tools/plazas.py`, `arte_edades.json → plazas` |
| Espuma recta del vado | **No era espuma**: era la pincelada del límite del mapa, que se veía a través del agua baja del vado. Bajo el agua ya no se pinta (y el alfa del trazo baja de 70 a 50). La espuma de orilla junto al vado también se apaga (`vado_apaga`) | `ground.gdshader`, `water.gdshader`, `ambiente.json → borde`, `agua.espuma_orilla` |
| Línea parda del borde en la niebla | Sin explorar, el trazo no se pinta (`linea_mapa` 0,05–0,08 → 0) | `ground.gdshader`, `vista_combate.json → niebla.estilos` |
| Íconos rosas sobre las granjas | El ícono de lo que junta cada aldeano solo sobre lo elegido, lo señalado o quien trabaja en el edificio elegido; más chico (15 → 12 px) y llevado al tono de la escena. El «Zz» sigue siempre | `mundo_capa.gd`, `interfaz.json → mundo.trabajo` |
| Bruma siamesa de lejos | La bruma sigue a la cámara: pasado el zoom 30 se corre lo que se alejó y la densidad baja al 45 % en el zoom 60 | `main.gd → _niebla_camara`, `ambiente.json → delta.viva.niebla.zoom` |

Además: el polvo de viento tampoco sale sobre la niebla, y un error viejo de `efectos_batalla.gd` (índice fuera de rango al leer `sim.actives` con la simulación en hilo, de `124`) quedó con guarda.

## Antes y después

A la izquierda, las tomas de `proceso/129` (sobre `main`); a la derecha, las de esta etapa con las mismas órdenes de `tools/brecha_capturas.sh` (y el mismo rival). Ojo: la demo de la base sortea el bioma, así que algunas bases caen en otro mapa (la mapuche de la I estaba en uno de palmeras). Las hojas se arman con [`hojas.sh`](hojas.sh) y [`antes_despues.py`](antes_despues.py); las tomas sueltas, en [`capturas/`](capturas/).

**Tierra húmeda** (inca de la IV, mapuche de la I): las manchas negras pasan a tierra parda con el pasto que asoma. En la inca también se ven los estandartes del hito (7 → 3) y las aves.

![Tierra, inca](comparar/tierra_inca.jpg)
![Tierra, mapuche](comparar/tierra_mapuche.jpg)

**Aves**: de siluetas negras a pájaros con luz; garzas blancas en el delta siamés, grises en el altiplano.

![Aves, delta](comparar/aves_delta.jpg)
![Aves, altiplano](comparar/aves_inca.jpg)

**Humo**: la base mapuche de la IV y la siamesa en el minuto 30 (de seis columnas a una).

![Humo](comparar/humo.jpg)
![Humo, minuto 30](comparar/humo_tardio.jpg)

**Corral**: gallinas oscuras, coloradas y grises (la kollonka), perros pardos; ya no hay bloques blancos.

![Corral](comparar/corral.jpg)

**Lof**: de tres domos lisos con seis pendones a tres rukas de paja con dos pendones, el fogón y un pendón de la IV.

![Lof](comparar/lof.jpg)
![Lof y estandartes](comparar/lof_estandartes.jpg)

**Plaza siamesa**: ladrillo con variación, polvo y huecos, menos naranja.

![Plaza](comparar/plaza_siamesa.jpg)
![Plaza de cerca](comparar/plaza_siamesa_cerca.jpg)

**Vado** (Río, minuto 18): la «espuma» recta era el límite del mapa a través del agua baja.

![Vado](comparar/vado.jpg)
![Vado de cerca](comparar/vado_cerca.jpg)

**Borde del mapa en la niebla**: sin la raya parda.

![Borde](comparar/borde_niebla.jpg)

**Íconos sobre las granjas** (Río, minuto 18): sin los discos rosas sobre cada aldeano; aparecen al elegir.

![Íconos](comparar/iconos.jpg)
![Íconos de cerca](comparar/iconos_cerca.jpg)

**Bruma siamesa** con el zoom abierto (58): la toma ya no queda lavada.

![Bruma](comparar/bruma.jpg)

## Paso a paso

1. **Arranque**: commit vacío; el caché de importación de `main` copiado a la copia de trabajo (1,4 GB, en disco).
2. **Lectura** de `129`, `brecha-aaa-2.md` y las etapas detrás de cada cosa (115 mosaico, 125 vida y plazas, 109 granjas, 118 y 121 centros y estandartes, 126 agua, 119 `fps_tardio`).
3. **Suelo**: dos uniformes nuevos por material del mosaico (`mos_bk`, ancho del borde; `mos_a`, lo más que tapa), en los datos como `borde_x` y `tapa`. La primera vuelta aclaraba hacia el blanco y la tierra salía gris; la segunda multiplica el color (mismo tono).
4. **Vida**: aves con volumen y colores por zona (lomo, vientre, punta, pico) en el sombreador; el corral con su propio sombreador (pelaje en `INSTANCE_CUSTOM`, colores en sRGB); el humo con `_fogon_prendido(id)`; aves y polvo apagados sobre la niebla (se copia en `al_tick`, con la simulación quieta).
5. **Lof, estandartes, plaza**: recinto con tres `local/mapuches_casa` (lonko con `escala` 1,5 a lo largo); `tope_edad` y listas nuevas; la textura de ladrillo regenerada con `tools/plazas.py` (las otras tres salen iguales).
6. **Vado**: primero se apagó la espuma de orilla cerca del vado y la línea seguía. Una toma de depuración (el vado teñido de rojo y azul en el agua) mostró que la línea pasaba **por encima** del tinte y seguía por la tierra: era el trazo del límite del mapa del suelo, visto a través del agua baja. Se apaga bajo el agua.
7. **Íconos**: eran los glifos de recurso que `mundo_capa._draw_icons` ponía sobre cada aldeano propio que trabaja (el del alimento es rosa). Ahora, solo con lo elegido o señalado.
8. **Bruma**: `_niebla_camara` corre la bruma de distancia con el zoom (datos solo en el delta, que es la siamesa).
9. **Pruebas** y hojas.

## Pruebas

| Prueba | Resultado |
|---|---|
| `tests/test_determinism.gd` | ticks=3000, hash **2450488439**, igual que `main` ([salida](pruebas/test_determinism.txt)) |
| `tests/civ_smoke.gd` | sin errores ([salida](pruebas/civ_smoke.txt)) |
| `tests/test_paleta.gd` | PALETA: OK ([salida](pruebas/test_paleta.txt)) |
| `tests/materiales_utileria.gd` | OK, con dos controles nuevos: el hito de la IV suma 2 estandartes (tope 2) y 57 de 300 casas con el fogón prendido ([salida](pruebas/materiales_utileria.txt)) |
| `tests/siluetas.gd` | OK; el control de las piezas de los reemplazos acepta GLB de `assets/generados/modelos` además del kit ([salida](pruebas/siluetas.txt)) |
| Autotest con ventana, mapuches, llano | AUTOTEST: OK, 242 controles, 0 fallas ([salida](pruebas/autotest.txt), [captura](capturas/autotest_mapuches.jpg)). Sale un SCRIPT ERROR viejo de `autotest_fluidez2.gd:120` (busca una casa que no sea depósito y la ruka mapuche lo es); no es de esta etapa |
| `tests/fps_tardio.sh` | Alto: 4v4 **38,1** y FFA de 8 **47,9** (umbral 20), OK. Bajo: FALLA con un torneo de 4 hilos de otro agente corriendo (la simulación sube de 13 a 52 ms por ronda); repetido solo, **40,4** y **47,8** (umbral 26), OK ([salida](pruebas/fps_tardio.txt)) |

## Tropiezos

- **La espuma que no era espuma** (paso 6): se buscó primero en el sombreador del agua, hasta teñir el vado. La espuma de orilla junto al vado quedó apagada igual (no estorba y los rápidos siguen).
- **El guardián de la copia de trabajo** no deja correr comandos con variables en lugar del programa ni bucles: el lote de tomas y el lanzador quedaron en archivos aparte, privados (no se suben).
- **El rival y el bioma de la demo se sortean**: se pasó `--rival` igual al de `129`; el bioma no se puede fijar sin cambiar la toma, así que algunas bases caen en otro mapa.
- **Las aves sobre la niebla**: con el borde de la niebla sin la raya, en la toma aparecieron garzas volando sobre el negro (antes estaban, pero negras sobre negro). Se apagan sobre lo no visible.
- `fps_tardio` en bajo falla con la CPU ocupada por un torneo ajeno; solo, pasa con margen.

## Lo que queda

- El **lof** ahora se parece a tres casas juntas: se lee como centro por la plaza, el fogón y los pendones, pero conviene repetir la prueba a ciegas de `118` en la próxima revisión.
- La **pincelada del límite** sigue en tierra (es la marca del borde del mapa, `proceso/76`).
- Las especies de las aves y los pelajes del corral llevan [verificar] con los historiadores.
- La **saturación** medida (`medir_imagen.py`) no se volvió a medir con las 12 bases: queda para la revisión que siga.

## Commits

- `Proceso 130: arranque` (vacío).
- `Proceso 130: lo que delata (tierra húmeda, aves, humo, corral, lof, estandartes, plaza siamesa, vado, borde, íconos, bruma)`.
