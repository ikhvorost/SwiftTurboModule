// swift-tools-version: 6.3

import Foundation
import PackageDescription
import CompilerPluginSupport

// React Native's C++ headers come from the app's CocoaPods install: SPM can't depend on React Native,
// so the Cxx target is compiled against them with unsafe flags (local packages only).
// The app's `Pods` directory is searched below the package (this repo's example app) and then in the
// package's parents and their subdirectories (e.g. a package in the app's `node_modules`).
// The headers are the same in every xcframework slice, so the settings apply to any platform.

/// `Pods` directory with React Native's headers in `directory` or up to `depth` levels below it.
func findPods(in directory: URL, depth: Int) -> URL? {
  let fileManager = FileManager.default
  let pods = directory.appendingPathComponent("Pods")
  if fileManager.fileExists(atPath: pods.appendingPathComponent("React-Core-prebuilt/Headers").path) { return pods }
  guard depth > 0 else { return nil }
  let children = (try? fileManager.contentsOfDirectory(
    at: directory, includingPropertiesForKeys: [.isDirectoryKey], options: .skipsHiddenFiles
  )) ?? []
  return children
    .filter { (try? $0.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true }
    .filter { !["Pods", "node_modules", "build"].contains($0.lastPathComponent) }
    .sorted { $0.path < $1.path }
    .lazy.compactMap { findPods(in: $0, depth: depth - 1) }.first
}

let packageURL = URL(fileURLWithPath: Context.packageDirectory)
let parents = sequence(first: packageURL.deletingLastPathComponent()) {
  let parent = $0.deletingLastPathComponent()
  return parent.path == "/" ? nil : parent
}
let pods = (findPods(in: packageURL, depth: 3)
  ?? parents.lazy.compactMap { findPods(in: $0, depth: 1) }.first
  ?? packageURL.appendingPathComponent("Pods")).path // not found: the Cxx target builds empty

let reactXCFramework = "\(pods)/React-Core-prebuilt/React.xcframework"
let reactSlice = (try? FileManager.default.contentsOfDirectory(atPath: reactXCFramework))?
  .sorted()
  .first { FileManager.default.fileExists(atPath: "\(reactXCFramework)/\($0)/React.framework") } ?? ""

let reactSettings: [CXXSetting] = [
  .define("RCT_NEW_ARCH_ENABLED", to: "1"),
  .define("FOLLY_NO_CONFIG"),
  .define("FOLLY_MOBILE", to: "1"),
  .define("FOLLY_USE_LIBCPP", to: "1"),
  .define("FOLLY_CFG_NO_COROUTINES", to: "1"),
  .define("FOLLY_HAVE_CLOCK_GETTIME", to: "1"),
  .unsafeFlags([
    "-F\(reactXCFramework)/\(reactSlice)",
    "-I\(pods)/React-Core-prebuilt/Headers",
    "-I\(pods)/Headers/Public/ReactNativeDependencies",
  ]),
]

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
      cxxSettings: reactSettings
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
