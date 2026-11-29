# 73 · Capturas de estado (2026-11-29)

> **Pedido:** «Dejame screenshots de comienzo de partida de cada civ y de mid game de cada civ, solo para ir viendo qué tan bien van quedando los cambios».

Capturas del juego tal como está en `main` después de las etapas 64 a 72 y 69: modelos 3D locales y de Meshy, terreno, interfaz pintada, animación, combate, niebla y diseño competitivo.

## Cómo se sacaron

- **Comienzo:** `godot --path . -- --civ=<pueblo> --rival=azar --terreno=llano --seed=7 --shot=… --shot-at=8` (8 s de juego).
- **Medio:** `godot --path . -- --aivai --civ=<pueblo> --rival=azar --terreno=llano --seed=7 --speed=8 --shot=… --shot-at=1080` (IA contra IA, minuto 18; la cámara sigue al jugador 0, así que se ve la base de ese pueblo).
- Las capturas son de 1920×1080, reducidas a JPG de 1600 px. El script está en este README para repetirlas después de otros cambios.

## Tawantinsuyu

**Comienzo**

![Tawantinsuyu, comienzo](img/tawantinsuyu_inicio.jpg)

**Minuto 18 (IA contra IA)**

![Tawantinsuyu, minuto 18](img/tawantinsuyu_medio.jpg)

## Mapuches

**Comienzo**

![Mapuches, comienzo](img/mapuches_inicio.jpg)

**Minuto 18 (IA contra IA)**

![Mapuches, minuto 18](img/mapuches_medio.jpg)

## Guaraníes

**Comienzo**

![Guaraníes, comienzo](img/guaranies_inicio.jpg)

**Minuto 18 (IA contra IA)**

![Guaraníes, minuto 18](img/guaranies_medio.jpg)

## Etiopía

**Comienzo**

![Etiopía, comienzo](img/etiopia_inicio.jpg)

**Minuto 18 (IA contra IA)**

![Etiopía, minuto 18](img/etiopia_medio.jpg)

## Palmares

**Comienzo**

![Palmares, comienzo](img/palmares_inicio.jpg)

**Minuto 18 (IA contra IA)**

![Palmares, minuto 18](img/palmares_medio.jpg)

## Ayutthaya

**Comienzo**

![Ayutthaya, comienzo](img/ayutthaya_inicio.jpg)

**Minuto 18 (IA contra IA)**

![Ayutthaya, minuto 18](img/ayutthaya_medio.jpg)

## Lo que se ve

- En el minuto 18 la base inca de la captura está en la edad III, con 3 sitios sagrados tomados y la cuenta de victoria corriendo, granjas de 2×2 con el cultivo creciendo, almacenes con su carga y el color del equipo en aleros y cumbreras.
- El rival «azar» puede tocar el mismo pueblo (en la inca salió un espejo).
