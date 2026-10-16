# MageSweeper – scengransking och assetplan

Granskad 2026-09-23. Underlag: `MageSweeper_Master_6x8_v001.blend` i angiven Pipeline-mapp och `Codex-bild 23 sep. 2026 12_34_42.png`. Blender-originalet är inte sparat eller ändrat. Inventering via Blender 5.2, kamerarenderingar och isolerad granskning av huvudträd och rötter. Dokument och bild används som underlag; aktuell beställning styr arbetets omfattning.

## Slutsats

Behåll den modellerade kompositionen och generera ett litet återanvändbart bibliotek. Rodin 2.5 via fal.ai är mitt förstaval för ett jämförande pilotprov, inte en verifierad kvalitetsvinnare. Stenar, tickor och vissa träddetaljer lämpar sig för provet. Mark, exakta rötter och animerbara löv byggs bäst kontrollerat i Blender. Huvudträdet har redan en användbar silhuett som bör förfinas och textureras, inte ersättas blint med en ny AI-form.

## Vad finns faktiskt i scenen?

553 objekt: 443 meshobjekt, 104 tomma föräldrar/ankare, 4 kameror och 2 ljus. `LAYOUT_6x8` har 529 objekt och `ENV 1` 24. `ENV` saknar direktägda objekt. Alla 553 finns klassificerade individuellt i `scene-objects.csv`; rådata finns i `scene-inventory.json`.

| Objekt/grupp | Antal | Betydelse |
|---|---:|---|
| Cube | 1 | Huvudträdet: stam, rotfot, stora grenar. Visuellt verifierat. |
| NurbsPath | 1 | Flera slingrande rötter samlade i en mesh, inte längre en kurva. |
| Plane.001 | 1 | Grov förgrenad rot som löper ut till vänster om trädet. |
| Plane | 1 | Större sammanhängande terräng med sluttande ytterområden. |
| Cube.001–Cube.012 | 12 | Tolkas som stenblock: tre stora i förgrunden, nio mindre vid sidor/bakre området. Namnen bekräftar inte avsikten. |
| Cylinder–Cylinder.005 | 6 | Lutade bakgrundsstammar. Deras lägen ger en kamerakomposition; de är inte upprätta botaniska träd. |
| Ground + Ground_Base | 2 | Ursprunglig markskiva och underskiva för spelbrädet. |
| Surface–Surface.047 | 48 | Rutornas markgeometri, cirka 0,94 × 0,94 enheter. |
| Leaf_01–Leaf_07, med suffix | 336 | Sju enkla lövformer per ruta, fördelade på 48 rutor. |
| BorderStone_01–28 | 28 | Små kantstenar från spelprototypen. |
| MeshInstance3D818–824 | 7 | Kropp/kappa, huvud, hattbrätte, hattspets, kappdekoration, stavskaft, kristall. Bekräftat mot witch.gd. |
| Tile_R01_C01–Tile_R08_C06 | 48 | Tomma positionsankare för 6 × 8 rutor. |
| LeafVisual med suffix | 48 | Tomma grupper för rutornas löv. |
| Övriga tomma objekt | 8 | MageSweeper_6x8, Witch_ScaleReference, Visual.001, StaffAnchor, Tree, Visual, Node3D815, Node3D825. Det sistnämndas mer specifika syfte är okänt. |
| Camera_Start/Close/Overview/RearRow_35mm | 4 | Perspektivkameror, samtliga 35 mm och 36 mm sensorbredd. |
| Point + Sun | 2 | Punktljus och solljus. |

Aktiv kamera är Start, upplösning 430 × 860. Den importerade Tree-gruppen har ingen trädmesh; det stora synliga trädet är Cube i ENV 1. Karaktären är fortfarande en enkel häxplatshållare och saknar ekorrens svans och färdiga anatomi.

Materialen är 20 Placeholder-material samt Material och Material.001. Inga bildtextur-noder hittades. De två laddade bilderna är referensbilder. Scenen är därmed en form- och kompositionsmodell, inte redan texturerade slutassets.

Granskningsbilderna är Workbench-renderingar, inte slutlig ljussättning. I de färgkodade bilderna: blått = huvudträd, orange = NurbsPath, lila = Plane.001, grönt = terräng. Dessa färger är endast för identifiering och har inte sparats i originalet.

## Skala ur ekorrens perspektiv

Blender är inställt på Metric med scale_length 1. Rutavståndet är 1 enhet och brädet 6 × 8. Nuvarande karaktär når cirka 1,224 enheter över markankaret inklusive hatt. Enheten säger alltså för närvarande meter, men det är inte en bekräftad fysisk art scale.

Förslag: behåll spelkoordinaterna och tolka **1 enhet som 25 cm i berättelsens värld**. Då blir brädet 1,5 × 2 m och karaktären cirka 31 cm inklusive hatt. Detta är en föreslagen konstnärlig kalibrering, inte zoologisk mätning. Gör eventuell fysisk omräkning samlat senare så kameror, hastigheter och interaktion inte får olika skala.

Löv kan vara 5–12 cm, småsten 2–8 cm, vanliga kantstenar 10–40 cm, större block 40–100 cm. Några förgrundsblock kan vara större för inramning. Tickor 5–18 cm och vegetation 8–40 cm blir tydliga landmärken för en ekorre. Rötter 5–25 cm tjocka kan upplevas som små vallar; de största rotbenen får vara grövre.

Låt storleken synas i grov bark, höga rötter och tydliga enskilda löv. Undvik människoskalig gräsmatta eller buskage som läses som fullvuxna träd i varje ruta. Bakgrundsstammarna är perspektivkuliss och bör inte skalas om var för sig efter höjdvärdena i inventeringen.

## Produktionslista från konceptbilden

Antal nedan är föreslagna unika varianter, inte en exakt räkning av bildens upprepningar. P0 ger läsbar grundscen; P1 ger bildens detaljrikedom; P2 är senare extra.

| ID | Asset | Varianter | Skala / placering | Metod och befintlig koppling | Prio |
|---|---|---:|---|---|---|
| ENV01 | Sammanhängande skogsmark | 1 | Hela gläntan och marginal för panorering | Förfina Plane; jämn gångyta i brädet | P0 |
| ENV02 | Markmaterial: jord, lövförna, smågrus | 3 blandbara lager | Samma yta, inga synliga fyrkantsplattor | Sömlösa texturer + målad blandningsmask | P0 |
| ENV03 | Huvudträdets stam/rotfot | 1 | Bakom brädet, enligt Cube | Behåll meshens silhuett, skulptera bark och UV | P0 |
| ENV04 | Grova formgivna rötter | 1 sammanhängande set | Enligt NurbsPath och Plane.001 | Befintliga former + barkmaterial; passning till terräng | P0 |
| ENV05 | Små dekorativa rötter | 3 | Mellan stenar och vid brädets kant | Kurvor med avsmalning; samma barkfamilj | P1 |
| ENV06 | Stora rundade stenblock | 3 | Förgrund och sidor | Rodin-pilot, ersätter utvalda Cube.001–012 | P0 |
| ENV07 | Mellanstenar | 3 | Sidoinramning och vid rotfoten | AI eller variationer av godkända stenar | P0 |
| ENV08 | Småsten/grus | 4 | Spridd kant och mark | Blender; återanvänd överallt | P1 |
| ENV09 | Bakgrundsstammar | 3 | Instanser på de sex cylinderplatserna | Enkel mesh, böjd stam, gemensam bark | P0 |
| ENV10 | Grenar och kvistar | 3 | Bakgrund och kant | Kurvor/enkla meshformer | P1 |
| ENV11 | Kron- och grenkort med höstlöv | 3 kluster | Övre bildkant och bakgrund | Tunna meshytor med lövatlas | P1 |
| ENV12 | Enskilda löv | 5 silhuetter | 5–12 cm långa | Platta lätt böjda meshformer, delat atlasmaterial | P0 |
| ENV13 | Spelbara lövhögar | 4 arrangemang | 0,8–0,95 rutor breda, cirka 0,15–0,35 enheter höga | Sammansätt ENV12; instanser på 48 rutor | P0 |
| ENV14 | Lövförna/dekorationskluster | 4 | Flata, vid rötter och stenar | Samma atlas; separat från spelbar täckning | P1 |
| ENV15 | Låga höstbuskar | 3 | Kantvegetation, cirka 15–40 cm | Kviststruktur + löv; håll isär från spelhögar | P1 |
| ENV16 | Torra örter, gräs och fröställningar | 3 | Smala ljusa strån längs sidor | Tunna kort/enkla stjälkar, eget atlasområde | P1 |
| ENV17 | Mossa och lav | 2 materiallager | Dämpat på bark och sten | Materialmasker; liten mängd silhuettgeometri | P1 |
| ENV18 | Tickor på huvudträdet | 2 | Hyllformade orange svampar, 5–18 cm | Bra fristående AI-prov; separata monterbara delar | P1 |
| ENV19 | Små rankor/löv mot stammen | 2 kluster | Rotfot och barkskrevor | Återanvänd kvistar/lövatlas; botanisk art osäker i bilden | P1 |
| CHAR01 | Ekorrhäxa | 1 | Cirka nuvarande höjd; enorm svans | Befintliga karaktärsreferenser, egen modell/rigg-pass | P0 |
| CHAR02 | Hatt, kappa, spänne och små dekorationer | 1 set | Anpassas till ekorren | Kan ingå i karaktärsmesh; separat materialindelning | P0 |
| PROP01 | Trästav och mintkristall | 1 set | Separat StaffAnchor | Enkel modell; kristallens ljus i spelmotorn | P0 |
| GAME01 | Wisp | 1 effekt | Svävar ovanför mark | Enkel kärna + shader/partiklar, inte tung AI-mesh | P0 |
| GAME02 | Spelrot/fälla | 2 varianter | Inom en spelruta | Separat från dekorativa trädrötter; form anpassad till regler | P0 |
| GAME03 | Bär/ingrediens | 2 varianter | Små men klickbara/läsbara | Behövs i nuvarande spel; syns inte tydligt i denna bild | P1 |
| CAMEO01 | Skymningsväktaren | 1 | Diskret bakom vänstra sidan av trädet | Liten silhuettfigur med lysande ögon; separat beställning | P2 |
| FX01 | Fallande/flygande löv | återbruk | Mellan träd, bräde och förgrund | Samma ENV12, olika rörelse och skärpedjup | P0 |
| FX02 | Ljus, dis, damm och magiglöd | 1 set | Varmt bakljus; mint endast för magi | Motorljus/shaders, inte separata 3D-modeller | P1 |
| UI01 | Siffror, paneler, ikoner och brygdflaska | 1 set | Skärmyta/sifferlager | 2D/UI; flaskan behöver inte bli en 3D-prop | P0 |

Bildens lönnliknande och flikiga löv behöver en sammanhållen formfamilj; exakt trädart går inte att fastställa från konceptet. De regelbundna orange formerna på brädet är lövhögar, inte 48 buskar. Förgrundens suddiga löv kan återanvända samma geometri. Ljusstrålar och målad skuggning bör inte bakas in hårt i varje asset.

## Texturer och teknisk passning

Förslag till gemensamma materialfamiljer: bark/rötter, sten, jord/lövförna, lövatlas, torr vegetation/tickor, karaktär/rekvisita och emissiv magi. Börja med 1–2K där det räcker och bedöm i närmaste spelkamera. Det är en startbudget, inte ett verifierat prestandalöfte för iPhone.

Färger: gråbrun bark, neutral grå sten, rost/orange/ockra löv, sparsamt dämpad mossa. Basfärg + roughness + normal där det gör synlig skillnad; metalness normalt noll för naturmaterial. Separat emissiv mask för kristall/ögon/wisp. Målat uttryck kräver gemensam färgpassning och ljussättning även om AI-resultaten är texturerade.

Det befintliga spelet kan importera GLB för karaktär, träd, lövtäckning, ingrediens och wisp. Mark och dekorativ miljö behöver också monteras på rätt plats. Blender använder Z upp, spelets konvention Y upp: kontrollera detta i export/import, rotera inte två gånger.

Viktigt: tile.gd låter just nu en importerad covered_model falla som en sammanhängande rot. För separata löv som fladdrar och landar krävs en liten integrationsändring som exponerar lövdelarna. Därför bör högarna levereras med separata löv redan nu. Staven har en egen rörelse i witch.gd, så en genererad stav får inte dessutom bakas fast i karaktären utan anpassning.

Skapa enklare versioner för avstånd, dela material mellan instanser och kontrollera överritning från löv. Bevara markplan, pivot och rutfotavtryck. Inspektera baksidor, hål, UV-sömmar och osammanhängande geometri efter AI-generering. Inga nya modeller har prestandatestats i detta arbete.

## API-jämförelse, kontrollerad 2026-09-23

| Alternativ | Publicerat pris per anrop | Vad det innebär här |
|---|---|---|
| Rodin 2.5 via fal.ai | 0,40 USD; HighPack ytterligare 0,80 USD | Förstaval för pilot: texturerade stenar/tickor och trädprov. GLB, PBR och flera referensvyer stöds. |
| Hunyuan3D v3 via fal.ai | Normal med textur 0,375 USD; PBR +0,15 USD = 0,525 USD. LowPoly 0,45 USD före tillägg. | Jämförelse på samma sten; inte billigare än Rodin när PBR läggs till. Multivy respektive anpassat face count kostar ytterligare 0,15 USD vardera. |
| TRELLIS via fal.ai | 0,02 USD | Billigt utforskande av former. Behandla resultat som grovutkast tills form och textur är granskade. |
| Meshy API | Meshy-6/7/7.1: 30 credits med 2K/4K-textur; retexture 10 credits | Intressant för att texturera befintlig geometri. Krediternas faktiska dollarpris behöver kontrolleras för kontot; inga osäkra abonnemangskalkyler används här. |

Källor: [Rodin 2.5 pris](https://fal.ai/models/fal-ai/hyper3d/rodin/v2.5), [Rodin API](https://fal.ai/models/fal-ai/hyper3d/rodin/v2.5/api), [Hunyuan pris](https://fal.ai/models/fal-ai/hunyuan3d-v3/image-to-3d), [Hunyuan API](https://fal.ai/models/fal-ai/hunyuan3d-v3/image-to-3d/api), [TRELLIS pris](https://fal.ai/models/fal-ai/trellis), [Meshy API-priser](https://docs.meshy.ai/en/api/pricing).

Fal-sidorna märker de tre tjänsterna för kommersiell användning. Det är inte samma sak som att kvalitet, exklusivitet eller alla avtalsdetaljer är granskade. Ingen generering, uppladdning, kontoregistrering eller betalning har utförts.

## Konkret pilot och budget

1. Förbered frilagda referenser för en sten, en ticka och en liten bark/rotform, utan UI, omgivande mark eller hårt bakat ljus. Använd befintlig 3D-form som silhuettstyrning där placeringen är viktig. Flera vyer måste beskriva samma objekt.
2. Kör två Rodin-försök per asset: 6 × 0,40 = 2,40 USD.
3. Kör samma tre assets en gång med Hunyuan Normal + PBR: 3 × 0,525 = 1,575 USD.
4. Kör tre enkla TRELLIS-jämförelser: 3 × 0,02 = 0,06 USD.
5. Sammanlagd annonserad 3D-inferenskostnad: cirka **4,04 USD**. Referensbildsframställning, moms, valutaväxling, eventuellt minsta kontopåfyllnad och manuellt efterarbete ingår inte.

Godkänn efter samma kameravinkel och materialljus: rätt silhuett, skala, läsbarhet, ren baksida, användbar textur och rimlig mesh. Kvaliteten är ännu inte testad mot MageSweeper.

Som produktionsscenario kostar 20 unika AI-assets med tre försök vardera 60 × 0,40 = **24 USD** på Rodins baspris. Det är ett räkneexempel, inte priset för hela färdiga miljön; många delar ovan ska byggas/återanvändas i Blender. Lägg inga pengar på 48 separata höggenereringar eller tolv unika stenblock om några få varianter räcker.

API-flödet kan senare vara: asset-ID och referens → köat jobb → spara jobb-ID och kostnad → hämta GLB/texturer → granskningsmapp → Blenderanpassning → Godot. Spara modellversion och inställningar per asset. Genereringen hör till produktionen, inte till den körande spelappen.
