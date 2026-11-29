# 69 · Diseño competitivo: las respuestas C-109 a C-121 (2026-11-29)

> **Pedido:** aplicar las respuestas del autor a C-109 a C-121 (`proceso/CONSULTAS.md`, «página de consultas», 2026-11-29): los tamaños que quedaban (59), los caminos y los árboles (64) y los siete cambios de diseño competitivo que salieron del torneo de expertos (35). Todo número en `data/`, la simulación determinista. Medir con el torneo de estilos (90 partidas, comparado con la etapa 35), el torneo del hito de la IA normal (4 semillas) y una revisión del panel.

## Respuesta → cambio

| Consulta | Respuesta | Qué cambió | Dónde |
|---|---|---|---|
| C-109 | a) lof y mocambo en 3×3 | Nada: ya estaban así | — |
| C-110 | a) maravilla 6×6 | Nada: ya era así | — |
| C-111 | b) casa del arco guaraní 3×3 | *Guyrapa róga* 2×2 → **3×3** | `guaranies.json → edificios.campo_tiro` |
| C-112 | b) mercado neutral 4×4 | Feria 3×3 → **4×4**; el generador lee el tamaño (antes suponía 3×3 en ocho lugares) | `edificios.json → mercado_neutral`, `sim_comercio.gd` |
| C-113 | a) caminos solo incas | Nada (ver «Tropiezos») | — |
| C-114 | a) los árboles así | Nada | — |
| C-115 | a) puesto de vigía y armadura de aldeanos | **Puesto de vigía** (1×1, 60 de madera, flechas, refugio para 3, solo junto a un almacén propio) y **Ropa acolchada** en la II (+2/+1 de armadura y +20 % de vida a los aldeanos). La IA compra la mejora, levanta puestos junto a sus almacenes lejanos y la campana mira los puestos | `edificios.json → puesto_vigia`, `tecnologias.json → armadura_aldeanos`, `reglas.ia_vigias`, `sim_ai._watch_posts` |
| C-116 | a) pico propio en la III y herrería II | La herrería II ya estaba en la III. Un pico por pueblo, con lo que ya había (tabla abajo) | `data/civs/*.json` |
| C-117 | a) la IV más cara, lenta y con menos ventaja | Hito de la IV 1800/1200/400 → **2200/1500/500** y 210 → **270 s**; élite +10 % → **+5 %** de ataque; herrería III de ataque +2 → **+1** (D-035) | `edades.json`, `tecnologias.json` |
| C-118 | a) torres y fortalezas, y reparar | Torre: piedra 150 → 100, vida 1000 → 1200. Fortaleza: piedra 450 → 350, vida 3500 → 4000 (las propias, la piedra en proporción). Las dos con bono contra la distancia, el explorador y los montados livianos (`ligero`). Reparar lo propio, +50 % de velocidad | `edificios.json`, `unidades.json → jinete.ligero`, `reglas.reparacion_propia_pct`, `Sim.attack_bonus` |
| C-119 | «solo unidades religiosas» | **Solo la unidad religiosa toma los sitios** (D-034); cualquier unidad rival junto al sitio frena la toma. Unidad nueva por pueblo, que no pelea ni cura; la IA la entrena y la escolta; el tutorial y el Arte de la guerra la dan | `reglas.sitios.captura_solo_religiosos`, `unidades.json → guia`, `reglas.ia_guias`, `sim_mods._sacred`, `sim_ai._guides` |
| C-120 | a) Palmares y el lof | **Palmares:** cada casa a 6 casillas de un mocambo, +3 de fama por minuto (hasta 6); con 4 casas es un mocambo grande y recibe una persona cada 45 s sin fama. La IA pone casas junto al mocambo más chico y la experta se expande con mocambos. **Mapuches:** el lof cuesta 30 % más por cada lof propio | `palmares.json → modulos.mocambo_crece`, `ia_expansion`; `mapuches.json → lof.costo_sube_pct`; `Sim.build_cost` |
| C-121 | b) la corte deja un depósito | Al mudarse, la corte vieja deja un *gotära* (granero) en medio de su huella | `etiopia.json → corte_nueva.funda_corte.deja`, `Sim._move_court` |

### El pico de la III de cada pueblo (C-116)

Lo pedido: «preferir lo que ya hay, movido o reforzado». Nada nuevo. Se mantienen 2 · 3 · 3 saberes por edad (`tests/saberes.gd`): lo que sube a la III cambia de lugar con uno económico o de remedios.

| Pueblo | Pico de la III | Antes |
|---|---|---|
| Tawantinsuyu | *Champi*, la porra de metal: **+2** de ataque al choque | +1 |
| Mapuches | *Kawellu* (remonta propia) **pasa a la III** (200/150): +5 % de vida a los montados y la gente a caballo 10 % más barata. El *lawen* pasa a la IV | IV, 300/200 |
| Guaraníes | *U'y hatã* (flecha dura) **pasa a la III** (150/150): +1 a la distancia. La *óga de takuára* pasa a la IV | IV, 200/200 |
| Etiopía | Cota de malla: **+2** de armadura contra el cuerpo a cuerpo al choque | +1 |
| Palmares | *Sanguar*: **25 %** menos daño de la distancia en movimiento | 15 % |
| Ayutthaya | *Ngao* (línea de la III): **150** de vida y **11** de ataque | 130 y 9 |

En los seis, además, la herrería II (ataque y armadura) y el nivel veterano de cada línea, que ya eran de la III.

### La unidad religiosa de cada pueblo (C-119)

Ningún pueblo tenía una unidad religiosa ni un sanador (el sanador del diseño 27, §6, quedó como mejoras). Se sumó una común, `unidades.guia`: no pelea (ataque 0) ni cura, se entrena desde la II donde se entrena el explorador (`junto_a`) y cuesta 50 de alimento y 100 de riqueza. Cada pueblo le da nombre y texto.

Las reglas de los historiadores: nada sagrado como arma, nada que pelee, nombres respetuosos. Además, ya estaban cerradas tres prohibiciones: nada de machi, rewe ni foye en las mecánicas mapuches; nada de opy ni karai en las guaraníes; nada religioso en Palmares (calundu, nganga). Por eso hay dos criterios:

| Pueblo | Unidad | Por qué | Consulta |
|---|---|---|---|
| Etiopía | Monje (*mänäkos*) [verificar] | El monacato de la Iglesia Tewahedo es una institución documentada y no pelea | Q-01 |
| Ayutthaya | Monje (*phra*) [verificar] | El monje theravada del wat; sin imagen del Buda | Q-14 |
| Tawantinsuyu | *Umu* (sacerdote) [verificar] | El sacerdote andino de los cronistas (Cobo) | Q-09 |
| Guaraníes | *Tujá* (anciano) [verificar] | No es el karai: el especialista de lo sagrado no entra en la mecánica hasta la consulta mbyá | Q-07 |
| Mapuches | *Kimche* (sabio) [verificar] | No es la machi: la persona sabia de la comunidad | Q-06 |
| Palmares | *Mais-velho* (ancião) [verificar] | Los más viejos del mocambo, que guardan la memoria; nada religioso | Q-10 |

La figura es de maqueta (`CivMeshes._person`, función `religioso`): bastón alto y manto claro, sin arma ni símbolo. Todo va a una consulta nueva a comunidades, **Q-29** (`docs/diseno/29`), y al autor, **C-122**.

**La IA** (`sim_ai._guides`, `reglas.ia_guias`): con sitios en el mapa y la edad para tomarlos, entrena hasta 2 (de a una) y manda cada una al sitio que no es del equipo: el del grupo que disputa sitios o el más cercano sin tropa rival, con 4 de escolta. Si la tropa rival cerca la supera, vuelve a la capital.

**Misiones:** el tutorial (o6) y el Arte de la guerra (arte-4) piden tomar sitios. Las dos dan el umu al empezar y el texto lo dice. En arte-4 la guía va de sitio en sitio: las medallas pasan de 60/90/150 s a 100/140/210 s. Las campañas no tienen sitios.

## Pasos y medición

PENDIENTE

## Tropiezos

PENDIENTE

## Commits

PENDIENTE
