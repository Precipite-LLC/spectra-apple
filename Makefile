SHELL := /bin/bash

XCODE_PROJECT := Spectra.xcodeproj
XCODE_SCHEME ?= Spectra
IOS_SIM_DEST ?= generic/platform=iOS Simulator
# The first available iPhone simulator, unless a UDID is given.
IOS_TEST_SIM ?= $(shell xcrun simctl list --json devices available | python3 -c "import json, sys; print(next(d['udid'] for r in json.load(sys.stdin)['devices'].values() for d in r if d['name'].startswith('iPhone')))")
# Optional isolation when another task is building the same Xcode project.
IOS_TEST_DERIVED_DATA ?=

# SPECTRA is the core checkout, absolute or relative to this repository's
# root: pass it to make or set it in the environment. The app's build takes
# core from it, and the source scans read it. It is exported as an absolute
# path, because not everything that reads it runs from the root.
override SPECTRA := $(if $(SPECTRA),$(abspath $(SPECTRA)))
export SPECTRA

.PHONY: verify lint check-ui test-ios ios iosr clean

# ── Verification ────────────────────────────────────────────────────
# `verify` runs the full gate for major changes described in AGENTS.md.
# `test-ios` needs Xcode and a simulator.
verify: lint check-ui test-ios

# Source scans: nothing exported or shipped may go unused, and the app may not
# spell chain names or amount precision itself. They read source, core's in
# SPECTRA, and compile nothing.
SOURCE_SCANS := scripts/unreachable-exports.py scripts/unused-strings.py \
	scripts/swift-shell-literals.py

lint:
	python3 -B scripts/test-source-scan.py
	@set -e; for scan in $(SOURCE_SCANS); do echo "$$scan"; python3 -B $$scan; done

check-ui:
	python3 -B scripts/check-design-tokens.py

# No sysdiagnose: a failing test's own output says what failed, and the
# collection can wait out a ten-minute timeout on a simulator another tool is
# attached to, even after every test passed.
#
# Booted first, because xcodebuild shuts down a simulator it booted itself and
# booting one again costs about 40 seconds a run. It stays up between runs;
# `xcrun simctl shutdown all` gives its memory back.
test-ios:
	xcrun simctl bootstatus "$(IOS_TEST_SIM)" -b > /dev/null
	xcodebuild test -project "$(XCODE_PROJECT)" -scheme "$(XCODE_SCHEME)" \
		-destination "platform=iOS Simulator,id=$(IOS_TEST_SIM)" -collect-test-diagnostics never \
		$(if $(IOS_TEST_DERIVED_DATA),-derivedDataPath "$(IOS_TEST_DERIVED_DATA)")

# ── Builds ──────────────────────────────────────────────────────────
ios:
	xcodebuild -project "$(XCODE_PROJECT)" -scheme "$(XCODE_SCHEME)" -configuration Debug -destination "$(IOS_SIM_DEST)" build

iosr:
	xcodebuild -project "$(XCODE_PROJECT)" -scheme "$(XCODE_SCHEME)" -configuration Release -destination "$(IOS_SIM_DEST)" build

clean:
	rm -rf app/generated/
