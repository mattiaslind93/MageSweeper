# UI designspråk – pass 1

2026-09-23. Tre konceptbilder; ingen ändring i Godot.

1. **Skogsboken**: krämfärgade ytor, bläckbrun text och mjuk boktypografi.
2. **Häxans verktyg**: indigofärgade ytor och små sömdetaljer kopplar UI till hatten och utrustningen.
3. **Skymningsglas**: samlad mörk statusrad och diskret verktygsrad. Mest utrymme för miljön.

## Gemensam typografi

- Fraunces Semibold för stora rubriker och menyer, cirka 28–32 px vid 430 px logisk bredd.
- Nunito Sans Semibold för funktionell text och knappar, 16 px. Hjälptext minst 14 px.
- Tydliga siffror, fasta sifferbredder om den valda fontfilen stöder det. Kontrollera 1, 2, 3, 5, 8 samt ÅÄÖ i Godot.
- Fontförslag: https://fonts.google.com/specimen/Fraunces och https://fonts.google.com/specimen/Nunito+Sans . Bildgeneratorns bokstäver är stilprov, inte verifierad rendering av dessa fontfiler.

## Gemensamma regler

- Minst 48×48 logiska px tryckyta. Ikoner cirka 24–28 px.
- Mint för aktiv markering/wisps; lavendel för brygden; koppar som sparsam dekor.
- Aktivt läge visas genom kontur och symbol, inte bara färg.
- Inga strukturer bakom liten text. Begränsad dekoration längs stora kanter.
- Samla relaterade räknare. Visa bärmagi som kort händelsemeddelande och låt det sedan försvinna.
- Skogen och brädet ska vara huvudmotivet. Undvik stor spellogotyp under spel.

## Bedömning och begränsningar

Förslag 3 har bäst informationstäthet och lämnar mest utrymme åt banan. Förslag 2 har en starkare koppling till karaktärens material och kan inspirera till subtila detaljer i en senare vald riktning.

Bild 2 visar Överblick två gånger och har för stora övre paneler; detta ska inte överföras till implementationen. Brädets siffror och antal lövhögar är illustrativa, inte ett verifierat spelstate. Bilderna är genererade UI-koncept, inte skärmdumpar från Godot. Kontrast, verkliga textmått och små tryckytor måste verifieras vid implementation. Ingen riktning är vald ännu.

## Underlag

Spelbild: ../concepts/16-scenario-barmagi.png. Befintlig spelstruktur och HUD lästes i Godot-koden. Bilder skapade med det inbyggda bildverktyget. Fullständiga bildprompter finns i prompts.md.
