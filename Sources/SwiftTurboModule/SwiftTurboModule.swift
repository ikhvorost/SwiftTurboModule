@_exported import SwiftTurboModuleCore

/// Exports a Swift class to JavaScript as a TurboModule (New Architecture, no legacy bridge).
///
/// The class must inherit from `NSObject`. The macro registers the class and its `@TurboMethod`s
/// when the app loads (`@section`), so no spec, Codegen or Objective-C file is needed.
///
///     @TurboModule
///     final class Calc: NSObject {
///       @TurboMethod @objc func add(_ a: Double, b: Double) -> NSNumber { NSNumber(value: a + b) }
///     }
///
/// - Parameter jsName: Module name for `TurboModuleRegistry.get(...)`. Defaults to the class name.
@attached(member, names: prefixed(initialize_))
public macro TurboModule(jsName: String? = nil) = #externalMacro(module: "SwiftTurboModuleMacros", type: "TurboModuleMacro")

/// Exposes a method of a `@TurboModule` class to JavaScript. The method must be `@objc`.
///
/// - returns an object (`NSNumber`, `String`, `[Any]`, `[String: Any]`) → sync call on the JS thread
/// - returns `Void` → async call on a background queue
/// - last parameters `resolve: RCTPromiseResolveBlock, reject: RCTPromiseRejectBlock` → `Promise`
///
/// - Parameter jsName: Method name in JavaScript. Defaults to the Swift method name.
@attached(peer)
public macro TurboMethod(jsName: String? = nil) = #externalMacro(module: "SwiftTurboModuleMacros", type: "TurboMethodMacro")
