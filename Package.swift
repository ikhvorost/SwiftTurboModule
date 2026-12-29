// swift-tools-version: 6.3

import Foundation
import PackageDescription
import CompilerPluginSupport

// React Native's headers come from the app's CocoaPods install: SPM can't depend on React Native,
// so the Cxx target is compiled against them with unsafe flags (local packages only).
// The app's `Pods` directory is searched below the package (this repo's example app) and then in the
// package's parents and their subdirectories (e.g. a package in the app's `node_modules`).
// Every pod's public headers are searched, as CocoaPods does for the app target (React Native 0.74+),
// plus `React.framework` of the prebuilt React Native core (0.87+), whose headers are the same in every slice.

func exists(_ path: String) -> Bool { FileManager.default.fileExists(atPath: path) }

func subdirectories(of path: String) -> [String] {
  let urls = (try? FileManager.default.contentsOfDirectory(
    at: URL(fileURLWithPath: path), includingPropertiesForKeys: nil, options: .skipsHiddenFiles
  )) ?? []
  return urls.filter(\.hasDirectoryPath).map(\.path).sorted()
}

/// `Pods` directory with React Native's headers in `directory` or up to `depth` levels below it.
func findPods(in directory: String, depth: Int) -> String? {
  let pods = "\(directory)/Pods"
  if exists("\(pods)/Headers/Public/ReactCommon") { return pods }
  guard depth > 0 else { return nil }
  return subdirectories(of: directory)
    .filter { !["Pods", "node_modules", "build"].contains(URL(fileURLWithPath: $0).lastPathComponent) }
    .lazy.compactMap { findPods(in: $0, depth: depth - 1) }.first
}

let packageDirectory = Context.packageDirectory
let parents = sequence(first: URL(fileURLWithPath: packageDirectory).deletingLastPathComponent().path) {
  $0 == "/" ? nil : URL(fileURLWithPath: $0).deletingLastPathComponent().path
}
let pods = findPods(in: packageDirectory, depth: 3)
  ?? parents.lazy.compactMap { findPods(in: $0, depth: 1) }.first
  ?? "\(packageDirectory)/Pods" // not found: the Cxx target builds empty

let publicHeaders = "\(pods)/Headers/Public"
let reactFramework = subdirectories(of: "\(pods)/React-Core-prebuilt/React.xcframework")
  .first { exists("\($0)/React.framework") }
let reactHeaderFlags = ([publicHeaders] + subdirectories(of: publicHeaders)).map { "-I\($0)" }
  + (reactFramework.map { ["-F\($0)"] } ?? [])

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
      cxxSettings: [.unsafeFlags(reactHeaderFlags)]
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
