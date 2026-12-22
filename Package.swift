// swift-tools-version: 6.3

import PackageDescription
import CompilerPluginSupport

let package = Package(
  name: "SwiftTurboModule",
  platforms: [
    .iOS(.v13),
    .macOS(.v10_15),
    .tvOS(.v13),
    .visionOS(.v1),
    .watchOS(.v6),
  ],
  products: [
    .library(name: "SwiftTurboModule", targets: ["SwiftTurboModule"]),
  ],
  dependencies: [
    .package(url: "https://github.com/swiftlang/swift-syntax.git", from: "604.0.0"),
  ],
  targets: [
    // Compiler plugin: @TurboModule / @TurboMethod
    .macro(
      name: "SwiftTurboModuleMacros",
      dependencies: [
        .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
        .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
      ]
    ),
    // Public API: macro declarations + re-export of the registry
    .target(
      name: "SwiftTurboModule",
      dependencies: ["SwiftTurboModuleMacros", "SwiftTurboModuleCore"]
    ),
    // Plain Objective-C registry, no React dependency
    .target(
      name: "SwiftTurboModuleCore"
    ),
    .testTarget(
      name: "SwiftTurboModuleTests",
      dependencies: [
        "SwiftTurboModuleMacros",
        .product(name: "SwiftSyntaxMacrosTestSupport", package: "swift-syntax"),
      ]
    ),
  ],
  swiftLanguageModes: [.v6]
)
