import Accelerate
import Foundation

/// Finds the fundamental frequency of a sound (YIN with parabolic interpolation).
public struct PitchDetector: Sendable {
    private let sampleRate: Double

    private static let minFrequency = 40.0
    private static let maxFrequency = 2000.0
    private static let threshold: Float = 0.15
    private static let minRMS: Float = 0.005

    public init(sampleRate: Double) {
        self.sampleRate = sampleRate
    }

    /// The fundamental in hertz, or `nil` for silence, noise or a pitch outside 40–2000 Hz.
    public func frequency(of samples: [Float]) -> Double? {
        let count = samples.count
        let tauMin = 2
        let tauMax = min(Int(sampleRate / Self.minFrequency) + 1, count / 2)
        guard tauMax > tauMin + 1 else { return nil }
        let window = count - tauMax

        let energy = samples.reduce(Float(0)) { $0 + $1 * $1 }
        guard (energy / Float(count)).squareRoot() >= Self.minRMS else { return nil }

        // Difference function, then cumulative mean normalisation.
        var cmnd = [Float](repeating: 1, count: tauMax + 1)
        var runningSum: Float = 0
        // d(tau) = sum x[i]^2 + sum x[i+tau]^2 - 2 sum x[i] x[i+tau]; squares via prefix sums.
        var prefix = [Double](repeating: 0, count: count + 1)
        for i in 0..<count { prefix[i + 1] = prefix[i] + Double(samples[i] * samples[i]) }
        samples.withUnsafeBufferPointer { s in
            for tau in 1...tauMax {
                var cross: Float = 0
                vDSP_dotpr(s.baseAddress!, 1, s.baseAddress! + tau, 1, &cross, vDSP_Length(window))
                let squares = prefix[window] + (prefix[window + tau] - prefix[tau])
                let d = max(Float(squares - 2 * Double(cross)), 0)
                runningSum += d
                cmnd[tau] = runningSum > 0 ? d * Float(tau) / runningSum : 1
            }
        }

        // First dip below the threshold, followed down to its local minimum.
        var tau = tauMin
        while tau < tauMax {
            if cmnd[tau] < Self.threshold {
                while tau + 1 < tauMax, cmnd[tau + 1] < cmnd[tau] { tau += 1 }
                let frequency = sampleRate / refinedLag(cmnd, at: tau)
                return (Self.minFrequency...Self.maxFrequency).contains(frequency) ? frequency : nil
            }
            tau += 1
        }
        return nil
    }

    private func refinedLag(_ values: [Float], at tau: Int) -> Double {
        guard tau > 1, tau + 1 < values.count else { return Double(tau) }
        let a = Double(values[tau - 1]), b = Double(values[tau]), c = Double(values[tau + 1])
        let denominator = a - 2 * b + c
        guard denominator > 0 else { return Double(tau) }
        return Double(tau) + (a - c) / (2 * denominator)
    }
}

/// The nearest note to a frequency and how far off it is.
public struct NoteReading: Equatable, Sendable {
    public let pitchClass: PitchClass
    /// Scientific octave: A4 is the A above middle C (C4).
    public let octave: Int
    /// From -50 (inclusive) to +50 (exclusive).
    public let cents: Double

    /// `nil` when `frequency` or `referenceA4` is not positive.
    public init?(frequency: Double, referenceA4: Double = 440) {
        guard frequency > 0, referenceA4 > 0 else { return nil }
        let semitones = 12 * log2(frequency / referenceA4)
        // The small margin keeps an exact halfway pitch on the upper note despite float error.
        let nearest = (semitones + 0.5 + 1e-9).rounded(.down)
        let midi = 69 + Int(nearest)
        pitchClass = PitchClass(rawValue: ((midi % 12) + 12) % 12)!
        octave = Int((Double(midi) / 12).rounded(.down)) - 1
        cents = min(max((semitones - nearest) * 100, -50), 49.999_999_999)
    }
}
