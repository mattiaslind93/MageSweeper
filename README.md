# MageSweeper — spelbar Godot-prototyp

En liten ekorrhäxa röjer en höstglänta med klassisk Minesweeper-logik. **Startscenen använder nu målade 2D-sprites i en perspektivisk 3D-värld**: kameran och objektens verkliga avstånd ger parallax, medan skog, löv, stenar, häxa och magi är illustrationer. Inga externa kodberoenden, nätverksfunktioner eller konton i spelet.

## Öppna och spela

- Projekt: `/Users/mattiaslind/Documents/GItHub/MageSweeper/project.godot`
- Använd **Godot 4.7.2**, installerad i `/Users/mattiaslind/Applications/Godot-4.7.2.app`.
- Importera `project.godot` i den versionen, öppna projektet och tryck **F5**.
- Alternativt dubbelklicka `tools/play.command` för att starta spelet direkt.
- Den äldre `/Applications/Godot.app` är kvar och har inte ersatts. Undvik att dubbelklicka projektfilen om macOS då väljer den äldre versionen.

## Kontroller och regler

- Dra med ett finger/vänster musknapp för att panorera. Nyp med två fingrar eller använd mushjulet för att zooma. **Överblick** centrerar och visar hela brädet.
- Tryck/klicka på en lövhög: häxan går dit, lyfter staven och swooshar bort löven.
- Klicka gärna på flera rutor i snabb följd: häxan sparar klicken och utför dem i ordning. Ljusringar visar väntande mål. Upprepade klick på samma mål köas bara en gång; kön töms vid rotträff och omstart.
- Första öppningen och dess grannar är säkra. 6 × 8 rutor, åtta rötter.
- En siffra anger antalet rötter i de åtta grannrutorna. Nollor öppnar sammanhängande säkra områden.
- **Långtryck (0,45 s)**, högerklick eller **Markera** + tryck placerar/tar tillbaka en wisp. Högst åtta samtidigt.
- Dra från wisp-rutan i övre vänstra hörnet till en dold ruta för att markera.
- Tryck på en öppnad siffra när lika många grannar är markerade: öppna resterande grannar (chording). Felplacerade wisps kan då träffa en rot.
- Ett synligt bär mosas med ett extra tryck, före eventuell chording. +100 poäng och en droppe i flaskan. Fem droppar ger +500 bonus och en färdig brygd. Bär kan samlas även efter vinst.
- En rot skickar en puls till trädet, trädet skakar och löv regnar ner. När de riktiga löven har landat återställs runda, wisps och poäng. Rötterna slumpas på nytt vid nästa första öppning.
- Vinst när alla 40 säkra rutor är öppna. Varken wisps eller ingredienser krävs.
- **Paus** uppe till höger stannar häxan och klickkön. Där finns **Börja om/Ny glänta**, ljud av/på och separata reglage för musik, skog och speljud. Musik och skogsambience fortsätter mjukt mellan rundorna.

## Projektets delar

| Del | Ansvar |
|---|---|
| `scripts/core/board.gd` | Ren, deterministiskt testbar Minesweeper-modell |
| `scripts/core/potion.gd` | Droppar, färdiga flaskor och bonuspoäng |
| `scripts/game.gd` | Spelflöde, touch/mus, koordinater och sekvenser |
| `scenes/witch.tscn`, `scripts/view/witch.gd` | Häxa, förflyttning och staff slam |
| `scenes/tile.tscn`, `scripts/view/tile.gd` | Rutor, löv, siffror, bär och wisps |
| `scenes/tree.tscn`, `scripts/view/tree.gd` | Trädets presentation och skakning |
| `scripts/view/effects.gd` | Swoosh, bonuspartiklar och rotpuls |
| `scripts/view/sound.gd` | Musik, skogsambience, loopövertoning och genererade speljud |
| `scripts/ui/hud.gd` | UI, flaskan, flygande bärmagi och säkra skärmmarginaler |

## Målad 2,5D-värld

Den befintliga 3D-scenens placeringar, bräde, perspektivkamera, panorering och zoom är grund för separata målade sprites på olika djup. Sammanhängande mark använder en målad textur; spelrutor har fortfarande inga synliga fyrkantiga plattor. Alla femton löv i varje hög är separata platta instanser som återanvänds genom lövregnet.

- **F5 / `scenes/main.tscn`**: illustrativ spriteversion (standard).
- **F6 / `scenes/large_meadow.tscn`**: större spritebana.
- **F6 / `scenes/legacy_3d.tscn`**: tidigare texturerade 3D-version för jämförelse.
- `illustrated_world` under **Art direction** växlar presentation på valfri huvudscen.

Små ljusa siffror, större glödande bär och ett sparsamt HUD med målade föremål följer UI-konceptet **Sparsam skogsmagi**. Trädkronor och buskar rör sig försiktigt i vinden. Marken har en jämnt belyst målad bas och ett separat rörligt skugglager; mjuka solstrålar kommer från övre vänster och en vinjett ramar in världen. Trädets rotkort ligger kvar på markplanet.

Ekorrhäxan är en första målad grundpose med spegling, rörelse och separat animerad stav. Kompletta bildruteanimationer och ytterligare miljövarianter återstår. Se [spritearkitektur, assets och begränsningar](docs/STORYBOOK_SPRITES.md). Den tidigare modellmiljön beskrivs i [ART_IMPLEMENTATION.md](docs/ART_IMPLEMENTATION.md).

## Blender → Godot (3D-jämförelseläget)

Exportera `.glb` till `assets/models/`. Behåll spelreglerna i `core` och använd scenens Inspector för att ange utbytbara PackedScenes:

- `witch.tscn`: `model_scene`. Valfri `AnimationPlayer` med klippen `idle`, `walk`, `slam`, `celebrate`. Placera modellen med fötterna vid origo, Y upp, cirka en Godot-enhet hög. Den separata placeholder-staven finns vid `StaffAnchor`; ersätt dess geometri vid grafikarbetet.
- `tree.tscn`: `model_scene`. Trädet skakas genom dess `Visual`-nod. Anpassa slutlig skala/placering i `game.gd` när kronans form är bestämd.
- `tile.tscn`: `covered_model`, `ingredient_model`, `wisp_model`. En ruta är 1 × 1 enhet i X/Z. Modellursprung vid marken. Siffrorna sköts separat och ska förbli läsbara.

I 3D-jämförelseläget använder tomma modellfält miljöbiblioteket för löv och bär; karaktären där har kvar sin procedurgenererade platshållare. Huvudträdet och tickorna monteras under trädets `Visual` av `forest.gd`. Inga Blender-filer behövs för att spela. Dokument i `docs/design/` är bevarade och exporteras inte med spelet.

## Verifiering

Kör `tools/check.command` för import, regeltester och en grafisk genomspelning. Skärmbilder hamnar i `build/qa/`. Testerna ligger utanför iOS-exporten. Se `docs/VERIFICATION.md` för utförda kontroller och begränsningar.

## iPhone

Se `docs/IOS.md`. `tools/export-ios.command` exporterar alltid till en ny tidsstämplad mapp under `build/`. Exporten skapar ett Xcode-projekt utan att signera, installera eller publicera.

Git är initierat på `main`. Ingen fjärrserver, commit eller publicering har skapats.

## Kamerautsnitt

Kameran följer Blender-referensen från 2026-09-23: perspektiv, 35 mm med 36 mm horisontell sensorreferens, 60° nedåtvinkel och avstånd 9,9 enheter. Främre brädkanten är bredare än den bortre. Värdena finns under **Camera framing** på huvudscenen och kan justeras utan att ändra touchprojektionen. Trädet står större bakom brädet.

## Panorering och zoom

Närgränsen är **8,8 enheter** på samtliga banstorlekar (startavstånd 9,9), så närmaste vy är bara måttligt närmare den ursprungliga bilden. Brännvidd och lutning hålls oförändrade. Utzoomningsgränsen beräknas från hela brädets hörn och den fria skärmytan mellan UI-delarna, inklusive säkra skärmmarginaler. När maximal utzoomning nås centreras vyn en gång. Därefter går det att panorera även helt utzoomat. Den bakre gränsen låter trädets fot nå mitten av hela skärmen vid alla zoomlägen.

Två fingrar förbrukar hela gesten: när det sista fingret släpps öppnas ingen ruta. Drag avbryter både tryck och väntande långtryck. Wisps från väskan fortsätter vara en separat draghandling. Kameran följer inte häxan automatiskt. På Mac fungerar även styrplattans zoom-/panoreringshändelser; de faktiska styrplattegesterna återstår att bedöma för känsla på hårdvaran.

Öppna `scenes/large_meadow.tscn` och tryck **F6** för en separat testglänta med **10 × 14 rutor och 28 rötter**. Startscenen är fortfarande 6 × 8. Ingen nivåprogression har lagts till i denna kamerajustering.

Kameran bor i `scripts/view/board_camera.gd`. Mark, kantstenar, trädplacering och lövregnets utbredning följer nu också banans storlek.

## Översta raden och löv som landar

Uppåtpanoreringen når så långt att trädets fot kan placeras vid mitten av hela skärmen och översta raden strax nedanför, även i startvyn och helt utzoomat. Närgränsen och Överblick är oförändrade.

Vid en rotträff återanvänds **samma lövobjekt som täcker rutorna**. Röjda rutors löv börjar ovanför sin respektive ruta, fladdrar ner och stannar på sin sparade lokala position, rotation och skala. Löv på redan täckta rutor ligger kvar. Siffror och ingredienser döljs när täckningen landar. Inga engångspartiklar används för återställningens lövregn.

Nästa rundas dolda regler skapas först efter att alla löv har landat. Kameran och häxan behåller sina positioner. Explicit **Börja om** återställer fortfarande vyn. Egna `covered_model`-scener återanvänds på samma sätt; deras rot faller som en sammanhållen lövgrupp. Standardhögarna använder 15 separata löv som ritas gemensamt via MultiMesh och fladdrar individuellt.
