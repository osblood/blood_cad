# blood_cad: headless binary RPC daemon + CLI (`hcad`, in server/) and desktop GPU window (`hcad_ui`, in ui/).
NAME     = hcad
CONTRACT = blood_cad
DIR      = server
PKG      = cad_server

UI_HOME  ?= $(HOME)/.local/blood-ui
OWN_LIBS := $(addprefix lib/,$(shell cat lib.own))

##@ Desktop Window (ui/ -> hcad_ui)
.PHONY: ui app install-ui ui-run snap test-libs test-app docs-check docs-build
ui: libs ## Build the native GPU desktop CAD window (target/hcad_ui)
	@mkdir -p target
	@$(BLOOD_LIB)/scripts/build_window.py hcad_ui.main target/hcad_ui.new && mv -f target/hcad_ui.new target/hcad_ui

# Build farm runs `release` and then `app`.
app: ui

install-ui: ui ## Build and install hcad_ui into ~/hero/bin
	@mkdir -p $(BIN) && cp target/hcad_ui $(BIN)/hcad_ui.new && mv -f $(BIN)/hcad_ui.new $(BIN)/hcad_ui

# `make install` installs both hcad (headless server + CLI) and hcad_ui (desktop window).
install: install-ui

ui-run: ui ## Build and launch the Blood CAD desktop window
	@exec $(wildcard $(UI_HOME)/bin/ui-run) target/hcad_ui

##@ Verification & Docs
.PHONY: ui app install-ui ui-run snap test-libs test-server test-app docs-check docs-build
test-libs: libs ## Run unit tests for all own CAD libraries
	@$(BLOOD) test --guard $(OWN_LIBS)

test-server: gen ## Run OSchema RPC and headless CLI tests for server/
	@$(BLOOD) test --guard server

test-app: libs ## Run hostless PoraUI harness tests for hcad_ui
	@$(BLOOD) test --guard ui

snap: ui ## Capture headless PNG screenshots of key CAD scenes into target/snaps/
	@mkdir -p target/snaps
	@for s in empty part apartment layout sketch wireframe flange gear export_modal new_modal; do \
	  $(wildcard $(UI_HOME)/bin/ui-run) target/hcad_ui --scene $$s --theme dark --size 1280x820 --snap target/snaps/$${s}_dark.png || exit 1; \
	done
	@$(wildcard $(UI_HOME)/bin/ui-run) target/hcad_ui --scene part --theme light --size 1280x820 --snap target/snaps/part_light.png
	@python3 -c 'import pathlib, struct; files = ["target/snaps/empty_dark.png","target/snaps/part_dark.png","target/snaps/apartment_dark.png","target/snaps/layout_dark.png","target/snaps/sketch_dark.png","target/snaps/wireframe_dark.png","target/snaps/flange_dark.png","target/snaps/gear_dark.png","target/snaps/export_modal_dark.png","target/snaps/new_modal_dark.png","target/snaps/part_light.png"]; bad = [f for f in files if not pathlib.Path(f).read_bytes().startswith(b"\x89PNG\r\n\x1a\n") or len(pathlib.Path(f).read_bytes()) <= 2048 or struct.unpack(">II", pathlib.Path(f).read_bytes()[16:24])[0] < 1280]; assert not bad, f"invalid pngs: {bad}"; print(f"OK: verified {len(files)} PNG snapshots in target/snaps/")'

docs-check: ## Validate manual chapter ordering with hdocs
	@hdocs check docs/blood_cad_manual

docs-build: ## Build Blood CAD manual in strict mode with hdocs
	@hdocs build docs/blood_cad_manual --strict
