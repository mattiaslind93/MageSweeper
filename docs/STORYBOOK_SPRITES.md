# MageSweeper: illustrativ 2,5D

2026-09-24. Första spelbara spritepresentationen utifrån den valda
`design/reference/main-art-reference.png`. Detta är implementerat i Godot,
inte en konceptbild eller ett bakgrundslager som föreställer spelet.

## Spela och jämför

`scenes/main.tscn` och `scenes/large_meadow.tscn` använder spritevärlden.
`scenes/legacy_3d.tscn` har kvar den tidigare modellpresentationen.
Inställningen `illustrated_world` under **Art direction** väljer presentation
innan scenen startas. Inga spelregler, kameragränser eller gester byttes ut.

## Hur djupet fungerar

- Den befintliga perspektivkameran och brädets X/Z-koordinater är kvar.
- Spritekort ligger på verkliga positioner i världen. Förgrund rör sig mer på
  skärmen än bakgrund vid panorering, och perspektivet skalar objekten vid zoom.
- Träd, stenar, växter, häxa, stav, bär, wisps och övergående partiklar är målade
  sprites. Varje spelhög består av femton platta lövsprites som delar geometri
  och material via MultiMesh. Grundmark och mjuka kontaktskuggor är plana ytor.
- Siffrorna är läsbara Label3D-texter och stavpulsen en plan effekt.
- Dekorationernas placeringar kommer från samma Blender-exporterade layout.
  Storlekarna anpassas till illustrationernas silhuetter; modellen är inte en
  pixelidentisk projektion av den gamla scenen.
- Tre avlägsna trädlager har olika djup och målat dis. Förgrundsväxter ramar in
  gläntan. Djupbufferten avgör överlappning, inte en fast skärmordning.
- Spritekorten följer den valda kameralutningen när världen skapas. Kameran
  panorerar och zoomar; fri rotation runt objekten ingår inte i denna lösning.

Huvudträdet är delat vid övergången mellan stam och rötter. Rotdelen ligger
plant på marken och stammen är förankrad i rotbildens bortre kant.
Bildbredden behålls över skarven och rotdjupet tar hänsyn till kameralutningen.
När trädet skakar rör sig stammen kring denna markkontakt medan rötterna
ligger stilla. Därmed glider inte de breda rötterna över jorden i parallaxen.

Målade högdagrar och skuggor bevaras med obelysta material. Kontaktskuggorna
förankrar objekten mot marken. Den tidigare 3D-modellens ljussättning behövs
inte för spritefärgerna.

## Assets och bildframställning

Alla bilder skapades med den inbyggda **image_gen**-funktionen, utifrån den
valda lokala designreferensen. Ingen extern API-nyckel användes.

- `assets/sprites/storybook/atlas-keyed-v1.png`: sten, växt, löv, häxa, stav,
  bär och wisp. Det ursprungliga trädutsnittet finns kvar i arket men används
  inte som huvudträd.
- `assets/sprites/storybook/oak-keyed-v1.png`: komplett träd med krona och rötter.
- `assets/sprites/storybook/earth-v1.png`: sammanhängande målad jord.
- `assets/sprites/storybook/atlas-v1.png`: bevarat första källförsök, oanvänt
  och exkluderat från export. Dess schackrutebakgrund var inbakad i RGB-bilden.

Generatorn gav inte en verklig alfakanal i första arket. Därför skapades en
version med enfärgad magentabakgrund. `StorybookAssets` delar upp källarket
och avkodar färgnyckeln till RGBA en gång per asset, innan mipmaps genereras.
Färgnyckeln visas aldrig i den färdiga spelrenderingen. Material och texturer
cachas och delas. En framtida handmålad RGBA-leverans kan ersätta detta steg.
Prompterna finns i [storybook-prompts.md](design/storybook-prompts.md).

## Rörelse och återställning

Häxan har en första målad grundpose, speglas vid gång åt vänster och rör sig
med den befintliga förflyttningskurvan. Staven är en separat sprite under
`StaffAnchor`, så upptakt och slag fortfarande syns. Vinsthoppet finns kvar.
Detta är inte ett färdigt bildruteanimerat gång-/kastanimationsark.

Löven behåller identiteter, lokala positioner, rotationer och skalor. Vid
rotträff skakas trädspriten och samma löv faller tillbaka till samma platser.
Oöppnade högar ligger kvar och nästa runda väntar på den verkliga landningen.
Spelarens ray picking använder fortfarande det osynliga brädet.

## Kod och verifiering

- `scripts/view/storybook_assets.gd`: delade spritebilder, material, löv och skuggor.
- `scripts/view/storybook_forest.gd`: scenplacering och avståndslager.
- `scripts/view/tile.gd`, `witch.gd`, `effects.gd`: gemensamma spelaktörer med spritepresentation.
- `tests/test_storybook.gd`: riktig rendering, djup/parallax, koordinater,
  alfakanaler och renderade löv genom återställning.
- `tools/check.command`: hela befintliga sviten plus spritekontrollerna.

Se [VERIFICATION.md](VERIFICATION.md) för resultat. Bilder finns i
`build/qa/storybook-*.png`. Mac-rendering och automatiserade gester är
kontrollerade; denna version är inte installerad eller prestandamätt på iPhone.
Fler spritevarianter och kompletta karaktärsanimationer är fortsatt grafiskt arbete.

En återställningskopia av de befintliga skripten, scenerna och testerna togs
före ändringen: `build/checkpoints/before-storybook-sprites-20260924.tgz`.
