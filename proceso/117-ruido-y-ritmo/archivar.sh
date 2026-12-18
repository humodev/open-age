#!/bin/bash
# Proceso 117: informes, registros comprimidos y salidas de las pruebas, de .cache/res a esta carpeta.
cd "$(dirname "$0")/../.." || exit 1
P=proceso/117-ruido-y-ritmo
R=.cache/res
mkdir -p $P/despues/normal $P/despues/expertos $P/registros $P/pruebas $P/experimentos
python3 tools/diversidad.py $R/final_normal.jsonl --salida=$P/despues/normal --titulo="Después, IA normal (proceso/117)" > /dev/null 2>&1
# Al retomar después de la mudanza (2026-12-18) .cache/res ya no estaba: lo que falta se saltea y queda lo archivado.
for f in base_normal final_normal base_expertos; do [ -s $R/$f.jsonl ] && gzip -c $R/$f.jsonl > $P/registros/$f.jsonl.gz; done
if [ -s $R/final_expertos.jsonl ]; then
  python3 tools/diversidad.py $R/final_expertos.jsonl --salida=$P/despues/expertos --titulo="Después, expertos (proceso/117, --por=2)" > /dev/null 2>&1
  gzip -c $R/final_expertos.jsonl > $P/registros/final_expertos.jsonl.gz
  python3 $P/comparar.py $R/base_expertos.jsonl $R/final_expertos.jsonl > $P/experimentos/expertos_final.txt
  python3 tools/remontadas.py $R/base_expertos.jsonl > $P/experimentos/remontadas_base_expertos.txt 2>&1
  python3 tools/remontadas.py $R/final_expertos.jsonl > $P/experimentos/remontadas_final_expertos.txt 2>&1
fi
for f in test_determinism bench civ_smoke guardado mecanicas arte_guerra maravilla asedio saberes campaign_smoke salud_ia tut_letra tut_indefenso; do
  [ -s $R/t_$f.txt ] && cp $R/t_$f.txt $P/pruebas/$f.txt
done
[ -s $R/autotest.txt ] && cp $R/autotest.txt $P/pruebas/autotest_guaranies_pampa.txt
[ -s $R/campaign_smoke_base.txt ] && cp $R/campaign_smoke_base.txt $P/pruebas/campaign_smoke_linea_base.txt
[ -s $R/salud_base.txt ] && cp $R/salud_base.txt $P/pruebas/salud_ia_linea_base.txt
python3 $P/comparar.py $R/base_normal.jsonl $R/final_normal.jsonl > $P/experimentos/normal_final.txt
python3 $P/cruces.py $R/base_normal.jsonl >> $P/experimentos/normal_final.txt
python3 $P/cruces.py $R/final_normal.jsonl >> $P/experimentos/normal_final.txt
python3 tools/remontadas.py $R/base_normal.jsonl > $P/experimentos/remontadas_base_normal.txt 2>&1
python3 tools/remontadas.py $R/final_normal.jsonl > $P/experimentos/remontadas_final_normal.txt 2>&1
[ -s $R/base_ayu30.jsonl ] && {
  echo "# Ayutthaya, 30 cruces: línea de base, v5, v8 (Wat 25 %, cortado) y v9 (Wat 15 %, final)"
  python3 $P/comparar.py $R/base_ayu30.jsonl $R/v5_ayu30.jsonl $R/v8_ayu.jsonl $R/v9_ayutthaya.jsonl --civ=ayutthaya
  echo "# Guaraníes v7 (rozas desde 14 aldeanos; no aplicado)"
  python3 $P/comparar.py $R/v7_guaranies_rozas.jsonl --civ=guaranies
  python3 $P/cruces.py $R/v7_guaranies_rozas.jsonl --civ=guaranies
} > $P/experimentos/ayutthaya_y_rozas.txt
du -sh $P
