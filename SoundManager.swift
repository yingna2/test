import AVFoundation

/// 合成木鱼敲击声, 不需要任何音频文件
final class SoundManager {
    static let shared = SoundManager()
    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private var buffer: AVAudioPCMBuffer?

    private init() {
        let format = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 1)!
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: format)
        buffer = Self.makeKnockBuffer(format: format)
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        try? engine.start()
    }

    func knock() {
        guard let buffer else { return }
        if !engine.isRunning { try? engine.start() }
        player.scheduleBuffer(buffer, at: nil, options: [.interrupts])
        if !player.isPlaying { player.play() }
    }

    /// 木鱼声: 低频正弦基音加高频泛音, 快速衰减
    private static func makeKnockBuffer(format: AVAudioFormat) -> AVAudioPCMBuffer? {
        let sampleRate = format.sampleRate
        let duration = 0.35
        let frames = AVAudioFrameCount(sampleRate * duration)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames),
              let channel = buffer.floatChannelData?[0] else { return nil }
        buffer.frameLength = frames
        for i in 0..<Int(frames) {
            let t = Double(i) / sampleRate
            let envelope = exp(-t * 28)
            let fundamental = sin(2 * .pi * 196 * t)
            let harmonic = 0.45 * sin(2 * .pi * 587 * t) * exp(-t * 60)
            let click = 0.25 * sin(2 * .pi * 1568 * t) * exp(-t * 160)
            channel[i] = Float(0.85 * envelope * (fundamental + harmonic + click))
        }
        return buffer
    }
}
