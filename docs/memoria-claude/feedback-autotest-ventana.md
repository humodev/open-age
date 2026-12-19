---
name: feedback-autotest-ventana
description: El autotest usa una ventana real y el mouse real; falla en masa si el autor usa la PC o hay carga pesada
metadata:
  node_type: memory
  type: feedback
  originSessionId: 481c6f08-db17-4268-bf0b-14788944cecc
  modified: 2026-11-20T02:55:02.297Z
---

El autotest (`godot --path . -- --autotest`) corre con ventana y lee el mouse y el foco reales. El 2026-11-20 dio ~30 fallas de clics y teclas (F2–F12, barra, grilla, minimapa) con el mismo código que en otra corrida dio OK: el autor estaba usando la PC y se instalaba ComfyUI en paralelo.

**Why:** casi revierto un merge sano; el agente no pudo reproducir la falla.

**How to apply:** si fallan muchas comprobaciones de entrada a la vez (y no las de simulación), reimportar (`--import`) y repetir el autotest antes de concluir que el código está roto. Fallas puntuales y repetibles sí son reales. Ver [[feedback-tokens]].
