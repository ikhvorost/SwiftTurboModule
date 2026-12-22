# SwiftTurboModuleTest

iOS app for testing the SwiftTurboModule package. The JS bundle is embedded at build time, so Metro is not needed.

## Run

```sh
npm install
cd ios && bundle install && bundle exec pod install
```

Open `ios/SwiftTurboModuleTest.xcworkspace` in Xcode and run the `SwiftTurboModuleTest` scheme.

## Files

- `ios/SwiftTurboModuleTest/Calc.swift`: the test `@TurboModule`
- `NativeCalc.ts`: its TypeScript interface
- `App.tsx`: buttons that call `add`, `log` and `load`
