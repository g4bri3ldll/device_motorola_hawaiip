function flush() { if (name != "") print name " = " v; name = ""; v = "" }
/^ *config / { flush(); p = 0; c = ($0 ~ /\(default\)/); next }
/^ *(spec resource|type |Package)/ { flush(); p = 0; next }
/^ *resource 0x/ {
  flush(); p = 0
  if (c && $3 ~ /\/(config|def)_/) {
    p = 1
    name = $3; sub(/^[^:]*:/, "", name); sub(/:$/, "", name)
    for (i = 4; i <= NF; i++) v = v $i " "
  }
  next
}
p && /^ *#[0-9]+ \(Key=/ {
  x = $0; sub(/^[^)]*\): /, "", x)
  if (x ~ /^\(int\)/) sub(/.* or /, "", x); else sub(/^\([a-z0-9]+\) /, "", x)
  v = v x ","
  next
}
p && /^ *\(/ { x = $0; sub(/^ +/, "", x); v = v x " "; next }
END { flush() }
