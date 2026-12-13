import Foundation
import CoreGraphics

// usage: simtouch tap X Y | simtouch drag X1 Y1 X2 Y2 durationMs [holdMs]
// drag: optional holdMs waits after touch-down before moving; the finger rests 150 ms before lift so there is no fling.
// Coordinates are Mac screen points (DeviceHub must be frontmost).
let args = CommandLine.arguments
func post(_ type: CGEventType, _ p: CGPoint) {
    let e = CGEvent(mouseEventSource: nil, mouseType: type, mouseCursorPosition: p, mouseButton: .left)!
    e.post(tap: .cghidEventTap)
}
func sleepMs(_ ms: Double) { usleep(useconds_t(ms * 1000)) }
if args[1] == "tap" {
    let p = CGPoint(x: Double(args[2])!, y: Double(args[3])!)
    post(.mouseMoved, p); sleepMs(60)
    post(.leftMouseDown, p); sleepMs(80)
    post(.leftMouseUp, p)
} else if args[1] == "drag" {
    let a = CGPoint(x: Double(args[2])!, y: Double(args[3])!)
    let b = CGPoint(x: Double(args[4])!, y: Double(args[5])!)
    let dur = Double(args[6])!
    let hold = args.count > 7 ? Double(args[7])! : 0
    post(.mouseMoved, a); sleepMs(60)
    post(.leftMouseDown, a)
    if hold > 0 { sleepMs(hold) }
    let steps = max(Int(dur / 8), 4)
    for i in 1...steps {
        let t = Double(i) / Double(steps)
        let p = CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
        post(.leftMouseDragged, p)
        sleepMs(dur / Double(steps))
    }
    sleepMs(150)
    post(.leftMouseUp, b)
}
