# Reproduction: unparseable biome.json silently ignored for explicit paths

Reproduction for [biomejs/biome#11504](https://github.com/biomejs/biome/issues/11504).

biome.json in this repo is intentionally invalid: it contains a //
comment, which is only legal in biome.jsonc. The severity of that mistake
depends entirely on how biome is invoked:

| Command | Result |
|---|---|
| biome check probe.ts | **No config diagnostic at all — built-in defaults applied** |
| biome check sub/ | **Same: silent defaults** |
| biome ci probe.ts / biome ci sub/ | **Same: silent defaults** |
| biome check . | biome.json parse errors reported (config file is in the scanned set) |
| biome check --config-path=biome.json probe.ts | Config parse errors reported loudly |

## Steps

One command (needs biome on PATH; override with `make reproduce-bug
BIOME='npx @biomejs/biome@2.5.9'`):
``` sh
make reproduce-bug
```
It runs the silent case, shows biome rage reporting the config as never
loaded, then the biome check . contrast. Manually:
```sh
biome check probe.ts
```
Expected: some signal that the discovered biome.json failed to parse
(the 1.x contract was "The configuration file has errors. Biome will report
only parsing errors until the configuration is fixed").

Actual: only diagnostics produced by biome's built-in defaults — a format
diff adding semicolons no configuration asked for, and a default-assist
organizeImports diagnostic. Nothing mentions the configuration.
biome rage in this directory shows Configuration: Status: Not set.

Contrast:
``` sh
biome check .          # parse diagnostics for biome.json appear
```
## Versions

Reproduced on Biome CLI 2.5.9, 2.4.15, and 2.2.4 (Linux x86_64).
