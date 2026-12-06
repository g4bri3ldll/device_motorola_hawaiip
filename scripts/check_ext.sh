#!/bin/bash
# Lista as bibliotecas pedidas por arquivos do vendor que vivem fora do vendor
M=${M:-/home/gabryel/stage}
D=${D:-/home/gabryel/device/motorola/hawaiip}
IGN=" libc.so libm.so libdl.so libdl_android.so "
R=$(mktemp); X=$(mktemp)
declare -A vis
find_lib(){ local L=lib d; [ "$2" = 64 ] && L=lib64
  for d in vendor/$L vendor/$L/hw vendor/$L/egl system/system/$L system/system_ext/$L product/$L apexroot/vndk.current/$L apexroot/i18n/$L; do
    if [ -e "$M/$d/$1" ] || [ -L "$M/$d/$1" ]; then echo "$d"; return; fi
  done; }
walk(){ local f=$1 t cls n d
  if [ -L "$f" ]; then t=$(readlink "$f")
    case $t in /vendor/*) f=$M/vendor${t#/vendor};; /system/*) f=$M/system/system${t#/system};; /*) ;; *) f=$(dirname "$f")/$t;; esac; fi
  [ -n "${vis[$f]}" ] && return; vis[$f]=1
  cls=32; readelf -h "$f" 2>/dev/null | grep -q ELF64 && cls=64
  for n in $(readelf -d "$f" 2>/dev/null | sed -n 's/.*(NEEDED).*\[\(.*\)\]/\1/p'); do
    case "$IGN" in *" $n "*) continue;; esac
    d=$(find_lib "$n" $cls)
    if [ -z "$d" ]; then
      case $f in $M/vendor/*) echo "$n ($cls-bit) <- ${f#$M/}" >> $X;; esac
      continue
    fi
    case $f in $M/vendor/*) case $d in vendor/*) ;; *) echo "${d%%/lib*} $cls $n" >> $R;; esac;; esac
    walk "$M/$d/$n"
  done; }
for f in $(find $M/vendor/bin $M/vendor/lib $M/vendor/lib64 -type f); do walk "$f"; done
sort -u $R > $D/configs/ext_libs.txt
echo "== libs distintas pedidas de fora, por origem:"
awk '{print $1" "$3}' $D/configs/ext_libs.txt | sort -u | awk '{print $1}' | uniq -c
echo "== ausentes em qualquer lugar: $(sort -u $X | wc -l)"
sort -u $X | head -20
echo "== de system/product/system_ext:"
awk '$1!~/^apexroot/{print $3}' $D/configs/ext_libs.txt | sort -u | tr '\n' ' ' | fold -w 150; echo
