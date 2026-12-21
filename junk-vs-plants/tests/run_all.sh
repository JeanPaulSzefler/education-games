#!/usr/bin/env bash
# Wszystkie testy automatyczne - uruchamiac przed kazda nowa wersja (APK) gry.
#   bash tests/run_all.sh            (pelny zestaw, z wyzwaniem sezonowym ok. 15 min)
#   QUICK=1 bash tests/run_all.sh    (bez dlugiego testu sezonowego)
# GODOT - sciezka do Godota 4.7.x, jak w tests/check.sh.
# Test konczy sie bledem, gdy: kod wyjscia != 0, w logu jest SCRIPT ERROR / Parse Error
# albo linia zaczynajaca sie od FAIL. Na koncu lista wynikow; kod wyjscia 1 = cos nie przeszlo.
cd "$(dirname "$0")/.."
GODOT="${GODOT:-/c/Users/ADMIN/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64.exe}"
export GODOT

# Kolejnosc: najpierw szybkie. PathEdgeCheck pilnuje granicy trawy i zwirowej sciezki:
# smiec tuz przed sciezka dostaje obrazenia, na sciezce - nie (notatki 2026-12-20).
TESTS=(PathEdgeCheck SnailCheck RosePileCheck PathFreezeCheck PoisonSortCheck BoardSmoke EventsSmoke MixSmoke)
if [ -z "$QUICK" ]; then
	TESTS+=(SeasonalSmoke)
fi

RESULTS=()
FAILED=0

if bash tests/check.sh; then
	RESULTS+=("OK    CheckAll (skladnia i sceny)")
else
	RESULTS+=("FAIL  CheckAll (skladnia i sceny)")
	FAILED=1
fi

for t in "${TESTS[@]}"; do
	echo "== $t"
	OUT="$(timeout 1800 "$GODOT" --headless --path . "res://tests/$t.tscn" 2>&1)"
	CODE=$?
	ERRS="$(echo "$OUT" | grep -E "SCRIPT ERROR|Parse Error|Compile Error|FAIL" | sort -u)"
	echo "$OUT" | grep -E "DONE|^FAIL|^OK|^SNAIL|^ROSE|^miesiac" | head -60
	if [ $CODE -ne 0 ] || [ -n "$ERRS" ]; then
		RESULTS+=("FAIL  $t (kod $CODE)")
		[ -n "$ERRS" ] && echo "$ERRS"
		FAILED=1
	else
		RESULTS+=("OK    $t")
	fi
done

echo
echo "=== WYNIKI ==="
printf '%s\n' "${RESULTS[@]}"
exit $FAILED
