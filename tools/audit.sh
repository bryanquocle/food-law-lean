#!/usr/bin/env bash
# CI gate: build, forbid proof shortcuts, and print the axioms behind every theorem.
set -euo pipefail
cd "$(dirname "$0")/.."

echo "== lake build"
lake build

echo "== forbidden tokens"
# Strip line and block comments first so documentation may mention the words.
bad=0
for f in FoodLaw.lean Main.lean FoodLaw/*.lean; do
  code=$(sed -e 's/--.*$//' "$f" | perl -0pe 's{/-.*?-/}{}gs')
  if echo "$code" | grep -nE '\bsorry\b|native_decide|\baxiom\b|\badmit\b' ; then
    echo "FAIL: forbidden token in $f"; bad=1
  fi
done
[ "$bad" -eq 0 ] || exit 1
echo "none found"

echo "== core modules must not import Lean.*"
if grep -nE '^import Lean' FoodLaw/Provenance.lean FoodLaw/Types.lean FoodLaw/Part113.lean \
     FoodLaw/Part114.lean FoodLaw/Part117.lean FoodLaw/Classifier.lean FoodLaw/Theorems.lean FoodLaw/Cases.lean; then
  echo "FAIL: core module imports Lean.*"; exit 1
fi
echo "ok"

echo "== #print axioms"
names=$( { grep -hoE '^theorem [A-Za-z0-9_]+' FoodLaw/Theorems.lean | sed 's/^theorem /FoodLaw./';
           grep -hoE '^theorem [A-Za-z0-9_]+' FoodLaw/Cases.lean | sed 's/^theorem /FoodLaw.Cases./'; } )
tmp=$(mktemp -d)/AxiomCheck.lean
{ echo "import FoodLaw"; for n in $names; do echo "#print axioms $n"; done; } > "$tmp"
out=$(lake env lean "$tmp" 2>&1)
echo "$out"
if echo "$out" | grep -E "depends on axioms" | grep -vE "depends on axioms: \[(propext|Quot\.sound|Classical\.choice)(, (propext|Quot\.sound|Classical\.choice))*\]$" ; then
  echo "FAIL: non-standard axiom"; exit 1
fi
if echo "$out" | grep -qiE "error|sorryAx"; then echo "FAIL"; exit 1; fi
echo "AUDIT PASS ($(echo "$names" | wc -w) declarations checked)"
