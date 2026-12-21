import SwiftUI
import WebKit
import CoreMotion
import AVFoundation

final class GameBridge: ObservableObject {
    @Published var background: Color = Color(red: 0x0f/255, green: 0x24/255, blue: 0x1d/255)
    weak var webView: WKWebView?

    private let motion = CMMotionManager()
    private var demoTimer: Timer?
    private var demoStart = Date()
    private var wantsAwake = false
    private var interruptionObserver: NSObjectProtocol?

    // Kept alive and warmed up, so the first tap of a round is not late.
    private lazy var notifyTap = UINotificationFeedbackGenerator()
    private lazy var rigidTap = UIImpactFeedbackGenerator(style: .rigid)
    private lazy var heavyTap = UIImpactFeedbackGenerator(style: .heavy)

    init() {
        // A phone call or Siri pauses the audio session. Switch it back on when that ends.
        interruptionObserver = NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification, object: nil, queue: .main
        ) { note in
            let raw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
            if raw == AVAudioSession.InterruptionType.ended.rawValue {
                try? AVAudioSession.sharedInstance().setActive(true)
            }
        }
    }

    deinit {
        if let interruptionObserver { NotificationCenter.default.removeObserver(interruptionObserver) }
    }

    // MARK: App in front / not in front
    func becameActive() {
        try? AVAudioSession.sharedInstance().setActive(true)
        UIApplication.shared.isIdleTimerDisabled = wantsAwake
        startMotion()
    }

    func leftForeground() {
        stopMotion()
        UIApplication.shared.isIdleTimerDisabled = false
    }

    // MARK: Screen awake
    /// The page asks for this at the start of a round and gives it back at the end.
    func setAwake(_ on: Bool) {
        wantsAwake = on
        UIApplication.shared.isIdleTimerDisabled = on
        if on { prepareHaptics() }
    }

    /// The page was reloaded from scratch, so nothing it asked for still holds.
    func pageRestarted() {
        setAwake(false)
        setBackground(hex: "#0f241d")
    }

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
    private func prepareHaptics() {
        notifyTap.prepare()
        rigidTap.prepare()
        heavyTap.prepare()
    }

    func buzz(_ kind: String) {
        switch kind {
        case "got":
            notifyTap.notificationOccurred(.success)
        case "pass":
            rigidTap.impactOccurred()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.09) { [weak self] in self?.rigidTap.impactOccurred() }
        case "time":
            notifyTap.notificationOccurred(.error)
            heavyTap.impactOccurred()
        default: return
        }
        if wantsAwake { prepareHaptics() }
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
