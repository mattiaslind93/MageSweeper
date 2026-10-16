# iOS: export och fysisk iPhone

## Miljö verifierad 2026-09-23

- Godot `4.7.2.stable.official.ed1daf0bf`:
  `/Users/mattiaslind/Applications/Godot-4.7.2.app`
- Matchande iOS-exportmall:
  `/Users/mattiaslind/Library/Application Support/Godot/export_templates/4.7.2.stable/ios.zip`
- Xcode `27.0 (27A266a)` och iPhoneOS SDK `27.0`.
- Aktiv utvecklarsökväg: `/Applications/Xcode.app/Contents/Developer`.
- Befintlig Godot 4.4.1 i `/Applications` är kvar.

Godot och mallarkivet hämtades från Godots officiella GitHub-release. Båda SHA256-värden verifierades mot release-metadata före uppackning. Endast iOS-mallen installerades; originalarkiven finns i Codex-uppgiftens `work/`.

En dry run kontrollerade målmappar, arkivinnehåll och utrymme. Ingen sudo, ändring av Xcode-val, säkerhetsinställning eller nyckelringsläsning användes. `com.apple.FinderInfo` togs bort på den nyinstallerade appens rotmapp eftersom det störde signaturkontrollen; den efterföljande `codesign --verify --deep --strict` lyckades. Quarantine/Gatekeeper ändrades inte.

## Exportinställningar

`export_presets.cfg` innehåller ett iOS-preset med:

- ARM64, endast iPhone, stående skärm, iOS 16 eller senare.
- Compatibility-renderare och ETC2/ASTC-texturimport aktiverad.
- Export Project Only = true.
- Team ID `WQR2FNLYL5`, samma befintliga utvecklarteam som Mattias andra iOS-projekt. Automatisk utvecklarsignering.
- Bundle ID `com.mattiaslind.magesweeper` för den fysiska prototypen.
- Inga insamlade data eller spårning deklareras; spelet använder inte nätverk, kamera eller mikrofon.

Senaste verifierade projektet: `/Users/mattiaslind/Documents/GItHub/MageSweeper/build/ios-final/MageSweeper.xcodeproj`.

## Fysisk iPhone — installerad och startad

Signerad Debug/ARM64-app byggd med Mattias befintliga Apple Development-identitet och automatiskt provisioneringsstöd. Team och bundle-ID ovan är sparade i både exportpreset och det exporterade Xcode-projektet.

Appfil: `/Users/mattiaslind/Library/Developer/Xcode/DerivedData/MageSweeper-device/Build/Products/Debug-iphoneos/MageSweeper.app`. Byggfilerna ligger utanför Dokument eftersom filsynkens FinderInfo-metadata annars återkommer och blockerar kodsignering. Källprojektet ligger kvar på sin vanliga plats.

Installerad och startad på Mattias iPhone 16 Pro (iOS 27.0) efter upplåsning. Developer Mode var redan aktiverat; inga säkerhetsinställningar ändrades. Skärmbild från telefonen visar pågående spel med 17 öppnade rutor, 100 poäng och 1/5 potion. Installations- och startkommandona rapporterade framgång.

Efter installation: kontrollera verklig fingerträff, panorering/nypzoom, långtryck, ljud, haptik, Dynamic Island/home-indicator, återgång från bakgrunden och bildfrekvens.

## Simulatorbegränsning i den hämtade mallen

Godots 4.7.2-mall anger `arm64` och `x86_64` i simulatorbibliotekets Info.plist, men `lipo -info` visar att det faktiska biblioteket är **endast x86_64**. ARM64-simulatorbygget misslyckas därför vid länkning. Ett explicit x86_64-simulatorbygge lyckades, men den startade iOS 26.5-simulatorn avvisade installationen med **Failed to find matching arch**.

Därför finns ingen verifierad iOS-simulatorkörning. Använd det fungerande macOS-spelet för snabb iteration och det fungerande ARM64-enhetsbygget för nästa fysiska kontroll. Att ersätta/bygga om Godots simulatorbibliotek är separat motorarbete och behövs inte för fysisk iPhone-export.

## Officiella källor

- https://godotengine.org/download/macos/
- https://github.com/godotengine/godot-builds/releases/tag/4.7.2-stable
- https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_ios.html
