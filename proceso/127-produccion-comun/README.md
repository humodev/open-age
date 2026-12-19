# 127 · El núcleo de producción común (2026-12-18)

## Pedido

Etapa 2 del plan «lo común y lo propio» (`docs/diseno/33`, §3.1, §4.1 y §5; P-007 aprobada en C-148 a). Equipo de
**sistemas, balance y arte**.

1. **Los mismos papeles de producción en los seis pueblos** (filas 14, 16–20, 26, 37 y 38 del plan): cuartel, campo de
   tiro, establo (solo donde hubo caballo, C-155 a: el hueco es la debilidad) y taller para todos (el ariete común; la
   catapulta donde tiene base). Misma huella, números, tecla e ícono por papel, con la forma como piel. Edades mínimas
   comunes para que la grilla por edad (`interfaz.json → grilla.por_edad`) sea la misma en los seis. Los modelos de la
   etapa 3 (`proceso/118`, `nuevos`) conectados: ningún edificio nuevo con la maqueta.
2. **Cada pueblo conserva su firma, sus unidades y su árbol** (C-159 c): las unidades pasan al edificio que les toca. El
   hondero de Palmares a su campo de tiro (las señales que quedaban adentro del mocambo, `proceso/118`). Ningún pueblo
   sin su edificio de producción.
3. **IA** (`produce`, `ia_edificios`, órdenes de obra), **tutorial y lecciones** y **campañas**.
4. **Balance con torneos sin reloj** (`proceso/122`): normal (180) y expertos (90) en pampa, cerro y vados, contra los de
   `122`. Metas: todos los pueblos entre 40 y 60 % con la normal; ningún estilo arriba del 65 % entre expertos; Etiopía
   (38 %, R8) y los guaraníes expertos (67 %, R1) con causa medida y solo datos.
5. El hash nuevo.

## En corto

- **El núcleo de producción común en los seis.** Cuartel (I), campo de tiro (I), establo (II; Etiopía en la I) y
  taller (II) con la misma huella, los mismos números, la misma tecla y el mismo ícono por papel. Cinco edificios nuevos:
  campos de tiro de mapuches, Etiopía y Palmares; talleres del Tawantinsuyu, los mapuches y Palmares (este último, el
  primer asedio de Palmares: el ariete). Los modelos de `118` conectados: ninguno con la maqueta.
- **Cada unidad en su edificio, ninguna perdida:** el asedio inca al taller; los arqueros mapuches, los jabalineros
  etíopes y los flecheiros, zagaieiros y espingardeiros de Palmares a su campo de tiro (el mocambo ya no entrena); los
  incendiarios al taller mapuche; el tapyi guaraní se separa en leñera y granero. Los árboles, intactos (C-159 c).
- **La grilla igual en los seis** (los paneles por edad y por función) y una **página «Más»** para el panel que no
  alcanza (Etiopía en la I).
- **Balance, solo datos y con causa medida:**
  - **Etiopía (R8):** el gult rinde 24 (era 17) y llega a 5 en la III y 7 en la IV. Su ingreso era el único que bajaba
    después del minuto 15; con el motor que libera aldeanos para la comida, **37 → 52 %**.
  - **Guaraníes (R1):** el Aty guasu trae un arquero cada 90 s (era 40) y su emboscada suma 10 % (era 15). Ese hito
    ganaba 22 de 27 con la normal y 12 de 14 entre expertos contra los cinco; ahora los guaraníes expertos van **67 → 56 %**.
- **IA normal (180):** pueblos **42–55 %** (`122`: 38–57). **Expertos (90):** estilos **33–60 %** (`122`: 27–60).
  Rendición 98 y 82 %, mediana 37:15 y 35:20, remontadas 31 y 27 %.
- **Hash** de `test_determinism`: **2450488439**, igual (esa prueba juega sin pueblo; ver Tropiezos). Guardado,
  **versión 5**.

## Quién entrena qué

Salida de [`quien_entrena.py`](quien_entrena.py) (antes: `f59836d4`, el `main` de `122`):

| Pueblo | Cuartel | Campo de tiro | Establo | Taller |
|---|---|---|---|---|
| **Tawantinsuyu** | Kallanka: guerrero, lancero | Warak'a kancha: hondero, boleador, galgueros (**sin el asedio**) | — (C-155 a: el caballo inca llega por el hito de Vilcabamba) | **Ruray wasi [verificar], nuevo**: ariete; desde la III el hondero de piedra caliente |
| **Mapuches** | Junta de guerra: **guerrero** (también en el lof), lancero | **Ramada de los arqueros, nuevo**: arquero | Corral (firma: ganado y montados) | **Taller de roble, nuevo**: ariete; desde la III los incendiarios |
| **Guaraníes** | Aty de guerra: guerrero, lancero | Guyrapa róga: arquero (**150 de madera**, era 125) | — (la caballería de las misiones sale del hito de la Misión) | Taller de tacuara: ariete, cañón de tacuara (**200**, era 150) |
| **Etiopía** | Campamento de chewa: chewa, guerrero de gaša | **Campo de los jabalineros, nuevo**: jabalinero (el mosquetero sigue en el hito de la Alianza) | Färäs bet (**en la I, la firma**; **175**, era 150): jinete noble, jinete, färäsäñña | Taller: ariete, pieza ligera |
| **Palmares** | Casa de guerra: gente de guerra, lanceiro, guarnição, capitão | **Casa dos flecheiros, nuevo**: flecheiro, zagaieiro, espingardeiro (**el mocambo ya no entrena**) | — | **Carpintaria de guerra, nuevo**: ariete (Palmares no tenía asedio) |
| **Ayutthaya** | Cuartel de la guardia: guerrero, lancero, ngao (**los defensores de Suan Phlu, solo en el barrio chino**) | Sanam ying thanu: arquero | Kraal (firma: elefantes) | Taller: ariete, cañón de muralla |

Números comunes en todos (`data/edificios.json`): cuartel 3×3, 150 de madera, edad I; campo de tiro 3×3, 150, I;
establo 3×3, 175, II (Etiopía en la I por C-152 a); taller 3×3, 200, II. Íconos del papel en la grilla
(`grilla.iconos`: campo de tiro → hondero, establo → jinete, taller → ariete).

**Lo que no entró, a propósito:**

- **La empalizada inca (fila 26).** La pirca es el cerco del Tawantinsuyu (su descripción, `proceso/58`); sumarla
  contradecía el dato histórico y llenaba el panel de la I. Queda como debilidad con fuente, como la piedra de los que
  no tienen piedra (`_doc_p127_empalizada`). Ayutthaya sí la suma (no la tenía en `construye`).
- **Galgueros (fila 37) y defensores de Suan Phlu (fila 38).** El pedido dice «cada pueblo conserva sus unidades»: los
  galgueros siguen en el campo de tiro inca (son tiro) y los defensores salen solo del barrio chino; juntarlos o sacarlos
  queda para la etapa 4 (firmas).
- **El establo guaraní.** C-155 a deja el establo donde hubo caballo; el caballo guaraní es de la misión y llega con su
  hito (como el inca con Vilcabamba). El modelo de `118` queda sin usar (`arte_siluetas.json → nuevos.guaranies`).

### El tapyi (fila 14)

El tapyi guaraní recibía alimento y madera. Ahora es la **leñera** común (sigue entrenando la canoa y con sus saberes:
kokue, canoas y óga de takuára, C-159 c) y suma el **granero** común, «Avati róga [verificar]» («casa del maíz», a
consultar), con el modelo del tapyi y la pila de grano como señal (`arte_siluetas.json → por_pueblo` ya no lo trata como
depósito mixto).

### Palmares y el mocambo

El mocambo deja de entrenar el flecheiro (C-153 a): queda como aldea, depósito y acogida, con sus saberes (forja,
hierro de Angola Janga, fojos). Para que la IA no levante mocambos de más como almacén (ya no «entrena»), el que
**acoge** cuenta como almacén alternativo (`SimAI`, una línea). La escuela de Palmares sigue sin el camino del asedio
(`escuela.caminos`), aunque ahora tenga ariete: el árbol queda como era.

## La grilla

- **Misma casilla por papel** en los seis: en los paneles por edad, cuartel A y campo de tiro S en la I, establo D
  (corral y kraal también: el establo propio va en la casilla del establo), taller A en la II, granero F en la I (y la
  qollqa); en la grilla por función, el establo propio va en X de Militar. `tests/grilla.gd` ahora controla que campo de
  tiro, establo y taller caigan en la misma tecla en todos.
- **Página «Más».** Con el campo de tiro y el establo en la I, el panel de la I de Etiopía tiene 13 edificios (los 11
  comunes, el gult y la corte nueva). Si un panel no alcanza, **V abre «Más»** y ahí van primero la puerta, la puerta de
  piedra y el puesto de vigía (`grilla.a_mas`; la puerta también se pone desde el trazo del muro), así lo propio queda en
  la primera página. Vale también para la grilla por función (Militar de Ayutthaya). `Grilla.MAS`, `tipos_edad`,
  `ruta_texto` («Q Edad I → V Más → Q»).

![Panel de la I de Etiopía](img/grilla_etiopia_e1_rec.jpg) ![Su página «Más»](img/grilla_etiopia_e1_mas_rec.jpg)

## Arte

Los seis modelos de `118` en `estilo.modelos` de cada pueblo (campos de tiro de mapuches, Etiopía y Palmares; talleres
del Tawantinsuyu, mapuches y Palmares) y el granero guaraní con el modelo del tapyi. `tests/siluetas.gd` controla que
cada edificio de producción y cada almacén que el pueblo levanta tenga su modelo (no la maqueta) y su señal en los tres
presets. Las notas de los recintos dicen desde cuándo están en el juego.

![Palmares en la IV: la casa dos flecheiros con sus dianas, la carpintaria de guerra con la grúa y el mocambo](img/palmares.jpg)

*Palmares (`--demo=base_completa --tipos=cuartel,campo_tiro,taller,mocambo`): el campo de tiro (dianas) y el taller
(grúa) con los modelos de `118`; el mocambo, arriba, ya sin entrenar.*

## IA, tutorial y campañas

- **IA:** `SimAI` ya construye por papel (`_producer_types` lee `produce`): los pueblos levantan su campo de tiro y su
  taller solos (`civ_smoke`: los seis los tienen al minuto 12). El gran weichan mapuche acelera también el campo de tiro
  y el taller (sus arqueros e incendiarios, que antes salían del cuartel).
- **Tutorial y Arte de la guerra** (Tawantinsuyu): no nombran dónde sale el asedio; la Guía, los consejos y la ficha
  leen el edificio de los datos (`Grilla.ruta_texto`). `lecciones` y `tutorial_letra` (los dos modos) en OK.
- **Campañas:** `campaign_smoke` igual a `122` línea por línea.

## Balance

### Ronda A: la etapa sola, sin pase de balance

IA normal, 180 partidas sin reloj (`tests/torneo.gd -- --seeds=4 --terreno=pampa,cerro,vados --hilos=4`), contra
`122`:

| Pueblo | `122` | Etapa 2 sola | cerro · pampa · vados |
|---|---|---|---|
| Ayutthaya | 55 % | 50 % | 55 · 45 · 50 |
| Etiopía | 38 % | **37 %** | 25 · 35 · 50 |
| Guaraníes | 53 % | 55 % | 50 · 55 · 60 |
| Mapuches | 42 % | 58 % | 65 · 60 · 50 |
| Palmares | 57 % | 43 % | 45 · 55 · 30 |
| Tawantinsuyu | 55 % | 57 % | 60 · 50 · 60 |

Solo Etiopía queda afuera. Palmares baja (el campo de tiro le cuesta 150 de madera que antes ponía el mocambo) y los
mapuches suben (el guerrero también en el cuartel y los arqueros en su edificio).

### Etiopía (R8): la causa

Perfil por minuto del torneo ([`perfil.py`](perfil.py); mediana de las 60 partidas de Etiopía, entre paréntesis el
cociente contra el rival):

| Minuto | 10 | 15 | 20 | 25 | 30 |
|---|---|---|---|---|---|
| Ingreso por minuto, ronda A | 1115 (1,15) | **1833 (1,37)** | 1612 (0,94) | 1485 (0,89) | **1468 (0,83)** |
| Ingreso de los otros cinco al 15 → 30 | | 1228–1621 | | | 1781–2144 (todos suben) |

**Etiopía es el único pueblo cuyo ingreso baja después del minuto 15**, con los mismos 42 aldeanos que los demás: va
adelante al 15 (poder 1,34) y pierde lo largo. La sonda ([`sonda_economia.gd`](sonda_economia.gd), 10 partidas por
pueblo en pampa, [salida](experimentos/sonda_etiopia3.txt)) dice por qué: al minuto 20–25 Etiopía tiene **8–11 aldeanos
en la arcilla** (los mapuches, 3–6) y **sus granjas rinden la mitad** (416 contra 832 por minuto, con más granjas). La
IA cuenta lo que da el motor propio como gente ya puesta en la riqueza (`SimAI._engine_rate`): el ganado mapuche
(hasta 180 por minuto) libera aldeanos para la comida; los 4 gult etíopes (≈ 95 por minuto) no alcanzan, y la corte
que se muda tampoco era la causa (el ingreso 3 minutos después de cada mudanza es igual al de antes: 1,03).

**El cambio (solo datos, `data/civs/etiopia.json → gult`):** renta 17 → 24 de riqueza (19 → 27 junto a la corte) y tope
4 → 5 en la III y 6 → 7 en la IV (la I y la II, iguales: su arranque ya era fuerte). Medición dirigida
(`--civ=etiopia`, las mismas 60 partidas): **37 → 50 %**, ingreso al 20 y al 25 de 0,94 y 0,89 a 1,01 y 0,97 del
rival, la IV de 30:26 a 27:26, contra Ayutthaya 1 → 4 de 12 y contra los mapuches 2 → 6 de 12
([salida](experimentos/etiopia_dirigida.txt)). En el torneo final, **52 %**.

### Guaraníes entre expertos (R1)

Primero, **el torneo de expertos tiene un sesgo**: con `--por=2` el primer pueblo de cada cruce es siempre Ayutthaya o
Etiopía (`tools/torneo_estilos.gd`, «pueblos rotando»), así que los guaraníes juegan 18 partidas y solo contra esos dos.
Para verlos contra todos, `torneo_estilos` suma `--civ=` y se jugaron 29 partidas con `--por=6`: **72 %**, contra los
cinco. El 67 % no era el azar de 18 partidas.

La causa, por hito de la II ([`juntar.py`](juntar.py) y el desglose por hito):

| | Aty guasu (militar) | Casa del karai (economía) |
|---|---|---|
| IA normal (60 partidas guaraníes) | **22 de 27 (81 %)** | 12 de 33 (36 %) |
| Expertos, contra los cinco (`--por=6`, 29) | **12 de 14 (86 %)** | 9 de 15 (60 %) |
| Expertos, el torneo (`--por=2`, 18) | **8 de 9** | 4 de 9 |

El Aty guasu trae **un arquero gratis cada 40 s** desde la II (unos 110 de recursos por minuto, lo mismo que el Kraal
real que en `117` se bajó de 120 a 150 s) y le suma 15 % a la emboscada, que ya es 50 % en el monte: con el hostigador y
el control, los arqueros del monte ganan todo lo que dura de 25 a 45 minutos.

**El cambio (solo datos, `data/civs/guaranies.json → aty_guasu`):** primero un arquero cada 60 s (entre expertos el
camino siguió 9 de 9, [`f_guaranies_expertos_60s`](registros/)); después **cada 90 s y la emboscada +10 %**. Resultado:
expertos **12 → 10 de 18 (67 → 56 %)**, el Aty guasu 8 → 6 de 9; con la normal los guaraníes **57 → 52 %** (el Aty
guasu 22 → 19 de 27, la Casa del karai igual).

### Cómo se armaron los torneos finales

Las partidas son deterministas: el mismo cruce, la misma semilla y el mismo mapa terminan igual
([`mismas.py`](mismas.py): las 75 que se repitieron, iguales). Un cambio de datos de un pueblo solo cambia las partidas
de ese pueblo. Por eso el torneo final se armó con [`juntar.py`](juntar.py) y no se volvió a jugar entero cada vez:

- **IA normal (180):** las 120 partidas sin Etiopía ni guaraníes de la ronda A; las de Etiopía de la medición dirigida
  con el gult nuevo; las 60 guaraníes de la medición dirigida con el Aty guasu final (que incluyen los cruces con
  Etiopía, ya con su gult).
- **Expertos (90):** el torneo entero con el gult nuevo (`tools/torneo_estilos.gd -- --nivel=experto --por=2 --hilos=4
  --terreno=pampa,cerro,vados`) y sus 18 partidas guaraníes vueltas a jugar con el Aty guasu final (`--civ=guaranies`).

### IA normal, final (180)

| Pueblo | `122` | Ronda A | **Final** | cerro · pampa · vados |
|---|---|---|---|---|
| Ayutthaya | 55 % | 50 % | **45 %** | 45 · 50 · 40 |
| Etiopía | 38 % | 37 % | **52 %** | 55 · 45 · 55 |
| Guaraníes | 53 % | 55 % | **52 %** | 55 · 45 · 55 |
| Mapuches | 42 % | 58 % | **55 %** | 50 · 60 · 55 |
| Palmares | 57 % | 43 % | **42 %** | 40 · 55 · 30 |
| Tawantinsuyu | 55 % | 57 % | **55 %** | 55 · 45 · 65 |

**Todos entre 40 y 60 %** (`122`: 38–57). Palmares queda abajo de la banda (42 %): pierde con los guaraníes (3 de 12) y
los mapuches (4 de 12); la causa es el campo de tiro que antes ponía el mocambo, y se mira en la etapa 4 (firmas).

### Expertos, final (90)

| Estilo | `122` | **Final** | | Pueblo (sesgado, ver arriba) | `122` | **Final** |
|---|---|---|---|---|---|---|
| rush | 53 % | **60 %** | | Ayutthaya (57) | 49 % | 44 % |
| hostigador | 60 % | **50 %** | | Etiopía (60) | 48 % | 55 % |
| castillo rápido | 60 % | **57 %** | | Guaraníes (18) | 67 % | **56 %** |
| control | 50 % | **53 %** | | Mapuches (18) | 44 % | 50 % |
| tortuga | 50 % | **33 %** | | Palmares (15) | 53 % | 27 % |
| boom | 27 % | **47 %** | | Tawantinsuyu (12) | 42 % | 75 % |

**Ningún estilo arriba del 65 %** (el más alto, el rush, 60). Kraal real 69 → 61 %, Wat 14 % (igual). El Tawantinsuyu
(9 de 12) y Palmares (4 de 15) entre expertos salen de 12 y 15 partidas contra Ayutthaya y Etiopía solamente: quedan
anotados con el sesgo del torneo (PENDIENTES).

### Remontadas, duración y finales

| | Normal `122` | **Normal final** | Expertos `122` | **Expertos final** |
|---|---|---|---|---|
| Finales | rendición 95 · conquista 3 · sitios 2 % | **rendición 98 · conquista 2 %** | rendición 82 · sitios 12 · maravilla 3 · conquista 1 · tope 1 % | **rendición 82 · maravilla 11 · sitios 4 · conquista 1 · tope 1 %** |
| Duración (mediana, Q1–Q3) | 36:50 (27:00–44:30) | **37:15 (28:10–45:30)** | 32:00 (25:34–43:50) | **35:20 (26:30–46:37)** |
| Terminan antes del 30 | 29 % | 28 % | 41 % | 37 % |
| Remontadas (atrás al 15 y gana) | 33 % | **31 %** | 40 % | **27 %** |
| Gana el de más poder al 20 | 79 % | 82 % | 76 % | 74 % |
| II · III · IV (mediana) | 5:14 · 16:25 · 26:49 | 5:16 · 16:37 · 26:22 | — | 5:05 · 16:15 · 25:55 |

- La normal queda igual de larga y con las remontadas en la meta (≥ 30 %).
- **Entre expertos bajan las remontadas (40 → 27 %) y suben las maravillas (3 → 10 de 90)**, con mediana de 52:33: con
  los talleres y los campos de tiro, las partidas largas se cierran menos por sitios (11 → 4) y llegan a la maravilla.
  Queda anotado (PENDIENTES R2).

## Pruebas

| Prueba | Resultado |
|---|---|
| `test_determinism` | **OK**, hash **2450488439** (igual: juega sin pueblo) ([salida](pruebas/test_determinism.txt)) |
| `bench` | 200 unidades, 600 ticks: **4,63 ms** por tick, peor 61,7 (`122`: 4,51 y 59,9) ([salida](pruebas/bench.txt)) |
| `civ_smoke` | sin errores; los seis levantan su campo de tiro y su taller ([salida](pruebas/civ_smoke.txt)) |
| `campaign_smoke` | igual a `122` línea por línea ([salida](pruebas/campaign_smoke.txt)) |
| `guardado` (versión 5) | OK ([salida](pruebas/guardado.txt)) |
| `mecanicas`, `saberes`, `juego_tardio` | OK ([mecánicas](pruebas/mecanicas.txt), [saberes](pruebas/saberes.txt), [juego tardío](pruebas/juego_tardio.txt)) |
| `rendicion` | OK. El caso C (2 contra 2, el equipo golpeado) se rendía a las 12:00 y ahora a las **16:40**: la Etiopía golpeada ve subir su poder con el gult nuevo unos minutos más; el horizonte de la prueba pasó de 15 a 20 minutos ([salida](pruebas/rendicion.txt)) |
| `salud_ia` | OK, 3 avisos de la prueba (`122`: 4): inca sin mercado al 15, guaraní con 4 de tropa en ese minuto, Palmares con recursos parados; Etiopía con 2 edificios de producción al 15 (era 4: campo de tiro y färäs bet, sin cuartel todavía) ([salida](pruebas/salud_ia.txt)) |
| `lecciones`, `tutorial_letra` (letra e indefenso) | OK ([lecciones](pruebas/lecciones.txt), [letra](pruebas/tutorial_letra_letra.txt), [indefenso](pruebas/tutorial_letra_indefenso.txt)) |
| `iconos`, `grilla`, `casillas`, `seleccion_pueblo` | OK ([íconos](pruebas/iconos.txt), [grilla](pruebas/grilla.txt), [casillas](pruebas/casillas.txt), [selección](pruebas/seleccion_pueblo.txt)) |
| `siluetas` | OK, con el control nuevo de los modelos ([salida](pruebas/siluetas.txt)) |
| Autotest con ventana, `--civ=guaranies --terreno=llano` | **AUTOTEST: OK**, 264 controles ([salida](pruebas/autotest_guaranies.txt)) |
| Autotest con ventana, Etiopía, Palmares, mapuches, Ayutthaya, Tawantinsuyu (llano) | **OK** los cinco (273, 264, 242, 270 y 271 controles). El del Tawantinsuyu falló una vez en un solo control de la escolta («el escolta va con la patrulla») con un torneo corriendo al lado; repetido sin carga, OK. El SCRIPT ERROR del mapuche (`autotest_fluidez2.gd:120`, la ruka no es casa sin depósito) ya estaba en `122` |

## Tropiezos

- **El panel de la I no alcanzaba.** Con el núcleo común, Etiopía tiene 13 edificios en la I y la grilla los dejaba
  afuera con un aviso en la consola; con la empalizada, también el Tawantinsuyu. De ahí la página «Más».
- **La pirca.** La fila 26 del plan sumaba la empalizada inca, pero los datos dicen que «los incas no levantan
  empalizada: la pirca es su cerco». No se sumó.
- **Los torneos leen los datos en cada partida** (`Sim.new` carga `data/`): mientras corre uno no se toca `data/` ni
  `src/sim/`.
- **El hash de `test_determinism` no cambió** (2450488439): esa prueba juega 5 minutos sin pueblo (la capa común), y la
  etapa solo toca a los seis.
- La sonda de la economía (`sonda_economia.gd`) cuenta los ociosos y la gente por recurso; la mediana de una clave que
  falta en una partida se calcula sin esa partida (los ociosos de un minuto sin ociosos no cuentan): el resumen por
  mudanzas usa la suma con ceros.
- **El sesgo del torneo de expertos** (`--por=2`: el primer pueblo es siempre Ayutthaya o Etiopía). Explica por qué los
  guaraníes, el Tawantinsuyu y Palmares se miden con 12 a 18 partidas y contra dos rivales. Se agregó `--civ=` a
  `tools/torneo_estilos.gd` para medir a uno contra todos con `--por=6`.
- **Un arquero cada 60 s no alcanzó** entre expertos (el Aty guasu siguió 9 de 9); hizo falta 90 s y la emboscada.
- **El primer torneo normal final se cortó a las 75 partidas**: iba a repetir exactamente la previsión armada con la
  ronda A y la medición de Etiopía (las 75 iguales), y hacía falta la máquina para los expertos.
- **Tiempos:** la ronda A, 2 h 35 min; la de Etiopía, 1 h 40 min; los expertos, 2 h 20 min; cada medición guaraní,
  1 h (normal) y 25 min (expertos), con 4 hilos.

## Consultas

- **C-166** · ¿La empalizada inca? La fila 26 del plan la suma; los datos dicen que la pirca es el cerco inca.

## Commits

- `Proceso 127: arranque`
- `Proceso 127: el núcleo de producción común (cuartel, campo de tiro, establo y taller por papel en los seis pueblos), página «Más» de la grilla, modelos de 118 conectados, guardado 5`
- `Proceso 127: Etiopía (R8), el gult rinde 24 (27 junto a la corte) y llega a 5 en la III y 7 en la IV; medición dirigida 37 → 50 %`
- `Proceso 127: guaraníes (R1), el Aty guasu trae un arquero cada 90 s (era 40) y su emboscada +10 % (era +15); torneo_estilos --civ; herramientas de medición`
- `Proceso 127: torneos finales, documentos y pruebas`
