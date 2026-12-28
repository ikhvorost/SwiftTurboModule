#pragma once

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Registers `moduleClass` as a TurboModule exposing `methods` (an array of `ObjCMethod`).
/// Called by the code that `@TurboModule` generates.
FOUNDATION_EXTERN void STMRegisterModule(Class moduleClass, NSString *jsName, NSArray *methods);

NS_ASSUME_NONNULL_END
