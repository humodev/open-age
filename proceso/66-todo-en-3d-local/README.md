# 66 · Todo en 3D, en local

> **Pedido del autor (2026-11-28):** hacer en 3D LOCAL (gratis) todo lo que faltaba, aprovechando al máximo el pipeline local, y DOCUMENTAR qué es cada pieza y cómo se hizo, para poder rehacerla en Meshy más adelante. Inventario de todos los edificios de los 18 pueblos y de los neutrales; primero los neutrales y las sobras del proceso 64, después los seis jugables y por último los rivales solo de IA, con juegos compartidos (andinos sobre el inca, tupíes cerca del guaraní, un juego colonial común con detalles por potencia; Adal y Birmania propios). Catálogo de todas las piezas 3D (`docs/catalogo-3d.md` y `data/catalogo_3d.json`). Capturas por grupo en dos colores.


## Inventario

`inventario.py` arma la tabla desde los datos. Qué cuenta como «lo que el pueblo levanta de verdad»:
- **jugables:** `construye` más los seis hitos;
- **solo IA:** el `construye` del aldeano de `data/unidades.json` más fortaleza, maravilla y los dos hitos comunes (la IA los levanta: `src/sim/sim_ai.gd`), menos `sin_edificios`; las potencias que heredan de `invasores` toman lo de la base. Las campañas no agregan tipos: los rivales de las misiones (`faccion`) juegan con la IA y arrancan con su centro;
- **neutrales** (dueño -1): la feria en sus tres estilos (por terreno), el ingenio, el sitio sagrado y Lalibela.

Antes de este proceso ([tabla entera](pruebas/inventario_antes.md)): **local 86, recinto 15, pieza por casillas 94, maqueta 130**. Las 130 maquetas: 120 de los doce rivales (10 tipos cada uno), las 6 neutrales y 4 sobras de los jugables (corral y hoyo mapuches, gult etíope, fojo de Palmares).

Después ([tabla entera](pruebas/inventario_despues.md)): **local 119, recinto 112, pieza por casillas 94, maqueta 0**. Todo edificio que el juego puede mostrar tiene ya un modelo 3D o un recinto.

| | Antes | Después |
|---|---|---|
| Modelo del pipeline local (`local/…`) | 86 | 119 |
| Recinto armado por partes (`recinto/…`) | 15 | 112 |
| Pieza por casillas (muros, puertas, caminos, campos) | 94 | 94 |
| Maqueta procedural | 130 | **0** |

**Piezas nuevas del pipeline (19 GLB):** casa redonda de piedra y de bahareque (andinos), mirador tupí, huanca (sitio sagrado), ingenio, almacén, cuerpo de guardia, garita, casa de ladrillo holandesa y casa bandeirista de taipa (coloniales), casa de Harar, tienda del imán, torre del Jugol y cuartel (Adal), *ein*, cuartel, sala del *pyatthat*, *kyaung* y *zedi* (Birmania). Referencias:

![Referencias de FLUX (intento a)](img/referencias_a.jpg)

**Descartadas** (quedan en `piezas_66.json` con su motivo y en el catálogo): la mezquita de Adal (FLUX le puso una cruz dos veces), Lalibela (losa y torre en T), y la casa encalada y la capilla coloniales (tres intentos: el alfa por fondo se come las paredes blancas y Paint las agrisa). Lalibela, la casa y la capilla van procedurales en `Recintos._prop`.

## Catálogo 3D

`catalogo.py` escribe [`docs/catalogo-3d.md`](../../docs/catalogo-3d.md) y `data/catalogo_3d.json`: **370 entradas** (99 edificios sueltos, 112 recintos, 19 estilos de piezas por casillas, 12 aldeanos, 23 soldados, 3 montados, 18 animales, 10 del paisaje, KayKit y 73 GLB sin uso). Por pieza: usos (pueblo, id, nombre), fuente (Meshy, pipeline local, recinto, procedural, KayKit), referencia y prompt (o imágenes de entrada de Meshy, sacadas de `assets/generados/registro.jsonl`), receta, GLB, rig, método y cobertura del color del equipo, debilidades y prioridad para rehacer en Meshy con el motivo. Tiene una sección «Cómo recrear» con los comandos de cada fuente. Las debilidades y prioridades a mano están en `NOTAS` del script; lo demás sale de los datos, así que se regenera con un comando.

Prioridad alta para Meshy: la casa colonial encalada (procedural), el almacén colonial, Lalibela, el hito y la maravilla de Adal (sin mezquita), el fortín de Ayutthaya y el Qorikancha.

## Método

- **Piezas sueltas con el pipeline** (`piezas.py` → `piezas_66.json`): un edificio por referencia, reglas históricas al frente del prompt, lo que toma el color en rojo plano y lo sagrado sin rojo.
- **Conjuntos con `recintos.gd`** (`recintos_66.py` → `data/arte_recintos.json`, 93 recintos nuevos): cerco, piezas del pipeline y utilería. Utilería nueva en `Recintos._prop`: bandera de colores fijos (por potencia), estacas (trampas), ovejas, caña, barriles, tienda, surcos, piedras paradas, muelle, canoa, agua e iglesia en cruz (Lalibela). Las piezas aceptan `"tinte"` (la misma casa con otro material).
- **Un renglón por edificio** (`conectar_66.py <grupo>`): en `data/civs/<pueblo>.json → estilo.modelos`; los neutrales en `data/arte_base.json → modelos_neutrales` (nuevo: `WorldView._modelo_de` los busca para el dueño -1). Solo conecta lo que existe.
- **Capturas** (`capturas.py <grupo>`): partida real con `--demo=base_completa --tipos=…`, edad IV, en azul y violeta. Nuevo en el demo: `--neutrales=…` (edificios del dueño -1) y la cámara al medio de lo puesto cuando hay `--tipos`.

## Grupos

### Andinos (chankas, caranquis, cañaris)

Casa redonda propia (los cañaris construían en planta circular, los incas en rectángulo): de piedra para los chankas, de bahareque para caranquis y cañaris. Lo demás, recintos con pirca, depósitos redondos (la qollqa inca) y lo propio de cada uno: la aldea de cumbre chanka y la imagen de Uscovilca (huaca sin color); la tola caranqui (cerro con la casa del señor) y el fuerte de cresta de Pambamarca; Guapondélig cañari.

![Chankas, azul](img/chankas_azul.jpg)
![Chankas, violeta](img/chankas_violeta.jpg)
![Caranquis, azul](img/caranquis_azul.jpg)
![Caranquis, violeta](img/caranquis_violeta.jpg)
![Cañaris, azul](img/canaris_azul.jpg)
![Cañaris, violeta](img/canaris_violeta.jpg)

### Tupíes

Oca, cuartel, depósito y mercado guaraníes (pueblos parientes); propios: la taba (ocas en ronda con doble empalizada), la caiçara, los hitos y el mirador de palos (pipeline).

![Tupíes, azul](img/tupies_azul.jpg)
![Tupíes, violeta](img/tupies_violeta.jpg)

### Sobras del proceso 64

Corral mapuche (palos, caballos, ovejas, bebedero), gult etíope (campo de tef en surcos con el gojjo bet), hoyo con estacas y fojo con estrepes (recintos de 1×1).

Capturas de las sobras (el hoyo y el fojo casi no se ven, como corresponde a una trampa):

![Corral y hoyo mapuches, azul](img/mapuches_azul.jpg)
![Corral y hoyo mapuches, violeta](img/mapuches_violeta.jpg)
![Gult etíope, azul](img/etiopia_azul.jpg)
![Gult etíope, violeta](img/etiopia_violeta.jpg)
![Fojo de Palmares, azul](img/palmares_azul.jpg)
![Fojo de Palmares, violeta](img/palmares_violeta.jpg)

### Neutrales del mapa

Dueño -1, sin color del equipo (los toldos toman el gris neutral). `data/arte_base.json → modelos_neutrales`:
- **Feria** en tres estilos, según el terreno: feria (puestos en ronda y banderín ocre), puerto de río (muelle, canoas, el almacén colonial) y feria de altura (pirca baja, llamas, casa redonda).
- **Ingenio:** la casa de moenda del pipeline, la casa de purgar, caña, barriles y bueyes en un cerco de palos.
- **Sitio sagrado:** círculo de piedras paradas alrededor de una huanca del pipeline.
- **Lalibela:** la iglesia en cruz griega (Bete Giyorgis) en su foso de toba roja, procedural: el pipeline la dio como losa y como torre.

Con el centro inca de referencia; en el llano (feria), el río (puerto) y la montaña (altura):

![Neutrales en el llano, azul](img/tawantinsuyu_llano_azul.jpg)
![Neutrales en el llano, violeta](img/tawantinsuyu_llano_violeta.jpg)
![Neutrales en el río](img/tawantinsuyu_rio_azul.jpg)
![Neutrales en la montaña](img/tawantinsuyu_montana_azul.jpg)

### Potencias coloniales (invasores, Castilla, Portugal, Países Bajos, Francia, paulistas)

Un juego común: cuerpo de guardia, garita, almacén e ingenio del pipeline; casa encalada y capilla procedurales (el pipeline no dio las paredes blancas en tres intentos). Por potencia cambian el muro (revoque encalado; ladrillo en los Países Bajos; sillar gris en Francia; taipa con empalizada en el arraial paulista), la casa (la de ladrillo con hastial escalonado holandesa, la bandeirista de taipa) y la **bandera de colores fijos** (Castilla: aspa de Borgoña; Países Bajos: la del príncipe, naranja, blanco y azul; Francia: blanca; Portugal: blanca y azul, a verificar; los paulistas, sin bandera). La capilla es chica y sin color del equipo (sin realce religioso). El color del equipo va en la faja del muro, los paños de la puerta, los toldos y las máscaras.

![Invasores, azul](img/invasores_azul.jpg)
![Invasores, violeta](img/invasores_violeta.jpg)
![Castilla, azul](img/castilla_azul.jpg)
![Castilla, violeta](img/castilla_violeta.jpg)
![Portugal, azul](img/portugal_azul.jpg)
![Portugal, violeta](img/portugal_violeta.jpg)
![Países Bajos, azul](img/holanda_azul.jpg)
![Países Bajos, violeta](img/holanda_violeta.jpg)
![Francia, azul](img/francia_azul.jpg)
![Francia, violeta](img/francia_violeta.jpg)
![Paulistas, azul](img/paulistas_azul.jpg)
![Paulistas, violeta](img/paulistas_violeta.jpg)

### Adal

Casa de Harar de piedra revocada y techo plano, torre del Jugol, cuartel y la tienda del imán, del pipeline. El campamento móvil del imán como centro (tiendas, caballos, estandartes); el Jugol en anillo irregular con torres en la fortaleza y la maravilla (Harar); cañones otomanos en el hito de guerra (desde 1541). **Sin mezquita:** FLUX la pintó dos veces con una cruz arriba, aun pidiendo «no cross»; queda pendiente (ver «Pendientes»).

![Adal, azul](img/adal_azul.jpg)
![Adal, violeta](img/adal_violeta.jpg)

### Birmania

Lo que la maqueta de C-71 adelantaba, en 3D: la casa de teca sobre pilotes (*ein*), el cuartel de teca, la sala real bajo el *pyatthat*, el monasterio de teca (*kyaung*) y la estupa en campana (*zedi*), del pipeline. El *myo* (plaza amurallada de ladrillo con la sala del pyatthat), el fuerte de troncos de 1765–1767 como torre, el kyaung como hito de la abundancia y la zedi de la victoria como hito de la guerra. **Lo sagrado sin color:** kyaung y zedi van sin máscara, y sus recintos sin faja ni paños (queda el estandarte del juego).

![Birmania, azul](img/birmanos_azul.jpg)
![Birmania, violeta](img/birmanos_violeta.jpg)

## Pruebas

| Prueba | Resultado |
|---|---|
| `test_determinism` | OK, hash **3617052205, igual** (todo es imagen) ([salida](pruebas/test_determinism.txt)) |
| `civ_smoke` | Sin errores ([salida](pruebas/civ_smoke.txt)) |
| `campaign_smoke` | Sin errores, todas las misiones con sus rivales ([salida](pruebas/campaign_smoke.txt)) |
| `iconos` | OK, 780 grillas ([salida](pruebas/iconos.txt)) |
| `grilla` | OK ([salida](pruebas/grilla.txt)) |
| Autotest con ventana (`--autotest --civ=etiopia --terreno=llano`) | OK, 260 controles, a la primera ([salida](pruebas/autotest_etiopia.txt)) |
| FPS, base de la IV con todos los edificios nuevos (`--demo=base_completa --perf`) | Castilla 138–145, Birmania 143–145, chankas 141–145 (tope del monitor), 770–890 objetos dibujados ([salida](pruebas/fps.txt)) |

## Tropiezos

- **Paredes blancas:** con fondo gris claro, `gen3d_entradas.py` arma el alfa por la distancia al color del fondo y se come el encalado: la casa colonial salió como un prisma de tejas. Con fondo oscuro salió de frente (una lámina) y desde 40°, rota. Lo mismo que el fortín de Ayutthaya del proceso 65. Las referencias blancas ahora piden fondo carbón; casa y capilla quedaron procedurales.
- **Tejas pardas en la máscara:** con ±15° de tono, las tejas del ingenio entraban como color del equipo (46 %). Coloniales a ±8° y el ingenio sin faja: 23 %.
- **FLUX y los símbolos:** la mezquita salió dos veces con cruz aun pidiendo «no cross» (como la cruz de la iglesia etíope del proceso 58).
- **CUDA sin memoria** en Paint una vez (otro proceso usó la GPU un momento): se reanudó; el pipeline saltea los pasos hechos.
- **Patio flotante:** sobre un cerro (`monte`), el patio es una losa a la altura de la cima; en la cumbre chanka tapaba todo. Sin patio sobre cerros.
- **Demo con pocos edificios:** la cámara quedaba lejos de lo puesto; ahora va al medio con `--tipos`.
- **Herencia de estilo:** las potencias heredan de `invasores`, pero un `estilo` propio pisa entero al heredado: cada potencia lleva una copia del estilo con sus modelos (anotado en `_estilo`).

## Pendientes

- Mezquita de Adal: otra referencia (por ejemplo, la mezquita de Jami de Harar con sus dos alminares) o Meshy, y revisar con alguien de Harar.
- La casa y la capilla coloniales en Meshy, con la referencia de fondo oscuro (`colonial_casa_43`); el almacén, igual.
- Las banderas de Portugal [verificar] y de los paulistas.
- El techo azul oscuro del *ein* birmano se puede confundir con el equipo azul.

## Commits

- `54c43a4` inventario, herramientas, andinos, tupíes y sobras
- `7a6e104` neutrales y potencias coloniales
- `6a6da02` Adal
- `3200147` Birmania
- (este) catálogo 3D, pruebas, inventario final, índice y estado
