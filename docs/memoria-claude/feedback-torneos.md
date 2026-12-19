---
name: feedback-torneos
description: "Balance: medir con herramientas dirigidas y un torneo por hito, no un torneo por cambio"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 481c6f08-db17-4268-bf0b-14788944cecc
  modified: 2026-11-16T23:57:09.983Z
---

No correr un torneo de balance por cada cambio. Ajustar con herramientas dirigidas (diagnóstico que repite las mismas semillas, matriz de micro, modelo numérico), agrupar cambios independientes y confirmar con un torneo de 10 semillas por hito (fin de un paso del juego tardío, antes de una ronda de jugadores). Un torneo por cambio solo para cambios amplios de IA o simulación con interacciones imprevisibles. Cambios de solo vista o interfaz (mismo hash): sin torneo.

**Why:** el autor (2026-11-16): "si no vamos a gastar muchos tokens solo en torneos y frenar el avance. Tenemos que acelerar la implementación."

**How to apply:** paralelizar la implementación (pasos en worktrees a la vez) y juntar la confirmación. Ver [[feedback-proceso]].

**Ruido de la primera victoria (2026-11-19):** `tools/primera_victoria.gd` es muy sensible a la numeración de ids: correr 2 ids (los mercados neutrales) la bajó de 6 a 3 de 8 sin ningún cambio real. Medir con 8 semillas o más, y no sacar conclusiones de diferencias de 2–3 semillas.
