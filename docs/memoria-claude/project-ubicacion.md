---
name: project-ubicacion
description: El repo vive en /home/humodev/_01_Projects/open-age desde 2026-12-11; la copia de /mnt/games se borró; limpieza automática de copias de agentes
metadata:
  type: project
---

El autor mudó el juego a `/home/humodev/_01_Projects/open-age` (2026-12-11) porque los dos discos estaban casi llenos. La copia vieja de `/mnt/games/01_Projects/open-age` se borró (quedó la carpeta vacía); el historial de Claude se copió a `~/.claude/projects/-home-humodev--01-Projects-open-age`.

**Why:** las copias de trabajo de los agentes (`.claude/worktrees/`, 1–3 GB cada una con su `.godot`) habían llegado a 166 GB y llenaron el disco.

**How to apply:** trabajar solo en la ruta nueva. `tools/limpiar_worktrees.sh` corre cada hora (timer `raices-limpieza` de systemd del usuario) y borra las copias ya fusionadas en `main`, sin cambios y sin procesos adentro; las ramas sin fusionar quedan. Al dejar de lado una rama de agente, fusionarla o borrarla a mano. Pendientes al mudar: `worktree-agent-af397c2da57779618` (proceso/117) y `worktree-agent-ac0ac007ca44243a5` (proceso/120), a retomar con worktrees nuevos. Ver [[feedback-juego-abierto]] y [[feedback-scratchpad-ram]].
