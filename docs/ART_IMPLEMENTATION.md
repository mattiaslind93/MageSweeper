# Höstmiljön i spelet

Implementerad 2026-09-23 från den valda `design/reference/main-art-reference.png`,
Godot-scenariot `design/concepts/15-scenario-rojning.png` och
`MageSweeper_Master_6x8_v002.blend`. Detta är verklig spelgrafik, inte en konceptbild
eller bakgrund som ersätter 3D-scenen. Karaktären och dess modell/animationer är
fortfarande den befintliga platshållaren, för senare eget karaktärsarbete.

## Miljö och utseende

- Huvudträd, ursprungliga formgivna rötter, tre stenvarianter, buskar, örter,
  tickor, grenar, bakgrundsträd, löv och bär använder de befintliga 3D-assetsen.
- Blender-placeringarna finns i `assets/models/autumn/layout.json`. Koordinaterna
  konverteras från Z upp till Y upp en gång vid exporten. Originalscenen sparas aldrig.
- Marken är en sammanhängande, texturerad yta. Rutornas fyrkantiga lådor är borta.
  Ljusa och mörka områden följer skogen, inte rutfältens gränser.
- Varmt riktat solljus, kallare fyllnadsljus, kontaktskuggor, avståndsdis,
  mjuka ljusstråk, långsamt damm och diskret kantmörkning. Disets avstånd följer
  kameran så att utzoomning inte gömmer större bräden.
- Materialen har dämpad mättnad, hög roughness och mipmaps. Ljussättningen och
  färgerna är ett spelanpassat närmande till den målade referensen; modellernas
  genererade form och texturmålning motsvarar inte konceptet exakt.
- Lövhögarna har 15 separata löv. De återanvänder samma noder och samma exakta
  vilotransformationer vid varje återställning. MultiMesh ritar en hel hög med
  gemensam geometri; lövens transformationer uppdateras var för sig under regnet.
- Swoosh använder samma texturerade lövfamilj. Stavslaget har en kort mintpuls,
  wisps en mjuk gloria och bären använder den genererade bärklasen.
- HUD behåller funktion och placering, med mörka transparenta paneler och
  tydligare bakgrund bakom texten. Inga nya karaktärer eller cameos har lagts till.

## Optimering

`assets/models/autumn/optimization.json` redovisar varje modell, kontrollsumma
för källscenen och triangelantal före/efter. Totalt för bibliotekets unika mesh:
**55 606 → 31 165 trianglar**, cirka **44 % ytterligare minskning** från de redan
förenklade produktionsfilerna. Detta är inte hela scenens instansierade triangelantal.

| Asset | Före | Spelkopian |
|---|---:|---:|
| Huvudträd | 17 999 | 14 000 |
| Bakgrundsträd | 6 000 | 1 600 |
| Löv | 320 | 120 |
| Buske | 5 500 | 1 400 |
| Örter | 2 500 | 650 |
| Gren | 2 500 | 850 |
| Bär | 1 800 | 700 |

De 14 GLB-filerna är tillsammans cirka **17,7 MB**. Spelkopiorna har endast
de texturer som materialet använder: basfärg, högst 2K för huvudträdet, 1K för
större props och 512 för löv/bär/örter/tickor. Separat marktextur är 2K.
Tidigare importerade normal-/ORM-filer finns kvar men är exkluderade från exporten.

Återkommande dekoration samlas i MultiMesh-grupper per asset och område. Det
minskar antalet renderingar utan att slå ihop hela skogen till en enda osynlig
eller synlig klump. Godots mesh-LOD är aktiverad i importinställningarna.
Det befintliga Compatibility-renderingsläget behålls.

Se [Godots MultiMesh-dokumentation](https://docs.godotengine.org/en/4.3/classes/class_multimesh.html)
för instansfärger och [Environment-dokumentationen](https://docs.godotengine.org/en/4.6/classes/class_environment.html)
för det använda djupdiset.

## Återskapa och justera

Exportera till spelprojektet med den installerade Blender-versionen:

```sh
/Applications/Blender.app/Contents/MacOS/Blender --background --factory-startup \
  "/sökväg/till/MageSweeper_Master_6x8_v002.blend" \
  --python tools/asset_pipeline/export_game_assets.py
```

Exportören läser assets från `incoming/ai_assets_v002` bredvid källprojektets
`model`-mapp. Den skriver enbart till detta spelprojekts `assets`-mapp. Texturer
och meshdata kopieras före förenkling; källfilens checksumma kontrolleras efteråt.

- Komposition, ljus, dis och damm: `scripts/view/forest.gd`.
- Mark, färgpassning, ljusstråk och magi: `assets/shaders/`.
- Modellcache och delade material: `scripts/view/autumn_assets.gd`.
- Spelbara löv, bär och wisps: `scripts/view/tile.gd`.
- Karaktärens framtida modellkoppling: `scenes/witch.tscn`, fältet `model_scene`.

`tools/check.command` kör även `tests/test_art_environment.gd`. Den verifierar
att den importerade miljön finns, att löv verkligen delar mesh och att renderade
MultiMesh-transformationer följer lövens fall och slutpositioner. Bilder och en
ögonblicksmätning av rendering ligger i `build/qa/autumn-*`.

Fysisk iPhone-prestanda är ännu inte verifierad för denna nya miljö. Tidigare
installationer på telefonen innehåller den äldre spelgrafiken. Mac-testernas FPS
och minnesuppgifter är inte ett löfte om mobilprestanda.
