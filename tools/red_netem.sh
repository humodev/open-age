#!/bin/bash
# Red con demora, vaivén y pérdida de verdad, sin sudo (proceso/70-rendimiento-y-red): corre el
# comando adentro de un espacio de usuario y de red propios (unshare -rn), donde se es dueño de
# la interfaz lo y se le puede poner tc netem. Todo lo que pase por 127.0.0.1 ahí adentro (ENet,
# el relevo) sufre la red; afuera no cambia nada.
#
#   tools/red_netem.sh <demora_ms> <vaiven_ms> <perdida_pct> -- comando [args…]
#
# La demora y la pérdida son por cada paso por lo: ida y vuelta entre dos procesos es el doble
# (demora 75 → ping de unos 150 ms; pérdida 2 → un 2 % de los paquetes en cada sentido).
# Con 0 0 0, sin netem (la referencia).
set -e
d=$1; j=$2; l=$3; shift 3
[ "$1" = "--" ] && shift
exec unshare -rn bash -c '
ip link set lo up
if [ "$0" != "0" ] || [ "$1" != "0" ] || [ "$2" != "0" ]; then
  args="delay ${0}ms"
  [ "$1" != "0" ] && args="$args ${1}ms distribution normal"
  [ "$2" != "0" ] && args="$args loss ${2}%"
  tc qdisc add dev lo root netem $args
fi
tc qdisc show dev lo | sed "s/^/netem: /"
shift 2
exec "$@"' "$d" "$j" "$l" "$@"
