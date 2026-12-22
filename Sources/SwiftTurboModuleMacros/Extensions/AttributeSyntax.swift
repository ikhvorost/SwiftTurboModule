import SwiftSyntax

extension AttributeSyntax {
  /// Value of a string literal argument, e.g. `jsName: "Calc"`.
  func stringArgument(_ label: String) -> String? {
    guard case .argumentList(let list) = arguments else { return nil }
    for arg in list where arg.label?.text == label {
      if let literal = arg.expression.as(StringLiteralExprSyntax.self) {
        return literal.segments.description
      }
    }
    return nil
  }
}
