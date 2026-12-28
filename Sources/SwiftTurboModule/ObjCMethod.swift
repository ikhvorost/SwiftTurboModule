@_exported import SwiftTurboModuleCxx
import Foundation

// Registry types used by the code that `@TurboModule` generates.
// Sources/SwiftTurboModuleCxx/ObjCMethod.h declares the same ObjC interface by hand: keep both in sync.

/// Mapped to `facebook::react::TurboModuleMethodValueKind` in STMRegisterModule.mm.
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
