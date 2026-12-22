import SwiftSyntaxMacros
import SwiftSyntaxMacrosTestSupport
import XCTest
@testable import SwiftTurboModuleMacros

let macros: [String: Macro.Type] = [
  "TurboModule": TurboModuleMacro.self,
  "TurboMethod": TurboMethodMacro.self,
]

final class SwiftTurboModuleTests: XCTestCase {

  // MARK: - @TurboModule

  func testEmptyModule() {
    assertMacroExpansion(
      """
      @TurboModule
      class Calc: NSObject {
      }
      """,
      expandedSource:
      """
      class Calc: NSObject {

        @section("__DATA,__mod_init_func")
        static let initialize_Calc: @convention(c) () -> Void = {
          registerTurboModule(Calc.self, "Calc", [

          ])
        }
      }
      """,
      macros: macros,
      indentationWidth: .spaces(2)
    )
  }

  func testModuleJsName() {
    assertMacroExpansion(
      """
      @TurboModule(jsName: "Calculator")
      class Calc: NSObject {
      }
      """,
      expandedSource:
      """
      class Calc: NSObject {

        @section("__DATA,__mod_init_func")
        static let initialize_Calc: @convention(c) () -> Void = {
          registerTurboModule(Calc.self, "Calculator", [

          ])
        }
      }
      """,
      macros: macros,
      indentationWidth: .spaces(2)
    )
  }

  func testMethodKinds() {
    assertMacroExpansion(
      """
      @TurboModule
      final class Calc: NSObject {
        @TurboMethod
        @objc func add(_ a: Double, b: Double) -> NSNumber { NSNumber(value: a + b) }
        @TurboMethod
        @objc func reset() {}
        @TurboMethod
        @objc func clear() -> () {}
        @TurboMethod
        @objc func load(url: String, resolve: @escaping RCTPromiseResolveBlock, reject: @escaping RCTPromiseRejectBlock) {}
      }
      """,
      expandedSource:
      """
      final class Calc: NSObject {
        @objc func add(_ a: Double, b: Double) -> NSNumber { NSNumber(value: a + b) }
        @objc func reset() {}
        @objc func clear() -> () {}
        @objc func load(url: String, resolve: @escaping RCTPromiseResolveBlock, reject: @escaping RCTPromiseRejectBlock) {}

        @section("__DATA,__mod_init_func")
        static let initialize_Calc: @convention(c) () -> Void = {
          registerTurboModule(Calc.self, "Calc", [
            ObjCMethod(jsName: "add", selector: #selector(Calc.add(_:b:)), argCount: 2, kind: .object),
            ObjCMethod(jsName: "reset", selector: #selector(Calc.reset), argCount: 0, kind: .void),
            ObjCMethod(jsName: "clear", selector: #selector(Calc.clear), argCount: 0, kind: .void),
            ObjCMethod(jsName: "load", selector: #selector(Calc.load(url:resolve:reject:)), argCount: 1, kind: .promise),
          ])
        }
      }
      """,
      macros: macros,
      indentationWidth: .spaces(2)
    )
  }

  func testMethodJsNameAndBackticks() {
    assertMacroExpansion(
      """
      @TurboModule
      class Calc: NSObject {
        @TurboMethod(jsName: "log")
        @objc func print(message: String) {}
        @TurboMethod
        @objc func `default`() -> String { "" }
      }
      """,
      expandedSource:
      """
      class Calc: NSObject {
        @objc func print(message: String) {}
        @objc func `default`() -> String { "" }

        @section("__DATA,__mod_init_func")
        static let initialize_Calc: @convention(c) () -> Void = {
          registerTurboModule(Calc.self, "Calc", [
            ObjCMethod(jsName: "log", selector: #selector(Calc.print(message:)), argCount: 1, kind: .void),
            ObjCMethod(jsName: "default", selector: #selector(Calc.default), argCount: 0, kind: .object),
          ])
        }
      }
      """,
      macros: macros,
      indentationWidth: .spaces(2)
    )
  }

  func testNotExportedMethodsAreSkipped() {
    assertMacroExpansion(
      """
      @TurboModule
      class Calc: NSObject {
        @objc func hidden() {}
        func helper() {}
      }
      """,
      expandedSource:
      """
      class Calc: NSObject {
        @objc func hidden() {}
        func helper() {}

        @section("__DATA,__mod_init_func")
        static let initialize_Calc: @convention(c) () -> Void = {
          registerTurboModule(Calc.self, "Calc", [

          ])
        }
      }
      """,
      macros: macros,
      indentationWidth: .spaces(2)
    )
  }

  // MARK: - @TurboModule diagnostics

  func testClassOnly() {
    assertMacroExpansion(
      """
      @TurboModule
      struct Calc {
      }
      """,
      expandedSource:
      """
      struct Calc {
      }
      """,
      diagnostics: [
        DiagnosticSpec(message: "@TurboModule can only be applied to a class", line: 1, column: 1),
      ],
      macros: macros,
      indentationWidth: .spaces(2)
    )
  }

  func testGenericClass() {
    assertMacroExpansion(
      """
      @TurboModule
      class Calc<T>: NSObject {
      }
      """,
      expandedSource:
      """
      class Calc<T>: NSObject {
      }
      """,
      diagnostics: [
        DiagnosticSpec(message: "@TurboModule can't be applied to a generic class", line: 2, column: 11),
      ],
      macros: macros,
      indentationWidth: .spaces(2)
    )
  }

  func testMustInherit() {
    assertMacroExpansion(
      """
      @TurboModule
      class Calc {
      }
      """,
      expandedSource:
      """
      class Calc {
      }
      """,
      diagnostics: [
        DiagnosticSpec(message: "@TurboModule class must inherit from NSObject", line: 2, column: 7),
      ],
      macros: macros,
      indentationWidth: .spaces(2)
    )
  }

  func testDuplicateJsName() {
    assertMacroExpansion(
      """
      @TurboModule
      class Calc: NSObject {
        @TurboMethod
        @objc func add() {}
        @TurboMethod(jsName: "add")
        @objc func sum() {}
      }
      """,
      expandedSource:
      """
      class Calc: NSObject {
        @objc func add() {}
        @objc func sum() {}

        @section("__DATA,__mod_init_func")
        static let initialize_Calc: @convention(c) () -> Void = {
          registerTurboModule(Calc.self, "Calc", [
            ObjCMethod(jsName: "add", selector: #selector(Calc.add), argCount: 0, kind: .void),
          ])
        }
      }
      """,
      diagnostics: [
        DiagnosticSpec(message: "Duplicate JavaScript method name", line: 5, column: 3),
      ],
      macros: macros,
      indentationWidth: .spaces(2)
    )
  }

  // MARK: - @TurboMethod diagnostics

  /// Expands `@TurboMethod` alone, so only its own diagnostics are reported.
  private func assertMethodDiagnostic(_ source: String, message: String, line: Int, column: Int,
                                      file: StaticString = #filePath, lineNumber: UInt = #line) {
    let expanded = source.split(separator: "\n").filter { !$0.contains("@TurboMethod") }.joined(separator: "\n")
    assertMacroExpansion(
      source,
      expandedSource: expanded,
      diagnostics: [DiagnosticSpec(message: message, line: line, column: column)],
      macros: ["TurboMethod": TurboMethodMacro.self],
      file: file,
      line: lineNumber
    )
  }

  func testFuncOnly() {
    assertMethodDiagnostic(
      """
      @TurboMethod
      var value = 0
      """,
      message: "@TurboMethod can only be applied to a function", line: 1, column: 1)
  }

  func testObjcOnly() {
    assertMethodDiagnostic(
      """
      @TurboMethod
      func add() {}
      """,
      message: "@TurboMethod function must be marked with @objc", line: 2, column: 6)
  }

  func testStatic() {
    assertMethodDiagnostic(
      """
      @TurboMethod
      @objc static func add() {}
      """,
      message: "@TurboMethod function can't be static, class, async or throws; use resolve/reject for a Promise", line: 2, column: 19)
  }

  func testAsync() {
    assertMethodDiagnostic(
      """
      @TurboMethod
      @objc func load() async {}
      """,
      message: "@TurboMethod function can't be static, class, async or throws; use resolve/reject for a Promise", line: 2, column: 12)
  }

  func testThrows() {
    assertMethodDiagnostic(
      """
      @TurboMethod
      @objc func load() throws {}
      """,
      message: "@TurboMethod function can't be static, class, async or throws; use resolve/reject for a Promise", line: 2, column: 12)
  }

  func testPrimitiveResult() {
    for type in ["Int", "Double", "Bool"] {
      assertMethodDiagnostic(
        """
        @TurboMethod
        @objc func value() -> \(type) { 0 }
        """,
        message: "@TurboMethod must return an object type (NSNumber, String, [Any], [String: Any]) or Void", line: 2, column: 20)
    }
  }
}
