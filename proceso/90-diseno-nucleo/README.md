# 90 · Mecánicas núcleo y diversidad (solo diseño)

> **Pedido (2026-12-09), con la corrección del autor:** el FFA del análisis llegó a 400 de población solo porque ese modo suma 50 por cada rey enemigo caído; eso no es una meta. Lo que muestran los videos es la **diversidad** de partidas del AoE4, y sale de mecánicas núcleo fuertes. «Eso es en lo que necesitamos enfocarnos: buen diseño de juego, que sea divertido y diverso.»
>
> **Quiénes:** los expertos de AoE (veterano y analista de esports), los historiadores (América Latina, África, Asia) y un jugador nuevo, como consejo de diseño. Voces simuladas.
>
> **Documento:** [`docs/diseno/32-mecanicas-nucleo-y-diversidad.md`](../../docs/diseno/32-mecanicas-nucleo-y-diversidad.md). **Consultas:** C-139 a C-142.

## Paso a paso

1. Lectura: `04-decisiones`, `diseno/27`, `30` y `31`, los dos análisis de videos del AoE4, `proceso/34`, `35`, `69`, `84`, `86` y `87`, `data/reglas.json` y `data/civs/*.json`.
2. Las transcripciones de los videos 1v1 (fuera de git) se releyeron buscando lo que dicen los relatores sobre mapas, remontadas, tempo, contadores y diversidad; las citas van con el video y el minuto, sin cuadros.
3. **Trece pilares** de la diversidad del AoE4, cada uno con evidencia y con el mecanismo que la produce. Lo común: una opción fuerte con un costo que el rival puede cobrar, y el mapa y el modo deciden qué opciones existen.
4. **Auditoría de Raíces** pilar por pilar, de 1 a 5, con nuestras mediciones.
5. **Dieciséis propuestas** (N1 a N16) con pilar, costo, dependencias y prioridad; lo que no hay que perseguir; y una hoja de ruta de cuatro hitos con metas medibles.

## Notas por pilar

| Pilar | Nota |
|---|---|
| P1 Economía con disyuntivas | 3 |
| P2 Funciones y contadores | 3 |
| P3 Objetivos de mapa | 3 |
| P4 Pueblos que cambian el cómo | 4 |
| P5 Hitos que fijan el plan | 4 |
| P6 Tempo y ventanas | 2 |
| P7 Defensa contra la agresión | 2 |
| P8 Remontadas | 2 |
| P9 Modos y victorias | 2 |
| P10 Mapas | 2 |
| P11 Información | 3 |
| P12 Micro | 3 |
| P13 Momentos y relato | 2 |
| **Promedio** | **2,7** |

## Las cinco primeras

1. **Medir la diversidad** (N1, S): índice de diversidad de estrategias, planes ganadores por pueblo, formas de terminar, ritmo 1v1 y torneo de estilos por mapa.
2. **Batalla y defensa** (N2 y N3, M): la oleada de C-128 a C-131 (ingenieros y muralla juntos, carga, aceleración) y la IA que defiende sus campamentos con los tres trabajos contra el ariete. El hostigador lleva tres de cuatro etapas arriba del 60 %.
3. **Relojes y ventanas visibles** (N8 y N4, S): cuenta grande de sitios y maravilla, carrera de hitos «3/4» y el cimiento del hito de la IV anunciado a todos (gana el de más edad 48 de 50).
4. **Mapas que hacen preguntas** (N6 y N7, M–L): Pampa abierta, Cerro del medio, Río con vados, Monte cerrado y Riqueza al medio, con riesgo y premio en los recursos.
5. **Un pueblo que se juega distinto** (N11 y N9, M): la convocatoria para un solo pueblo (Ayutthaya, la leva de los *phrai*, por defecto) y el modo «Mando», la versión del regicidio que aceptan los historiadores.

## Tropiezos

- La auditoría quería la tasa de victoria por mapa y no existe: `tools/torneo_estilos.gd` no elige terreno. Quedó como parte de N1.
- El regicidio: los historiadores rechazaron un «rey» común para todos (Cajamarca, el *toqui* que se reemplaza, la memoria de Zumbi). La salida fue un mando distinto por pueblo, sin nombres de personas reales, y una consulta (C-139).

## Pruebas

Solo documentos: no se tocó código ni datos, no hizo falta correr pruebas.

## Commits

- El de esta etapa: `docs/diseno/32`, este README, C-139 a C-142 en `CONSULTAS.md` y el índice de `proceso/`.
