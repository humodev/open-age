# 83 · Propuesta de mecánicas tipo AoE4

> **Pedido del autor (2026-12-06):** más mecánicas divertidas aprendidas del AoE4 («si tenemos murallas, podemos subir unidades a las murallas como en Age of Empires») y la sensación del combate: carga de caballería, formaciones que mantienen el paso y se sueltan al contacto, aceleración y frenado, el cuerpo a cuerpo que rodea al blanco, y la falla de los enemigos que «se llevan por delante y empiezan a moverse de izquierda a derecha».

Solo diseño: no se tocó código ni se corrió el juego. El documento es [`docs/diseno/30-mecanicas-tipo-aoe4.md`](../../docs/diseno/30-mecanicas-tipo-aoe4.md).

## Paso a paso

1. Lectura de `docs/04`, `docs/diseno/27`, `proceso/34`, `35`, `60` y `69`, y de `data/civs/*.json`, para saber qué tiene cada pueblo y no proponer lo que ya está (campana, flechas por guarnición, puesto de vigía, auras, rebaños, corte en marcha, sigilo, comercio).
2. Búsqueda de las mecánicas del AoE4 (muros con gente arriba, carga, ingeniería de asedio) en aoe4world y la wiki; lo demás, de `docs/diseno/investigacion-aoe4/`.
3. Diagnóstico de la falla en el código (`Sim._separate` y el giro en `world_view.gd`).
4. Panel (veterano y analista) e historiadores: 25 candidatas, cada una con qué hace en el AoE4, cómo entra y en qué pueblo, chequeo histórico, valor, costo y recomendación.

## La falla del baile

El esquive «de frente, cada uno por su derecha» del proceso 60 vale también entre **enemigos** que se persiguen: los dos se corren a su derecha y giran como un molinete; el perseguidor recalcula, «su derecha» cambia y en un montón el signo salta de un tick a otro. Se suman la separación de a dos ticks (sacudones), el frente que recibe empujones de todos lados y la vista, que gira la figura hacia cualquier empujón antes que hacia su blanco y le pone pasos de caminar. Arreglo: esquive solo entre aliados con mano fija por par, contacto sin empuje entre enemigos, el que pelea no se corre, y en la vista mirar siempre al blanco (detalle en el §A1).

## Resultado

**Hacer ya (oleada 2):** A1 arreglo del baile · A2 rodear al blanco · A3 formación que se suelta al contacto · A4 carga de caballería (C-128) · A5 aceleración de montados y elefantes (C-129) · B1 gente sobre la muralla (C-130) · B2 ingenieros de asedio (C-131).

**Después:** red de pukaras contra el acoso, arreo con el explorador, estrepes de Palmares, cola automática, ariete con gente, emplazamientos, antorcha, descanso en el campamento, capitanes con nivel, khipukamayuq, caza del monte, pesca de orilla, *negarit*, torres de asedio.

**No:** reliquias y ovoo (lo sagrado como recurso), monte cerrado para todos (rompe la asimetría), veteranía general.

## Tropiezos

- Muchas de las ideas del AoE4 ya estaban hechas: la lista «ya tenemos» del documento evita repetirlas.
- La carpeta es la 83: otras etapas (79 a 82) corren en paralelo.

## Commits

- El de este README: documento 30, consultas C-128 a C-131 y el índice.
