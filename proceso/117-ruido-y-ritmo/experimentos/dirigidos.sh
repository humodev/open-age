#!/bin/bash
# Proceso 117: resúmenes de las mediciones dirigidas (30 partidas cada una, las mismas semillas que la línea
# de base) a partir de los registros en .cache/res (fuera del repositorio).
cd "$(dirname "$0")/../../.." || exit 1
C=proceso/117-ruido-y-ritmo/comparar.py
X=proceso/117-ruido-y-ritmo/cruces.py
E=proceso/117-ruido-y-ritmo/experimentos
{
  echo "# Guaraníes, 30 cruces (tests/torneo.gd --civ=guaranies --seeds=2, tres mapas)"
  echo "## v1: etapa 1 + II 400/200 + mínimo (tropa 1, espera 90 s)"; python3 $C .cache/res/base_guaranies30.jsonl .cache/res/v1_guaranies.jsonl --civ=guaranies
  echo "## v2: como v1, sin los datos guaraníes de la etapa 1"; python3 $C .cache/res/v2_guaranies_sindatos.jsonl --civ=guaranies
  echo "## v3: v1 + yerba 800"; python3 $C .cache/res/v3_guaranies_yerba.jsonl --civ=guaranies
  echo "## v4: v3 + kokue a 60 de madera + espera del mínimo 45 s"; python3 $C .cache/res/v4_guaranies.jsonl --civ=guaranies; python3 $X .cache/res/v4_guaranies.jsonl --civ=guaranies
  echo "## v6: v4 + jinete noble 90/45"; python3 $C .cache/res/v6_guaranies.jsonl --civ=guaranies; python3 $X .cache/res/v6_guaranies.jsonl --civ=guaranies
} > $E/guaranies.txt
{
  echo "# Palmares, 30 cruces"; python3 $C .cache/res/base_palmares30.jsonl .cache/res/v4_palmares.jsonl --civ=palmares
} > $E/palmares.txt
{
  echo "# Etiopía, 30 cruces: línea de base, v5 (etapa 1 + II) y v6 (jinete noble 90/45)"
  python3 $C .cache/res/base_etiopia30.jsonl .cache/res/v5_etiopia30.jsonl .cache/res/v6_etiopia.jsonl --civ=etiopia
} > $E/etiopia.txt
{
  echo "# IA normal, 180 partidas: línea de base (main 905e7799) y v5 (etapa 1 + II 400/200 + mínimo, antes del jinete noble)"
  python3 $C .cache/res/base_normal.jsonl .cache/res/v5_normal.jsonl; python3 $X .cache/res/base_normal.jsonl; python3 $X .cache/res/v5_normal.jsonl
} > $E/normal_v5.txt
