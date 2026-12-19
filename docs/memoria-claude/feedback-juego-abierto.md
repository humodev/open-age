---
name: feedback-juego-abierto
description: Dejar el juego abierto en el menú principal para que el autor lo vaya viendo
metadata:
  node_type: memory
  type: feedback
  originSessionId: 481c6f08-db17-4268-bf0b-14788944cecc
  modified: 2026-11-13T18:00:25.597Z
---

Mientras no haga falta, el juego queda abierto en el menú principal (`godot --path . -- --menu`, en segundo plano). Si hace falta probar algo dentro del juego, se toma el control o se usan instancias aparte para las capturas, y al terminar se vuelve a dejar abierto en el menú.

**Why:** el autor lo pidió el 2026-11-13: "Dejá el juego abierto mientras no lo necesites; si lo necesitás tomá control, pero cuando termines de probar dejalo abierto en el menú principal para que lo pueda ir viendo."

**How to apply:**
- Antes de terminar un bloque de trabajo, verificar que haya una instancia en el menú con `pgrep -af "godot --path . -- --menu"`; si no hay, relanzarla.
- Después de cambios en el código, reiniciarla para que el autor vea lo nuevo.

Relacionado: [[feedback-proceso]].
