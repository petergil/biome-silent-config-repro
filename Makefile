# Override to test another binary or version, e.g.:
#   make reproduce-bug BIOME='npx @biomejs/biome@2.5.9'
BIOME ?= biome

.PHONY: reproduce-bug
reproduce-bug:
	@echo '### 1. biome check probe.ts — explicit path.'
	@echo '###    Expected: a diagnostic that biome.json failed to parse.'
	@echo '###    Actual: only built-in-default diagnostics; config never mentioned.'
	-@$(BIOME) check probe.ts
	@echo
	@echo '### 2. biome rage — proof the discovered config was silently dropped:'
	-@$(BIOME) rage | grep -A 2 'Biome Configuration'
	@echo
	@echo '### 3. Contrast: biome check . — the very same config now produces parse errors:'
	-@$(BIOME) check .
