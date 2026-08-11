#!/usr/bin/env bash
#
# Bündelt alle SVG-Dateien aus elements/ in elements-data.js.
#
# So können die vordefinierten Elemente auch beim Öffnen per Doppelklick
# (file://) geladen werden, ohne dass ein lokaler Server nötig ist.
#
# Nutzung:
#   ./build-elements.sh            einmal bauen
#   ./build-elements.sh --watch    bei jeder Änderung automatisch neu bauen
#
# Nur Standard-Werkzeuge (bash, awk) — keine externen Abhängigkeiten.

set -euo pipefail

# In das Skriptverzeichnis wechseln, damit relative Pfade immer stimmen.
cd "$(dirname "$0")"

ELEMENTS_DIR="elements"
OUTPUT="elements-data.js"

# --- Hilfsfunktionen ----------------------------------------------------------

# Dateiinhalt -> JSON-String-Inhalt (ohne umschließende Anführungszeichen).
# Escaped Backslash, Anführungszeichen und Tabs; verbindet Zeilen mit \n.
json_escape() {
  awk '
    BEGIN { ORS = "" }
    {
      line = $0
      gsub(/\\/, "\\\\", line)   # Backslash zuerst, sonst doppelt escaped
      gsub(/"/,  "\\\"", line)   # Anführungszeichen
      gsub(/\t/, "\\t",  line)   # Tabs
      sub(/\r$/, "",     line)   # evtl. Windows-Zeilenende (CR) entfernen
      if (NR > 1) printf "\\n"   # Zeilenumbruch zwischen den Zeilen
      printf "%s", line
    }
  ' "$1"
}

# Dateiname (ohne .svg) -> Anzeigename: "pfeil-rechts" -> "Pfeil rechts".
prettify() {
  local name="$1"
  name="${name//-/ }"                       # Bindestriche -> Leerzeichen
  name="${name//_/ }"                        # Unterstriche -> Leerzeichen
  printf '%s' "$(tr '[:lower:]' '[:upper:]' <<< "${name:0:1}")${name:1}"
}

# Optionaler Anzeigename aus einem Kommentar "<!-- name: … -->" (erste Fundstelle).
# So bleiben Dateinamen ASCII, während das Label Umlaute o. Ä. enthalten darf.
extract_name() {
  sed -n 's/.*<!--[[:space:]]*[Nn]ame:[[:space:]]*\(.*\)-->.*/\1/p' "$1" \
    | head -1 | sed 's/[[:space:]]*$//'
}

# Backslash und Anführungszeichen in einem String fürs JSON escapen.
json_escape_str() {
  local s="$1"
  s="${s//\\/\\\\}"
  s="${s//\"/\\\"}"
  printf '%s' "$s"
}

# --- Bauen --------------------------------------------------------------------

build() {
  if [[ ! -d "$ELEMENTS_DIR" ]]; then
    echo "Ordner nicht gefunden: $ELEMENTS_DIR" >&2
    return 1
  fi

  # Sammelt einen JSON-Eintrag für eine Datei (optional mit Gruppenname,
  # d. h. dem Namen des Unterordners, in dem die Datei liegt) im Array entries.
  local entries=()
  add_entry() {
    local path="$1" group="$2"
    local file stem name svg
    file="$(basename "$path")"
    stem="${file%.svg}"
    name="$(extract_name "$path")"          # bevorzugt "<!-- name: … -->"
    [[ -n "$name" ]] || name="$(prettify "$stem")"
    name="$(json_escape_str "$name")"
    group="$(json_escape_str "$group")"
    svg="$(json_escape "$path")"
    entries+=("  { \"name\": \"$name\", \"file\": \"$file\", \"group\": \"$group\", \"svg\": \"$svg\" }")
  }

  # Ungruppierte Dateien direkt in elements/ (kein Unterordner) zuerst, alphabetisch.
  while IFS= read -r path; do
    [[ -e "$path" ]] || continue
    add_entry "$path" ""
  done < <(find "$ELEMENTS_DIR" -maxdepth 1 -name '*.svg' | sort)

  # Danach je Unterordner ein Abschnitt — Gruppenname = Ordnername (unverändert,
  # keine Umformatierung), Reihenfolge der Ordner alphabetisch.
  while IFS= read -r dir; do
    [[ -d "$dir" ]] || continue
    local group
    group="$(basename "$dir")"
    while IFS= read -r path; do
      [[ -e "$path" ]] || continue
      add_entry "$path" "$group"
    done < <(find "$dir" -maxdepth 1 -name '*.svg' | sort)
  done < <(find "$ELEMENTS_DIR" -mindepth 1 -maxdepth 1 -type d | sort)

  # In temporäre Datei schreiben und am Ende atomar umbenennen.
  local tmp
  tmp="$(mktemp)"
  {
    echo "// AUTOMATISCH GENERIERT von build-elements.sh — nicht von Hand bearbeiten."
    echo "window.ELEMENTS = ["
    local n=${#entries[@]} i
    for ((i = 0; i < n; i++)); do
      printf '%s' "${entries[i]}"
      if (( i < n - 1 )); then echo ","; else echo ""; fi
    done
    echo "];"
  } > "$tmp"

  mv "$tmp" "$OUTPUT"
  chmod 644 "$OUTPUT"   # mktemp erzeugt 600 (nur Besitzer) -> vom Webserver sonst nicht lesbar (403)
  echo "${#entries[@]} Element(e) -> $OUTPUT"
}

# --- Watch-Modus --------------------------------------------------------------

# Kompakter Fingerabdruck aller SVGs (Name + Änderungszeit).
snapshot() {
  find "$ELEMENTS_DIR" -maxdepth 2 -name '*.svg' -exec ls -l {} + 2>/dev/null \
    | awk '{print $9, $6, $7, $8}' | sort
}

watch() {
  build
  echo "Beobachte $ELEMENTS_DIR/ … (Strg+C zum Beenden)"
  local last current
  last="$(snapshot)"
  while true; do
    sleep 0.7
    current="$(snapshot)"
    if [[ "$current" != "$last" ]]; then
      last="$current"
      build
    fi
  done
}

# --- Einstieg -----------------------------------------------------------------

if [[ "${1:-}" == "--watch" ]]; then
  watch
else
  build
fi
