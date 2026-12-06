#!/bin/bash
# Segue as dependencias (NEEDED) dos servicos do vendor e lista o que nao existe nas imagens
M=${M:-/home/gabryel/mnt}
D=${D:-/home/gabryel/device/motorola/hawaiip}
IGN=" libc.so libm.so libdl.so libdl_android.so "   # vivem no apex runtime
declare -A seen miss
find_lib(){ local L=lib d; [ "$2" = 64 ] && L=lib64
  for d in vendor/$L vendor/$L/hw vendor/$L/egl system/system/$L system/system_ext/$L product/$L apexroot/vndk.current/$L apexroot/i18n/$L; do
    if [ -e "$M/$d/$1" ] || [ -L "$M/$d/$1" ]; then echo "$M/$d/$1"; return; fi
  done; }
walk(){ local f=$1 t cls n p k
  if [ -L "$f" ]; then t=$(readlink "$f")
    case $t in /vendor/*) f=$M/vendor${t#/vendor};; /system/*) f=$M/system/system${t#/system};; /*) ;; *) f=$(dirname "$f")/$t;; esac; fi
  cls=32; readelf -h "$f" 2>/dev/null | grep -q ELF64 && cls=64
  for n in $(readelf -d "$f" 2>/dev/null | sed -n 's/.*(NEEDED).*\[\(.*\)\]/\1/p'); do
    case "$IGN" in *" $n "*) continue;; esac
    k="$cls:$n"; [ -n "${seen[$k]}" ] && continue; seen[$k]=1
    p=$(find_lib "$n" $cls)
    if [ -z "$p" ]; then miss[$k]="$f"; else walk "$p"; fi
  done; }
while read s n b; do
  [ "$s" = OK ] || continue
  case $b in /system/vendor/*) f=$M/vendor${b#/system/vendor};; /vendor/*) f=$M/vendor${b#/vendor};; /system/*) f=$M/system$b;; /system_ext/*) f=$M/system$b;; /product/*) f=$M/product${b#/product};; *) continue;; esac
  walk "$f"
done < $D/configs/services_check.txt
echo "bibliotecas resolvidas: $(( ${#seen[@]} - ${#miss[@]} ))"
echo "bibliotecas ausentes: ${#miss[@]}"
for k in "${!miss[@]}"; do echo "FALTA ${k#*:} (${k%%:*}-bit) pedida por ${miss[$k]#$M/}"; done | sort
