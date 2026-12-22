#import "SwiftTurboModuleCore.h"

@implementation STMMethod

- (instancetype)initWithJsName:(NSString *)jsName selector:(SEL)selector argCount:(NSInteger)argCount kind:(STMMethodKind)kind
{
  if (self = [super init]) {
    _jsName = [jsName copy];
    _selector = selector;
    _argCount = argCount;
    _kind = kind;
  }
  return self;
}

@end
