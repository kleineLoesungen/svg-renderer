# SVG Renderer

Ein eigenständiges SVG-Kompositions-Werkzeug im Browser: aus einer Palette
vordefinierter Elemente eine Szene zusammenstellen, die einzelnen Element-**Gruppen**
per Pfeil-Buttons verschieben und das Ergebnis als SVG oder PNG herunterladen.

## Nutzung

`index.html` per Doppelklick im Browser öffnen. Kein Build, keine Abhängigkeiten.

- **Elemente** (links): auf ein Element klicken, um es als **Gruppe** zur Szene
  hinzuzufügen.
- **＋ Pfeil** (Toolbar Mitte): fügt einen Pfeil als Gruppe hinzu. Ein Pfeil wird
  durch **Start-** und **Endpunkt** (X1/Y1, X2/Y2) definiert; das Häkchen
  **geschwungen** blendet einen **Kontrollpunkt** (CX/CY) ein und zeichnet statt
  einer Geraden eine Kurve durch diesen Punkt. Das Häkchen **gepunktet** zeichnet
  die Linie gestrichelt in feinen Punkten statt durchgehend (die Pfeilspitze
  bleibt davon unberührt). Dazu **Farbe** und **Stärke** der Linie (die Spitze
  skaliert mit der Stärke).
- **Gruppen** (Mitte): jede hinzugefügte Gruppe erscheint als Zeile mit
  **X/Y-Inputfeldern** für die exakte Position, ▲/▼ zum Ändern der Reihenfolge,
  einem D-Pad (↑ ↓ ← →) zum Verschieben, ↺/↻ zum Drehen (45°-Schritte um die
  eigene Mitte), ✎ zum Bearbeiten von Text (bei Textelementen), ⧉ zum
  Duplizieren und ✕ zum Entfernen.
- Pfeil-Gruppen haben in der Liste dieselben ▲/▼- (Reihenfolge), D-Pad-
  (ganzen Pfeil verschieben), ⧉- und ✕-Buttons wie Element-Gruppen.
- **⧉ Duplizieren**: fügt direkt danach eine leicht versetzte Kopie ein (neue,
  eigenständige ID). Bei Pfeilen werden alle Zwischenpunkte mitkopiert (die
  Form bleibt erhalten); eine Verknüpfung (siehe unten) wird nicht mit
  übernommen, ebenso wenig eine „Pfad folgen"-Bindung fremder Gruppen — die
  Kopie eines Pfeils hat also noch keine eigenen Element-Begleiter.
- **▶ Start** / **⏹ Stop** (rechts, nur aktiv, wenn mindestens eine Gruppe über
  „Pfad folgen" einem Pfeil zugewiesen ist): spielt die Bewegung in der Vorschau
  ab bzw. stoppt sie und setzt sie auf den Anfang zurück. Bewegungen starten
  **nicht automatisch** — auch nicht nach dem Bearbeiten von Werten (jede
  Änderung stoppt eine laufende Vorschau).
- **SVG ↓** / **PNG ↓** / **GIF ↓** (rechts): Ergebnis herunterladen (PNG und GIF mit
  wählbarer Skalierung). **GIF ↓** ist nur sinnvoll, wenn mindestens eine Gruppe
  über „Pfad folgen" (siehe unten) einem Pfeil zugewiesen ist — sonst erscheint
  ein Hinweis. Das heruntergeladene **SVG** startet Bewegungen dagegen wie
  konfiguriert automatisch, sobald es (z. B. in einer Webseite) geöffnet wird —
  „▶ Start"/„⏹ Stop" betreffen nur die Vorschau in dieser App.

### Mit Standardwerten laden

Die App lässt sich vorkonfiguriert öffnen — praktisch für Lesezeichen oder zum
Einbetten. Zwei Wege, die sich kombinieren lassen (URL hat Vorrang):

- **Im Code:** die Konstante `DEFAULTS` oben im `<script>` von `index.html`
  anpassen (`width`, `height`, `bg`, `example`).
- **Per URL-Parameter** an `index.html` anhängen:

  | Parameter | Bedeutung | Beispiel |
  |-----------|-----------|----------|
  | `w` / `width`  | Canvas-Breite | `w=600` |
  | `h` / `height` | Canvas-Höhe | `h=400` |
  | `bg` | Hintergrund: `transparent` (Standard) oder ein Farbwert — `#rrggbb`, `rrggbb`, Kurzform `rgb` oder CSS-Name | `bg=%234caf50` (= `#4caf50`), `bg=tomato`, `bg=transparent` |
  | `example` | Beispiel-Szene laden (`1`) oder leer starten (`0`) | `example=0` |

  Beispiel — leeres, grünes 600×400-Feld:

  ```
  index.html?w=600&h=400&bg=%234caf50&example=0
  ```

  Hinweis: `#` in der URL als `%23` schreiben.

### Automatisches Speichern

Die aktuelle Szene (Größe, Hintergrund und alle Gruppen inkl. Pfeile) wird bei
jeder Änderung im **`localStorage`** des Browsers gesichert und beim nächsten
Öffnen automatisch wiederhergestellt — ein Reload geht also nicht verloren.

Rangfolge beim Laden:

1. **URL-Parameter** (siehe oben) — ein expliziter Konfig-Link hat Vorrang und
   startet mit den dort gesetzten Werten (überschreibt damit den gespeicherten
   Stand).
2. **Gespeicherter Stand** aus `localStorage`, falls vorhanden.
3. Sonst die **`DEFAULTS`** (mit Beispiel-Szene).

Der Speicher ist an den Browser/das Gerät gebunden (kein Server). Zum Zurücksetzen
genügt ein Klick auf **Leeren** oder das Öffnen eines Konfig-Links wie
`index.html?example=0`.

### Das Szenen-Modell

Die App führt intern eine **Szene** (Canvas-Breite/-Höhe + Liste von Gruppen) als
alleinige Quelle der Wahrheit. Aus ihr wird das SVG erzeugt und in der Vorschau
gerendert. Jedes aus der Palette hinzugefügte Element wird zu einem `<g>` mit einem
`transform="translate(x y)"` — die Pfeil-Buttons ändern nur diese Verschiebung, das
Element selbst bleibt unangetastet. Ein **Pfeil** ist ein eigener Gruppentyp
(`kind: 'arrow'`): ein `<path>` (gerade `M…L…` bzw. geschwungen `M…Q…`) mit einem
`<marker>` als Spitze — definiert über absolute Punkte statt Verschieben/Drehen.

- **Breite / Höhe**: Größe des Canvas (viewBox).
- **Schritt**: Verschiebeweite pro Klick (1 / 5 / 10 / 25).
- **Hintergrund**: *Transparent*, eine einzelne *Farbe* oder ein zweifarbiges
  *Muster*. Der Hintergrund wird als Rechteck in Canvas-Größe ganz nach hinten
  gelegt und wirkt in Vorschau *und* Export (SVG wie PNG). Transparent = kariertes
  Vorschaumuster, PNG mit Alpha.
  - **Muster** (zweifarbig, Vordergrund + zweite Farbe): *Linear horizontal*,
    *Linear vertikal*, *Punkte*, *Rauten*. Umgesetzt als `<pattern>` in `<defs>`
    (Kachel 20×20). Neue Muster lassen sich in `patternTile()` in `index.html`
    ergänzen.
- **Reihenfolge (▲/▼)**: verschiebt eine Gruppe in der Zeichenreihenfolge. Weiter
  unten in der Liste = später gezeichnet = **weiter vorne** im Bild.
- **Position (X/Y)**: absolute Koordinaten direkt eintippen — alternativ zum
  D-Pad. Beide Wege halten sich gegenseitig aktuell.
- **Drehen (↺/↻)**: dreht die Gruppe in 45°-Schritten um ihre eigene Mitte
  (`rotate()` im `transform`). Der aktuelle Winkel steht als Badge in der Zeile.
- **Skalieren (⤢)**: Größenfaktor der Gruppe (1 = Original, z. B. 2 = doppelt,
  0.5 = halb). Skaliert um die eigene Mitte (`scale()` im `transform`), sodass
  die Position erhalten bleibt.
- **Text bearbeiten (✎)**: bei Gruppen mit einem `<text>` (z. B. „Freitext")
  erscheint ein Stift-Button; er fragt den neuen Text ab und ersetzt ihn.
  Hinweis: der Hintergrund des „Freitext"-Elements hat eine feste Breite —
  bei sehr langem Text ggf. die `width`/`viewBox` in `elements/freitext.svg` anpassen.
- Beim Überfahren einer Zeile wird die Gruppe in der Vorschau markiert.

### Animation: eine Gruppe einem Pfeil folgen lassen

Jede Element-Gruppe hat unter ihren Steuerelementen ein Dropdown **„Pfad
folgen"** mit allen Pfeilen der Szene. Ist ein Pfeil ausgewählt:

- Die Gruppe „klebt" mit ihrer **optischen Mitte** (tatsächlich gezeichneter
  Inhalt, nicht das evtl. größere viewBox-Rechteck) am **Startpunkt des
  Pfeils** — die X/Y-Inputfelder und das D-Pad sind währenddessen deaktiviert
  (Position wird vom Pfeil bestimmt, nicht mehr frei gesetzt). Das gilt für
  alle Vorlagen einheitlich, auch für die Körperteile (Kopf/Oberkörper/
  Gliedmaß), deren viewBox für die manuelle Drehung (↺/↻) absichtlich größer
  ist als der gezeichnete Inhalt, damit sich dort um ein Gelenk statt die
  Mitte drehen lässt — **nur** die manuelle Drehung nutzt weiterhin diesen
  Gelenkpunkt, „Pfad folgen" immer die optische Mitte.
- **Dauer (s)** und **Start (s)**: wie lange ein Durchlauf dauert und nach
  welcher Verzögerung er beginnt.
- **drehen**: richtet die Gruppe während der Bewegung in Bewegungsrichtung aus
  (Tangente am Pfad), statt ihre feste Rotation beizubehalten.
- **wiederholen**: Endlosschleife (Standard) oder nur ein Durchlauf, danach
  bleibt die Gruppe am Pfad-Ende stehen.

In der **Vorschau** läuft die Bewegung als natives SVG (`<animateMotion>`) und
startet nur per **▶ Start**-Button (siehe oben). Dieselbe Animation ist auch im
heruntergeladenen **SVG ↓** enthalten und läuft dort automatisch, sobald die
Datei irgendwo geöffnet/eingebettet wird.

Für ein Video-taugliches Format gibt es zusätzlich **GIF ↓**: es berechnet die
Position jeder animierten Gruppe für jeden Frame exakt nach und rendert die
Szene wie beim PNG-Export einzeln pro Frame — unabhängig von der
Live-Vorschau, daher auch nutzbar, wenn der Tab im Hintergrund läuft. Die
GIF-Länge richtet sich nach dem langsamsten Durchlauf (Start + Dauer) aller
animierten Gruppen. Für die Kodierung wird beim ersten Export einmalig die
Bibliothek `gif.js` von einem CDN nachgeladen (Internetverbindung nötig).

### Tabs: „Gruppen" und „Quelltext"

- **Gruppen** — die Navigation (Vordergrund, Standard).
- **Quelltext** — zeigt den aus der Szene erzeugten SVG-Code und ist editierbar:
  eigenen SVG-Code hier einfügen (z. B. den Inhalt eines zuvor mit „SVG ↓"
  heruntergeladenen oder aus diesem Tab kopierten SVG) und auf **„Laden"**
  klicken, um ihn als neue Szene zu übernehmen (fragt vorher nach Bestätigung,
  da die aktuelle Szene ersetzt wird). Eigene Exporte tragen intern
  `data-gid`/`data-name`/`data-arrow` und werden dadurch verlustfrei
  wiederhergestellt (Name, Position, Drehung, Skalierung). Diese drei Marker
  werden beim Herunterladen entfernt (siehe „SVG ↓" unten); in dem Fall wird
  bestmöglich rekonstruiert — Gruppengröße anhand der verschachtelten `<svg>`
  im Inhalt, Pfeile an Pfad + Pfeilspitzen-Marker erkannt, inklusive aller
  Zwischenpunkte und ob sie gerade oder geschwungen sind (nur der Name wird in
  diesem Fall generisch, z. B. „Importiertes Element" statt „Hütchen (rot)").
  Funktioniert für jede Art von Vorlage aus der Palette, nicht nur für Pfeile.

### Responsives Layout

Die drei Spalten (Elemente / Gruppen / Vorschau) passen sich der Fensterbreite an:

- **Desktop (≥ 900 px):** drei Spalten nebeneinander; die Element-Palette skaliert
  mit (`clamp`), die beiden übrigen Spalten teilen sich den Rest.
- **Tablet (640–900 px):** Palette als Streifen oben, darunter Gruppen + Vorschau.
- **Mobil (≤ 640 px):** kompakter Header; die **Elemente** liegen hinter dem
  Menü-Button **☰ Elemente** (Off-Canvas-Schublade, schließt bei Auswahl eines
  Elements, per ✕ oder Tippen daneben); Gruppen über Vorschau gestapelt; die
  allgemeinen Einstellungen (Breite/Höhe/…) scrollen zusammen mit der Gruppenliste.

## Eigene Elemente hinzufügen / anpassen

1. Eine SVG-Datei im Ordner `elements/` ablegen oder bearbeiten, z. B. `elements/wolke.svg`.
   - Jede Datei ist ein vollständiges `<svg>…</svg>` mit `viewBox` und `width`/`height`
     (die `width`/`height` legen auch das Drehzentrum der Gruppe fest).
   - **Anzeigename:** standardmäßig aus dem Dateinamen (`pfeil-rechts.svg` →
     „Pfeil rechts"). Für Umlaute oder Klammern eine Zeile
     `<!-- name: Hütchen -->` einfügen — dieser Kommentar bestimmt dann das Label.
   - **Kommentare erlaubt:** SVG ist XML, `<!-- … -->` verbessert die Lesbarkeit
     und bleibt beim Bündeln und beim SVG-Download erhalten (stört Rendern/PNG nicht).

   Mitgeliefert sind u. a. Vorlagen für **Fußball-Trainingspläne**: Spieler in
   vier Farben, Hütchen in vier Farben (orange/rot/blau/gelb), Ring (Bodenring,
   ca. Spielerkörper-Größe), Hürde, Stange, Freitext (mit Hintergrund),
   Koordinationsleiter und drei Torgrößen — **Minitor** („Mini", etwas breiter
   als ein Spieler), **Kleintor** („Klein", ~3 Spieler breit) und **Tor**
   (ohne Schrift, ~5 Spieler breit).
   - **Gruppieren:** Dateien in einen Unterordner legen, z. B.
     `elements/Hütchen/huetchen-rot.svg` — der **Ordnername** wird unverändert
     zum Gruppentitel in der Palette (ein-/ausklappbar). Dateien direkt in
     `elements/` (kein Unterordner) erscheinen weiterhin einzeln ohne Gruppe,
     immer vor den Gruppen.
2. Generator ausführen, damit die App die Änderungen sieht:

   ```bash
   ./build-elements.sh
   ```

   Oder automatisch bei jeder Änderung:

   ```bash
   ./build-elements.sh --watch
   ```

3. `index.html` neu laden.

### Warum ein Generator?

Beim Öffnen per Doppelklick (`file://`) verbieten Browser das dynamische Nachladen
einzelner Dateien. `build-elements.sh` bündelt daher alle `elements/*.svg` in
`elements-data.js`, die die App zuverlässig lädt. `elements-data.js` ist generiert
und sollte nicht von Hand bearbeitet werden. Das Skript nutzt nur `bash` und `awk`
— keine externen Abhängigkeiten.

## Dateien

| Datei | Zweck |
|-------|-------|
| `index.html` | Die komplette App (UI + Logik) |
| `elements/*.svg` | Vordefinierte Elemente — hier bearbeiten |
| `build-elements.sh` | Bündelt `elements/` → `elements-data.js` |
| `elements-data.js` | Generiert, nicht von Hand bearbeiten |
