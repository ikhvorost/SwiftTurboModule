# SwiftTurboModule

Swift macros that expose Swift classes to React Native as **TurboModules** (New Architecture,
legacy bridge disabled), with no TypeScript spec, no Codegen and no Objective-C file per module.
Same idea as ReactBridge, which does this for the legacy `RCTBridgeModule` API.

```swift
import React
import SwiftTurboModule

@TurboModule
final class Calc: NSObject {

  @TurboMethod                                   // sync, JS thread
  @objc func add(_ a: Double, b: Double) -> NSNumber { NSNumber(value: a + b) }

  @TurboMethod                                   // async, background queue
  @objc func log(_ message: String) { print(message) }

  @TurboMethod                                   // Promise
  @objc func load(url: String, resolve: @escaping RCTPromiseResolveBlock, reject: @escaping RCTPromiseRejectBlock) {
    resolve(url)
  }
}
```

```ts
import {TurboModuleRegistry, type TurboModule} from 'react-native';

interface Calc extends TurboModule {
  add(a: number, b: number): number;
  log(message: string): void;
  load(url: string): Promise<string>;
}
export default TurboModuleRegistry.getEnforcing<Calc>('Calc');
```

## Requirements

- Swift 6.3+ (`@section`), Xcode 26.4+
- Platforms: iOS 13.4, macOS 10.15, tvOS 13, visionOS 1 (React Native itself supports only a subset)
- React Native 0.74+ with the New Architecture (bridgeless): the first release with `registerCxxModuleToGlobalModuleMap`

## Installation

1. Swift package: `File > Add Package Dependencies...` → this repo, add `SwiftTurboModule` to the app target.
2. Nothing to add to the app target: the `SwiftTurboModuleCxx` target builds the React Native C++ layer.

## How it works

```
@section init -> STMRegisterModule -> SwiftTurboModule (ObjCTurboModule + method list) -> registerCxxModuleToGlobalModuleMap
```

1. `@TurboModule` generates an initializer that runs when the app loads, before `main`:
   ```swift
   @section("__DATA,__mod_init_func")
   static let initialize_Calc: @convention(c) () -> Void = {
     STMRegisterModule(Calc.self, "Calc", [
       ObjCMethod(jsName: "add", selector: #selector(Calc.add(_:b:)), argCount: 2, kind: .object),
     ])
   }
   ```
2. `STMRegisterModule` registers a factory with `registerCxxModuleToGlobalModuleMap`.
3. The factory creates `SwiftTurboModule`, a subclass of React Native's `ObjCTurboModule` with the method list
   in `methodMap_`. Calls go through `invokeObjCMethod`, so argument conversion, promises and threading are
   React Native's own, the same as for Codegen modules.

## Limitations

- No compile-time check between the Swift class and the TS interface (there is no spec).
- Sync methods must return an object (`NSNumber`, not `Double`), as in `ObjCTurboModule`.
- Not supported: `async`/`throws` methods, callbacks, events, constants, native view components.
