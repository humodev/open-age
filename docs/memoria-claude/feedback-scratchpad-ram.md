---
name: feedback-scratchpad-ram
description: "El scratchpad está en /tmp (tmpfs, en RAM): las copias del repo de los agentes llenaron 16 GB y cerraron la sesión"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 481c6f08-db17-4268-bf0b-14788944cecc
  modified: 2026-11-18T22:56:42.337Z
---

/tmp es tmpfs de 16 GB en RAM. Los agentes copiaban el repo entero (~480 MB cada copia) al scratchpad para comparar versiones, y el 2026-11-17/18 llegó al 98 %: CachyOS se quedó sin memoria y cerró la sesión de Claude.

**Why:** la memoria "usada" sin procesos visibles era el tmpfs; al limpiar se liberaron 10 GB.

**How to apply:**
- En los pedidos a los agentes: copias de comparación del repo con `git worktree` en disco (bajo .claude/worktrees o el repo), nunca en el scratchpad; si usan el scratchpad, borrar al terminar.
- Revisar `df -h /tmp` antes de lanzar tandas y borrar carpetas viejas del scratchpad (las de agentes que ya terminaron).
- Ver [[feedback-tokens]].
