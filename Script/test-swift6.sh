#!/bin/bash

# Swift 6 checks for AEPRulesEngine.
#   build:    compiles the AEPRulesEngine sources in Swift 6 language mode. Package.swift stays on tools 5.10
#             (minimum toolchain), so the sources are copied into a temporary Swift 6 package.
#   consumer: builds a Swift 6 target that uses AEPRulesEngine from this checkout.

set -e

MODE="$1"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WORK="$ROOT/build/swift6-$MODE"
DERIVED_DATA_PATH="$ROOT/build/swift6-$MODE-dd"

rm -rf "$WORK"
mkdir -p "$WORK"
cd "$WORK"

if [ "$MODE" = "build" ]; then
    mkdir -p Sources
    cp -R "$ROOT/Sources/AEPRulesEngine" Sources/AEPRulesEngine
    cat > Package.swift <<'MANIFEST'
// swift-tools-version:6.0
import PackageDescription
let package = Package(
    name: "AEPRulesEngine",
    platforms: [.iOS(.v15), .tvOS(.v15)],
    products: [.library(name: "AEPRulesEngine", targets: ["AEPRulesEngine"])],
    targets: [
        .target(name: "AEPRulesEngine", swiftSettings: [.swiftLanguageMode(.v6)])
    ]
)
MANIFEST
    SCHEME=AEPRulesEngine
elif [ "$MODE" = "consumer" ]; then
    mkdir -p Sources/Consumer
    cat > Package.swift <<MANIFEST
// swift-tools-version:6.0
import PackageDescription
let package = Package(
    name: "Consumer",
    platforms: [.iOS(.v15), .tvOS(.v15)],
    products: [.library(name: "Consumer", targets: ["Consumer"])],
    dependencies: [
        .package(name: "aepsdk-rulesengine-ios", path: "$ROOT")
    ],
    targets: [
        .target(
            name: "Consumer",
            dependencies: [.product(name: "AEPRulesEngine", package: "aepsdk-rulesengine-ios")],
            swiftSettings: [.swiftLanguageMode(.v6)])
    ]
)
MANIFEST
    cat > Sources/Consumer/Consumer.swift <<'SOURCE'
import AEPRulesEngine

struct ConsumerData: Traversable {
    let values: [String: String]
    func get(key: String) -> Any? { values[key] }
}

struct ConsumerRule: Rule {
    let condition: Evaluable
}

final class ConsumerLogger: Logging {
    func log(level: LogLevel, label: String, message: String) {
        print("[\(level.toString())] \(label): \(message)")
    }
}

@MainActor
public enum Consumer {
    public static func matchingRuleCount(for value: String) -> Int {
        Log.logging = ConsumerLogger()
        let rulesEngine = RulesEngine<ConsumerRule>(evaluator: ConditionEvaluator(options: .defaultOptions))
        let condition = ComparisonExpression(lhs: Operand<String>(mustache: "{{key}}"), operationName: "equals", rhs: "abc")
        rulesEngine.addRules(rules: [ConsumerRule(condition: condition)])
        rulesEngine.trace { _, _, _, _ in }
        let template = Template(templateString: "value: {{key}}")
        _ = template.render(data: ConsumerData(values: ["key": value]), transformers: Transformer())
        return rulesEngine.evaluate(data: ConsumerData(values: ["key": value])).count
    }
}
SOURCE
    SCHEME=Consumer
else
    echo "usage: $0 build|consumer"; exit 1
fi

for platform in "iOS Simulator" "tvOS Simulator"; do
    echo "############# Swift 6 $MODE: $platform ###############"
    xcodebuild build -scheme $SCHEME -configuration Debug -destination "generic/platform=$platform" -derivedDataPath "$DERIVED_DATA_PATH"
done
