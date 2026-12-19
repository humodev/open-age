# Cómo retomar el proyecto (en otra computadora o en una sesión nueva)

Escrito el 2026-12-19, al cerrar la sesión larga que hizo las etapas 89 a 131. Esta sesión no va a estar disponible: todo lo que hace falta para seguir está en el repositorio.

## 1. Qué leer primero (en este orden)

1. [`CLAUDE.md`](../CLAUDE.md): las reglas para cualquier agente.
2. [`proceso/EN-CURSO.md`](../proceso/EN-CURSO.md): qué quedó en marcha y las últimas decisiones del autor.
3. [`proceso/PENDIENTES.md`](../proceso/PENDIENTES.md): toda la deuda, con el orden recomendado. La **sección 0** es la hoja de ruta vigente (de `proceso/129`).
4. [`docs/09-estado.md`](09-estado.md): el estado del juego por áreas.
5. [`docs/analisis/brecha-aaa-2.md`](analisis/brecha-aaa-2.md): la última revisión contra el AoE4 (AAA 5,9/10; competitivo 6,9; pilares 3,1/5).
6. [`docs/diseno/33-comun-y-propio.md`](diseno/33-comun-y-propio.md): el plan aprobado (C-148 a) de base común y firmas por pueblo.
7. [`proceso/CONSULTAS.md`](../proceso/CONSULTAS.md): todas las decisiones del autor y las preguntas abiertas.
8. [`docs/memoria-claude/`](memoria-claude/): las notas de trabajo que Claude fue guardando (cómo prefiere trabajar el autor, errores que no hay que repetir). En otra computadora no existe la memoria local de Claude: **leer estos archivos al empezar** y, si se quiere, copiarlos a la memoria de la sesión nueva.

## 2. Preparar la computadora

| Qué | Para qué | Notas |
|---|---|---|
| `git clone git@github.com:humodev/open-age.git` | El juego | Push por **SSH** (la clave de humodev); por HTTPS no hay credenciales |
| **Godot 4.7.2** | Correr el juego y las pruebas | Al clonar, `godot --headless --path . --import` una vez (y después de cada fusión grande: sin eso el juego no arranca por la caché de clases) |
| **Blender 5.3** | Modelos hechos a mano (`tools/murallas/*.py`, `tools/tropas/*.py`) | Solo para arte |
| Python 3 | Herramientas (`tools/*.py`) | Sin dependencias raras para las de documentación |
| ComfyUI + FLUX | Hojas de referencia y atlas | Estaba en `/mnt/games/01_Projects/comfyui/` (no está en el repo). Arrancarlo siempre aislado con tope de memoria (`arrancar_aislado.sh`) |
| Hunyuan3D-2mini + Paint | Edificios del pipeline local | Estaba en `/home/humodev/_01_Projects/gen3d/` (~62 GB con los modelos; no está en el repo). Scripts del juego: `tools/gen3d_*` |
| Clave de Meshy | Mallas de personas | **No está en el repo.** Estaba en `../apex-open/.secrets/meshy.env`. Saldo al 2026-12-18: **48 créditos permanentes**, sin plan mensual (alcanza para 1–2 personajes) |

Para seguir solo con diseño, balance, IA e interfaz alcanzan **git, Godot y Python**. ComfyUI, Hunyuan, Blender y Meshy hacen falta solo para arte nuevo.

**Limpieza del disco** (en la PC vieja era un timer de systemd del usuario). Cada copia de trabajo de un agente pesa 1–3 GB. En la computadora nueva, instalar el timer o correr a mano `tools/limpiar_worktrees.sh` (con `--seco` para ver qué haría). Borra las copias ya fusionadas en `main` que tienen más de 12 h y nada cambiado en las últimas 2. Para el timer, crear `~/.config/systemd/user/raices-limpieza.service` (`ExecStart=<ruta>/tools/limpiar_worktrees.sh`) y `raices-limpieza.timer` (`OnUnitActiveSec=1h`), y `systemctl --user enable --now raices-limpieza.timer`.

## 3. Comprobar que todo anda

```
godot --headless --path . --import
godot --headless --path . -s tests/test_determinism.gd     # DETERMINISMO: OK (hash 2450488439 al 2026-12-19, salvo lo que cambie 128)
godot --headless --path . -s tests/guardado.gd
godot --path . -- --autotest --civ=guaranies --terreno=llano   # con ventana; si fallan muchos clics a la vez, reimportar y repetir
godot --path . -- --menu                                     # el juego en el menú principal
```

El hash de la determinación cambia cuando cambia la simulación (por ejemplo, con las firmas de `proceso/128`); el valor vigente queda anotado en el README de la última etapa que tocó `src/sim`.

## 4. La página de consultas

- **URL:** https://claude.ai/artifact/9XkC658pZ5XkWG6v8VWfVW (privada, de la cuenta del autor en claude.ai). Se abre desde cualquier computadora con esa cuenta.
- **De dónde sale:** `python3 tools/consultas_html.py` arma `proceso/consultas.html` desde `proceso/CONSULTAS.md`. Las referencias (texto e imágenes por consulta) están en `tools/consultas_referencias.json`, y las imágenes en `proceso/consultas_ref/`.
- **Cómo se publica:** una sesión de Claude Code con la herramienta de Artifacts publica `proceso/consultas.html` en la **misma URL** (pasándola como `url`), con las imágenes de `proceso/consultas_ref/` como archivos.
- **Cómo se leen las respuestas:** las que elige el autor en la página quedan en la base del artifact (colección `respuestas`, un documento por consulta: `opcion`, `texto`, `fecha`). Una sesión nueva las lee con la herramienta de datos del artifact, las pasa a `CONSULTAS.md` como `**Respuesta:** … (fecha, página de consultas).` y regenera la página. Las respuestas ya aplicadas se borran de la base para que la página no las vuelva a mostrar.
- **Abiertas al 2026-12-19:**
  - C-99: tono y armas;
  - C-126: voces;
  - C-164: estandartes y emblemas;
  - C-165: el nombre «Megaazar»;
  - C-166: la empalizada inca;
  - más las que deje `proceso/128`.

## 5. Cómo se trabaja (lo que el autor pidió y no hay que olvidar)

**Documentación:**
- **Cada etapa** tiene su carpeta numerada en `proceso/`, con README (pedido, paso a paso, tropiezos, pruebas), capturas JPG de 300 KB o menos embebidas, y su fila en `proceso/README.md`. Ningún commit sin su entrada en `proceso/`.
- **`proceso/EN-CURSO.md`** se pone al día en cada push: equipos trabajando, estado y decisiones. **`docs/09-estado.md`** y **`proceso/PENDIENTES.md`**, cuando algo cambia.
- **Las preguntas** van a `CONSULTAS.md` y a la página. Si el autor contesta en el chat, se anota igual.

**Reglas del código:**
- **`src/sim/` es determinista:** enteros, sin `Time`, sin `randf` y sin trigonometría.
- **Ningún número de balance en el código:** va en `data/`.
- **Historia:** nada sagrado como color de equipo ni como arma, sin estereotipos y sin «gritos de guerra» inventados. Lo dudoso se marca [verificar] y lo revisan los historiadores.

**Agentes:**
- **Cada uno en su copia** (`git worktree`), con un commit vacío al arrancar para que la limpieza no la tome.
- **Fusión:** `git pull`, `git merge --no-edit <rama>`. Los choques en README, EN-CURSO, PENDIENTES y estado se resuelven conservando los dos lados. Después, `godot --headless --path . --import`, determinación y push. Si un `.uid` sin seguir traba la fusión, se borra. Si se toca, `git checkout -- src/game/shaders/minimapa_niebla.gdshader.uid`.
- **Numeración:** dos agentes en paralelo pueden tomar el mismo número de consulta (C-) o de decisión (D-). Hay que renumerar al fusionar.
- **Recursos** (la PC vieja se colgó varias veces por RAM): Godot siempre con tope (`systemd-run --user --scope -p MemoryMax=4G -p MemorySwapMax=1G`), con 6 GB libres o más, y menos de 3 instancias de prueba a la vez además del menú. Los torneos van de a uno, con `--hilos=4` y 10 GB libres o más. Nunca `pkill -f godot`: se mata por PID y en un comando aparte. Nunca copias del repo en `/tmp`.
- **Torneos por hito, no por cambio.** Desde `proceso/122` van **sin reloj** (terminan por rendición, conquista, sitios o maravilla, con un tope de 90 min).

**El juego para el autor:**
- **Queda abierto en el menú:** `godot --path . -- --menu`, en segundo plano. Se relanza después de cada fusión.
- **Topes de cuadros:** el menú va a 30 cuadros y sin foco a 10 (`data/graficos.json`), así no se lleva la placa.

**Ritmo:** el autor pide paralelizar y aprovechar el límite de uso, pero cuidando la PC; 3 a 5 equipos a la vez rindió bien.

## 6. Dónde quedó todo (2026-12-19)

**Fusionado en `main`:**
- etapas 89 a 131 (salvo 128);
- la mudanza a `/home/humodev/_01_Projects/open-age` en la PC vieja.

**Las últimas, en orden:**

| Etapas | Qué |
|---|---|
| 117 | Ruido y ritmo |
| 118 | Siluetas |
| 119 | Presupuesto tardío |
| 120 | Retoques |
| 121 | Estandartes y emblema |
| 122 | Rendirse |
| 123 | Megaazar |
| 124 | Efectos de batalla |
| 125 | Base por edad y vida |
| 126 | Cámara y agua |
| 127 | Producción común |
| 129 | Revisión de los paneles |
| 130 | Lo que delata |
| 131 | Tropas y poder |

**Lo que estaba corriendo al cerrar:**
- **`proceso/128`, las firmas:** etapa 4 del plan, con la leva de Ayutthaya y el malón mapuche. Ver `proceso/EN-CURSO.md` para saber si quedó fusionada o si su rama hay que retomarla.

**Lo próximo recomendado** (sección 0 de `PENDIENTES.md`):
- cerrar las firmas, con un torneo de expertos sin sesgo (R9) y Palmares y las remontadas (R10);
- la etapa 5 del plan: «lo propio» visible en la pantalla de pueblos y en el observador;
- la IA de pelea: micro en la pelea, y usar y cortar caminos;
- el resto de la brecha AAA: vegetación, luz, interfaz, aprendizaje, sonido.

**Lo que necesita al autor:**
- **voces** (C-126);
- **créditos de Meshy** para mallas de tropas nuevas;
- **la prueba cerrada:** un servidor (VPS de 4–6 USD por mes), probadores y claves de itch.io;
- **las consultas abiertas.**
