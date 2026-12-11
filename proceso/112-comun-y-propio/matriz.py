#!/usr/bin/env python3
"""Matriz «lo común y lo propio» (proceso 112, docs/diseno/33).

Clasificación a mano, leída de data/edificios.json, data/unidades.json, data/tecnologias.json y
data/civs/<pueblo>.json en 35f80d3d. Este script solo cuenta y escribe las tablas en Markdown:

    python3 proceso/112-comun-y-propio/matriz.py > /tmp/x.md

Códigos: C común (igual para todos) · P piel (mismo papel, huella y números; otra forma)
· V variante (mismo papel, otros números o reglas) · U único (solo este pueblo) · — no lo tiene.
"""
import collections

PUEBLOS = ["T", "M", "G", "E", "Pa", "A"]
NOMBRES = {"T": "Tawantinsuyu", "M": "Mapuches", "G": "Guaraníes", "E": "Etiopía", "Pa": "Palmares", "A": "Ayutthaya"}

# (grupo, fila, [T, M, G, E, Pa, A], nota)
FILAS = [
    # --- edificios del núcleo
    ("Edificios", "Centro", "P V V V V V", "lof 3×3 que encarece y entrena guerreros; oga guasu aloja 20; kätäma que se muda; cerca real sin aldeanos; wang con 3 flechas"),
    ("Edificios", "Casa", "P V P P V P", "ruka = casa y depósito (D-036); la casa de Palmares da fama y hace crecer el mocambo"),
    ("Edificios", "Granja", "P P V P V V", "kokue se quema y deja yerbal; roça con 500 de vida; arrozal +25 % junto al agua"),
    ("Edificios", "Granero", "V — V P P —", "qollqa (alimento + tope de mit'a + leva); tapyi mixto; Ayutthaya usa el elefante del rey"),
    ("Edificios", "Leñera", "P — V P — —", "mapuches: la ruka; Palmares: el mocambo; Ayutthaya: el elefante"),
    ("Edificios", "Barrero (mina)", "P — P P P V", "Ayutthaya: solo riqueza (khlang din)"),
    ("Edificios", "Cuartel", "P V P V V P", "mapuches: también arqueros e incendiarios; Etiopía: también jabalineros; Palmares: todo menos el hondero"),
    ("Edificios", "Campo de tiro", "V — P — — P", "inca: también el asedio, boleador y galgueros; los demás tiran desde el cuartel o el mocambo"),
    ("Edificios", "Establo", "— U — V — U", "corral mapuche (ganado + montados, motor); färäs bet desde la I; kraal de elefantes"),
    ("Edificios", "Taller de asedio", "— — P P — P", "inca: el asedio sale del campo de tiro; mapuches: incendiarios del cuartel; Palmares: sin asedio"),
    ("Edificios", "Torre", "V — — P — P", "pukara inca desde la I, con mit'a y 1500 de vida"),
    ("Edificios", "Puesto de vigía", "C C C C C C", ""),
    ("Edificios", "Fortaleza", "P V V P V P", "tres de madera con otro costo; la de Palmares con espinas"),
    ("Edificios", "Muralla de piedra", "V — — P — V", "pirca 2100 de vida; kamphaeng 1700 y otro costo"),
    ("Edificios", "Empalizada", "— V C C V —", "con foso (más barata); cerca con estrepes (espinas, 380 de vida)"),
    ("Edificios", "Mercado", "P P P P P P", ""),
    ("Edificios", "Maravilla", "V V V V V V", "cada una con su efecto; los guaraníes tienen dos (misión o monte)"),
    # --- unidades del núcleo
    ("Unidades", "Aldeano", "P P V P V P", "ava con tasas propias; en Palmares no se entrena: llega por la fama"),
    ("Unidades", "Explorador", "V P P P P P", "chaski más rápido y con más vista"),
    ("Unidades", "Guerrero (choque)", "P V P V V V", "weichafe rápido; en Etiopía es un jinete noble; Palmares más vida; Ayutthaya más ataque"),
    ("Unidades", "Hondero (distancia)", "V P V V V P", "honda 5750; arquero guaraní más débil; jabalinero de 4000; flecheiro +1"),
    ("Unidades", "Lancero (línea)", "P V V V P P", "costos y vidas distintos"),
    ("Unidades", "Jinete", "— V — V — —", "inca solo con el hito de la IV; guaraní solo con la misión; Ayutthaya, elefantes"),
    ("Unidades", "Ariete", "V — V C — C", "inca y guaraní lo reemplazan por una pieza que tira de lejos"),
    ("Unidades", "Catapulta", "V — V V — V", "cuatro piezas con números propios"),
    ("Unidades", "Arcabucero", "— — P V V V", "misión (III); mosquetero (IV); espingardeiro (II); compañía portuguesa (II, solo riqueza)"),
    ("Unidades", "Guardias de la IV", "P P P P P P", ""),
    ("Unidades", "Guía de los sitios", "P P P P P P", "D-034"),
    ("Unidades", "Comerciante", "P P P P P P", ""),
    ("Unidades", "Rebaño", "P P P P P P", "llama, chilihueque, buey, cerdo, búfalo"),
    # --- economía
    ("Economía", "Cuatro recursos", "C C C C C C", "D-006"),
    ("Economía", "Cómo se hace la riqueza", "U U U U U U", "cumbi, kulliñ, ka'a, amole, oficios, suai: seis motores del mismo tipo"),
    ("Economía", "Recurso propio extra", "U — — — U —", "mit'a, fama"),
    ("Economía", "Aldeanos del centro", "C V C C V C", "lof; fama"),
    ("Economía", "Construcción decreciente", "C C V C C C", "potirõ (D-017)"),
    ("Economía", "Sitios, comercio, ingenios", "C C C C C C", ""),
    ("Economía", "Sigilo y emboscada", "— V V — V —", "el mismo módulo en tres pueblos"),
    ("Economía", "Tiro desde la cerca", "— V V — V —", "el mismo módulo en tres pueblos"),
    ("Economía", "Trampa (hoyo)", "— V — — V —", "el mismo edificio en dos pueblos"),
    # --- árbol
    ("Árbol", "Mejoras económicas comunes", "C C C C C C", ""),
    ("Árbol", "Herrería", "C C C C C C", ""),
    ("Árbol", "Veterano y élite", "C C C C C C", "D-035"),
    ("Árbol", "Escuela", "P P P P P P", "otro nombre, los mismos caminos"),
    ("Árbol", "Pico de la III", "V V V V V V", "C-116: cada uno con su número"),
    ("Árbol", "Saberes propios (8 a 10)", "U U U U U U", "seis pueblos con el mismo tipo de árbol propio"),
    # --- hitos
    ("Hitos", "La regla (2 por edad, plan)", "C C C C C C", "D-038"),
    ("Hitos", "Los seis edificios", "U U U U U U", "36 hitos"),
    # --- propios fuera del núcleo
    ("Propios", "Edificios propios", "U U — U U U", "T: taller de tejido, qollqa, camino, andén, tambo · M: lof, corral, hoyo · G: — (maravilla del monte) · E: corte nueva, gult · Pa: mocambo, hoyo · A: kraal, tres barrios"),
    ("Propios", "Unidades propias", "U U U U U U", "T 4 · M 3 · G 3 · E 4 · Pa 3 · A 5"),
    # --- arte
    ("Arte", "Arquitectura", "P P P P P P", "seis estilos con reglas históricas (proceso/58)"),
    ("Arte", "Granjas (aspecto)", "P P P P P P", "el andén inca, además, es un edificio propio"),
    ("Arte", "Murallas (aspecto)", "P P P P P P", "kit de proceso/100"),
    ("Arte", "Utilería y animales", "P P P P P P", ""),
    ("Arte", "Color del equipo", "C C C C C C", "máscara roja + estandarte"),
    ("Arte", "Íconos pintados", "P P P P P P", "arte_pueblos.json"),
]


def tabla():
    out = ["| Grupo | Elemento | " + " | ".join(NOMBRES[p] for p in PUEBLOS) + " | Nota |",
           "|---|---|" + "---|" * len(PUEBLOS) + "---|"]
    for g, f, cod, nota in FILAS:
        c = cod.split()
        assert len(c) == 6, f
        out.append(f"| {g} | {f} | " + " | ".join(c) + f" | {nota} |")
    return "\n".join(out)


def cuentas():
    cnt = {p: collections.Counter() for p in PUEBLOS}
    for _, _, cod, _ in FILAS:
        for p, c in zip(PUEBLOS, cod.split()):
            cnt[p][c] += 1
    out = ["| Pueblo | C común | P piel | V variante | U único | — no lo tiene | Distinto (V+U) |",
           "|---|---|---|---|---|---|---|"]
    tot = collections.Counter()
    for p in PUEBLOS:
        k = cnt[p]
        tot.update(k)
        out.append(f"| {NOMBRES[p]} | {k['C']} | {k['P']} | {k['V']} | {k['U']} | {k['—']} | {k['V'] + k['U']} |")
    out.append(f"| **Total ({len(FILAS)} filas × 6)** | {tot['C']} | {tot['P']} | {tot['V']} | {tot['U']} | {tot['—']} | {tot['V'] + tot['U']} |")
    return "\n".join(out)


if __name__ == "__main__":
    print(tabla())
    print()
    print(cuentas())
