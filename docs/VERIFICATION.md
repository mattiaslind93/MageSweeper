# Verifiering — senast 2026-09-24

## Senaste kontroll: klickkö, skogsmagi och ljud

2026-09-24, Godot 4.7.2 på Mac med riktig Compatibility-rendering:

- Regler: **21 843 kontroller, 0 fel** (200 seeds).
- Grafisk genomspelning: **142 kontroller, 0 fel**.
- Kamera: **740 kontroller, 0 fel**, från 6 × 8 till 16 × 24 rutor.
- Lövåterställning: **11 296 kontroller, 0 fel** (slumpat andra bräde).
- Äldre 3D-miljö: **176 kontroller, 0 fel**.
- Spritevärld och trädets markkontakt: **265 kontroller, 0 fel**.
- Ny kö-/paus-/ljudsvit: **44 kontroller, 0 fel**. Fem snabba touchtryck före
  första animationens slut, ordningsföljd, dubbletter, flaggändring, flood som
  öppnar väntande mål, engångsinsamlade bär, paus/fortsätt, omstart under gång
  och stavslag, omedelbar tömning vid rotträff samt inga gamla klick i ny runda.
  Testar även separata ljudreglage, bibehållen musikposition över omstart,
  fulla inspelningslängder, överlappande tresekunders övertoning och mute.

Den kompletta slutkörningen i `build/qa/living-forest-check.log` har inga
script-, shader-, resurs- eller ObjectDB-varningar. Testspelens ljudutgång är
Dummy så att flera tester inte spelar musik samtidigt; den vanliga spelstarten
använder den riktiga ljudutgången. Uppspelningens hörbara mix och fysisk
telefons prestanda är inte verifierade av dessa automatiska tester.

Visuellt granskade: introduktion, ljusa mindre siffror, förstorade glödande
bär, väntande steg, aktiv runsten, fylld flaska och pausmeny. Den separata
rörliga kronskuggan ligger över en jämnt belyst jordtextur och ritas före
transparenta spelobjekt, så siffror och bär behåller sin läsbarhet. Trädkronor
och buskar har försiktig vindrörelse, med stillastående stamfot/rötter. En
sexsekunders kamerarörelse visar vind, markljus och parallax. Solstrålar och
mjuk vinjett ritas över världen, under HUD.

Bilder: `build/qa/living-final.png`, `living-queued.png`, `living-marking.png`,
`living-bottle.png`, `living-pause.png`, `living-intro.png`.
Rörelse: `build/qa/living-forest.mp4`.
Bildprompter: [implementation-prompts-2026-09-24.md](design/ui/implementation-prompts-2026-09-24.md).

En renderingsögonblicksbild: **156 draw calls**, **1 874 primitives**, cirka
**90,4 MB grafikminne**. Inte ett benchmark eller bevis för fysisk iPhone.
Musikens MP3 är kopierad oförändrad. Den nästan 17 minuter långa WAV-filen
har en cirka 18 MB MP3-spelkopia; originalen i incoming/sounds är orörda.


## Tidigare kontroll: målade sprites med 3D-parallax

Den illustrativa startscenen använder separata sprites, delade lövplan och
samma perspektivkamera/spellogik. Kontrollerna kördes med Godot 4.7.2 och
riktig Compatibility-rendering på Mac:

- Regeltester: **21 843 kontroller, 0 fel** på 200 seeds.
- Grafisk genomspelning: **141 kontroller, 0 fel**, inklusive start, gester,
  flaggor, bär, potion, rotträff, återställning och vinst.
- Kamera: **740 kontroller, 0 fel** på 6 × 8, 10 × 14 och 16 × 24.
- Sprites: **265 kontroller, 0 fel** efter det sista grafikpasset. Testar
  faktiskt olika parallaxförskjutning för nära/fjärran objekt, bibehållen
  skärm-till-ruta-projektion, RGBA/mipmaps, målade spelobjekt och samma löv som
  faller och landar exakt. Inga äldre modellmesh laddas i spritevärlden. Efter användarens observation
  om ett svävande träd tillkom kontroller av alla rotkortets hörn på markplanet,
  exakt stam-/rotskarv, stillaliggande rötter under trädskakning samt samma
  jordkontakt vid kameraändringar. Den riktade slutkörningen passerade.
  Logg: `build/qa/tree-grounding-check.log`. Rörelseförhandsvisning:
  `build/qa/tree-grounded-parallax.mp4` (och GIF).
- Lövåterställning efter testisolering: **11 394 kontroller, 0 fel**.
- Tidigare 3D-presentation: **176 miljökontroller, 0 fel** i jämförelsescenen.

Den första kompletta körningen passerade även alla lövtester. En senare
omkörning rapporterade två kamerajämförelser som avvek i det levande
spelfönstret. Två riktade diagnostiska omkörningar passerade (12 430 respektive
11 408 kontroller), utan HUD-resize. Kamerakoden är oförändrad. Lövtestet
väntar nu på första ritade bilden och stänger av extern användarinmatning,
eftersom det driver spelhandlingarna direkt. Mus-/touch-/styrplattestesterna
finns kvar separat i kameratestet och genomspelningen. Antalet lövkontroller
varierar eftersom andra rundans bräde slumpas.

Visuellt granskade: täckt glänta, öppnade siffror och wisp, lövregn, överblick,
bakre panorering och den större banan. Den stora banans först avklippta
trädkort ersattes med en komplett målad ek. Kvar är samma HUD som tidigare.

En renderingsögonblicksbild efter slutligt grafikpass gav **148 draw calls,
4 104 primitives och cirka 71,3 MB grafikminne**. Detta är ett utsnitt på
M2 Max, inte en iPhone-mätning eller ett jämförbart benchmark mot äldre vyer.

Resurspaketet `build/qa/storybook-resources.pck` (cirka 27 MB) exporterades
med iOS-presetens resursfilter och startades från `/tmp`, utan projektmappen
som resursbas. Den levande spelvyn inspekterades via macOS-fönstret och visade
32/40 öppnade rutor och fem återstående wisps, med den nya kompletta eken.
Detta paket föregår den sista korrigeringen av trädets markkontakt.
Paketering och pågående spel i spriteversionen är alltså kontrollerade; detta är inte ett nytt
signerat iPhone-bygge. Körloggen innehöll inga fel.

Nya loggar: `build/qa/storybook-check.log`, `storybook-focused.log`,
`storybook-leaf-debug.log`, `storybook-leaf-layout.log`,
`storybook-leaf-final.log`, `storybook-export.log`.
Bilder: `build/qa/storybook-01-covered.png` till `storybook-05-rear-pan.png`.

Karaktären har en grundpose med spegling/rörelse och separat stavslag;
bildruteanimationer är inte färdiga. Den här spriteversionen är inte
installerad eller prestandaverifierad på fysisk iPhone.
Se [STORYBOOK_SPRITES.md](STORYBOOK_SPRITES.md) för implementation och assets.

Nedan följer historiska kontroller av tidigare presentationer.

## Tidigare kontroll: texturerad höstmiljö

Efter integration av Blender v002 och speloptimerade assets kördes hela
`tools/check.command` med Godot 4.7.2, med riktig macOS-rendering i Compatibility:

- 21 843 regelkontroller, 0 fel.
- 141 grafiska spelkontroller, 0 fel, inklusive vinst, bär, flaggor, root/reset,
  långtryckets tidiga/sena gräns och städning av övergående effekter.
- 740 kamerakontroller, 0 fel, på 6 × 8, 10 × 14 och 16 × 24.
- 11 198 lövkontroller, 0 fel: samma individuella löv återanvänds och landar
  exakt även med MultiMesh-rendering och vid avbruten återställning.
- 176 nya miljökontroller, 0 fel: exporterade assets, delad geometri och
  individuella renderade fall-/vilotransformationer.
- Ingen script-, shader- eller resursvarning i slutkörningen.

Långtryckstestet använder nu samma monotona klocka som spelkontrollen.
En SceneTreeTimer hann tidigare uppge 0,52 simulerade sekunder efter bara
0,385 verkliga sekunder under rendererstart. Spelregler och långtryckstid är
oförändrade. Karaktärsskriptet och den rena brädmodellen är byte-identiska med
återställningskopian före grafikpasset.

Slutbilderna `autumn-01-covered`, `autumn-02-clearing`, `autumn-03-falling` och
`autumn-04-overview` under `build/qa/` är granskade, liksom större bräden och
översta raden. Ursprunglig Blender-master har verifierat oförändrad SHA-256.

Resurspaketet `build/qa/autumn-resources.pck` exporteras med iOS-presetens
resursfilter, cirka 21 MB. Det har startats från `/tmp` utan tillgång till
projektmappen som resursbas. Manuella klick i det körande macOS-fönstret
verifierade start, 24/40 röjda rutor, en wisp, 100 poäng och 1/5 i flaskan.
Paketets körlogg innehåller inga fel. Detta bevisar resurskoppling och
paketering, **inte ett nytt signerat iPhone-bygge**.

En renderingsögonblicksbild på M2 Max rapporterade 391 draw calls,
337 722 primitives inklusive renderingspass och cirka 91,3 MB grafikminne.
Det är ingen mätning av toppbelastning eller fysisk iPhone-prestanda.

Loggar: `build/autumn-all-checks.log`, `build/autumn-export-pack.log`,
`build/autumn-pack-runtime.log`. Grafikens upplägg och återexport finns i
[ART_IMPLEMENTATION.md](ART_IMPLEMENTATION.md).

Äldre verifieringsavsnitt nedan beskriver tidigare prototypversioner.

## Genomfört

- Godot 4.7.2 importerar och kör projektet utan scriptfel.
- **21 843 regelkontroller, 0 fel** på 200 seeds: antal rötter, separat koordinatberäknad grannreferens, säker första öppning, flood fill, wisp-tak/återtagning, ogiltiga koordinater, blockerad flaggad ruta, korrekt/felaktig chording, vinstgräns, låsning efter förlust, engångsinsamlade bär och potionbonus.
- **138 grafiska integrationskontroller, 0 fel**: start/omstart genom injicerade touchhändelser till riktiga UI-knappar, alla 48 rutors skärmprojektion och HUD-gränser, dragavbrott, avbruten touch, extra fingrar, långtryck, wisp-drag, högerklick, markeringsläge, röjning, bär, full potion, hela rot–träd–lövregn–reset-sekvensen, vinst och bonusinsamling efter vinst.
- Native macOS-fönstret kontrollerat visuellt. Start, öppning/flood fill och högerklickswisp utförda via riktiga UI-interaktioner. Sju återstående wisps och öppnade siffror verifierade i skärmbild.
- Sex renderade skärmbilder finns i `build/qa/`: start, röjning, bär, lövregn, vinst och fylld potion. Granskade visuellt.
- Slutlig iOS-export skapar Xcode-projekt. Osignerat ARM64-bygge för fysisk iPhone har lyckats med Xcode 27.
- Intel-simulatorbygge lyckades; ARM64-simulatorbygge och installation av Intel-bygget misslyckades på grund av arkitekturinnehållet i Godots mall. Se `IOS.md`.
- Start-, test- och exportskript passerar skalets syntaxkontroll.

## Praktiska gränser

- Uppdatering: signerad, installerad och startad på fysisk iPhone 16 Pro; skärmbild granskad. Telefonens ljud, haptik, prestanda och gestkänsla är ännu inte fullständigt testade.
- Inget simulatorkörningsbevis. macOS-rendering och syntetiska touchtester kan inte ersätta en fysisk telefonkontroll.
- Prototypen sparar inte pågående runda eller highscore efter avslut. Poäng och flaskor gäller aktuell glänta.
- Grafiken, staven, animationerna och ljuden är avsiktliga platshållare. Importerade Blender-animationer kan behöva anpassade timingvärden.
- Slumpningen är klassisk Minesweeper med säker första nollruta, inte en garanti för gissningsfria bräden.
- iPhoneexporten använder nu Mattias befintliga team och `com.mattiaslind.magesweeper`.

## Upprepa

`tools/check.command` kör regeltester och den grafiska testsviten. Testsviten skapar skärmbilder under `build/qa/` och stänger därefter sitt spelfönster.

`tools/export-ios.command` skapar en ny exportmapp varje gång. Spelresurserna i det exporterade Xcode-projektet är en ögonblicksbild; exportera igen efter kod- eller grafikändringar.

Byggloggar från denna körning finns även i:
`/Users/mattiaslind/Documents/Codex/2026-09-23/referenced-chatgpt-conversation-this-is-an/work/`

Viktiga loggar: `playthrough-final.log`, `ios-export-final.log`, `xcode-device-final.log`, `xcode-simulator.log`, `xcode-simulator-x86.log`.

Xcode rapporterar några varningar från Godots genererade mall: tomma kameramikrofon-/bildbiblioteksbeskrivningar, `#pragma once` i mallfilen och överhoppad App Intents-metadata. Spelet begär inte dessa behörigheter. Bygget lyckas; exportmallens metadata bör städas inför eventuell distribution.

## Kamerajustering efter Blender-referens

Perspektivkamera med 35 mm/36 mm sensorreferens, 60° nedåtvinkel och avstånd 9,9. Trädet flyttat bakom brädet och återställt till full skala. Den grafiska sviten kördes om: **138 kontroller, 0 fel**, inklusive alla 48 rutors skärmprojektion, touch/mus, vinst och reset. Renderat utsnitt granskat. iOS-projektets PCK uppdaterat; osignerat ARM64-bygge lyckades på nytt.

## Panorering och begränsad zoom

- **828 kamerakontroller, 0 fel**, på 6 × 8, 10 × 14 och 16 × 24 rutor. Samma närgräns, växande utzoomningsgräns, nypzoom, muszoom, panorering, avbrutna gester/extra fingrar, touch på Överblick, alla hörn nåbara vid närgränsen, ray picking efter kameraflytt och anpassning till ändrad fri skärmyta.
- **139 integrationskontroller, 0 fel** för hela spelrundan efter ändringen. Ett extra finger avbryter nu det ursprungliga trycket; spelaren trycker på nytt efter en nypgest.
- Renderade vyer av stor bana nära respektive i överblick finns i `build/qa/camera-large-close.png` och `build/qa/camera-large-overview.png`.
- Gester testade med injicerade touch-/mushändelser och riktig macOS-rendering. Fysisk iPhone och faktisk styrplattekänsla återstår fortfarande.

Panorering med riktigt musdrag och Överblick-knappen verifierades också manuellt i Godots spelfönster på testbanan 10 × 14/28 rötter: 0 öppnade rutor och oförändrat wisp-antal efter panorering, hela banan synlig efter Överblick. iOS-paketet uppdaterat och osignerat ARM64-bygge lyckades igen.

## Utökad uppåtpanorering och bestående lövregn

- **748 kamerakontroller, 0 fel**: översta raden når mitten av den fria spelytan på 6 × 8, 10 × 14 och 16 × 24, med samma närgräns. Kontrollantalet varierar med hur många rutor som är synliga i den panorerade testvyn.
- **6 150 lövkontroller, 0 fel**, med upprepade riktiga rotträffar på 6 × 8 och 10 × 14. Lövens instans-ID bevaras före/under/efter reset. Alla sluttransformationer matchar ursprunget. Redan täckta rutor flyttas inte. Nästa runda väntar på sista landningen; kameran och häxan hoppar inte. Även explicit omstart mitt i lövfallet kontrollerad: gammal animation kan inte återställa den nya rundan.
- **139 integrationskontroller, 0 fel**, för hela spelrundan efter förändringen.
- Renderade skärmbilder granskade: `camera-top-row-close.png`, `leaf-reset-falling.png`, `leaf-reset-landed.png` under `build/qa/`.
- Uppdaterat iOS-paket och lyckat osignerat ARM64-bygge. Ingen ny fysisk iPhone-körning.

## Trädet till halva skärmen, vid varje zoomläge

Den tidigare spärren som återcentrerade varje drag vid full utzoomning är borttagen. Bakre gränsen beräknas nu efter trädets fot och hela skärmens mitt. Överblick och zoom till maximal utzoomning centrerar en gång; efterföljande drag tillåts.

- **740 kamerakontroller, 0 fel** på 6 × 8, 10 × 14 och 16 × 24. Faktiska injicerade touchdrag vid närgräns, startavstånd och maximal utzoomning kontrollerar trädets skärmposition, kvarvarande panstopp, zoomgränser och att inga rutor öppnas/flaggas.
- **139 integrationskontroller, 0 fel**.
- Manuellt musdrag efter Överblick verifierat i det omstartade 10 × 14-fönstret: trädets fot vid skärmens mitt, 0 öppnade rutor och alla 28 wisps kvar.

## Signerad installation på fysisk iPhone

Signerad ARM64/Debug byggd, strikt signaturkontroll godkänd, installation och start lyckades på Mattias iPhone 16 Pro med iOS 27.0. Skärmbild från telefonen visar pågående spel: 17/40 öppnade rutor, 100 poäng, 1/5 potion, åtta wisps. Ingen uttömmande prestanda-/ljud-/gestkontroll på telefonen har gjorts.

Bygget använder `/Users/mattiaslind/Library/Developer/Xcode/DerivedData/MageSweeper-device` för att undvika filsynkens FinderInfo-attribut som blockerade signering i Dokument. Team/bundle-ID sparade i exportpreset och Xcode-projekt. Loggar: `tree-midpoint-iphone-build-local.log`, `tree-midpoint-iphone-install.log`, `tree-midpoint-iphone-launch.log`.
