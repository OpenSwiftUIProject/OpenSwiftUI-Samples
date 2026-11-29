.DEFAULT_GOAL := macOS_run

SAMPLE ?= HelloWorld
CONFIGURATION ?= Debug
SWIFTPM_DIR := OpenSwiftUISamples.xcworkspace/xcshareddata/swiftpm
SAMPLES := $(sort $(patsubst Samples/%/Project.swift,%,$(wildcard Samples/*/Project.swift)))
SIGNING_OPTIONS = $(if $(strip $(DEVELOPMENT_TEAM)),-allowProvisioningUpdates CODE_SIGN_STYLE=Automatic DEVELOPMENT_TEAM="$(DEVELOPMENT_TEAM)")

ifneq ($(words $(SAMPLE)),1)
$(error Select one SAMPLE from: $(SAMPLES).)
endif
ifeq ($(filter $(SAMPLES),$(SAMPLE)),)
$(error Unknown SAMPLE '$(SAMPLE)'. Select from: $(SAMPLES).)
endif

.PHONY: apple_setup iOS macOS visionOS iOS_run macOS_run visionOS_run android_setup android linux_setup linux

apple_setup:
	mise trust
	mise install
	mise exec -- tuist clean
	# Restore the release pins when switching back from another renderer.
	mkdir -p "$(SWIFTPM_DIR)"
	cp .package.resolved "$(SWIFTPM_DIR)/Package.resolved.tmp"
	mv -f "$(SWIFTPM_DIR)/Package.resolved.tmp" "$(SWIFTPM_DIR)/Package.resolved"
	mise exec -- tuist generate --no-open

iOS: DESTINATION ?= generic/platform=iOS Simulator
macOS: DESTINATION ?= platform=macOS
visionOS: DESTINATION ?= generic/platform=visionOS Simulator

iOS macOS visionOS:
	mise exec -- xcodebuild \
		-workspace OpenSwiftUISamples.xcworkspace \
		-scheme "$(SAMPLE)App" \
		-configuration "$(CONFIGURATION)" \
		-destination "$(DESTINATION)" \
		$(SIGNING_OPTIONS) \
		build

iOS_run macOS_run visionOS_run:
	mise exec -- xcrun python3 Scripts/run-apple.py \
		"$(@:_run=)" --sample "$(SAMPLE)" --configuration "$(CONFIGURATION)" \
		--destination "$(DESTINATION)" --development-team "$(DEVELOPMENT_TEAM)"

android_setup android:
	@echo "Android is not supported yet."

linux_setup linux:
	@echo "Linux is not supported yet."
