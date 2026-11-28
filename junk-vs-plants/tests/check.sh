#!/usr/bin/env bash
# Kontrola skladni i scen: uruchamia tests/CheckAll.tscn w Godocie bez okna.
# Wypisuje bledy skryptow; konczy sie kodem 1, gdy jakis jest.
cd "$(dirname "$0")/.."
GODOT="${GODOT:-/c/Users/ADMIN/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64.exe}"
# Odswieza cache klas (class_name), inaczej nowe klasy wygladaja na niezadeklarowane.
timeout 300 "$GODOT" --headless --path . --editor --quit > /dev/null 2>&1
OUT="$(timeout 300 "$GODOT" --headless --path . res://tests/CheckAll.tscn 2>&1)"
ERRS="$(echo "$OUT" | grep -E "SCRIPT ERROR|Parse Error|Compile Error|Failed to load|FAIL" | sort -u)"
echo "$OUT" | grep "CHECK DONE"
if [ -n "$ERRS" ]; then echo "$ERRS"; exit 1; fi
echo "OK: brak bledow"
