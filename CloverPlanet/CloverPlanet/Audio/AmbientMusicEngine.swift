import AVFoundation

/// Procedural Lydian/pentatonic pad. Samples never touch disk.
final class AmbientMusicEngine {
    private let engine = AVAudioEngine()
    private let eq = AVAudioUnitEQ(numberOfBands: 1)
    private let chimePlayer = AVAudioPlayerNode()
    private var padNode: AVAudioSourceNode?
    private let padState = PadState()
    private var didConnect = false
    private var running = false
    private var enabled = true
    private var volume: Float = 0.55
    private var sceneActive = true
    private var format: AVAudioFormat?

    private final class PadState: @unchecked Sendable {
        var p1: Double = 0
        var p2: Double = 0
        var p3: Double = 0
        var p4: Double = 0
        var lfo: Double = 0
        var clock: Double = 0
        var nextBell: Double = 11
        var bellAmp: Double = 0
        var bellPhase: Double = 0
        var chimeAmp: Double = 0
        var chimePhase: Double = 0
    }

    func setEnabled(_ on: Bool) {
        enabled = on
        syncRunning()
    }

    func setVolume(_ value: Float) {
        volume = max(0, min(1, value))
        if running {
            engine.mainMixerNode.outputVolume = volume
        }
    }

    func handleSceneActive(_ active: Bool) {
        sceneActive = active
        syncRunning()
    }

    func playFindChime() {
        guard running else { return }
        padState.chimeAmp = 0.22
        padState.chimePhase = 0
    }

    func shutdown() {
        enabled = false
        sceneActive = false
        stopEngine()
    }

    private func syncRunning() {
        if enabled && sceneActive {
            startEngine()
        } else {
            stopEngine()
        }
    }

    private func startEngine() {
        if running { return }
        do {
            try setupIfNeeded()
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
            engine.mainMixerNode.outputVolume = volume
            try engine.start()
            running = true
        } catch {
            running = false
        }
    }

    private func stopEngine() {
        if engine.isRunning {
            engine.stop()
        }
        running = false
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    private func setupIfNeeded() throws {
        if didConnect { return }

        let session = AVAudioSession.sharedInstance()
        let sampleRate = session.sampleRate > 0 ? session.sampleRate : 44_100
        guard let fmt = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 2) else {
            throw NSError(domain: "CloverPlanet.Audio", code: 1)
        }
        format = fmt

        let state = padState
        let node = AVAudioSourceNode(format: fmt) { _, _, frameCount, ablPointer in
            let abl = UnsafeMutableAudioBufferListPointer(ablPointer)
            let frames = Int(frameCount)
            let sr = fmt.sampleRate
            let f1 = 174.61
            let f2 = 220.47
            let f3 = 261.63
            let f4 = 369.99
            let twoPi = Double.pi * 2

            for i in 0..<frames {
                state.clock += 1 / sr
                state.lfo += (0.07 * twoPi) / sr
                let drift = 0.72 + 0.28 * sin(state.lfo)
                let lp = 0.82 + 0.18 * sin(state.lfo * 0.37)

                state.p1 += twoPi * f1 / sr
                state.p2 += twoPi * f2 / sr
                state.p3 += twoPi * f3 / sr
                state.p4 += twoPi * f4 / sr
                if state.p1 > twoPi { state.p1 -= twoPi }
                if state.p2 > twoPi { state.p2 -= twoPi }
                if state.p3 > twoPi { state.p3 -= twoPi }
                if state.p4 > twoPi { state.p4 -= twoPi }

                func tri(_ p: Double) -> Double {
                    let w = p / twoPi
                    return 4 * abs(w - floor(w + 0.5)) - 1
                }

                let pad =
                    0.38 * sin(state.p1) +
                    0.12 * tri(state.p1) +
                    0.34 * sin(state.p2) +
                    0.10 * tri(state.p2) +
                    0.12 * sin(state.p3) +
                    0.04 * sin(state.p4)

                if state.clock >= state.nextBell {
                    state.bellAmp = 0.09
                    state.bellPhase = 0
                    state.nextBell = state.clock + 9 + Double(i % 7)
                }
                state.bellPhase += twoPi * 523.25 / sr
                let bell = sin(state.bellPhase) * state.bellAmp
                state.bellAmp *= 0.9994

                state.chimePhase += twoPi * 784.0 / sr
                let chime = sin(state.chimePhase) * state.chimeAmp
                state.chimeAmp *= 0.9991

                var sample = (pad * drift + bell + chime) * 0.18 * lp
                if sample > 1 { sample = 1 }
                if sample < -1 { sample = -1 }
                let s = Float(sample)

                for buf in abl {
                    guard let ptr = buf.mData?.assumingMemoryBound(to: Float.self) else { continue }
                    ptr[i] = s
                }
            }
            return noErr
        }
        padNode = node

        let band = eq.bands[0]
        band.filterType = .lowPass
        band.frequency = 1200
        band.bandwidth = 1.0
        band.gain = 0
        band.bypass = false

        engine.attach(node)
        engine.attach(eq)
        engine.attach(chimePlayer)
        engine.connect(node, to: eq, format: fmt)
        engine.connect(eq, to: engine.mainMixerNode, format: fmt)
        engine.connect(chimePlayer, to: engine.mainMixerNode, format: fmt)
        didConnect = true
    }
}
