# dossier — build recipes
#
# Typst 0.14 does not support variable fonts, so `make fonts` fetches *static*
# instances. Every vendored font is OFL-licensed.

ROOT    := $(CURDIR)
OUT     := $(ROOT)/build
TYPST   ?= typst
FONTDIR := $(ROOT)/fonts
GF      := https://github.com/googlefonts/opensans/raw/main/fonts/ttf
GFD     := https://github.com/google/fonts/raw/main
WEIGHTS := Regular Italic SemiBold SemiBoldItalic Bold BoldItalic ExtraBold Light

COMPILE = $(TYPST) compile --root $(ROOT) --font-path $(FONTDIR)

.PHONY: all fonts build columns watch fallback test docs bundle webapp link clean

all: build

## Fetch the vendored OFL fonts into fonts/ (run once).
fonts:
	@mkdir -p $(FONTDIR)
	@for w in $(WEIGHTS); do \
		echo "  OpenSans-$$w"; \
		curl -sfL -o "$(FONTDIR)/OpenSans-$$w.ttf" "$(GF)/OpenSans-$$w.ttf" || echo "    FAILED"; \
	done
	@echo "  BebasNeue-Regular"
	@curl -sfL -o "$(FONTDIR)/BebasNeue-Regular.ttf" "$(GFD)/ofl/bebasneue/BebasNeue-Regular.ttf"
	@curl -sfL -o "$(FONTDIR)/OFL-BebasNeue.txt" "$(GFD)/ofl/bebasneue/OFL.txt"
	@curl -sfL -o "$(FONTDIR)/OFL-OpenSans.txt" "$(GFD)/ofl/opensans/OFL.txt"
	@rm -f "$(FONTDIR)/OpenSans.ttf"   # variable build, unusable in typst 0.14
	@echo "fonts ready:"; ls $(FONTDIR)

## Compile the demo report.
build:
	@mkdir -p $(OUT)
	$(COMPILE) template/main.typ $(OUT)/demo.pdf
	@echo "-> $(OUT)/demo.pdf"

## Compile the same demo with a two-column body.
columns:
	@mkdir -p $(OUT)
	$(COMPILE) --input columns=2 template/main.typ $(OUT)/demo-columns.pdf
	@echo "-> $(OUT)/demo-columns.pdf"

## Recompile the demo on every change.
watch:
	@mkdir -p $(OUT)
	$(TYPST) watch --root $(ROOT) --font-path $(FONTDIR) template/main.typ $(OUT)/demo.pdf

## Compile without --font-path, proving the system-font fallback still works.
fallback:
	@mkdir -p $(OUT)
	$(TYPST) compile --root $(ROOT) template/main.typ $(OUT)/demo-fallback.pdf
	@echo "-> $(OUT)/demo-fallback.pdf"

## Compile every file under tests/.
test:
	@mkdir -p $(OUT)/tests
	@fail=0; for f in $(ROOT)/tests/*.typ; do \
		n=$$(basename "$$f" .typ); printf '  %-14s' "$$n"; \
		if $(COMPILE) "$$f" "$(OUT)/tests/$$n.pdf" >/dev/null 2>&1; then echo ok; \
		else echo FAILED; fail=1; fi; \
	done; exit $$fail

## Generate the reference manual from the docstrings in src/.
docs:
	@mkdir -p $(OUT)
	$(COMPILE) docs/manual.typ $(OUT)/manual.pdf
	@echo "-> $(OUT)/manual.pdf"

## Flatten src/*.typ into one importable file (build/dossier.typ).
## typst.app has no @local namespace, so a project there imports one file.
bundle:
	@mkdir -p $(OUT)
	@python3 tools/bundle.py src $(OUT)/dossier.typ

## Assemble a folder whose contents can be uploaded straight to typst.app.
webapp: bundle
	@rm -rf $(OUT)/webapp && mkdir -p $(OUT)/webapp
	@cp $(OUT)/dossier.typ template/refs.bib $(OUT)/webapp/
	@cp -r template/assets fonts $(OUT)/webapp/
	@sed 's|"../src/lib.typ"|"dossier.typ"|' template/main.typ > $(OUT)/webapp/main.typ
	@cd $(OUT)/webapp && $(TYPST) compile --font-path fonts main.typ /dev/null -f pdf 		&& echo "-> $(OUT)/webapp  (upload its contents to a typst.app project)"

## Symlink this package into the Typst local namespace, so that
## `#import "@local/dossier:0.1.0"` resolves from anywhere on this machine.
link:
	@dest="$$HOME/Library/Application Support/typst/packages/local/dossier"; \
	mkdir -p "$$dest"; rm -f "$$dest/0.1.0"; ln -s "$(ROOT)" "$$dest/0.1.0"; \
	echo "linked -> $$dest/0.1.0"

clean:
	rm -rf $(OUT)
