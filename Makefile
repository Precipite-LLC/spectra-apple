SHELL := /bin/bash

XCODE_PROJECT := Spectra.xcodeproj
XCODE_SCHEME ?= Spectra
IOS_SIM_DEST ?= generic/platform=iOS Simulator
IOS_TEST_DEST ?= platform=iOS Simulator,name=iPhone 17 Pro
# Optional isolation when another task is building the same Xcode project.
IOS_TEST_DERIVED_DATA ?=

# SPECTRA is the core checkout, absolute or relative to this repository's
# root: pass it to make or set it in the environment. The app's build takes
# core from it. It is exported as an absolute path, because not everything
# that reads it runs from the root.
override SPECTRA := $(if $(SPECTRA),$(abspath $(SPECTRA)))
export SPECTRA

.PHONY: verify check-ui test-ios ios iosr ios-artifacts ios-artifacts-release bindgen-ios clean clean-generated

# ── Verification ────────────────────────────────────────────────────
# `verify` is the gate AGENTS.md describes: it must pass before a change
# is done. `test-ios` needs Xcode and a simulator, so it stays local.
verify: test-ios

check-ui:
	scripts/check-design-tokens.sh

test-ios:
	xcodebuild test -project "$(XCODE_PROJECT)" -scheme "$(XCODE_SCHEME)" \
		-destination "$(IOS_TEST_DEST)" \
		$(if $(IOS_TEST_DERIVED_DATA),-derivedDataPath "$(IOS_TEST_DERIVED_DATA)")

# ── Builds ──────────────────────────────────────────────────────────
ios:
	xcodebuild -project "$(XCODE_PROJECT)" -scheme "$(XCODE_SCHEME)" -configuration Debug -destination "$(IOS_SIM_DEST)" build

iosr:
	xcodebuild -project "$(XCODE_PROJECT)" -scheme "$(XCODE_SCHEME)" -configuration Release -destination "$(IOS_SIM_DEST)" build

ios-artifacts:
	scripts/build-ios.sh
	scripts/bindgen-ios.sh

ios-artifacts-release:
	scripts/build-ios.sh --release
	scripts/bindgen-ios.sh

bindgen-ios:
	scripts/bindgen-ios.sh

clean: clean-generated
	rm -rf build/

clean-generated:
	rm -rf app/generated/
