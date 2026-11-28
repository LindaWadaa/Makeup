#!/usr/bin/env bash
set -euo pipefail

fail() {
  echo "ERREUR: $1"
  exit 1
}

echo "=== Vérification du projet Makeup ==="

if [ -f .env ]; then
  fail ".env présent : ne jamais le versionner"
fi
echo "OK: aucun .env à la racine"

[ -f .env.example ] || fail ".env.example manquant"
echo "OK: .env.example présent"

[ -f pom.xml ] || fail "pom.xml manquant"
echo "OK: pom.xml présent"

[ -d src/main/java ] || fail "src/main/java manquant"
echo "OK: src/main/java présent"

echo "-> mvn -q test"
if mvn -q test; then
  echo "OK: tests Maven réussis"
else
  fail "tests Maven en échec"
fi

echo "=== Projet valide ==="
exit 0
