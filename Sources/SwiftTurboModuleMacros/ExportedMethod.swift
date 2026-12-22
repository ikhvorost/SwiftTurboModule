import SwiftSyntax
import SwiftDiagnostics

/// A validated `@TurboMethod` and its `STMMethod(...)` registration code.
struct ExportedMethod {
  let jsName: String
  let registration: String

  /// Types that Objective-C passes by value; a sync result must be an object.
  private static let primitives: Set<String> = [
    "Int", "Int8", "Int16", "Int32", "Int64", "UInt", "UInt8", "UInt16", "UInt32", "UInt64",
    "Double", "Float", "CGFloat", "Bool",
  ]

  init(funcDecl: FunctionDeclSyntax, attribute: AttributeSyntax, className: String) throws(Diagnostic) {
    guard funcDecl.attributes.attribute(named: "objc") != nil else {
      throw Diagnostic(node: funcDecl.name, message: ErrorMessage.objcOnly)
    }
    let signature = funcDecl.signature
    if funcDecl.modifiers.contains(where: { ["static", "class"].contains($0.name.text) })
        || signature.effectSpecifiers?.asyncSpecifier != nil || signature.effectSpecifiers?.throwsClause != nil {
      throw Diagnostic(node: funcDecl.name, message: ErrorMessage.unsupported)
    }

    let params = Array(signature.parameterClause.parameters)
    // Strip attributes such as `@escaping`, which promise blocks need in Swift.
    let types = params.map { ($0.type.as(AttributedTypeSyntax.self)?.baseType ?? $0.type).trimmedDescription }
    let isPromise = types.suffix(2) == ["RCTPromiseResolveBlock", "RCTPromiseRejectBlock"]

    let kind: String
    if isPromise {
      kind = ".promise"
    } else if let returnClause = signature.returnClause, !["Void", "()"].contains(returnClause.type.trimmedDescription) {
      if Self.primitives.contains(returnClause.type.trimmedDescription) {
        throw Diagnostic(node: returnClause, message: ErrorMessage.mustBeObject)
      }
      kind = ".object"
    } else {
      kind = ".void"
    }

    let name = funcDecl.name.plainName
    let selector = params.isEmpty ? name : "\(name)(\(params.map { "\($0.firstName.plainName):" }.joined()))"
    jsName = attribute.stringArgument("jsName") ?? name
    registration = "STMMethod(jsName: \"\(jsName)\", selector: #selector(\(className).\(selector)), argCount: \(params.count - (isPromise ? 2 : 0)), kind: \(kind))"
  }
}
