# blood_cad: headless binary RPC daemon + CLI (`hcad`, server/) and native GPU PoraUI window (`hcad_ui`, ui/).
NAME     = hcad
CONTRACT = blood_cad
DIR      = server
PKG      = cad_server
UI_HOME ?= $(if $(wildcard $(HOME)/.local/blood-ui-0.0.28),$(HOME)/.local/blood-ui-0.0.28,$(HOME)/.local/blood-ui)
OWN_LIBS := $(addprefix lib/,$(shell cat lib.own))

##@ Desktop Window (ui/)
.PHONY: ui app install-ui ui-run run-ui test-libs test-server test-app snap docs-check docs-build
ui: libs ## Build the native GPU desktop window in target/hcad_ui
	@mkdir -p target
	@$(BLOOD_LIB)/scripts/build_window.py hcad_ui.main target/hcad_ui.new && mv -f target/hcad_ui.new target/hcad_ui

# The build farm runs `release` and then `app`, collecting target/hcad and target/hcad_ui.
app: ui

install-ui: ui ## Build and install hcad_ui into ~/hero/bin
	@mkdir -p $(BIN) && cp target/hcad_ui $(BIN)/hcad_ui.new && mv -f $(BIN)/hcad_ui.new $(BIN)/hcad_ui

# `make install` builds and installs both hcad (backend) and hcad_ui (frontend).
install: install-ui

ui-run: ui ## Launch the desktop Blood CAD window
	@exec $(wildcard $(UI_HOME)/bin/ui-run) target/hcad_ui

# `make run` builds and installs both front and back, restarts the backend, and opens the UI window.
run: run-ui
run-ui: install ## Build front & back, restart hcad, and open hcad_ui
	@$(BIN)/$(NAME) --restart || true
	@exec $(wildcard $(UI_HOME)/bin/ui-run) $(BIN)/hcad_ui

##@ Verification & Docs
test-libs: libs ## Run unit tests for all own CAD libraries
	@$(BLOOD) test --guard $(OWN_LIBS)

test-server: gen ## Run OSchema RPC and headless CLI tests for server/
	@$(BLOOD) test --guard server

test-app: ui ## Run hostless PoraUI harness tests for hcad_ui
	@if [ "$$(uname -s)" = Darwin ]; then $(BLOOD) test --guard ui; \
	else cd "target/window-$$(sed -n 's/.*toolchain: *"\([^"]*\)".*/\1/p' workspace.blood)" && $(BLOOD) test --guard ui; fi

snap: ui ## Capture headless PNG screenshots of key CAD scenes (Light & Dark) into target/snaps/
	@mkdir -p target/snaps
	@for s in part apartment layout flange gear sketch wireframe export_modal new_modal; do \
	  $(wildcard $(UI_HOME)/bin/ui-run) target/hcad_ui --scene $$s --theme light --size 1280x820 --snap target/snaps/$${s}_light.png || exit 1; \
	done
	@for s in empty part apartment layout sketch wireframe flange gear export_modal new_modal; do \
	  $(wildcard $(UI_HOME)/bin/ui-run) target/hcad_ui --scene $$s --theme dark --size 1280x820 --snap target/snaps/$${s}_dark.png || exit 1; \
	done
	@python3 -c 'import pathlib, struct; light = ["part","apartment","layout","flange","gear","sketch","wireframe","export_modal","new_modal"]; dark = ["empty","part","apartment","layout","sketch","wireframe","flange","gear","export_modal","new_modal"]; files = [f"target/snaps/{s}_light.png" for s in light] + [f"target/snaps/{s}_dark.png" for s in dark]; bad = [f for f in files if not pathlib.Path(f).read_bytes().startswith(b"\x89PNG\r\n\x1a\n") or len(pathlib.Path(f).read_bytes()) <= 2048 or struct.unpack(">II", pathlib.Path(f).read_bytes()[16:24])[0] < 1280]; assert not bad, f"invalid pngs: {bad}"; print(f"OK: verified {len(files)} PNG snapshots (9 light + 10 dark) in target/snaps/")'

docs-check: ## Validate manual chapter ordering with hdocs
	@hdocs check docs/blood_cad_manual

docs-build: ## Build Blood CAD manual in strict mode with hdocs
	@hdocs build docs/blood_cad_manual --strict
