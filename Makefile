# AEPRulesEngine is distributed via Swift Package Manager only.
# Its release XCFramework is built by aepsdk-core-ios from this package.

SCHEME = AEPRulesEngine
# SPM test project: local AEPRulesEngine (../..), no other dependencies.
TEST_PROJECT = TestApps/AEPRulesEngineSPMTests/AEPRulesEngineSPMTests.xcodeproj
TEST_SCHEME = AEPRulesEngineSPMTests
IOS_DESTINATION ?= platform=iOS Simulator,name=iPhone 18 Pro,OS=27.0
TVOS_DESTINATION ?= platform=tvOS Simulator,name=Apple TV 4K (3rd generation),OS=27.0
# Keep DerivedData outside of TCC-protected folders (e.g. ~/Documents) so the simulator can load the test bundle.
DERIVED_DATA_PATH ?= $(HOME)/Library/Developer/Xcode/DerivedData/AEPRulesEngine
RESULTS_DIR = build/results

clean:
	rm -rf build .build

build-ios:
	xcodebuild build -scheme $(SCHEME) -configuration Debug -destination 'generic/platform=iOS Simulator' -derivedDataPath $(DERIVED_DATA_PATH)

build-tvos:
	xcodebuild build -scheme $(SCHEME) -configuration Debug -destination 'generic/platform=tvOS Simulator' -derivedDataPath $(DERIVED_DATA_PATH)

build: build-ios build-tvos

# Runs the tests from the SPM test project.
unit-test-ios:
	rm -rf $(RESULTS_DIR)/ios.xcresult
	xcodebuild test -project $(TEST_PROJECT) -scheme $(TEST_SCHEME) -destination '$(IOS_DESTINATION)' -derivedDataPath $(DERIVED_DATA_PATH) -resultBundlePath $(RESULTS_DIR)/ios.xcresult -enableCodeCoverage YES

unit-test-tvos:
	rm -rf $(RESULTS_DIR)/tvos.xcresult
	xcodebuild test -project $(TEST_PROJECT) -scheme $(TEST_SCHEME) -destination '$(TVOS_DESTINATION)' -derivedDataPath $(DERIVED_DATA_PATH) -resultBundlePath $(RESULTS_DIR)/tvos.xcresult -enableCodeCoverage YES

test: unit-test-ios unit-test-tvos

# Package.swift declares no test targets, every test file is in the SPM test project, Sources import no test modules.
check-test-setup:
	./Script/check-test-setup.sh

# Compiles the AEPRulesEngine sources in Swift 6 language mode (temporary Swift 6 package, see Script/test-swift6.sh).
build-swift6:
	(sh ./Script/test-swift6.sh build)

# Builds a Swift 6 target that uses AEPRulesEngine from this checkout.
test-swift6-consumer:
	(sh ./Script/test-swift6.sh consumer)

# Verifies the package still builds with the minimum supported toolchain (run on Xcode 15.4 in CI).
build-min-toolchain: build

lint-autocorrect:
	swiftlint autocorrect

lint:
	swiftlint lint

check-format:
	swiftformat --lint Sources

format:
	swiftformat .

# make check-version VERSION=1.0.0
check-version:
	(sh ./Script/version.sh $(VERSION))

test-SPM-integration:
	(sh ./Script/test-SPM.sh)

version-source-code:
	(cat ./Sources/AEPRulesEngine/RulesEngine.swift | egrep '\s*version\s*=\s*\"(.*)\"' | ruby -e "puts gets.scan(/\"(.*)\"/)[0] " | tr -d '"')
