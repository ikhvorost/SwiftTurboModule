// JSI layer of SwiftTurboModule, built by SPM with React Native's headers (see Package.swift).
//
// @section init -> STMRegisterModule -> SwiftTurboModule (ObjCTurboModule + method list) -> registerCxxModuleToGlobalModuleMap

// React Native's headers need UIKit and the CocoaPods headers; the file is empty where either is missing (e.g. macOS).
#if __has_include(<UIKit/UIKit.h>) && __has_include(<React/RCTBridgeModule.h>) \
    && !__has_include(<ReactCommon/CxxTurboModuleUtils.h>)
#error "SwiftTurboModule requires React Native 0.74+ (registerCxxModuleToGlobalModuleMap)"
#endif

#if __has_include(<UIKit/UIKit.h>) && __has_include(<ReactCommon/CxxTurboModuleUtils.h>)

#import "STMRegisterModule.h"

#import <React/RCTBridgeModule.h>
#import <ReactCommon/CxxTurboModuleUtils.h>

#import "QueueInvoker.h"
#import "SwiftTurboModule.h"

using namespace facebook::react;
using namespace swiftturbomodule;

void STMRegisterModule(Class moduleClass, NSString *jsName, NSArray *methods)
{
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

#endif // UIKit and React Native headers available
