import SwiftSyntax

extension TokenSyntax {
  /// Identifier text without backticks.
  var plainName: String { text.filter { $0 != "`" } }
}
