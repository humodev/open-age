# Instrucciones para agentes

**Para retomar en otra computadora o en una sesión nueva: [`docs/RETOMAR.md`](docs/RETOMAR.md).** Las notas de trabajo de Claude (cómo prefiere trabajar el autor) están en [`docs/memoria-claude/`](docs/memoria-claude/).

1. Leer primero `docs/00-indice.md` y `docs/04-decisiones.md`. Las reglas del índice valen para todo el repositorio.
2. Estado actual y próximos pasos: `docs/09-estado.md`. Actualizarlo al terminar una tarea.
3. `src/sim/` es determinista: solo enteros, sin nodos, sin `Time`, sin `randf`, sin trigonometría. Detalle en `docs/06-arquitectura.md`.
4. Ningún número de balance en el código: va en `data/`.
5. Antes de entregar cambios en la simulación, correr:
   - `godot --headless --path . -s tests/test_determinism.gd`
   - `godot --headless --path . -s tests/bench.gd`
6. Antes de entregar cambios en la interfaz o los controles, correr `godot --path . -- --autotest --civ=guaranies --terreno=llano` y revisar una captura (`-- --shot=screenshots/x.png --shot-at=3`).
7. Cambios en civilizaciones o en la IA: `tests/civ_smoke.gd`. Cambios en campañas o en el motor de escenarios: `tests/campaign_smoke.gd`. Balance: `tests/torneo.gd -- --minutes=30 --seeds=2`.
8. **Proceso, en cada push**: cada etapa de trabajo tiene su carpeta numerada en `proceso/`, con su `README.md` (pedido, paso a paso, tropiezos, commits), sus capturas, sus videos y los resultados de las pruebas. El índice `proceso/README.md` se actualiza en el mismo commit; nunca se acumula todo en una sola etapa. Las preguntas para el autor van a `proceso/CONSULTAS.md`, y se revisa si las contestó antes de cada push.
9. **Disco**: el repo vive en `/home/humodev/_01_Projects/open-age` (desde 2026-12-11). Las copias de trabajo de los agentes (`.claude/worktrees/`) pesan 1–3 GB cada una: `tools/limpiar_worktrees.sh` borra cada hora (timer `raices-limpieza` de systemd del usuario) las que ya están fusionadas en `main`, sin cambios y sin procesos adentro. Las ramas sin fusionar quedan; al abandonar una, fusionarla o borrarla a mano.
