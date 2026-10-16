# UI pass 2 – spel före app

2026-09-23. Användaren avvisade pass 1 som för applikt. Tre nya koncept, ingen implementation.

## Visuellt studerade spel

- [Strange Horticulture](https://store.steampowered.com/app/1574580/Strange_Horticulture/): uppslagen bok, etiketter, förstoringsglas och hyllfack gör gränssnittet till konkreta föremål. Överför principen till häxans föremål, inte dess täta bordslayout.
- [Tiny Glade](https://store.steampowered.com/app/2198150/Tiny_Glade/): liten illustrerad verktygsrad, fristående symboler och mycket plats åt världen. Överför återhållsamheten och ikonernas tecknade uttryck.
- [Wytchwood](https://store.steampowered.com/app/729000/Wytchwood/): två officiella screenshots studerade för sagografik och silhuetter; dessa saknar HUD och ger därför inget belägg för dess faktiska interface.

## Alternativ i visningsordning

1. 04-haxans-utrustning.png: väska, graderad flaska, karta och talisman. Mest fysisk materialkänsla; föremålen kan behöva krympas.
2. 05-tryckt-folksaga.png: tecknade krämfärgade ornament, kantiga sagoboksbokstäver och tryckt besvärjelse. Mest grafisk identitet; rubriken blev större än avsett. Återställ tydligt snedstreck i 21/40 i implementationen.
3. 06-sparsam-skogsmagi.png: fria symboler, små räknare och en aktiv runsten. Mest utrymme åt banan och minst visuell apparat.

## Typografi och beteende

Ersätt pass 1:s Fraunces/Nunito-identitet med ett mer personligt sagouttryck: rubriker med kilformade seriffer, ojämn bokstavsrytm och handritade avslut. Funktionell text får lugnare former, öppna bokstäver och tydliga siffror. Detaljrikedom ska sitta i stora bokstäver och illustrationer; små räknare ska vara rena. Slutlig fontfil är inte vald och genererade bokstäver är inte exakta fontprover.

- Ljud och Börja om föreslås ligga i pausmenyn; detta är en föreslagen navigationsändring, inte befintlig funktion.
- Markera är ett magiskt föremål, aktivt läge visas med ljus och kontur. Inaktivt läge släcks, tryck komprimerar föremålet kort. Inga eviga stora pulser.
- Överblick har samma symbol hela tiden och får textförklaring första gången. Symbolens begriplighet behöver provas.
- Räknare sitter på stabila skärmpositioner. Föremålsutseende innebär inte att kontrollerna flyttar med kameran.
- 48 px minsta tryckyta vid logisk mobilupplösning även om synlig symbol är mindre. Kontrast säkras med lokal mörk skugga och lugn bakgrund.
- Bärpoäng visas nära insamlingen kort, inte i en permanent informationspanel.

Genererade med inbyggda bildverktyget. Lokal spelbild bifogad som miljö- och karaktärsunderlag; externa screenshots studerade visuellt i webbläsaren, inte bifogade bildgeneratorn. Spelbrädets exakta cellantal och siffror är illustrativa. Ingen Godot-kod ändrad. Fulla prompter i prompts-v2.md.
