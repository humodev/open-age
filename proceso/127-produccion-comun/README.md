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

‹se completa al cerrar›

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

‹se completa al cerrar›

### Guaraníes entre expertos (R1)

‹se completa al cerrar›

## Pruebas

‹se completa al cerrar›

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

## Commits

‹se completa al cerrar›
