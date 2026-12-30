import AVFoundation
import Foundation

/// 極輕量的音效播放器：預載 4 個 CC0 WAV，使用 .ambient 類別所以會尊重靜音鍵。
final class SoundPlayer {
    static let shared = SoundPlayer()

    enum Effect: String, CaseIterable {
        case tap, pick, pop, success
    }

    private var players: [String: AVAudioPlayer] = [:]

    private init() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)

        for effect in Effect.allCases {
            guard let url = Bundle.main.url(forResource: effect.rawValue, withExtension: "wav") else { continue }
            if let player = try? AVAudioPlayer(contentsOf: url) {
                player.prepareToPlay()
                players[effect.rawValue] = player
            }
        }
    }

    func play(_ effect: Effect) {
        guard let player = players[effect.rawValue] else { return }
        player.currentTime = 0
        player.play()
    }
}
