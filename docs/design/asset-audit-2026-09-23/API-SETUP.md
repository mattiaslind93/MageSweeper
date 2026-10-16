# Lokal fal-anslutning

Nyckeln läses direkt från `api.txt` i projektroten, utan kopia i kod eller loggar. Filen ska innehålla endast nyckeln på en rad. Den är undantagen från Git och iOS-exporten och har filbehörighet 600.

Kostnadsfri anslutningskontroll:

```sh
python3 tools/fal_api.py
```

Kontrollen läser Rodins katalogpost hos `api.fal.ai`. En avsiktligt ogiltig testnyckel måste ge 401, medan projektnyckeln måste ge 200. Offentlig åtkomst utan nyckel räcker inte som autentiseringsbevis. Detta testar nyckeln, inte en färdig 3D-generering.

För en uttryckligen beställd generering kan verktyget skicka en förberedd Rodin-JSON med `--submit <payloadfil>`. Det är ett betalt anrop och kan skicka referensbilder om payloaden innehåller dem. Modell: `fal-ai/hyper3d/rodin/v2.5`. Jobb-ID och status-/resultatlänkar sparas under `build/fal/`. Inget automatiskt återförsök görs; vid oklart nätverksresultat ska fal:s jobbhistorik kontrolleras innan ny beställning.

Källor: https://fal.ai/models/fal-ai/hyper3d/rodin/v2.5/api och https://fal.ai/docs/documentation/model-apis/inference/queue

Verifierat 2026-09-23: giltig nyckel HTTP 200, ogiltig kontroll HTTP 401. Ingen bild laddades upp och inget genereringsjobb startades. Betald submission är implementerad men ännu inte körd/verifierad.
