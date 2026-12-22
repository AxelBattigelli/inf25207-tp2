#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
LIB="$ROOT/lib"
OUT="$ROOT/out"
mkdir -p "$OUT"

javac --release 11 -encoding UTF-8 -cp "$LIB/*" -d "$OUT" "$ROOT"/src/bibliotheque/*.java
echo "Compilation OK -> $OUT"
echo "Lancement : java -cp \"$OUT:$LIB/*:$ROOT/src\" bibliotheque.Main"
