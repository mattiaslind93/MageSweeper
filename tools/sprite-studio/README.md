# Spriteverkstan

Lokal webbapp för att skapa spriteanimationer från filmklipp och bildsekvenser. Egen implementation inspirerad av arbetsflödet i SpriteLoop. Inga externa beroenden, konton, API-nycklar eller uppladdningar. MageSweeper-filerna påverkas inte.

## Starta

Dubbelklicka **Starta Spriteverkstan.command**. Det öppnar appen i din vanliga webbläsare. Låt terminalfönstret vara öppet medan du arbetar. Avsluta med Ctrl+C där när du är klar.

Alternativt, från den här mappen:

```sh
python3 server.py --open
```

Adress: http://127.0.0.1:4173/. Python 3 behövs och finns på denna Mac. Om porten används kan du välja `python3 server.py --port 4174 --open`. Servern lyssnar bara på din egen dator och tar inte emot filer. Bildbearbetningen sker i webbläsarens minne.

## Arbetsflöde

1. Öppna eller dra in ett filmklipp, eller flera PNG-, WebP- eller JPG-bilder. Bilderna läggs till i naturlig filnamnsordning och behåller sin transparens. Olika storlekar centreras i gemensamma rutor.
2. För film: ange start/slut, källans bildfrekvens och högsta bildsida. Första importen hämtar högst de första fem sekunderna, normalt 12 rutor/sekund och högst 512 px per sida. Ändra och välj **Hämta bildrutor** för en annan sekvens. Hämtningen ersätter nuvarande rutor först när den lyckas.
3. Klicka på rutor för att välja bort/välja tillbaka. Dra med musen för att måla ett urval eller skiftklicka för ett intervall. Alla, Ingen och Invertera finns i verktygsraden.
4. Duplicera valda rutor, lägg till dem baklänges, vänd deras ordning eller ta bort dem från arbetsytan. **Ångra** återställer de senaste 16 sekvensändringarna. Import och ny hämtning nollställer ångrahistoriken. Originalfiler på disken ändras aldrig.
5. Testa uppspelningen och välj hastighet. Hastigheten följer med i JSON som `fps` och `duration` per ruta. Mellanslag och piltangenter fungerar när du inte står i ett formulärfält eller på en knapp.
6. Aktivera bakgrundsborttagning vid behov. Auto uppskattar den vanligaste färgen längs kanterna. Välj annars vit, svart, grön, magenta eller egen färg. Tolerans, mjuka kanter och kantstädning justerar resultatet. Kantbegränsningen skyddar inneslutna färgpartier; stäng av den för att också frilägga hål inuti figuren.
7. Exportera ett PNG-spriteark, spriteark och JSON i ZIP, eller separata PNG-rutor och JSON i ZIP. Kolumner, mellanrum och skalning kan justeras.

Spritearket läses radvis från övre vänstra hörnet. JSON innehåller `frames[].frame` (x, y, w, h), `duration` i millisekunder, källnamn och tidsstämpel samt `meta` med arkstorlek, cellstorlek, kolumner, rader, padding och fps. Formatet kan läsas av egna importverktyg; någon specifik spelmotors JSON-import utlovas inte. För Godot kan du välja **Add frames from a sprite sheet** i SpriteFrames och dela upp arket efter kolumner/rader. Använd 0 px mellanrum för enklast import och ange samma animationshastighet.

## Begränsningar

- 300 rutor, 48 miljoner källpixlar totalt, högst 4 096 px per källsida. Duplicering återanvänder samma bilddata.
- Spriteark får vara högst 8 192 px per sida och 48 miljoner pixlar totalt. Separata PNG-rutor går att exportera även när hela arket skulle bli för stort.
- Enfärgad bakgrundsborttagning, inte AI-friläggning. Färg som liknar figuren och skuggor kan behöva bearbetas i ett bildprogram.
- MP4/MOV/WebM läses med webbläsarens egna videokodekar. H.264 i MP4 är ett bra utgångsformat. MOV är en behållare, inte en garanti för stöd.
- Ingen automatisk projektsparning, GIF-export, ljudexport eller rörelsestabilisering. Exportera innan du stänger sidan. En varning visas om det finns arbete kvar.
- Långa/högupplösta källor behöver kortare tidsintervall eller mindre bildstorlek för rimlig minnesåtgång.

## Verifiera

```sh
npm test
```

Det kör tester för tidsurval, arkplacering, skydd mot för stora exporter, friläggning, PNG-metadata och ZIP-kontrollsummor. Se `qa/VERIFICATION.md` för genomförda webbläsartester.
