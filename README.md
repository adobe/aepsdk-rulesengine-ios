# AEPRulesEngine

[![SPM](https://img.shields.io/badge/SPM-Supported-orange.svg?logo=apple&logoColor=white)](https://swift.org/package-manager/)
[![Build](https://github.com/adobe/aepsdk-rulesengine-ios/actions/workflows/build.yml/badge.svg)](https://github.com/adobe/aepsdk-rulesengine-ios/actions/workflows/build.yml)
[![Code Coverage](https://img.shields.io/codecov/c/github/adobe/aepsdk-rulesengine-ios/main.svg?logo=codecov)](https://codecov.io/gh/adobe/aepsdk-rulesengine-ios/branch/main)
[![GitHub](https://img.shields.io/github/license/adobe/aepsdk-rulesengine-ios)](https://github.com/adobe/aepsdk-rulesengine-ios/blob/main/LICENSE)


## Overview

A simple, generic, extensible Rules Engine in Swift.

## Requirements
- Xcode 15.3 (or newer)
- Swift 5.10 (or newer)

## Installation

AEPRulesEngine is distributed through Swift Package Manager only. CocoaPods is no longer supported.

### Swift Package Manager

To add the AEPRulesEngine package to your application, from the Xcode menu select:

`File > Swift Packages > Add Package Dependency...`

Enter the URL for the AEPRulesEngine package repository: `https://github.com/adobe/aepsdk-rulesengine-ios.git`.

When prompted, input a specific version or a range of versions.

Alternatively, if your project has a `Package.swift` file, you can add AEPRulesEngine directly to your dependencies:

```
dependencies: [
    .package(url: "https://github.com/adobe/aepsdk-rulesengine-ios.git", .upToNextMajor(from: "5.0.0"))
]
```

## Usage

### Initialize the Rules Engine

To create a `RulesEngine` instance, define an `Evaluator` and pass it to the `RulesEngine`'s initializer:
```
let evaluator = ConditionEvaluator(options: .caseInsensitive)
let rulesEngine = RulesEngine(evaluator: evaluator)
```

### Define Rules

Anything that conforms to the `Rule` protocol can be used as rule:
``` Swift
public class MobileRule: Rule {
    init(condition: Evaluable) { self.condition = condition }
    var condition: Evaluable
}
let condition = ComparisonExpression(lhs: "abc", operationName: "equals", rhs: "abc")
let rule = MobileRule(condition: condition)
rulesEngine.addRules(rules: [rule])
```
A rule without the flexibility to dynamically fetch a value will always evaluate to true or false.  To fetch the value for a rule at runtime, use a Mustache Token:

``` Swift
let mustache = Operand<String>(mustache: "{{company}}")
let condition = ComparisonExpression(lhs: mustache, operationName: "equals", rhs: "adobe")
let rule = MobileRule(condition: condition)
rulesEngine.addRules(rules: [rule])
```

### Evaluate data

Use the `evaluate` method to process `Traversable` data through the `RulesEngine`:

```
let matchedRules = rulesEngine.evaluate(data: ["company":"adobe"])
```


## Development

Unit tests run from the SPM test project `TestApps/AEPRulesEngineSPMTests/AEPRulesEngineSPMTests.xcodeproj`, which uses this package from the local checkout.

```bash
make build              # build the package for iOS and tvOS
make unit-test-ios      # run the unit tests on an iOS simulator
make unit-test-tvos     # run the unit tests on a tvOS simulator
make check-test-setup   # check the package manifest and test project membership
make build-swift6       # build the sources in Swift 6 language mode
make test-SPM-integration
```

## Contributing

Contributions are welcomed! Read the [Contributing Guide](./.github/CONTRIBUTING.md) for more information.

## Licensing

This project is licensed under the Apache V2 License. See [LICENSE](LICENSE) for more information.
