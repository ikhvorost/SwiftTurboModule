// swift-tools-version: 6.3

import PackageDescription
import CompilerPluginSupport

// React Native's C++ headers come from the test app's CocoaPods install: SPM can't depend on React Native,
// so the Cxx target is compiled against them with unsafe flags (local packages only).
// The settings apply to whichever platform the app builds for; the headers are the same in every slice.
let pods = "\(Context.packageDirectory)/Examples/SwiftTurboModuleTest/ios/Pods"
let reactFramework = "\(pods)/React-Core-prebuilt/React.xcframework/ios-arm64_x86_64-simulator"
let reactHeaders = "\(pods)/React-Core-prebuilt/Headers"
let dependencyHeaders = "\(pods)/Headers/Public/ReactNativeDependencies"

let reactDefines = [
  "RCT_NEW_ARCH_ENABLED=1", "FOLLY_NO_CONFIG", "FOLLY_MOBILE=1", "FOLLY_USE_LIBCPP=1",
  "FOLLY_CFG_NO_COROUTINES=1", "FOLLY_HAVE_CLOCK_GETTIME=1",
].map { define -> CXXSetting in
  let parts = define.split(separator: "=", maxSplits: 1).map(String.init)
  return .define(parts[0], to: parts.count > 1 ? parts[1] : nil)
}

let package = Package(
  name: "SwiftTurboModule",
  platforms: [
    .iOS(.v13),
    .macOS(.v10_15),
    .tvOS(.v13),
    .visionOS(.v1),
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
    // Public API: macro declarations + ObjCMethod, re-exports STMRegisterModule
    .target(
      name: "SwiftTurboModule",
      dependencies: ["SwiftTurboModuleMacros", "SwiftTurboModuleCxx"]
    ),
    // ObjC++: ObjCTurboModule subclass, exposes only the C function STMRegisterModule
    .target(
      name: "SwiftTurboModuleCxx",
      cxxSettings: reactDefines + [
        .unsafeFlags(["-F\(reactFramework)", "-I\(reactHeaders)", "-I\(dependencyHeaders)"]),
      ]
    ),
    .testTarget(
      name: "SwiftTurboModuleTests",
      dependencies: [
        "SwiftTurboModuleMacros",
        .product(name: "SwiftSyntaxMacrosTestSupport", package: "swift-syntax"),
      ]
    ),
  ],
  swiftLanguageModes: [.v6],
  cxxLanguageStandard: .cxx20
)
