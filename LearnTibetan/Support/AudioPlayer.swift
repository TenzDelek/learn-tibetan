import AVFoundation
import TibetanCore
import Observation

/// Plays the bundled recordings.
@Observable
final class AudioPlayer {
    enum Speed { case normal, slow }

    private let files: ContentFiles
    private var player: AVAudioPlayer?
    private var sessionConfigured = false

    init(files: ContentFiles) {
        self.files = files
    }

    func hasAudio(for itemID: String) -> Bool {
        files.hasAudio(for: itemID)
    }

    func hasSpelling(for itemID: String) -> Bool {
        files.hasAudio(for: itemID, .spelling)
    }

    /// Plays an item. For slow speed a separate slow recording is used when one exists;
    /// otherwise the normal recording is played back at a reduced rate.
    func play(_ itemID: String, speed: Speed = .normal) {
        switch speed {
        case .normal:
            play(files.audioURL(for: itemID), rate: 1)
        case .slow where files.hasAudio(for: itemID, .slow):
            play(files.audioURL(for: itemID, .slow), rate: 1)
        case .slow:
            play(files.audioURL(for: itemID), rate: 0.7)
        }
    }

    func playSpelling(_ itemID: String) {
        play(files.audioURL(for: itemID, .spelling), rate: 1)
    }

    func stop() {
        player?.stop()
    }

    private func play(_ url: URL, rate: Float) {
        guard FileManager.default.fileExists(atPath: url.path) else { return }
        configureSessionIfNeeded()
        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.enableRate = true
            player.rate = rate
            player.play()
            self.player = player
        } catch {
            // A recording that cannot be decoded is a content problem; the lesson carries on
            // without sound rather than interrupting the learner.
            self.player = nil
        }
    }

    private func configureSessionIfNeeded() {
        guard !sessionConfigured else { return }
        sessionConfigured = true
        // Lesson audio is the point of the app, so it plays even with the ring switch on silent.
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio)
    }
}
