#!/bin/bash
# Proceso 127: registros comprimidos, informes y salidas de las pruebas, de .cache/res a esta carpeta.
cd "$(dirname "$0")/../.." || exit 1
P=proceso/127-produccion-comun
R=.cache/res
B=proceso/122-rendirse/registros
mkdir -p $P/registros $P/pruebas $P/experimentos
for f in a_normal b_etiopia c_normal_parcial final_normal final_expertos final_expertos_corrida d_guaranies_antes e_guaranies_normal_60s e_guaranies_normal f_guaranies_expertos_60s g_guaranies_expertos; do
  [ -s $R/$f.jsonl ] && gzip -c $R/$f.jsonl > $P/registros/$f.jsonl.gz
done
C=proceso/117-ruido-y-ritmo/comparar.py
{
  echo "# IA normal: 122 · etapa sola (ronda A) · final"
  python3 $C $B/final_normal.jsonl.gz $R/a_normal.jsonl $R/final_normal.jsonl
} > $P/experimentos/normal_comparar.txt 2>&1
[ -s $R/final_expertos.jsonl ] && python3 $C $B/final_expertos.jsonl.gz $R/final_expertos.jsonl > $P/experimentos/expertos_comparar.txt 2>&1
for f in a_normal final_normal final_expertos; do
  [ -s $R/$f.jsonl ] && python3 proceso/122-rendirse/finales.py $R/$f.jsonl > $P/experimentos/finales_$f.txt 2>&1
  [ -s $R/$f.jsonl ] && python3 $P/perfil.py $R/$f.jsonl > $P/experimentos/perfil_$f.txt 2>&1
done
python3 $P/perfil.py $B/final_normal.jsonl.gz > $P/experimentos/perfil_122_normal.txt 2>&1
python3 $P/perfil.py $R/b_etiopia.jsonl etiopia > $P/experimentos/etiopia_dirigida.txt 2>&1
for f in sonda_etiopia3 sonda_mapuches2; do [ -s $R/$f.txt ] && grep -A20 Mediana $R/$f.txt > $P/experimentos/$f.txt; done
for f in test_determinism bench civ_smoke campaign_smoke guardado mecanicas rendicion salud_ia lecciones seleccion_pueblo iconos grilla casillas siluetas juego_tardio saberes tutorial_letra_letra tutorial_letra_indefenso; do
  [ -s $R/t_$f.txt ] && cp $R/t_$f.txt $P/pruebas/$f.txt
done
for c in guaranies etiopia palmares mapuches tawantinsuyu ayutthaya; do
  [ -s $R/autotest_$c.txt ] && grep -vE '^\s*$' $R/autotest_$c.txt > $P/pruebas/autotest_$c.txt
done
python3 $P/quien_entrena.py > $P/experimentos/quien_entrena.txt
du -sh $P
