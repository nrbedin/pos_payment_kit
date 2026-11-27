# Project commands. Run `make` to list them.
#
# Flutter (and its Dart) comes from the version pinned in .fvmrc, through
# FVM. On CI, where Flutter is already installed, use `make ... FVM=`.

FVM ?= fvm
FLUTTER := $(FVM) flutter
DART := $(FVM) dart

APP_DIR := example
DEVICE ?=

# JDK used only by Gradle. Gradle 8.10 does not run on the JDK 25 that ships
# with Android Studio, so the Gradle daemon runs on JDK 17
# (brew install openjdk@17). This does not change the system Java or the
# global Flutter config. `./gradlew` is called directly, so it gets the same
# JDK through JAVA_HOME. On CI, pass ANDROID_JDK=$JAVA_HOME.
ANDROID_JDK ?= /opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home
ANDROID_ENV := GRADLE_OPTS="-Dorg.gradle.java.home=$(ANDROID_JDK)"

.DEFAULT_GOAL := help
.PHONY: help setup deps codegen check-codegen format check-format analyze \
	test test-app check-android-jdk test-android check \
	app-run app-release-apk app-install-apk app-brand clean

help: ## List the commands
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2}'

# --- Environment ------------------------------------------------------------

setup: ## Install the Flutter version from .fvmrc and get dependencies
	$(FVM) install
	$(MAKE) deps

deps: ## Get the plugin and example app dependencies
	$(FLUTTER) pub get
	cd $(APP_DIR) && $(FLUTTER) pub get

# Generated code of the example app, committed: MobX (*.g.dart) and the
# localizations (lib/l10n/gen, from lib/l10n/*.arb).
GENERATED = '$(APP_DIR)/*.g.dart' '$(APP_DIR)/lib/l10n/gen'

codegen: ## Generate the MobX code and the localizations of the example app
	cd $(APP_DIR) && $(DART) run build_runner build --delete-conflicting-outputs
	cd $(APP_DIR) && $(FLUTTER) gen-l10n

# Also catches new generated files that were never committed.
check-codegen: codegen ## Fail if the committed generated code is out of date
	@test -z "$$(git status --porcelain -- $(GENERATED))" || { \
		git status --short -- $(GENERATED); \
		echo "Generated code is out of date: run 'make codegen' and commit."; \
		exit 1; }

# --- Quality ----------------------------------------------------------------

# Project .dart files, without the generated ones.
DART_SOURCES = $(shell find lib test $(APP_DIR)/lib $(APP_DIR)/test \
	$(APP_DIR)/integration_test -name '*.dart' -not -name '*.g.dart' \
	-not -path '*/l10n/gen/*' 2>/dev/null)

format: ## Format all code (except generated code)
	$(DART) format $(DART_SOURCES)

check-format: ## Fail if any file is not formatted
	$(DART) format --output=none --set-exit-if-changed $(DART_SOURCES)

analyze: ## Static analysis of the plugin and the example app
	$(FLUTTER) analyze --fatal-infos
	cd $(APP_DIR) && $(FLUTTER) analyze --fatal-infos

test: ## Dart tests of the plugin
	$(FLUTTER) test

test-app: ## Tests of the example app
	cd $(APP_DIR) && $(FLUTTER) test

check-android-jdk:
	@test -x "$(ANDROID_JDK)/bin/java" || { \
		echo "JDK 17 not found at $(ANDROID_JDK)."; \
		echo "Install it with 'brew install openjdk@17' or pass ANDROID_JDK=<path>."; \
		exit 1; }

test-android: check-android-jdk ## JUnit tests of the Java plugin code (through the example's Gradle)
	cd $(APP_DIR)/android && JAVA_HOME="$(ANDROID_JDK)" ./gradlew --console=plain \
		:pos_payment_kit:testDebugUnitTest

check: check-format analyze test test-app test-android ## Everything CI runs

# --- Example app ------------------------------------------------------------

app-run: check-android-jdk ## Run the example app in debug (pick a device with DEVICE=<id>)
	cd $(APP_DIR) && $(ANDROID_ENV) $(FLUTTER) run $(if $(DEVICE),-d $(DEVICE))

app-release-apk: check-android-jdk ## Build the release APK (signed with the debug key, for testing only)
	cd $(APP_DIR) && $(ANDROID_ENV) $(FLUTTER) build apk --release
	@echo "APK: $(APP_DIR)/build/app/outputs/flutter-apk/app-release.apk"

app-install-apk: app-release-apk ## Build and install the release APK on the connected device
	cd $(APP_DIR) && $(ANDROID_ENV) $(FLUTTER) install --release

app-brand: ## Regenerate the app icon and splash from example/brand/draw.py (macOS)
	$(APP_DIR)/brand/generate.sh

clean: ## Delete build outputs
	$(FLUTTER) clean
	cd $(APP_DIR) && $(FLUTTER) clean
