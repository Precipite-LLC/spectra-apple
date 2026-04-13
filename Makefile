# SPECTRA is the core checkout, absolute or relative to this repository's
# root: pass it to make or set it in the environment. The build scripts build
# core from it. It is exported as an absolute path, because not everything
# that reads it runs from the root.
override SPECTRA := $(if $(SPECTRA),$(abspath $(SPECTRA)))
export SPECTRA

.PHONY: ios clean bindgen-ios

# Build iOS static libraries and regenerate Swift bindings
ios:
	scripts/build-ios.sh
	scripts/bindgen-ios.sh

# Regenerate Swift bindings from a previously built host dylib
bindgen-ios:
	scripts/bindgen-ios.sh

# Remove all build artifacts
clean:
	rm -rf build/
