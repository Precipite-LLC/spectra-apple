SHELL := /bin/bash

.DEFAULT_GOAL := help

XCODE_PROJECT := Spectra.xcodeproj
XCODE_SCHEME ?= Spectra
IOS_SIM_DEST ?= generic/platform=iOS Simulator

# SPECTRA is the core checkout, absolute or relative to this repository's
# root: pass it to make or set it in the environment. The app's build takes
# core from it. It is exported as an absolute path, because not everything
# that reads it runs from the root.
override SPECTRA := $(if $(SPECTRA),$(abspath $(SPECTRA)))
export SPECTRA

.PHONY: help check-ui ios iosr ios-artifacts ios-artifacts-release bindgen-ios clean clean-generated

help:
	@printf "Spectra build targets\n"
	@printf "\n"
	@printf "  make check-ui              Check Swift views against the design tokens\n"
	@printf "  make ios                   Build the iOS app through Xcode (Debug simulator)\n"
	@printf "  make iosr                  Build the iOS app through Xcode (Release simulator)\n"
	@printf "  make ios-artifacts         Build standalone iOS Rust libs + Swift bindings\n"
	@printf "  make ios-artifacts-release Build standalone release iOS Rust libs + Swift bindings\n"
	@printf "  make bindgen-ios           Regenerate Swift bindings only\n"
	@printf "  make clean                 Remove build and generated artifacts\n"

check-ui:
	scripts/check-design-tokens.sh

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
