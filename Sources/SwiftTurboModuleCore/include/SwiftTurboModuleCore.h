#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Mapped to `facebook::react::TurboModuleMethodValueKind` in SwiftTurboModuleJSI.mm.
typedef NS_ENUM(NSInteger, STMMethodKind) {
  STMMethodKindVoid,    // async, no result
  STMMethodKindObject,  // sync, returns an object
  STMMethodKindPromise, // `resolve:reject:` as the last two parameters
};

/// An exported method, created by the code that `@TurboModule` generates.
@interface STMMethod : NSObject
@property (nonatomic, readonly) NSString *jsName;
@property (nonatomic, readonly) SEL selector;
@property (nonatomic, readonly) NSInteger argCount; // JS arguments, without resolve/reject
@property (nonatomic, readonly) STMMethodKind kind;
- (instancetype)initWithJsName:(NSString *)jsName selector:(SEL)selector argCount:(NSInteger)argCount kind:(STMMethodKind)kind;
- (instancetype)init NS_UNAVAILABLE;
@end

/// Registers `moduleClass` with `registerCxxModuleToGlobalModuleMap` as a TurboModule exposing `methods`.
/// Implemented in SwiftTurboModuleJSI.mm, which is compiled in the app target.
FOUNDATION_EXTERN void STMRegisterModule(Class moduleClass, NSString *jsName, NSArray<STMMethod *> *methods);

NS_ASSUME_NONNULL_END
