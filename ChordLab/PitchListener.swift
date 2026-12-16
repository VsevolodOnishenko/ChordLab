import AVFoundation
import ChordLabCore
import Observation

/// Listens to the microphone while the tuner is open and publishes the heard frequency.
@MainActor @Observable
final class PitchListener {
    enum Access { case undetermined, denied, granted }

    private(set) var access = Access.undetermined
    /// Last heard frequency in hertz; `nil` once nothing was heard for 0.5 seconds.
    private(set) var frequency: Double?

    @ObservationIgnored private var engine: AVAudioEngine?
    @ObservationIgnored private var isWanted = false
    @ObservationIgnored private var lastHeard = Date.distantPast
    @ObservationIgnored private var expiryTask: Task<Void, Never>?

    nonisolated private static let blockSize: AVAudioFrameCount = 4096
    private static let holdTime: TimeInterval = 0.5

    /// Asks for microphone access if needed, then starts listening.
    func start() async {
        isWanted = true
        switch AVAudioApplication.shared.recordPermission {
        case .granted: access = .granted
        case .denied: access = .denied
        default:
            access = await AVAudioApplication.requestRecordPermission() ? .granted : .denied
        }
        guard isWanted, access == .granted, engine == nil else { return }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, options: .defaultToSpeaker)
            try session.setActive(true)
            let engine = AVAudioEngine()
            let input = engine.inputNode
            let sampleRate = input.outputFormat(forBus: 0).sampleRate
            guard sampleRate > 0 else { return stop() }
            Self.installTap(on: input, sampleRate: sampleRate) { [weak self] frequency in
                Task { @MainActor in self?.publish(frequency) }
            }
            try engine.start()
            self.engine = engine
            expiryTask = Task {
                while !Task.isCancelled {
                    try? await Task.sleep(for: .milliseconds(100))
                    if Date.now.timeIntervalSince(lastHeard) > Self.holdTime { frequency = nil }
                }
            }
        } catch {
            // shortcut: a failed start looks like silence; show an error once it matters.
            stop()
        }
    }

    /// Stops listening and gives the audio session back to chord playback.
    func stop() {
        isWanted = false
        expiryTask?.cancel()
        expiryTask = nil
        engine?.inputNode.removeTap(onBus: 0)
        engine?.stop()
        engine = nil
        frequency = nil
        try? AVAudioSession.sharedInstance().setCategory(.playback)
    }

    private func publish(_ heard: Double?) {
        guard engine != nil, let heard else { return }
        frequency = heard
        lastHeard = .now
    }

    /// Built outside the main actor: the tap block runs on the audio thread.
    nonisolated private static func installTap(
        on input: AVAudioInputNode, sampleRate: Double,
        onResult: @escaping @Sendable (Double?) -> Void
    ) {
        let analyzer = WindowAnalyzer(sampleRate: sampleRate, onResult: onResult)
        input.installTap(onBus: 0, bufferSize: blockSize, format: nil) { buffer, _ in
            guard let channel = buffer.floatChannelData?[0] else { return }
            analyzer.append(Array(UnsafeBufferPointer(start: channel, count: Int(buffer.frameLength))))
        }
    }
}

/// Keeps the latest 4096 samples and analyzes them one window at a time.
// @unchecked Sendable is safe: `window` and `isBusy` are only touched on `stateQueue`,
// and the detector runs on `workQueue` with its own copy of the samples.
nonisolated private final class WindowAnalyzer: @unchecked Sendable {
    private static let windowSize = 4096

    private let detector: PitchDetector
    private let onResult: @Sendable (Double?) -> Void
    private let stateQueue = DispatchQueue(label: "WindowAnalyzer.state")
    private let workQueue = DispatchQueue(label: "WindowAnalyzer.work")
    private var window: [Float] = []
    private var isBusy = false

    init(sampleRate: Double, onResult: @escaping @Sendable (Double?) -> Void) {
        detector = PitchDetector(sampleRate: sampleRate)
        self.onResult = onResult
    }

    /// Adds samples; starts an analysis unless one is running, so stale windows are skipped.
    func append(_ samples: [Float]) {
        stateQueue.async { [self] in
            window.append(contentsOf: samples)
            if window.count > Self.windowSize { window.removeFirst(window.count - Self.windowSize) }
            guard window.count == Self.windowSize, !isBusy else { return }
            isBusy = true
            let snapshot = window
            workQueue.async { [self] in
                let frequency = detector.frequency(of: snapshot)
                stateQueue.async { self.isBusy = false }
                onResult(frequency)
            }
        }
    }
}
