import SwiftSyntax
import SwiftSyntaxMacros
import SwiftDiagnostics

/// `@TurboMethod`: only reports errors; `@TurboModule` generates the registration.
public struct TurboMethodMacro: PeerMacro {
  public static func expansion(
    of node: AttributeSyntax,
    providingPeersOf declaration: some DeclSyntaxProtocol,
    in context: some MacroExpansionContext
  ) throws -> [DeclSyntax] {
    guard let funcDecl = declaration.as(FunctionDeclSyntax.self) else {
      context.diagnose(Diagnostic(node: node, message: ErrorMessage.funcOnly))
      return []
    }
    do {
      _ = try ExportedMethod(funcDecl: funcDecl, attribute: node) // validation only
    } catch {
      context.diagnose(error)
    }
    return []
  }
}
