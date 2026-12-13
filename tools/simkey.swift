import Foundation
import CoreGraphics

// usage: simkey type TEXT intervalMs|minMs-maxMs   (DeviceHub must be frontmost; letters, digits, space, return)
let codes: [Character: UInt16] = [
  "a": 0, "s": 1, "d": 2, "f": 3, "h": 4, "g": 5, "z": 6, "x": 7, "c": 8, "v": 9, "b": 11, "q": 12, "w": 13,
  "e": 14, "r": 15, "y": 16, "t": 17, "1": 18, "2": 19, "3": 20, "4": 21, "6": 22, "5": 23, "9": 25, "7": 26,
  "8": 28, "0": 29, "o": 31, "u": 32, "i": 34, "p": 35, "\n": 36, "l": 37, "j": 38, "k": 40, "n": 45, "m": 46,
  " ": 49, "\u{8}": 51
]
let args = CommandLine.arguments
let text = args[2]
let parts = args[3].split(separator: "-").map { Double($0)! }
let lo = parts[0]; let hi = parts.count > 1 ? parts[1] : parts[0]
for ch in text {
  guard let code = codes[ch] else { continue }
  let down = CGEvent(keyboardEventSource: nil, virtualKey: code, keyDown: true)!
  let up = CGEvent(keyboardEventSource: nil, virtualKey: code, keyDown: false)!
  down.post(tap: .cghidEventTap)
  let interval = Double.random(in: lo...hi)
  usleep(useconds_t(interval * 400))
  up.post(tap: .cghidEventTap)
  usleep(useconds_t(interval * 600))
}
