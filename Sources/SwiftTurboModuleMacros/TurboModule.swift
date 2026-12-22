import SwiftSyntax
import SwiftSyntaxMacros
import SwiftDiagnostics

/// `@TurboModule`: registers the class and its `@TurboMethod`s when the app loads (`@section`).
public struct TurboModuleMacro: MemberMacro {
  public static func expansion(
    of node: AttributeSyntax,
    providingMembersOf declaration: some DeclGroupSyntax,
    conformingTo protocols: [TypeSyntax],
    in context: some MacroExpansionContext
  ) throws -> [DeclSyntax] {
    guard let classDecl = declaration.as(ClassDeclSyntax.self) else {
      context.diagnose(Diagnostic(node: node, message: ErrorMessage.classOnly))
      return []
    }
    if let generic = classDecl.genericParameterClause {
      context.diagnose(Diagnostic(node: generic, message: ErrorMessage.genericClass))
      return []
    }
    guard classDecl.inheritanceClause != nil else {
      context.diagnose(Diagnostic(node: classDecl.name, message: ErrorMessage.mustInherit))
      return []
    }

    let className = classDecl.name.plainName
    var names = Set<String>()
    var methods: [String] = []
    for member in classDecl.memberBlock.members {
      guard let funcDecl = member.decl.as(FunctionDeclSyntax.self),
            let attribute = funcDecl.attributes.attribute(named: "TurboMethod"),
            let method = try? ExportedMethod(funcDecl: funcDecl, attribute: attribute) // errors: @TurboMethod
      else { continue }

      guard names.insert(method.jsName).inserted else {
        context.diagnose(Diagnostic(node: attribute, message: ErrorMessage.duplicate))
        continue
      }
      methods.append("    \(method.registration(className: className)),")
    }

    return [
      """
      @section("__DATA,__mod_init_func")
      static let initialize_\(raw: className): @convention(c) () -> Void = {
        registerTurboModule(\(raw: className).self, "\(raw: node.stringArgument("jsName") ?? className)", [
      \(raw: methods.joined(separator: "\n"))
        ])
      }
      """
    ]
  }
}
