---
name: feedback-matar-procesos
description: Cómo cerrar procesos de godot sin matar la propia shell ni el juego del autor
metadata:
  node_type: memory
  type: feedback
  originSessionId: 481c6f08-db17-4268-bf0b-14788944cecc
  modified: 2026-11-14T08:22:13.785Z
---

`pkill -f "patrón"` y `for p in $(pgrep -f "patrón")` matan también la shell que ejecuta el comando, porque su línea contiene el patrón: el comando muere con código 144 y no se ejecuta nada de lo que sigue.

**Why:** pasó tres veces el 2026-11-13 y el 2026-11-14 (captura del menú, torneo de balance). En el último caso un commit quedó describiendo un cambio que no se había aplicado.

**How to apply:**
- Anclar el patrón al proceso real, por ejemplo `pgrep -f "^godot --path \. -- --menu$"`, o usar `ps -eo pid,args | grep "[t]orneo.gd"`.
- Matar en un comando aparte y seguir en otro.
- Nunca matar el juego del autor salvo para relanzarlo en el menú ([[feedback-juego-abierto]]).
- Antes de commitear un ajuste hecho con un script, verificar que los valores quedaron aplicados.
