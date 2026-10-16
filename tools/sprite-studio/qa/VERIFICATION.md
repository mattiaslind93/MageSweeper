# Verifiering — 2026-09-23

Resultat: godkänt för det lokala kärnflödet. Testat i Codex inbyggda webbläsare på denna Mac. Ingen publicering eller fysisk mobiltestning har gjorts.

## Automatiska kontroller

- 8/8 Node-tester: tidsurval, dimensionsberäkning, padding och radplacering, storleksgränser, friläggning med kantanslutning, bevarad alfa, färgdetektering/mjukhet/erosion, naturlig sortering, JSON och ZIP/CRC.
- 10/10 medietester i webbläsaren: en riktig H.264-fil (96 × 64, 2 sekunder), trimning 0,5–1,5 sek vid 4 fps, fyra olika bildinnehåll, återsökning till start, skalning, avbrott och lyckad extraktion efter avbrott, transparent PNG efter återavkodning, bevarad opak figur samt PNG läst ur ZIP.
- JavaScript-syntaxkontroll och Python-kompilering godkända.

Kör medietestet igen genom `python3 tests/make-fixtures.py`, starta appens server och öppna `/tests/browser.html`. Välj **Kör medietest**. ffmpeg behövs bara för att skapa testfilmen, inte för appen.

## Riktiga användarflöden

- PNG-filer importerade via filväljaren i ordningen frame10, frame2, frame1. Appen sorterade dem till frame1, frame2, frame10 och centrerade olika bildstorlekar.
- Val av enstaka ruta med mus, tangentbordets mellanslag, välj alla/ingen, duplicering, lägg till baklänges, ångra och återställd sekvens efter tomt urval.
- Förhandsvisning spelar, pausar och stegar bildrutor.
- Friläggning ger genomskinliga miniatyrer och förhandsvisning. Inställningarna visas när funktionen aktiveras. Hjälpdialogen öppnas och stängs.
- Filmimport hämtade 24 rutor från två sekunder vid 12 fps. Ny hämtning 0,5–1,5 sek vid 4 fps gav exakt fyra rutor med rätt tidsstämplar. Ogiltigt tidsintervall visade fel och bevarade tidigare sekvens.
- Filmimport vid 60 fps gav 120 rutor. Det lilla klippet blev färdigt innan Avbryt hann klickas. Avbrott och återhämtning har verifierats i medietestet med samma extraktionsfunktion; avbrott via själva gränssnittet under en långfilm återstår.
- Både spriteark + JSON och PNG-sekvens + JSON exporterades och laddades ner till riktiga ZIP-filer. Även fristående PNG-export från filmen genomfördes.

## Kontroll av nedladdade filer

`frame-spritesheet.zip` öppnades med Pythons zipfile; inga CRC-fel. Det innehöll ett 194 × 130 PNG-ark med 2 kolumner, 2 rader, 2 px mellanrum, 96 × 64-rutor och JSON-ordningen frame1, frame10, frame10, frame1. PNG:n avkodades med ffmpeg: bakgrund och mellanrum hade alfa 0, figurpixlarna exakt sina förväntade färger och alfa 255.

`frame-frames.zip` innehöll fyra numrerade 96 × 64 PNG-filer och JSON med samma filnamn och lokala rutkoordinater.

## Visuell kontroll

- Dator: 1 280 px sidbredd, ingen horisontell överströmning. Källa och bildrutor till vänster, förhandsvisning och export till höger.
- Smal skärm: 390 px sidbredd, ingen horisontell överströmning. Panelerna staplas och kontrollerna ryms.
- Sparade skärmbilder: `desktop.png` och `mobile.png` i denna mapp.
- Inga fel eller varningar i webbläsarloggen vid slutkontrollen.

## Kända gränser

Ingen automatisk projektsparning, GIF-export eller AI-friläggning. MP4/H.264 och PNG har provats; MOV/WebM/JPEG/WebP följer webbläsarens avkodningsstöd och har inte testats med separata formatfiler här. Mycket långa filmer och bildserier nära minnesgränsen behöver fortfarande praktisk provning med användarens material. Se README för begränsningar.
