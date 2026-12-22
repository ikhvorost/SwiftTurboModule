// JSI layer of SwiftTurboModule. Add this file to the app target: it needs React Native's headers.
//
// @section init -> registerTurboModule -> SwiftTurboModule (ObjCTurboModule + method list) -> registerCxxModuleToGlobalModuleMap
//
// Argument/result conversion, promises and threading are React Native's own `ObjCTurboModule::invokeObjCMethod`,
// the same path codegen modules use.

#import <Foundation/Foundation.h>
#import <React/RCTBridgeModule.h>
#import <ReactCommon/CxxTurboModuleUtils.h>
#import <ReactCommon/RCTTurboModule.h>

using namespace facebook;
using namespace facebook::react;

// Declared in Swift (Sources/SwiftTurboModule/ObjCMethod.swift): keep in sync.
typedef NS_ENUM(NSInteger, ObjCMethodKind) {
  ObjCMethodKindVoid,
  ObjCMethodKindObject,
  ObjCMethodKindPromise,
};

@interface ObjCMethod : NSObject
@property (nonatomic, readonly) NSString *jsName;
@property (nonatomic, readonly) SEL selector;
@property (nonatomic, readonly) NSInteger argCount;
@property (nonatomic, readonly) ObjCMethodKind kind;
@end

namespace {

/// Void/promise methods run on a serial queue, sync methods inline on the JS thread (like codegen modules).
class QueueInvoker : public NativeMethodCallInvoker {
 public:
  void invokeAsync(const std::string &, NativeMethodCallFunc &&func) noexcept override
  {
    static dispatch_queue_t queue = dispatch_queue_create("SwiftTurboModule", DISPATCH_QUEUE_SERIAL);
    auto call = std::make_shared<NativeMethodCallFunc>(std::move(func));
    dispatch_async(queue, ^{ (*call)(); });
  }
  void invokeSync(const std::string &, NativeMethodCallFunc &&func) override { func(); }
};

class SwiftTurboModule : public ObjCTurboModule {
 public:
  SwiftTurboModule(const InitParams &params, NSArray<ObjCMethod *> *methods) : ObjCTurboModule(params)
  {
    for (ObjCMethod *method in methods) methods_[method.jsName.UTF8String] = method;
  }

 protected:
  /// Called once per property name, TurboModule caches the result.
  jsi::Value create(jsi::Runtime &rt, const jsi::PropNameID &propName) override
  {
    std::string name = propName.utf8(rt);
    auto it = methods_.find(name);
    if (it == methods_.end()) return ObjCTurboModule::create(rt, propName);

    ObjCMethod *method = it->second;
    TurboModuleMethodValueKind kind = method.kind == ObjCMethodKindPromise ? PromiseKind
        : method.kind == ObjCMethodKindObject                          ? ObjectKind
                                                                      : VoidKind;
    return jsi::Function::createFromHostFunction(
        rt, propName, (unsigned int)method.argCount,
        [this, name, method, kind](jsi::Runtime &rt, const jsi::Value &, const jsi::Value *args, size_t count) {
          return invokeObjCMethod(rt, kind, name, method.selector, args, count);
        });
  }

  /// Codegen knows each return type; here every object result is converted by its runtime type.
  jsi::Value convertReturnIdToJSIValue(jsi::Runtime &rt, const char *, TurboModuleMethodValueKind kind, id result) override
  {
    if (kind == VoidKind) return jsi::Value::undefined();
    if (result == nil || result == (id)kCFNull) return jsi::Value::null();
    return TurboModuleConvertUtils::convertObjCObjectToJSIValue(rt, result);
  }

  std::unordered_map<std::string, ObjCMethod *> methods_;
};

} // namespace

/// Called from Swift (ObjCMethod.swift), which passes ObjC objects as pointers.
extern "C" void registerTurboModule(void *classPtr, void *jsNamePtr, void *methodsPtr)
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
