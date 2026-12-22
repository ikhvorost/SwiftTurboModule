import SwiftCompilerPlugin
import SwiftSyntaxMacros

@main
struct SwiftTurboModulePlugin: CompilerPlugin {
  let providingMacros: [Macro.Type] = [
    TurboModuleMacro.self,
    TurboMethodMacro.self,
  ]
}
