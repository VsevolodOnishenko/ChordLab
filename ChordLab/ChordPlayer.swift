import AVFoundation
import ChordLabCore

/// Plays a chord for a moment through the system's built-in sampler sound.
final class ChordPlayer {
    private let engine = AVAudioEngine()
    private let sampler = AVAudioUnitSampler()
    private var soundingNotes: [UInt8] = []
    private var releaseTask: Task<Void, Never>?

    init() {
        engine.attach(sampler)
        engine.connect(sampler, to: engine.mainMixerNode, format: nil)
        // .playback so chords are heard even with the silent switch on.
        try? AVAudioSession.sharedInstance().setCategory(.playback)
    }

    /// Stops the previous sound and plays these notes for 1.5 seconds, together or strummed from the lowest.
    func play(notes: [Int], strum: Bool) {
        if !engine.isRunning {
            // shortcut: if the engine cannot start, the tap is silent; show an error once sound matters more.
            try? engine.start()
        }
        release()
        soundingNotes = notes.map(UInt8.init)
        let sounding = soundingNotes
        if !strum {
            for note in sounding { sampler.startNote(note, withVelocity: 90, onChannel: 0) }
        }
        releaseTask = Task {
            if strum {
                for note in sounding {
                    sampler.startNote(note, withVelocity: 90, onChannel: 0)
                    try? await Task.sleep(for: .milliseconds(30))
                    guard !Task.isCancelled else { return }
                }
            }
            try? await Task.sleep(for: .seconds(1.5))
            guard !Task.isCancelled else { return }
            release()
        }
    }

    private func release() {
        releaseTask?.cancel()
        for note in soundingNotes {
            sampler.stopNote(note, onChannel: 0)
        }
        soundingNotes = []
    }
}
