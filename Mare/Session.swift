import SwiftUI
import AVFoundation

@MainActor final class Session: NSObject, ObservableObject, AVAudioPlayerDelegate {
    @Published var minutes = UserDefaults.standard.integer(forKey: "minutes").clampedMinutes
    @Published var starts = UserDefaults.standard.array(forKey: "starts") as? [Date] ?? []
    @Published var elapsed = 0.0
    @Published var paused = false
    @Published var issue: String?
    @Published var active = false
    private var player: AVAudioPlayer?
    private var timer: Timer?
    private var startDate = Date()
    private var saved = false
    private let file = FileManager.default.temporaryDirectory.appendingPathComponent("practice.wav")
    var score: Score { Score(seconds: minutes * 60) }
    var end: Double { Double(score.seconds) }
    var preparation: Double { Double(Score.preparation) }
    var settling: Bool { active && elapsed < 0 }
    var age: Double { elapsed - Double(score.cues.last { Double($0) <= elapsed } ?? 0) }

    override init() {
        super.init()
        NotificationCenter.default.addObserver(self, selector: #selector(interruption), name: AVAudioSession.interruptionNotification, object: nil)
    }

    @objc private func interruption(_ note: Notification) {
        if note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt == AVAudioSession.InterruptionType.began.rawValue {
            pause()
        }
    }

    func begin() {
        guard !active else { return }
        do {
            player?.stop()
            player = nil
            func clip(_ name: String) throws -> Data {
                guard let url = Bundle.main.url(forResource: name, withExtension: "wav") else { throw CocoaError(.fileNoSuchFile) }
                return try Data(contentsOf: url)
            }
            try score.write(to: file, bowl: clip("Bowl"), interval: clip("Interval"))
            let audio = AVAudioSession.sharedInstance()
            try audio.setCategory(.playback, mode: .default)
            try audio.setActive(true)
            let track = try AVAudioPlayer(contentsOf: file)
            track.delegate = self
            player = track
            elapsed = -preparation
            saved = false
            paused = false
            startDate = Date().addingTimeInterval(preparation)
            guard track.play() else { throw CocoaError(.fileReadUnknown) }
            active = true
            UIApplication.shared.isIdleTimerDisabled = true
            schedule()
        } catch { stop(); issue = "Couldn’t play the bells. Check audio output and try again." }
    }

    private func schedule() {
        timer?.invalidate()
        guard active && !paused else { return }
        let delay = settling || age < 4 || elapsed >= end || end-elapsed < 1 || age > 299 ? 1.0/30 : 0.5
        timer = Timer.scheduledTimer(withTimeInterval: delay, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated { self?.update() }
        }
    }

    func update() {
        guard active, !paused, let player else { return }
        elapsed = max(elapsed, player.currentTime - preparation)
        schedule()
        if elapsed >= end { record() }
        if elapsed >= end + 4.5 {
            active = false
            timer?.invalidate()
            UIApplication.shared.isIdleTimerDisabled = false
        }
    }

    private func record() {
        guard !saved else { return }
        saved = true
        starts.append(startDate)
        UserDefaults.standard.set(starts, forKey: "starts")
    }

    func pause() {
        guard active, !paused else { return }
        update()
        if elapsed >= end { stop(); return }
        player?.pause()
        timer?.invalidate()
        paused = true
        UIApplication.shared.isIdleTimerDisabled = false
    }

    func resume() {
        guard paused else { return }
        try? AVAudioSession.sharedInstance().setActive(true)
        guard player?.play() == true else { issue = "Audio is unavailable. Try resuming again."; return }
        if settling { startDate = Date().addingTimeInterval(-elapsed) }
        paused = false
        schedule()
        UIApplication.shared.isIdleTimerDisabled = true
    }

    nonisolated func audioPlayerDidFinishPlaying(_ track: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor in
            guard track === self.player else { return }
            if flag { self.record() } else { self.issue = "Playback stopped unexpectedly." }
            self.stop()
        }
    }

    func stop() {
        timer?.invalidate()
        player?.stop()
        player = nil
        active = false
        paused = false
        UIApplication.shared.isIdleTimerDisabled = false
        try? FileManager.default.removeItem(at: file)
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
}
private extension Int {
    var clampedMinutes: Int { (5...60).contains(self) && self % 5 == 0 ? self : 15 }
}
