#pragma once

#import <ReactCommon/RCTTurboModule.h>

namespace swiftturbomodule {

/// Void/promise methods run on a serial queue, sync methods inline on the JS thread (like codegen modules).
class QueueInvoker : public facebook::react::NativeMethodCallInvoker {
 public:
  void invokeAsync(const std::string &, facebook::react::NativeMethodCallFunc &&func) noexcept override
  {
    static dispatch_queue_t queue = dispatch_queue_create("SwiftTurboModule", DISPATCH_QUEUE_SERIAL);
    auto call = std::make_shared<facebook::react::NativeMethodCallFunc>(std::move(func));
    dispatch_async(queue, ^{ (*call)(); });
  }

  void invokeSync(const std::string &, facebook::react::NativeMethodCallFunc &&func) override { func(); }
};

} // namespace swiftturbomodule
