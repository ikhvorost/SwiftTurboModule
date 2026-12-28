#pragma once

#import <Foundation/Foundation.h>

// Mirrors Sources/SwiftTurboModule/ObjCMethod.swift: keep both in sync.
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
