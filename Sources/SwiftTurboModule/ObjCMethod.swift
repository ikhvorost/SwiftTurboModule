import Foundation

// Registry types used by the code that `@TurboModule` generates.
// Sources/SwiftTurboModuleJSI/ObjCMethod.h declares the same ObjC interface by hand: keep both in sync.

/// Mapped to `facebook::react::TurboModuleMethodValueKind` in SwiftTurboModuleJSI.mm.
@objc public enum ObjCMethodKind: Int {
  case void    // async, no result
  case object  // sync, returns an object
  case promise // `resolve:reject:` as the last two parameters
}

/// An exported method, created by the code that `@TurboModule` generates.
public final class ObjCMethod: NSObject {
  @objc public let jsName: String
  @objc public let selector: Selector
  @objc public let argCount: Int // JS arguments, without resolve/reject
  @objc public let kind: ObjCMethodKind

  public init(jsName: String, selector: Selector, argCount: Int, kind: ObjCMethodKind) {
    self.jsName = jsName
    self.selector = selector
    self.argCount = argCount
    self.kind = kind
  }
}

/// Registers `moduleClass` as a TurboModule exposing `methods`. Called by the code `@TurboModule` generates.
public func STMRegisterModule(_ moduleClass: AnyClass, _ jsName: String, _ methods: [ObjCMethod]) {
  let args: [AnyObject] = [moduleClass, jsName as NSString, methods as NSArray]
  withExtendedLifetime(args) {
    let ptrs = args.map { Unmanaged.passUnretained($0).toOpaque() }
    _STMRegisterModule(ptrs[0], ptrs[1], ptrs[2])
  }
}

/// Implemented in SwiftTurboModuleJSI.mm, which is compiled in the app target.
/// C can't take ObjC objects, so they are passed as pointers and bridged back there.
@_extern(c, "STMRegisterModule")
private func _STMRegisterModule(_ moduleClass: UnsafeMutableRawPointer, _ jsName: UnsafeMutableRawPointer, _ methods: UnsafeMutableRawPointer)
