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

    /// Stops the previous chord and plays this one for 1.5 seconds.
    func play(_ chord: DiatonicChord) {
        if !engine.isRunning {
            // shortcut: if the engine cannot start, the tap is silent; show an error once sound matters more.
            try? engine.start()
        }
        release()
        soundingNotes = chord.midiNotes.map(UInt8.init)
        for note in soundingNotes {
            sampler.startNote(note, withVelocity: 90, onChannel: 0)
        }
        releaseTask = Task {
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
