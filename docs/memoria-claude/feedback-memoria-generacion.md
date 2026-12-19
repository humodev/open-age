---
name: feedback-memoria-generacion
description: "ComfyUI se arranca aislado con tope de memoria (systemd-run); si no, systemd-oomd mata la terminal entera con la sesión"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 481c6f08-db17-4268-bf0b-14788944cecc
  modified: 2026-11-20T21:56:09.156Z
---

Se llenó la RAM tres veces (2026-11-17, 11-20 y 11-20 tarde). La última vez el journal mostró la causa: **systemd-oomd mató el scope de la terminal ghostty** (30,3 de 31 GB y 16 GB de swap), y con él la sesión de Claude, los agentes y ComfyUI, porque ComfyUI (lanzado con setsid nohup desde Bash) seguía en el mismo cgroup. ComfyUI creció al alternar FLUX y SDXL+IP-Adapter: con --lowvram los modelos se descargan a la RAM.

**Why:** cada caída cortó trabajo y gastó tokens en retomar; el límite semanal se renueva cada 167 h.

**How to apply:**
- Arrancar ComfyUI SIEMPRE con `/mnt/games/01_Projects/comfyui/arrancar_aislado.sh` (systemd-run --user --scope, MemoryMax=14G): si se pasa, muere solo ComfyUI.
- Un modelo por sesión; para cambiar de FLUX a SDXL, POST /free a ComfyUI antes.
- Nada de torneos ni Godot pesados en paralelo; 2–3 agentes como máximo ([[feedback-tokens]], [[feedback-scratchpad-ram]]).
- 4.ª caída (2026-11-20 noche, prueba 3D + otro agente del autor en paralelo): TODO lo pesado (bajadas, pip, modelos 3D, Blender) va en `systemd-run --user --scope -p MemoryMax=10G`, y solo se arranca si `free -g` da ≥12 GB disponibles. El autor puede tener otros agentes corriendo.
- Si algo pesa en disco, el autor autorizó mover juego y generación a /home/humodev/_01_Projects/ (disco raíz).
