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
	$(CHERRI) $< --skip-sign --derive-uuids --output=$@

## lint: workflows do GitHub Actions e busca de segredos
lint:
	$(ACTIONLINT)
	$(GITLEAKS) dir --redact --no-banner .

## check: tudo o que o CI roda
check: lint build

clean:
	rm -rf build
