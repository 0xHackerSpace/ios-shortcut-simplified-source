CHERRI     ?= cherri
ACTIONLINT ?= actionlint
GITLEAKS   ?= gitleaks

SOURCES := $(wildcard shortcuts/*.cherri)
OUTPUTS := $(patsubst shortcuts/%.cherri,build/%.shortcut,$(SOURCES))

.PHONY: build lint check clean

## build: compila os atalhos SEM assinar (assinatura é passo manual, ver docs/seguranca-entrega.md)
build: $(OUTPUTS)

build/%.shortcut: shortcuts/%.cherri
	@mkdir -p build
	$(CHERRI) $< --skip-sign --derive-uuids
	@# Com --skip-sign o cherri v3.0.0 ignora --output e grava <pasta do fonte>/<#define name>_unsigned.shortcut.
	n="$$(sed -n 's/^#define name[[:space:]]*//p' $< | head -1)"; mv "$(<D)/$${n:-$*}_unsigned.shortcut" $@

## lint: workflows do GitHub Actions e busca de segredos
lint:
	$(ACTIONLINT)
	$(GITLEAKS) dir --redact --no-banner .

## check: tudo o que o CI roda
check: lint build

clean:
	rm -rf build
