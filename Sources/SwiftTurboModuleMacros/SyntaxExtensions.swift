import SwiftSyntax

extension AttributeListSyntax {
  func attribute(named name: String) -> AttributeSyntax? {
    for case .attribute(let attr) in self where attr.attributeName.trimmedDescription == name {
      return attr
    }
    return nil
  }
}

extension AttributeSyntax {
  /// Value of a string literal argument, e.g. `jsName: "Calc"`.
  func stringArgument(_ label: String) -> String? {
    guard case .argumentList(let list) = arguments else { return nil }
    return list.first { $0.label?.text == label }?.expression.as(StringLiteralExprSyntax.self)?.segments.description
  }
}

extension TokenSyntax {
  /// Identifier text without backticks.
  var plainName: String { text.filter { $0 != "`" } }
}
