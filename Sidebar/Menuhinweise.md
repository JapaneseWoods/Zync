# Divine-Menüs in Be the Greatest!

Die Luau-Dateien in diesem Ordner sind eine Quellkopie. Der vollständige Instanzbaum mit Navigation, InputContexts und Admin-Vorlage liegt in Roblox Studio.

## Vorschau

Im Explorer unter StarterGui → MainHUD → MenuData ist das Bool-Attribut Preview eingeschaltet. Mit F5 und einem Klick auf das gewünschte Menü siehst du die Beispieldaten. Schalte Preview vor dem nächsten Playtest aus, um die leeren Zustände zu prüfen. Während eines Tests lässt sich das Attribut direkt auf Players → eigener Spieler → PlayerGui → MainHUD → MenuData umschalten.

MenuData prüft RunService:IsStudio(). StudioSamples enthält ausschließlich Ansichtsbeispiele und schreibt weder Spielstände noch Käufe. Der Adminbereich verwendet die echte Player-Liste und benötigt weiterhin die Freigabe über ServerScriptService → Admin → AdminConfig.

## Spätere Datenanbindung

Die replizierte Ansicht eines bestehenden Diensts kann clientseitig über das im PlayerGui liegende Modul aktualisiert werden. Für die Integration Preview ausschalten. Beispiel für eine bereits vom Server freigegebene Liste:

```luau
local hud = game.Players.LocalPlayer.PlayerGui:WaitForChild("MainHUD")
local data = require(hud:WaitForChild("MenuData"))
data.set("Inventory", {rows = items, capacity = capacity})
```

Unterstützte Namen sind Inventory, Spells, Quests, Mastery und Shop. StudioSamples dokumentiert durch die Beispieltabellen alle erwarteten Felder. Für die Ansicht kann art entweder eine Bild-URI oder ein Index von 1 bis 16 im Atlas sein. Questpositionen beziehen sich auf eine Fläche von 1640 × 900. requires enthält Knoten-IDs. Spell-Slots referenzieren Indizes der ungefilterten Liste. Bei noch fehlenden Daten können {rows={}, loading=true} oder {rows={}, error="..."} übergeben werden.

Die Schnittstelle ist nur für die Anzeige vorgesehen. Für Änderungen an Besitz, Zauberslots, Fortschritt, Belohnungen und Einkäufen fehlen serverseitige Dienste und die zugehörigen Aktionsschaltflächen. Vor der Übertragung müssen verborgene Daten serverseitig entfernt werden.

## Ressourcen

UIConfig und UITheme liegen in ReplicatedStorage → UI. Das Originalbild Shop.png stammt aus dem Buttons-Ordner. Atlas.png und Map.png wurden mit dem integrierten Imagegen-Tool erstellt. Die beiden Eingaben stehen in Art/Prompts.txt. Screenshots enthält die sechs Studio-Aufnahmen.
