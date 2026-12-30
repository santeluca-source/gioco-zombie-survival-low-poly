# Radici e Ruggine

Survival zombi 3D low poly in terza persona, con contorni a inchiostro: ferite e bisogni realistici, zaino a griglia, armi modificabili, scav e predoni, basi costruibili ovunque, orto, e rifugi in una torre d'acqua, in una sequoia cava e in un faro.

Il gioco per PC è fatto con [Godot 4.5.1](https://godotengine.org). Comandi e istruzioni per chi gioca: [LEGGIMI.txt](LEGGIMI.txt).

## Aprire ed esportare
1. Apri `project.godot` con Godot 4.5.1.
2. Per creare gli eseguibili installa i modelli di esportazione, crea le cartelle `build/windows` e `build/linux`, poi usa Progetto > Esporta oppure:
   `godot --headless --path . --export-release Windows` (o `Linux`).

## Cartelle
- `scripts/data.gd`: oggetti, armi, ricette, bottino, nemici, obiettivi. Quasi tutto il bilanciamento è qui.
- `scripts/game.gd`: regole, nemici, scav, combattimento, costruzione, tempo, salvataggi.
- `scripts/world.gd`, `view.gd`, `ui.gd`, `main.gd`, `sound.gd`: mondo, grafica, interfaccia, avvio e comandi, suoni.
- `shaders/`, `assets/`: aspetto, modelli, icone, suoni.
- `tests/`: prove. `tests/logic.sh` per le regole; `GRUPPO=scav tests/run.sh tests/shots.gd` per le immagini (Linux con Xvfb), salvate in `build/prove/`.
- `tools/`: controllo degli script e conversione dei modelli dalla versione web.
- `versione-web/`: la prima versione per browser, non più sviluppata.

## Licenze di terzi
Godot Engine (MIT), Three.js nella versione web (MIT), carattere Montserrat (SIL OFL, `assets/Montserrat-OFL.txt`).
