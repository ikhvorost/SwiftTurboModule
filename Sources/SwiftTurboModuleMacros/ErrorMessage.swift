import SwiftDiagnostics

/// Lets macros throw a diagnostic and report it in one `catch`.
extension SwiftDiagnostics.Diagnostic: Swift.Error {}

struct ErrorMessage: DiagnosticMessage {
  let message: String
  var diagnosticID: MessageID { MessageID(domain: "SwiftTurboModule", id: message) }
  var severity: DiagnosticSeverity { .error }

  static let classOnly = Self(message: "@TurboModule can only be applied to a class")
  static let genericClass = Self(message: "@TurboModule can't be applied to a generic class")
  static let mustInherit = Self(message: "@TurboModule class must inherit from NSObject")
  static let funcOnly = Self(message: "@TurboMethod can only be applied to a function")
  static let objcOnly = Self(message: "@TurboMethod function must be marked with @objc")
  static let unsupported = Self(message: "@TurboMethod function can't be static, class, async or throws; use resolve/reject for a Promise")
  static let mustBeObject = Self(message: "@TurboMethod must return an object type (NSNumber, String, [Any], [String: Any]) or Void")
  static let duplicate = Self(message: "Duplicate JavaScript method name")
}
