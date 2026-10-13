SCRIPT := sync.sh

.PHONY: help setup lint pull push

help:
	@echo "make setup               Install the pre-commit git hook"
	@echo "make lint                Run shellcheck on $(SCRIPT)"
	@echo "make pull PLATFORM=...   ./sync.sh pull {win|deck|mac}"
	@echo "make push PLATFORM=...   ./sync.sh push {win|deck|mac}"
	@echo "                         add DRY=1 to list differences without copying"

setup:
	pre-commit install

lint:
	shellcheck -x --severity=warning $(SCRIPT)

pull push:
	@test -n "$(PLATFORM)" || { echo "PLATFORM is required: win, deck or mac" >&2; exit 2; }
	./$(SCRIPT) $@ $(PLATFORM) $(if $(DRY),--dry)
