#!/bin/bash
# prints class names and member signatures needed to write the mod
jars=$(find ~/.gradle/caches/fabric-loom .gradle -name '*.jar' 2>/dev/null | grep -i minecraft | grep -vi sources)
echo "JARS:"; echo "$jars"
CP=$(echo "$jars" | tr '\n' ':')
for j in $jars; do unzip -Z1 "$j" | grep -E '^(net/minecraft|com/mojang/blaze3d)/.*\.class$'; done | sort -u > /tmp/all.txt
echo "CLASSCOUNT $(wc -l < /tmp/all.txt)"
grep -v '^#' ci/classes.txt | while read -r n; do
  [ -z "$n" ] && continue
  if [[ $n == find:* ]]; then echo "== FIND ${n#find:}"; grep -E "${n#find:}" /tmp/all.txt | grep -v '\$[0-9]' | head -60; continue; fi
  opt=""; [[ $n == p:* ]] && { opt="-p"; n=${n#p:}; }
  m=$(grep -E "/$(echo "$n" | sed 's/\$/\\$/g')\.class$" /tmp/all.txt | head -3)
  [ -z "$m" ] && { echo "== MISSING $n"; continue; }
  for c in $m; do c=${c%.class}; echo "== $c"; javap $opt -cp "$CP" "${c//\//.}" | grep -v 'CODEC' ; done
done
