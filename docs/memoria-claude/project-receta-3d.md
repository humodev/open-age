---
name: project-receta-3d
description: "Cómo se hacen los modelos 3D de Raíces (decidido por el autor, nov 2026): personas con Meshy solo malla + rig propio + KayKit; edificios con pipeline local; color de equipo por máscara roja"
metadata:
  node_type: memory
  type: project
  originSessionId: 481c6f08-db17-4268-bf0b-14788944cecc
  modified: 2026-11-28T15:56:35.292Z
---

Decidido por el autor (2026-11-26 a 11-28):
- **Personas** (aldeanos, soldados): Meshy solo para la malla (30 créditos, pose A, manos vacías, ropa en rojo plano, `--remesh`), después rig propio (`tools/gen3d_rig.py --normalizar --cabeza-rigida --calor-escala=10`) y animaciones KayKit por retarget. El rig de Meshy rompía la cabeza. Hojas de referencia con FLUX: frente y espalda con la MISMA ropa; si no coinciden, se usa solo el frente.
- **Edificios**: pipeline local gratis (FLUX → Hunyuan3D-2mini + Paint → Blender), con reglas históricas por pueblo (proceso/58). Los recintos con patio salen como barriles: van a Meshy (lista de 18 en proceso/58, para cuando se renueven los créditos mensuales).
- **Color de equipo**: máscara del rojo plano + `equipo_3d.gdshader`; en edificios, bandas en alero y cumbrera (10–25 %). Nada sagrado lleva rojo.
- **Gasto de créditos de Meshy**: lo lanza la sesión principal (los agentes en segundo plano quedan bloqueados por permisos).

**Why:** el autor priorizó personas en Meshy y edificios locales por costo; probado en proceso/56, 57, 58 y 62.

**How to apply:** para unidades nuevas (montados, elefantes) hace falta un rig de cuadrúpedo y jinete; para todo lo nuevo, seguir esta receta. Ver [[feedback-memoria-generacion]].
