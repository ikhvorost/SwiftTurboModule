import SwiftSyntax
import SwiftDiagnostics

/// A validated `@TurboMethod`, shared by both macros: `@TurboMethod` reports its errors,
/// `@TurboModule` generates its `ObjCMethod(...)` registration.
struct ExportedMethod {
  let jsName: String
  private let selector: String
  private let argCount: Int
  private let kind: String

  /// Types that Objective-C passes by value; a sync result must be an object.
  private static let primitives: Set<String> = [
    "Int", "Int8", "Int16", "Int32", "Int64", "UInt", "UInt8", "UInt16", "UInt32", "UInt64",
    "Double", "Float", "CGFloat", "Bool",
  ]

  init(funcDecl: FunctionDeclSyntax, attribute: AttributeSyntax) throws(Diagnostic) {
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
    let returnType = signature.returnClause?.type.trimmedDescription ?? "Void"

    if isPromise {
      kind = ".promise"
    } else if returnType == "Void" || returnType == "()" {
      kind = ".void"
    } else if Self.primitives.contains(returnType), let returnClause = signature.returnClause {
      throw Diagnostic(node: returnClause, message: ErrorMessage.mustBeObject)
    } else {
      kind = ".object"
    }

    let name = funcDecl.name.plainName
    selector = params.isEmpty ? name : "\(name)(\(params.map { "\($0.firstName.plainName):" }.joined()))"
    argCount = params.count - (isPromise ? 2 : 0)
    jsName = attribute.stringArgument("jsName") ?? name
  }

  func registration(className: String) -> String {
    "ObjCMethod(jsName: \"\(jsName)\", selector: #selector(\(className).\(selector)), argCount: \(argCount), kind: \(kind))"
  }
}
