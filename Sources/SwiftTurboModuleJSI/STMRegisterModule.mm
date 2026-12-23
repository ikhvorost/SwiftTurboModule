// JSI layer of SwiftTurboModule. Add this file to the app target: it needs React Native's headers.
// The headers next to it are found automatically.
//
// @section init -> STMRegisterModule -> SwiftTurboModule (ObjCTurboModule + method list) -> registerCxxModuleToGlobalModuleMap

#import <React/RCTBridgeModule.h>
#import <ReactCommon/CxxTurboModuleUtils.h>

#import "QueueInvoker.h"
#import "SwiftTurboModule.h"

using namespace facebook::react;
using namespace swiftturbomodule;

/// Called from Swift (ObjCMethod.swift), which passes ObjC objects as pointers.
extern "C" void STMRegisterModule(void *classPtr, void *jsNamePtr, void *methodsPtr)
{
  Class moduleClass = (__bridge Class)classPtr;
  NSString *jsName = (__bridge NSString *)jsNamePtr;
  NSArray<ObjCMethod *> *methods = (__bridge NSArray<ObjCMethod *> *)methodsPtr;
  std::string name = jsName.UTF8String;

  registerCxxModuleToGlobalModuleMap(name, [=](std::shared_ptr<CallInvoker> jsInvoker) -> std::shared_ptr<TurboModule> {
    ObjCTurboModule::InitParams params = {
        .moduleName = name,
        .instance = (id<RCTBridgeModule>)[moduleClass new],
        .jsInvoker = std::move(jsInvoker),
        .nativeMethodCallInvoker = std::make_shared<QueueInvoker>(),
        .isSyncModule = false,
    };
    return std::make_shared<SwiftTurboModule>(params, methods);
  });
}
