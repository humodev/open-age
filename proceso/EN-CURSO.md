# En curso

Lo que se está haciendo ahora, con su estado. Se actualiza en cada push; cuando una etapa termina pasa al [índice](README.md) con su carpeta.

**Última actualización:** 2026-12-11

**Lista de edificios, hitos y unidades por pueblo** (para buscar imágenes históricas): [`docs/lista-pueblos.md`](../docs/lista-pueblos.md).

## Equipos trabajando

| Etapa | Equipo | Estado |
|---|---|---|
| 103 · Remontadas | Diseño, panel AoE y balance | **Diagnóstico listo** (315 registros): la defensa ya pesa mucho (el atacante gana 1–26 % de las peleas en base ajena), pero la IA manda oleadas por conteo (7+4n cada 50 s) sin mirar la defensa y sin retirarse; el perdedor pierde ≥ 80 % de su tropa en el 82–86 % de las peleas y eso arma la bola de nieve (el que va adelante al minuto 15 gana el 74–76 %). La edad no decide las peleas (el de más edad gana el 47–56 %). Cambios en curso: oleada con juicio y retirada, acoso temprano, el que va atrás hostiga y disputa. **Pedido del autor:** la IA junta el ejército en un punto, marcha agrupada y hace micro (foco, kiteo, lanceros adelante, retirar heridos), **también en Fácil** |
| 109 · Granjas | Arte e historiadores | Pedido del autor: las granjas están mal comparadas con AoE. **Cambio de rumbo:** una granja común de calidad (parcela, surcos, cultivo con altura y viento, etapas por la comida que queda) con variación barata por pueblo (cultivo y tono); distinta solo donde respalda una mecánica (arrozal de Ayutthaya) |
| 113 · Respuesta y jugo | Sensación de juego, audio, efectos | Respuesta a cada orden (sonido y marca), producción, golpes, daño de edificios, mezcla y opciones de accesibilidad |
| 114 · Obra y derrumbe | Arte técnico | Obra por etapas (cimiento, andamio, paredes), daño por umbrales de vida, derrumbe con escombros; sistema genérico para todos los edificios |
| 115 · Niebla y suelo | Arte de terreno | Ítems 1 y 2 de la hoja de ruta AAA: niebla de guerra en dos versiones para elegir (gouache refinada o pizarra azul-negra como el AoE4) y suelo en mosaico con senderos que se forman con el tránsito |

## Terminadas hoy

- **116 · Sin maquetas** ([carpeta](116-sin-maquetas/README.md)): cercos de los centros IV con el kit de murallas, centro etíope IV hecho a mano (sala con cúpula y mástil, sin anillo), las formas blancas guaraníes eran el yerbal silvestre sin modelo, llamas y rebaños con pelaje por especie, ariete, catapulta y cañón en Blender compartidos con piel por pueblo y piezas que se mueven. La Guía no se abre en IA contra IA, observador ni repeticiones (C-160: ¿G sigue andando ahí?).
- **105 · Sitios separados** ([carpeta](105-sitios-separados/README.md), D-040): ningún edificio defensivo cubre dos sitios en los 5 mapas (2–8 jugadores) ni en los 13 clásicos (antes, en Islas uno solo cubría de 4 a 8). Entre expertos, las partidas que terminan por sitios bajan de 68 a 33 % en Pampa y de 51 a 33 % en Vados.
- **111 · Revisión de mecánicas** ([carpeta](111-revision-mecanicas/README.md)): `tests/mecanicas.gd` (55 controles). Arreglados el Qhapaq Ñan (banda de 1–3 casillas, solo dueño y aliados, ruta preferida, destructible por tramos, mejoras por edad +25/30/35/45 % con aspecto propio), el potirõ, el riego y la tasa «*»; Iglesia, Mocambo de guerra, Remonta y Qollqa cumplen lo que prometen. **Falta:** torneo de balance de estos cambios; la IA inca casi no usa el camino ni lo repara, y los rivales no lo cortan (para 103).

**2026-12-11:** tras el reinicio del límite, las etapas 103, 105, 109, 113, 114, 115 y 116 retoman donde quedaron.

- **110 · Brecha AAA** ([carpeta](110-brecha-aaa/README.md), [análisis](../docs/analisis/brecha-aaa.md)): promedio 4,6/10 contra el AoE4 (menú 7; luz, vegetación, cámara e interfaz 6; suelo, agua, edificios, tropas, vida, respuesta, audio, aprendizaje y rendimiento 4–5; efectos de combate y niebla 3). Hoja de ruta de 15 etapas; en marcha las 1–5 (115, 116, 114, 113).
- **112 · Lo común y lo propio** ([carpeta](112-comun-y-propio/README.md), [diseño](../docs/diseno/33-comun-y-propio.md)): 55 elementos × 6 pueblos; 56 diferencias que son ruido, 26 firmas que quedan; base común de 15 edificios y 13 líneas de tropa; 11 modelos a re-siluetear y 5–8 nuevos, sin créditos de Meshy; plan en 5 etapas. **Esperan tu decisión: C-148 (aprobar el plan) a C-159** en la página de consultas.

## Últimas decisiones del autor (2026-12-10)

- Granjas y todo lo demás: base común y pocas firmas por pueblo (112); la granja va primero.
- La IA en Fácil también agrupa y hace micro; Fácil se facilita por otras vías.
- Qhapaq Ñan: solo para el dueño, destructible, banda ancha, mejoras por edad con su estilo.
- Edificios que prometen más de lo que dan: que lo cumplan.
- Segunda pasada de luz (107): pendiente de que el autor la vea en el juego.
