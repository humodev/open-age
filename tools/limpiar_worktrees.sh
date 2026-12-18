#!/bin/bash
# Borra las copias de trabajo (worktrees) de los agentes que ya no hacen falta, para que no se llene
# el disco: cada una pesa 1–3 GB con su .godot. Se borra una copia solo si:
#   - su rama ya está fusionada en main (nada se pierde: el trabajo está en main y en GitHub),
#   - no tiene cambios sin guardar en archivos del repo,
#   - ningún proceso está trabajando adentro,
#   - tiene más de 12 horas y nada adentro cambió en las últimas 2 (una copia recién creada todavía
#     no tiene commits propios y parece «fusionada»: así se borró una el 2026-12-18).
# Las que no cumplen se dejan y se nombran en el informe. También poda las entradas de copias que
# ya no existen y borra las ramas fusionadas. Corre solo cada hora (systemd del usuario:
# raices-limpieza.timer) y se puede correr a mano: tools/limpiar_worktrees.sh [--seco]
set -u
REPO="$(cd "$(dirname "$0")/.." && pwd)"
SECO=0
[ "${1:-}" = "--seco" ] && SECO=1
cd "$REPO" || exit 1
# Las copias de los agentes quedan «bloqueadas»; si su carpeta ya no existe, se desbloquean para podarlas.
for w in .git/worktrees/*; do
	[ -f "$w/gitdir" ] || continue
	[ -e "$(dirname "$(cat "$w/gitdir")")" ] || rm -f "$w/locked"
done
git worktree prune
borradas=0; quedan=0; libre_antes=$(df --output=avail -B1M "$REPO" | tail -1)
for d in "$REPO"/.claude/worktrees/*/; do
	[ -d "$d" ] || continue
	d="${d%/}"
	rama=$(git -C "$d" rev-parse --abbrev-ref HEAD 2>/dev/null) || { quedan=$((quedan+1)); continue; }
	motivo=""
	creada=$(stat -c %Y "$d/.git" 2>/dev/null || echo 0)
	if [ $(( $(date +%s) - creada )) -lt 43200 ]; then motivo="recién creada (menos de 12 h)"; fi
	if [ -z "$motivo" ] && [ -n "$(find "$d" -maxdepth 4 -newermt '-2 hours' -not -path '*/.godot/*' -print -quit 2>/dev/null)" ]; then motivo="cambios en las últimas 2 h"; fi
	if [ -z "$motivo" ] && ! git merge-base --is-ancestor "$rama" main 2>/dev/null; then motivo="rama sin fusionar"; fi
	if [ -z "$motivo" ] && [ -n "$(git -C "$d" status --porcelain --untracked-files=no 2>/dev/null)" ]; then motivo="cambios sin guardar"; fi
	if [ -z "$motivo" ]; then
		for p in /proc/[0-9]*; do
			c=$(readlink "$p/cwd" 2>/dev/null) || continue
			case "$c" in "$d"|"$d"/*) motivo="proceso trabajando adentro"; break;; esac
		done
	fi
	if [ -n "$motivo" ]; then
		echo "queda  $(basename "$d") ($rama): $motivo"
		quedan=$((quedan+1))
		continue
	fi
	echo "borra  $(basename "$d") ($rama)"
	if [ $SECO -eq 0 ]; then
		git worktree remove -f -f "$d" && git branch -d "$rama" >/dev/null 2>&1
		borradas=$((borradas+1))
	fi
done
git worktree prune
libre=$(df --output=avail -B1M "$REPO" | tail -1)
echo "copias borradas: $borradas · quedan: $quedan · libre: $((libre/1024)) GB (antes $((libre_antes/1024)) GB)"
