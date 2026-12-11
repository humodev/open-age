# 114 · Obra y derrumbe: edificios que cuentan su estado

**Pedido (equipo de arte: artista técnico y efectos, con los veteranos del AoE4 mirando):** que los edificios digan en qué estado están, como en el AoE4. La obra tiene que verse por etapas: el cimiento marcado, después el andamio con muros a medio levantar y al final el edificio terminado. El daño tiene que verse en grietas, partes rotas, hollín, fuego y humo. El derrumbe tiene que dejar satisfecho: se cae con polvo, queda un montón de escombros y el montón se va de a poco. El autor pidió sistemas **genéricos**, que sirvan solos para todos los edificios de todos los pueblos, sin trabajo a mano por modelo. Es el mismo rumbo de un núcleo compartido con pieles por pueblo que analiza `proceso/112`. Todos los valores van en datos. Solo imagen: el hash no cambia (**827098674**).

**Estado:** hecho. Hash igual (827098674).

## Qué había (proceso/71)

`Pulido` ya tenía la obra de los modelos locales en tres etapas, humo y fuego con el daño (dos niveles) y un derrumbe con polvo y escombros grises. Al revisarlo aparecieron cuatro huecos:

- **La obra se veía entera en los presets medio, alto y ultra.** `obra_revelar` solo sabía convertir los materiales comunes y los de `equipo_3d`. Desde `proceso/93`, los modelos locales usan `edificio_material.gdshader`. Ese material no se convertía, la geometría quedaba entre las «ocultas», y como la base estaba a la altura del suelo, se mostraba desde el 0 %.
- Las maquetas (los edificios sin modelo) y los recintos no subían de a poco: saltaban de etapa en etapa.
- El andamio era siempre de madera, y los muros y las torres no tenían daño.
- Los escombros eran iguales para todos, cualquiera fuera el material, y no había topes para una pelea con muchos edificios ardiendo.

## Qué se hizo

Todo nuevo está en `src/game/estado_edificio.gd` (`EstadoEdificio`) y `data/arte_estado_edificio.json`. `Pulido` lo usa, y `WorldView` solo le pasa el edificio.

### 1. Obra

- **El edificio sube cortado a la altura de lo construido**, con una franja clara de material nuevo en el borde. Ahora funciona con cualquier material:
  - los comunes, `equipo_3d` y **`edificio_material`** pasan a `obra_revelar` mientras dura la obra;
  - los muros del kit de `proceso/100` (`kit_muro`) suben con su propio alto (`suelo.w`), sin `discard` y sin costo extra para los muros terminados.
- **Las maquetas usan el mismo camino** que los modelos.
- **Andamio generado desde la caja del modelo** (`EstadoEdificio.andamio`):
  - postes cada `paso_m`, travesaños cada `nivel_m`, tablones y diagonales en los lados que dan a la cámara, y telas en los de atrás;
  - sube **un poco por delante de lo construido** (`adelante_m`);
  - es **del material del pueblo** (`obra.andamio.por_pueblo`): **madera** escuadrada con telas para los europeos, **rollizo** atado para los andinos, los mapuches y Etiopía, **bambú** con nudos para Ayutthaya y los birmanos, y **caña tacuara** fina y tupida para guaraníes y tupíes;
  - queda en caché por tipo y por medida.
- **Tierra removida bajo la obra** (`EstadoEdificio.tierra`): una mancha irregular con borde suave, distinta para cada id. En la etapa 0 se suman el cimiento marcado (zanja, estacas y cuerda) y las pilas de material.
- **Polvo mientras se construye** (una nube cada `polvo_cada_pct`). Al terminar, el andamio se va con una ronda de polvo.
- **Recintos por partes** (`proceso/65`): el cerco sube hasta `cerco_hasta_pct` y después cada pieza del patio, una tras otra y solapadas, cada una con su andamio chico, que desaparece cuando la pieza termina. `Recintos.armar` marca qué es suelo y qué es pieza.
- **Muros, torres y puertas del kit** suben de a poco, y las torres y las puertas llevan andamio (`piezas_con_andamio`).

### 2. Daño

- **Tres niveles por vida**, con los umbrales en `danio.umbrales_pct`: 75, 50 y 25 %.
- **Capa del daño** (`shaders/danio_edificio.gdshader`), puesta como `material_overlay`. Por eso sirve encima de **cualquier** material: modelos locales, maquetas, recintos y kit de murallas. Funciona en coordenadas del mundo y por el eje dominante de cada cara:
  - grietas finas y quebradas (ruido en cresta con el dominio torcido) que crecen con el nivel;
  - manchas de hollín;
  - parches quemados;
  - en el último nivel, brasas que laten.

  Hay una capa compartida por nivel (tres materiales en todo el juego) y convive con la capa de la niebla.
- **Zócalos de efectos automáticos** (`EstadoEdificio.zocalos`): de 1 a 4 puntos en el techo según el lado mayor, más puntos a media altura de los lados y al pie. Salen de la caja del edificio.
- **Efectos por nivel:**

| Nivel | Capa | Efectos |
|---|---|---|
| 1 (menos del 75 %) | grietas leves | humo claro en un zócalo |
| 2 (menos del 50 %) | grietas, hollín y quemado | humo en dos zócalos y restos al pie |
| 3 (menos del 25 %) | todo, con brasas | humo negro, fuego en tres zócalos, chispas, luz que parpadea y más restos |

- **Restos al pie:** son montoncitos de escombro del material del edificio. Es la parte rota que se ve sin tocar el modelo.
- **Muros, torres y puertas:** la capa y un resto al pie. El humo queda apagado por datos (`danio.piezas.humo`), porque un muro largo serían decenas de columnas de humo.
- **Coordinación con `proceso/113` (fuego y efectos):** cuando arranqué no había rama ni carpeta de esa etapa. Para que la puedan reusar, quedaron públicas `EstadoEdificio.zocalos`, `emisor`, `emisor_fuego`, `capa`, `escombros` y `familias_de`. Las clases de partículas (`humo_leve`, `humo`, `humo_fuego`, `fuego`, `chispas`, `polvo`, `polvo_golpe`, `humea`) están todas en datos. Si `113` hace un fuego mejor, alcanza con cambiar `emisor_fuego` o la entrada `danio.fuego`.

### 3. Derrumbe

- **Cómo se cae:** el edificio **tiembla** (`temblor_s`), después **se hunde y se ladea acelerando** y se aplasta un poco. Hay **dos golpes de polvo**: un anillo al empezar y una nube más grande al tocar el suelo (`golpe_pct`). Son partículas de GPU de una sola tanda.
- **Escombros por material** (`EstadoEdificio.escombros`):
  - Hay cinco familias, cada una con sus colores y formas:
    - **piedra:** bloques y lajas;
    - **adobe:** bloques y terrones;
    - **madera:** tablas y vigas;
    - **paja:** manojos;
    - **teja:** tejas.
  - La familia se busca en este orden:
    1. la clase del modelo en `materiales_edificio.json` (`derrumbe.por_clase`);
    2. el estilo del muro (`por_estilo_muro`, para murallas y empalizadas);
    3. el pueblo (`por_pueblo`).
  - El montón mezcla muro y techo (`mezcla_techo_pct`). Si el edificio ardía, una parte de las piezas sale carbonizada y el montón **humea** `humea_s` segundos.
  - El montón crece mientras el edificio cae, dura `calidad.escombros_s` y se desvanece.
- **Trozos que saltan** (solo en alto y ultra): de 8 a 12 pedazos que vuelan, rebotan y quedan con los escombros.
- Sirve igual para casas, recintos, murallas, puertas y torres.

### 4. Rendimiento

En `calidad.<preset>`, con el preset de efectos de `graficos.json`:

- **Cantidad de partículas:** se multiplica por `particulas`, que vale 0,5 en el preset bajo.
- **Topes de efectos de daño:** solo los más cercanos a la cámara tienen fuego, humo o luz (`max_fuegos`, `max_humos` y `max_luces`). En el bajo: 3 fuegos, 6 humos y ninguna luz.
- **Distancia:** desde `medio_m` se dibuja la mitad de las partículas (`amount_ratio`), y más allá de `lejos_m` no se dibuja nada. Se recalcula cada 0,25 s.
- **Escombros:** con más de `max_escombros` montones, los más viejos empiezan a irse antes.
- **Polvo de la obra:** no aparece en el preset bajo.

## Tiras

Cada hoja tiene tres filas:

1. **Obra:** 0, 12, 30, 45, 60, 75, 90 y 100 %.
2. **Daño:** 100, 70, 45, 20 y 5 % de vida.
3. **Derrumbe:** 0,2, 0,6, 1,1, 1,6, 2,3, 3,5 y 8 s.

Se hicieron en el preset alto con `tools/estado_edificio_tiras.gd`.

**Guaraníes, cuartel:** andamio de caña tacuara, madera y paja, trozos que saltan y escombros que humean.

![Guaraníes](img/tira_guaranies.jpg)

**Etiopía, cuartel:** rollizo atado, piedra y paja; la luz del fuego se ve en el último nivel.

![Etiopía](img/tira_etiopia.jpg)

**Castilla, casa colonial (recinto):** el cerco bajo sube primero y la pieza del kit después. Los escombros son de adobe y teja.

![Castilla](img/tira_castilla_recinto.jpg)

**Muralla de piedra de Castilla con torre al medio:** la torre lleva andamio; el muro tiene grietas y hollín, y deja escombros de piedra.

![Muralla](img/tira_muralla.jpg)

Lo que se ve en las tiras:

- El modelo sube con el corte: el arreglo de `edificio_material` funciona en el preset alto.
- El andamio va un poco por delante de lo construido.
- El daño se lee desde lejos por el humo y el fuego; las grietas y el hollín se ven de cerca.
- El derrumbe tiene dos golpes de polvo y el montón queda con el color de su material.

## Pruebas

| Prueba | Resultado |
|---|---|
| `tests/test_determinism.gd` | OK, hash **827098674** (igual) |
| `tests/civ_smoke.gd` | corre completo, sin errores de script |
| `tests/materiales_utileria.gd` | OK |
| `tests/combate_vista.gd` | OK |
| Tiras (4 corridas con ventana) | sin errores de script, después de arreglar un `lod` que asignaba un nodo ya liberado |
| Incendio, preset bajo (`--modo=incendio --n=30`) | 30 cuarteles al 20 %: 54,0 fps sin daño y 45,3 con daño; topes respetados (3 con fuego, 6 con humo, 0 luces). Los 30 derrumbados a la vez: 44 fps, sin trozos |
| `--autotest --civ=guaranies --terreno=llano` (con ventana, una sola corrida) | **AUTOTEST: OK** ([captura](pruebas/autotest.jpg)) |
| `test_determinism` después de fusionar `main` | OK, hash 827098674 |

Resultados en [`pruebas/`](pruebas/).

## Tropiezos

- Al principio, el lanzador privado esperaba hasta que hubiera menos de 4 Godot, contando el menú del autor. Eso dejaba correr 3 pruebas al mismo tiempo, una más de lo pedido. Lo corregí a menos de 3, y por eso hubo largas esperas por turno: otros 8 agentes corrían a la vez.
- **Pendiente:** en el recinto de la casa colonial no se vio el andamio chico de la pieza del patio, aunque la pieza sube a su turno. Hay que mirar si la pieza del kit (`arq/…`) deja una caja que no corresponde.
- En la muralla saltaban 8 trozos por casilla, y un tramo largo llenaba el cielo. Ahora son 2 por casilla (`trozos.por_casilla`).
- En el primer cuadro, las tiras mostraban trozos y escombros demasiado grandes; quedaron más chicos en los datos.
- `edificio_material` no tiene corte y agregarle `discard` habría encarecido todos los edificios terminados. Por eso, mientras dura la obra el material se cambia por `obra_revelar` y no se toca el shader de siempre.
- El kit de murallas tampoco lleva `discard`: sube con su propio alto (`suelo.w`), que ya estaba en el shader.

## Archivos

- `src/game/estado_edificio.gd` (nuevo), `src/game/shaders/danio_edificio.gdshader` (nuevo), `data/arte_estado_edificio.json` (nuevo).
- `src/game/pulido.gd`: obra por grupos, `revelar`, derrumbe nuevo, avance de trozos, humo y polvo.
- `src/game/world_view.gd`: maqueta y muros en obra, familias de escombros, daño en muros, polvo al terminar.
- `src/game/recintos.gd`: marcas de suelo y pieza.
- `tools/estado_edificio_tiras.gd`: tiras y medida del incendio.

## Commits

- `8b95ea5b`: sistemas de obra, daño y derrumbe (en curso, con el determinismo).
- El de este cierre: tiras, pruebas, ajustes (trozos más chicos y 2 por casilla en los muros, grietas más anchas, `lod` sin nodos liberados), fusión con `main`, índice y estado.
