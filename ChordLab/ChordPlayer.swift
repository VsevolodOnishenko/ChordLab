import AVFoundation
import ChordLabCore

/// Plays a chord for a moment through the system's built-in sampler sound.
final class ChordPlayer {
    private let engine = AVAudioEngine()
    private let sampler = AVAudioUnitSampler()
    private var soundingNotes: [UInt8] = []
    private var releaseTask: Task<Void, Never>?
    /// Kept apart from `releaseTask`, so `play` cannot drop it and leave a strum running after `release()`.
    private var strumTask: Task<Void, Never>?
    private let clickPlayer = AVAudioPlayerNode()
    private let clickFormat = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 1)!
    private lazy var normalClick = Self.makeClick(frequency: 1000, amplitude: 0.5, format: clickFormat)
    private lazy var accentClick = Self.makeClick(frequency: 1500, amplitude: 0.9, format: clickFormat)

    init() {
        engine.attach(sampler)
        engine.connect(sampler, to: engine.mainMixerNode, format: nil)
        engine.attach(clickPlayer)
        engine.connect(clickPlayer, to: engine.mainMixerNode, format: clickFormat)
        // .playback so chords are heard even with the silent switch on.
        try? AVAudioSession.sharedInstance().setCategory(.playback)
    }

    /// Stops the previous sound and plays these notes for 1.5 seconds, together or strummed from the lowest.
    func play(notes: [Int], strum: Bool) {
        hold(notes: notes, strum: strum)
        releaseTask = Task {
            try? await Task.sleep(for: .seconds(1.5))
            guard !Task.isCancelled else { return }
            release()
        }
    }

    /// Stops the previous sound and plays these notes until `release()`, together or strummed from the lowest.
    func hold(notes: [Int], strum: Bool) {
        startEngine()
        release()
        soundingNotes = notes.map(UInt8.init)
        let sounding = soundingNotes
        if strum {
            strumTask = Task {
                for note in sounding {
                    sampler.startNote(note, withVelocity: 90, onChannel: 0)
                    try? await Task.sleep(for: .milliseconds(30))
                    guard !Task.isCancelled else { return }
                }
            }
        } else {
            for note in sounding { sampler.startNote(note, withVelocity: 90, onChannel: 0) }
        }
    }

    /// Plays a short metronome click; the first beat of a bar is higher and louder.
    func click(accent: Bool) {
        startEngine()
        let buffer = accent ? accentClick : normalClick
        clickPlayer.scheduleBuffer(buffer, at: nil, options: .interrupts)
        if !clickPlayer.isPlaying { clickPlayer.play() }
    }

    func release() {
        releaseTask?.cancel()
        strumTask?.cancel()
        for note in soundingNotes {
            sampler.stopNote(note, onChannel: 0)
        }
        soundingNotes = []
    }

    private func startEngine() {
        if !engine.isRunning {
            // shortcut: if the engine cannot start, the tap is silent; show an error once sound matters more.
            try? engine.start()
        }
    }

    /// A 30 ms sine burst with a fast decay.
    private static func makeClick(frequency: Double, amplitude: Float, format: AVAudioFormat) -> AVAudioPCMBuffer {
        let frames = AVAudioFrameCount(format.sampleRate * 0.03)
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames)!
        buffer.frameLength = frames
        let samples = buffer.floatChannelData![0]
        for i in 0..<Int(frames) {
            let t = Double(i) / format.sampleRate
            samples[i] = amplitude * Float(sin(2 * .pi * frequency * t) * exp(-t * 150))
        }
        return buffer
    }
}
