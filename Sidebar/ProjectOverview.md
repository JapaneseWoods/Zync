# GodsDiversion · Projektübersicht für Agenten

Be the Greatest!  |  Place 137686640125108  |  Gruppe 32719731

Diese Übergabe dokumentiert die in diesem Chat umgesetzten Arbeiten an der
Oberfläche und der Admin-Freigabe. Die Übersicht selbst führt keinen Code aus.

## Einstieg in Studio

StarterGui/MainHUD enthält die Vorlage. SidebarController erzeugt die Buttons
beim Spielstart. MenuController baut das jeweils geöffnete Fenster zur Laufzeit
auf. Die sichtbaren Instanzen liegen im Playtest unter
Players/<Spieler>/PlayerGui/MainHUD. ResetOnSpawn ist deaktiviert.

StarterGui/MainHUD/MenuData hat das Bool-Attribut Preview. Es war bei der
Übergabe eingeschaltet. Nur in Studio lädt es StudioSamples. Die Beispiele
enthalten 56 Gegenstände, 27 Zauber, 12 Quests, 21 Meisterschaftseinträge
und 12 Angebote. Bei ausgeschalteter Vorschau und außerhalb von Studio
zeigen die fünf Spielmenüs ohne Daten ihre Leerzustände. Die Adminansicht
verwendet auch im Test die tatsächliche Spielerliste.

## Navigation und gemeinsame Komponenten

- ReplicatedStorage/UI/UIConfig enthält die sechs hochgeladenen Original-PNGs
  als Asset-IDs, Abstände, Skalierung und Animationswerte. Bei 1920 × 1080
  sind die Buttons 110 × 110 px groß, mit 10 px Abstand und 26 px Rand.
- NavigationContainer liegt links mittig. Inventory und Spells bilden die
  erste Reihe, Quests und Mastery die zweite. Die dritte enthält Shop und
  Admin. Ohne Berechtigung steht Shop allein in der Mitte.
- ReplicatedStorage/UI/UITheme bündelt Farben, Schriften, Seltenheiten,
  Elemente und Fenstergrößen. Für die Menüs wurden ein eigener Bildatlas
  und eine Weltkarte erstellt und hochgeladen. Die IDs stehen in UITheme.
- StarterGui/MainHUD/SidebarController verbindet die Eingaben mit den Menüs.
  Controls und TextGuard sind InputContexts für Bedienung und Texteingabe.
- AnimationController animiert Hover, Druck und aktive Auswahl.
  TooltipController verwaltet den gemeinsamen Tooltip. SoundController
  enthält stumme Aufrufe. Es wurden keine UI-Sounds hinzugefügt.
- MenuController steuert Wechsel, Schließen, Escape, Hintergrundabdunklung
  und Größenanpassung. Bei kompaktem Layout verschwindet die Sidebar während
  ein Menü offen ist. FantasyUI stellt wiederverwendbare Schaltflächen,
  Reiter, Suchfelder, Rahmen, Fortschrittsbalken und Detaildialoge bereit.

## Umgesetzte Ansichten unter StarterGui/MainHUD

- InventoryView enthält Kategorien, Sofortsuche, kombinierbare
  Seltenheitsfilter, Sortierung, ein scrollbares Raster mit wiederverwendeten
  Karten sowie Auswahl und Gegenstandsdetails.
- SpellsView zeigt Elementfilter, Zauberkarten, Sperrstatus, Details und
  die Belegung der Zauberplätze.
- QuestsView zeigt eine verzweigte Karte mit Knoten und Verbindungen aus
  Voraussetzungen. Verschieben, Zoomen, Zentrieren und Knotendetails sind
  eingebaut. Nebenquests, tägliche und abgeschlossene Quests haben eigene Reiter.
- MasteryView zeigt Kategorien, Stufenfortschritt, drei Meilensteine,
  gesperrte Einträge und Details. Der Prozentwert bezieht sich auf die Stufe.
- ShopView enthält Angebotswechsel, Kategorien aus den vorhandenen Daten,
  Produktkarten und Vorschauen. Es wurden keine Produkte oder Preise angelegt.

MenuData.get, MenuData.set und MenuData.Changed verbinden die Ansichten mit
Anzeigedaten. StudioSamples zeigt die verwendeten Feldnamen. Es wurden keine
Dienste für Besitz, Ausrüstung, Zauberbelegung, Questbelohnungen, Fortschritt,
Währungen, Käufe oder Datenspeicherung umgesetzt. Die Beispielinteraktionen
verändern keine Spielstände und lösen keine Transaktionen aus.

## Admin-Zugriff

- ServerScriptService/Admin/AdminConfig enthält die verbindliche Namensliste.
  In diesem Chat wurde AustriaVictory eingetragen. Weitere Einträge im aktuellen
  Studio-Projekt stammen nicht aus dieser Arbeit. Die lokale Quellkopie der
  AdminConfig weicht vom Studio-Stand ab.
- AdminService vergleicht Player.Name vollständig und ohne Beachtung der
  Groß-/Kleinschreibung. Es prüft Anfragen serverseitig und begrenzt ihre Rate.
  DisplayName, Gruppe und Spielbesitz erteilen keine Rechte.
- AdminServer erzeugt zur Laufzeit ReplicatedStorage/UI/AdminRequest
  als RemoteFunction. Visible prüft die Anzeige, Open erneut den Zugriff.
  Erst nach Freigabe wird ServerStorage/AdminPanelTemplate als DivineAdmin
  in PlayerGui kopiert. MenuController lädt daraus AdminView.
- AdminView zeigt Spielerzahl, Suche, Benutzernamen, UserIds und
  Charakterstatus. Es wurden keine administrativen Befehle eingebaut.

## Durchgeführte Prüfungen und lokale Dateien

Im Studio-Playtest wurden alle sechs Buttons, Menüwechsel und Schließen,
Suche, Filter, Scrollen, Detailansichten, Questkartenbewegung und Zoom,
Angebotswechsel, Respawn sowie erlaubte und abgelehnte Adminzugriffe geprüft.
Gerätesimulation und Layoutmessungen umfassten 720p bis 4K, Ultrawide,
iPhone und iPad. Es gab keinen vollständigen Test auf physischen Geräten,
mit mehreren gleichzeitigen Spielern oder über längere Laufzeiten.

Im lokalen Projektordner Sidebar liegen Luau-Quellkopien, Menuhinweise.md,
Art mit Bildern und Generierungstexten sowie Screenshots mit sechs Aufnahmen.
Die Quellkopien bilden nicht den vollständigen Studio-Instanzbaum ab.

Flügel, Flug, Double Jump, Charakterbewegung, bestehende Animationen und
Spielstände blieben bei dieser Arbeit unverändert. Es wurde nichts veröffentlicht.
