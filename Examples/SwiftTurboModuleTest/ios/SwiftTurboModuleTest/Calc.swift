import Foundation
import React
import SwiftTurboModule

@TurboModule
final class Calc: NSObject {

  @TurboMethod // sync, JS thread
  @objc func add(_ a: Double, b: Double) -> NSNumber {
    NSNumber(value: a + b)
  }

  @TurboMethod // async, background queue
  @objc func log(_ message: String) {
    NSLog("[Calc] %@", message)
  }

  @TurboMethod // Promise
  @objc func load(url: String, resolve: @escaping RCTPromiseResolveBlock, reject: @escaping RCTPromiseRejectBlock) {
    resolve("Loaded \(url)")
  }
}
