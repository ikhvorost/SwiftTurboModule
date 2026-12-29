#pragma once

#import <ReactCommon/RCTTurboModule.h>

namespace swiftturbomodule {

/// `NativeMethodCallFunc` (0.75+), `CallFunc` in 0.74: the same type under different names.
using NativeMethodCall = std::function<void()>;

/// Void/promise methods run on a serial queue, sync methods inline on the JS thread (like codegen modules).
class QueueInvoker : public facebook::react::NativeMethodCallInvoker {
 public:
  void invokeAsync(const std::string &, NativeMethodCall &&func) noexcept override
  {
    static dispatch_queue_t queue = dispatch_queue_create("SwiftTurboModule", DISPATCH_QUEUE_SERIAL);
    auto call = std::make_shared<NativeMethodCall>(std::move(func));
    dispatch_async(queue, ^{ (*call)(); });
  }

  void invokeSync(const std::string &, NativeMethodCall &&func) override { func(); }
};

} // namespace swiftturbomodule
