# En curso

Lo que se está haciendo ahora, con su estado. Se actualiza en cada push; cuando una etapa termina pasa al [índice](README.md) con su carpeta.

**Última actualización:** 2026-12-11

**Lista de edificios, hitos y unidades por pueblo** (para buscar imágenes históricas): [`docs/lista-pueblos.md`](../docs/lista-pueblos.md).

**Pendientes de todas las etapas, con el orden recomendado:** [`PENDIENTES.md`](PENDIENTES.md).

## Equipos trabajando

| Etapa | Equipo | Estado |
|---|---|---|
| 103 · Remontadas | Diseño, panel AoE y balance | **Primera vuelta lista, sin fusionar.** Cumple 3 de 7 metas: primera escaramuza 6:25 → 3:44 (normal) y 4:39 (expertos), remontadas entre expertos 27 → 30 %, vaivén bajo el tope; punto de reunión en todas las dificultades (llegada dispersa 34 → 24 s en normal, 56 → 8 s en experta). No cumple: el de más edad o más ejército sigue ganando casi siempre. **Regresión grave:** los guaraníes ganan 1 de 30 contra la IA normal; se arregla antes de fusionar |

## Terminadas hoy

- **113 · Respuesta y jugo** ([carpeta](113-respuesta-y-jugo/README.md)): cada orden suena según lo que hace (tela, arma, herramienta, martillo, puerta) bajo el instrumento del pueblo, una vez por clic; polvo y sonido al salir una tropa; muertes sin quejidos; sangre optativa y apagada; temblor leve solo con asedio y derrumbes cerca; la edad, la alarma y los ataques bajan la música; volumen de interfaz y llaves de destellos, temblor, sangre y números en Opciones. 23 sonidos CC0.
- **115 · Niebla y suelo** ([carpeta](115-niebla-y-suelo/README.md)): niebla en dos estilos (gouache refinada o pizarra, la de fábrica; **C-161** para elegir), borde suave que se mueve, lo no explorado casi negro; suelo en mosaico (tierra húmeda, arena, musgo, ocre) con grava junto a piedra y oro y pasto gastado junto a edificios, contraste 0,125 → 0,143; senderos por el tránsito, marcados al minuto 15, al minuto 2 todavía se confunden (falta un ajuste).
- **109 · Granjas** ([carpeta](109-granjas/README.md)): una granja común para todos (borde de tierra con estacas, suelo labrado con surcos en relieve, cultivo que se mueve con el viento, etapas por la comida que queda: siembra, joven, madura, cosechada en rastrojo); por pueblo cambia solo el cultivo y el tono del suelo por bioma. Dos especiales porque son mecánica: el arrozal de Ayutthaya con agua y el andén inca. Los granjeros trabajan dentro del campo, a lo largo de los surcos.
- **114 · Obra y derrumbe** ([carpeta](114-obra-y-derrumbe/README.md)): sistema genérico para todos los edificios. Obra que sube con andamio del material de cada pueblo (madera, palos atados, bambú, caña) y polvo; daño en tres niveles (grietas, hollín, brasas, humo y fuego); derrumbe que tiembla, se hunde y deja escombros por material que se desvanecen. Arreglado: los modelos locales aparecían enteros desde el 0 % en preset medio y alto. 30 edificios ardiendo en bajo: 54 → 45 fps.
- **116 · Sin maquetas** ([carpeta](116-sin-maquetas/README.md)): cercos de los centros IV con el kit de murallas, centro etíope IV hecho a mano (sala con cúpula y mástil, sin anillo), las formas blancas guaraníes eran el yerbal silvestre sin modelo, llamas y rebaños con pelaje por especie, ariete, catapulta y cañón en Blender compartidos con piel por pueblo y piezas que se mueven. La Guía no se abre en IA contra IA, observador ni repeticiones (C-160: ¿G sigue andando ahí?).
- **105 · Sitios separados** ([carpeta](105-sitios-separados/README.md), D-040): ningún edificio defensivo cubre dos sitios en los 5 mapas (2–8 jugadores) ni en los 13 clásicos (antes, en Islas uno solo cubría de 4 a 8). Entre expertos, las partidas que terminan por sitios bajan de 68 a 33 % en Pampa y de 51 a 33 % en Vados.
- **111 · Revisión de mecánicas** ([carpeta](111-revision-mecanicas/README.md)): `tests/mecanicas.gd` (55 controles). Arreglados el Qhapaq Ñan (banda de 1–3 casillas, solo dueño y aliados, ruta preferida, destructible por tramos, mejoras por edad +25/30/35/45 % con aspecto propio), el potirõ, el riego y la tasa «*»; Iglesia, Mocambo de guerra, Remonta y Qollqa cumplen lo que prometen. **Falta:** torneo de balance de estos cambios; la IA inca casi no usa el camino ni lo repara, y los rivales no lo cortan (para 103).

**2026-12-11:** 105, 109, 114 y 116 fusionadas; 103 (arreglo guaraní), 113 y 115 retoman tras otra pausa por el límite de uso.

- **110 · Brecha AAA** ([carpeta](110-brecha-aaa/README.md), [análisis](../docs/analisis/brecha-aaa.md)): promedio 4,6/10 contra el AoE4 (menú 7; luz, vegetación, cámara e interfaz 6; suelo, agua, edificios, tropas, vida, respuesta, audio, aprendizaje y rendimiento 4–5; efectos de combate y niebla 3). Hoja de ruta de 15 etapas; en marcha las 1–5 (115, 116, 114, 113).
- **112 · Lo común y lo propio** ([carpeta](112-comun-y-propio/README.md), [diseño](../docs/diseno/33-comun-y-propio.md)): 55 elementos × 6 pueblos; 56 diferencias que son ruido, 26 firmas que quedan; base común de 15 edificios y 13 líneas de tropa; 11 modelos a re-siluetear y 5–8 nuevos, sin créditos de Meshy; plan en 5 etapas. **Esperan tu decisión: C-148 (aprobar el plan) a C-159** en la página de consultas.

## Últimas decisiones del autor (2026-12-10)

- Granjas y todo lo demás: base común y pocas firmas por pueblo (112); la granja va primero.
- La IA en Fácil también agrupa y hace micro; Fácil se facilita por otras vías.
- Qhapaq Ñan: solo para el dueño, destructible, banda ancha, mejoras por edad con su estilo.
- Edificios que prometen más de lo que dan: que lo cumplan.
- Segunda pasada de luz (107): pendiente de que el autor la vea en el juego.
