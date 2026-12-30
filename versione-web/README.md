# Radici e Ruggine

Gioco survival zombi 3D in terza persona, low poly con contorni a inchiostro. Gira nel browser, senza installazione né compilazione.

## Avvio
Apri `index.html` con un doppio clic (serve WebGL 2: Chrome, Edge o Firefox recenti).

## File
- `js/data.js`: oggetti, armi, moduli, ricette, strutture, bottino, rifugi, obiettivi. Quasi tutto il bilanciamento è qui.
- `js/gfx.js`: geometrie, materiali cartoon, contorni, icone.
- `js/world.js`: collisioni, terreno, borgo, bosco, rifugi speciali, modelli delle strutture.
- `js/game.js`: inventario, corpo, nemici, combattimento, costruzione, coltivazione, tempo.
- `js/render.js`: animazioni, effetti, camera, luce e meteo.
- `js/ui.js`, `js/main.js`, `js/audio.js`: interfaccia, comandi, suoni.
- `js/three.min.js`: Three.js r160 (licenza MIT).

I salvataggi stanno nel browser (`localStorage`).
