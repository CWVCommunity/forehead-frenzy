import SwiftUI
import WebKit
import CoreMotion

final class GameBridge: ObservableObject {
    @Published var background: Color = Color(red: 0x0f/255, green: 0x24/255, blue: 0x1d/255)
    weak var webView: WKWebView?

    private let motion = CMMotionManager()
    private var demoTimer: Timer?
    private var demoStart = Date()

    // MARK: Background
    func setBackground(hex: String) {
        var s = hex.trimmingCharacters(in: .whitespaces)
        if s.hasPrefix("#") { s.removeFirst() }
        guard s.count == 6, let v = UInt32(s, radix: 16) else { return }
        let c = Color(red: Double((v >> 16) & 0xff) / 255,
                      green: Double((v >> 8) & 0xff) / 255,
                      blue: Double(v & 0xff) / 255)
        withAnimation(.easeInOut(duration: 0.15)) { background = c }
    }

    // MARK: Haptics
    func buzz(_ kind: String) {
        switch kind {
        case "got":
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        case "pass":
            let g = UIImpactFeedbackGenerator(style: .rigid)
            g.impactOccurred()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.09) { g.impactOccurred() }
        case "time":
            UINotificationFeedbackGenerator().notificationOccurred(.error)
            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
        default: break
        }
    }

    // MARK: Motion
    private func sendTilt(_ z: Double) {
        webView?.evaluateJavaScript("window.ffTilt&&window.ffTilt(\(String(format: "%.3f", z)))", completionHandler: nil)
    }

    func startMotion() {
        stopMotion()
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-ffTiltDemo") {
            demoStart = Date()
            demoTimer = Timer.scheduledTimer(withTimeInterval: 1.0 / 30.0, repeats: true) { [weak self] _ in
                guard let self else { return }
                // 1.2 s @0.1, 0.5 s @-0.9, 1.2 s @0.1, 0.5 s @0.95 (3.4 s loop)
                let t = Date().timeIntervalSince(self.demoStart).truncatingRemainder(dividingBy: 3.4)
                let z: Double = t < 1.2 ? 0.1 : t < 1.7 ? -0.9 : t < 2.9 ? 0.1 : 0.95
                self.sendTilt(z)
            }
            return
        }
        #endif
        guard motion.isDeviceMotionAvailable else { return }
        motion.deviceMotionUpdateInterval = 1.0 / 30.0
        motion.startDeviceMotionUpdates(to: .main) { [weak self] data, _ in
            guard let data else { return }
            self?.sendTilt(-data.gravity.z)
        }
    }

    func stopMotion() {
        motion.stopDeviceMotionUpdates()
        demoTimer?.invalidate()
        demoTimer = nil
    }
}
