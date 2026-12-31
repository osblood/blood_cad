# blood_cad: Native parametric 2D/3D CAD application in Blood (port of CADCraft)
.DEFAULT_GOAL := help
BLOOD    ?= $(HOME)/.local/blood/blood
export PATH := $(dir $(BLOOD)):$(PATH)
ifeq ($(shell command -v clang >/dev/null 2>&1 || echo no),no)
  ifneq ($(wildcard $(HOME)/.local/blood-ui/bin/ui-clang),)
    export BLOOD_CC ?= $(HOME)/.local/blood-ui/bin/ui-clang
  endif
endif

include lib.mk

NAME     := hcad
PROGRAM  := $(CURDIR)/target/$(NAME)
BIN      := $(or $(PATH_BIN),$(HOME)/hero/bin)
UI_HOME  ?= $(HOME)/.local/blood-ui
M        ?=
OWN_LIBS := $(addprefix lib/,$(shell cat lib.own))
OWN      := app $(OWN_LIBS)

.PHONY: help build install check lint test test-libs test-app snap docs-check docs-build run push

help: ## Show available targets
	@echo "$(NAME): $$(sed -n 's/^description *= *"\(.*\)"/\1/p' hero_repo.toml | head -1)"
	@awk 'BEGIN {FS = ":.*## "} \
	  /^##@ / {printf "\n%s\n", substr($$0, 5)} \
	  /^[a-z][a-z0-9-]*:.*## / {printf "  make %-17s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

##@ Build
build: libs ## Build the native Blood CAD desktop & CLI binary (target/hcad)
	@[ -e package.lock ] || $(BLOOD) pkg lock
	@mkdir -p target
	@$(BLOOD_LIB)/scripts/build_window.py hcad.main $(PROGRAM).new && mv -f $(PROGRAM).new $(PROGRAM)

install: build ## Build and install hcad into ~/hero/bin
	@mkdir -p $(BIN)
	@cp $(PROGRAM) $(BIN)/$(NAME).new && mv -f $(BIN)/$(NAME).new $(BIN)/$(NAME)

##@ Check and test
lint: libs ## Lint the app and all own libraries
	@for p in $(OWN); do $(BLOOD) lint $$p || exit 1; done

check: libs ## Type-check, lint, and test all packages
	@$(BLOOD) --all-errors check
	@$(MAKE) --no-print-directory lint
	@$(MAKE) --no-print-directory test

test-libs: libs ## Run unit tests for all own CAD libraries
	@$(BLOOD) test --guard $(OWN_LIBS)

test-app: libs ## Run hostless UI harness and CLI tests for hcad
	@$(BLOOD) test --guard app

test: libs ## Run all unit and hostless UI harness tests
	@$(BLOOD) test --guard $(OWN)

##@ Visual & Docs
snap: build ## Capture headless PNG screenshots of key CAD scenes
	@mkdir -p target/snaps
	@for s in empty part sketch wireframe flange; do \
	  $(wildcard $(UI_HOME)/bin/ui-run) $(PROGRAM) --scene $$s --theme dark --size 1280x820 --snap target/snaps/$${s}_dark.png || exit 1; \
	done
	@$(wildcard $(UI_HOME)/bin/ui-run) $(PROGRAM) --scene part --theme light --size 1280x820 --snap target/snaps/part_light.png
	@python3 -c 'import pathlib, struct; files = ["target/snaps/empty_dark.png","target/snaps/part_dark.png","target/snaps/sketch_dark.png","target/snaps/wireframe_dark.png","target/snaps/flange_dark.png","target/snaps/part_light.png"]; bad = [f for f in files if not pathlib.Path(f).read_bytes().startswith(b"\x89PNG\r\n\x1a\n") or len(pathlib.Path(f).read_bytes()) <= 2048 or struct.unpack(">II", pathlib.Path(f).read_bytes()[16:24])[0] < 1280]; assert not bad, f"invalid pngs: {bad}"; print(f"OK: verified {len(files)} PNG snapshots in target/snaps/")'

docs-check: ## Validate manual chapter ordering with hdocs
	@hdocs check docs/blood_cad_manual

docs-build: ## Build Blood CAD manual in strict mode with hdocs
	@hdocs build docs/blood_cad_manual --strict

##@ Run
run: build ## Build and launch Blood CAD desktop window
	@exec $(wildcard $(UI_HOME)/bin/ui-run) $(PROGRAM)

##@ Repo
push: check libs-pushed ## Commit and push via lab
	@lab repo push . -m "$(or $(M),Update blood_cad)"
