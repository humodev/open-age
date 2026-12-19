---
name: feedback-cerrar-instancias
description: Cerrar las instancias del juego (Godot) que ningún agente está usando; se acumula memoria
metadata:
  node_type: memory
  type: feedback
  originSessionId: 481c6f08-db17-4268-bf0b-14788944cecc
  modified: 2026-11-28T17:46:45.941Z
---

El autor pidió (2026-11-28): cuando ningún agente esté usando una instancia del juego, cerrarla, porque se acumula memoria en algo que no se usa.

**Why:** las ventanas de Godot que dejan los agentes (capturas, pruebas) quedan huérfanas, colgadas de systemd, y suman cientos de MB cada una; la PC ya se colgó varias veces por RAM.

**How to apply:**
- Al cerrar cada etapa y cuando llega el informe de un agente, listar `ps -eo pid,etime,rss,args | grep [g]odot`. Matar por PID, en un comando aparte, las que no tengan un agente vivo detrás: padre systemd y un rato sin uso.
- Pedirle a cada agente que cierre lo que abre y que lance Godot con `timeout`.
- La instancia del menú para el autor se mantiene ([[feedback-juego-abierto]]), salvo mientras haya trabajos de GPU (Hunyuan, FLUX): ocupa ~1,6 GB de VRAM y les quita lugar. Se cierra y se vuelve a abrir al terminar.
- Nunca `pkill -f godot` ([[feedback-matar-procesos]]).
