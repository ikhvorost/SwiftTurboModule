#pragma once

#import <ReactCommon/RCTTurboModule.h>

#import "ObjCMethod.h"

namespace swiftturbomodule {

using namespace facebook;
using namespace facebook::react;

/// `ObjCTurboModule` that exposes the methods registered by `@TurboModule`.
/// Argument/result conversion, promises and threading are React Native's own `invokeObjCMethod`.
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

 private:
  std::unordered_map<std::string, ObjCMethod *> methods_;
};

} // namespace swiftturbomodule
