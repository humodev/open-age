# En curso

Lo que se está haciendo ahora, con su estado. Se actualiza en cada push; cuando una etapa termina pasa al [índice](README.md) con su carpeta.

**Última actualización:** 2026-12-10

**Lista de edificios, hitos y unidades por pueblo** (para buscar imágenes históricas): [`docs/lista-pueblos.md`](../docs/lista-pueblos.md).

## Equipos trabajando

| Etapa | Equipo | Estado |
|---|---|---|
| 103 · Remontadas | Diseño, panel AoE y balance | **Diagnóstico listo** (315 registros): la defensa ya pesa mucho (el atacante gana 1–26 % de las peleas en base ajena), pero la IA manda oleadas por conteo (7+4n cada 50 s) sin mirar la defensa y sin retirarse; el perdedor pierde ≥ 80 % de su tropa en el 82–86 % de las peleas y eso arma la bola de nieve (el que va adelante al minuto 15 gana el 74–76 %). La edad no decide las peleas (el de más edad gana el 47–56 %). Cambios en curso: oleada con juicio y retirada, acoso temprano, el que va atrás hostiga y disputa. **Pedido del autor:** la IA junta el ejército en un punto, marcha agrupada y hace micro (foco, kiteo, lanceros adelante, retirar heridos), **también en Fácil** |
| 105 · Sitios sagrados separados | Diseño de mapas | Observación del autor: con un castillo entre dos sitios se defienden dos. Regla: ningún edificio defensivo cubre dos sitios; generador y validador en los 150 mapas |
| 109 · Granjas | Arte e historiadores | Pedido del autor: las granjas están mal comparadas con AoE. **Cambio de rumbo:** una granja común de calidad (parcela, surcos, cultivo con altura y viento, etapas por la comida que queda) con variación barata por pueblo (cultivo y tono); distinta solo donde respalda una mecánica (arrozal de Ayutthaya) |
| 111 · Revisión de mecánicas | QA | **Auditoría lista.** Rotas y ya arregladas: el Qhapaq Ñan solo aceleraba en la casilla exacta (+35 % encima, 0 % al lado; el camino no cambiaba nada para un grupo), el potirõ guaraní iba al revés (×1,24 contra ×2), el riego no hacía nada en la roza, la tasa «*» salteaba carne y yerba. **Decisiones del autor (C-144 a C-147):** que la Iglesia, el Mocambo de guerra, la Remonta y la Qollqa hagan lo que prometen; el camino no acelera al enemigo, se puede dañar y destruir (como los acueductos bizantinos), con banda de influencia ancha, preferencia en la ruta y **mejoras por edad con aspecto propio** (tierra, borde de piedra, empedrado con drenaje, Qhapaq Ñan completo con tambos y chaskis). Funcionan bien: mit'a, fama, ruka, relevo, sigilo, altura, defensa del centro, carga, boleadoras, galgas, sitios, comercio, asedio |
| 113 · Respuesta y jugo | Sensación de juego, audio, efectos | Respuesta a cada orden (sonido y marca), producción, golpes, daño de edificios, mezcla y opciones de accesibilidad |
| 114 · Obra y derrumbe | Arte técnico | Obra por etapas (cimiento, andamio, paredes), daño por umbrales de vida, derrumbe con escombros; sistema genérico para todos los edificios |

| 115 · Niebla y suelo | Arte de terreno | Ítems 1 y 2 de la hoja de ruta AAA: niebla de guerra en dos versiones para elegir (gouache refinada o pizarra azul-negra como el AoE4) y suelo en mosaico con senderos que se forman con el tránsito |
| 116 · Sin maquetas | Arte | Ítem 3: murallas blancas de los centros IV, centro etíope, formas blancas guaraníes, llamas sin textura, arietes y catapultas en Blender; y el error de la Guía que se abre sola en IA contra IA |

## Terminadas hoy

- **110 · Brecha AAA** ([carpeta](110-brecha-aaa/README.md), [análisis](../docs/analisis/brecha-aaa.md)): promedio 4,6/10 contra el AoE4 (menú 7; luz, vegetación, cámara e interfaz 6; suelo, agua, edificios, tropas, vida, respuesta, audio, aprendizaje y rendimiento 4–5; efectos de combate y niebla 3). Hoja de ruta de 15 etapas; en marcha las 1–5 (115, 116, 114, 113).
- **112 · Lo común y lo propio** ([carpeta](112-comun-y-propio/README.md), [diseño](../docs/diseno/33-comun-y-propio.md)): 55 elementos × 6 pueblos; 56 diferencias que son ruido, 26 firmas que quedan; base común de 15 edificios y 13 líneas de tropa; 11 modelos a re-siluetear y 5–8 nuevos, sin créditos de Meshy; plan en 5 etapas. **Esperan tu decisión: C-148 (aprobar el plan) a C-159** en la página de consultas.

## Últimas decisiones del autor (2026-12-10)

- Granjas y todo lo demás: base común y pocas firmas por pueblo (112); la granja va primero.
- La IA en Fácil también agrupa y hace micro; Fácil se facilita por otras vías.
- Qhapaq Ñan: solo para el dueño, destructible, banda ancha, mejoras por edad con su estilo.
- Edificios que prometen más de lo que dan: que lo cumplan.
- Segunda pasada de luz (107): pendiente de que el autor la vea en el juego.
