//
// Project: AudioManager
// Author: Mark Battistella
// Website: https://markbattistella.com
//

#if os(iOS) || os(tvOS) || targetEnvironment(macCatalyst) || os(visionOS)
    import AVFAudio

    /// Caches and reuses `AVAudioPlayer` instances per sound URL.
    ///
    /// `AVAudioPlayer` is expensive to construct — each instantiation spins up a CoreAudio
    /// decode/loudness path. Since the set of sounds is small and fixed, we decode each file
    /// once, keep it alive, and rewind for replays instead of rebuilding a player every time.
    ///
    /// A cached player cannot overlap with itself: replaying while it is still playing rewinds
    /// and restarts rather than layering a second voice.
    internal final class AudioPlayerCoordinator: NSObject, @unchecked Sendable {

        internal static let shared = AudioPlayerCoordinator()

        private var cache: [URL: AVAudioPlayer] = [:]
        private let lock = NSLock()

        private override init() { super.init() }

        internal func play(url: URL) {
            lock.lock()
            var player = cache[url]
            if player == nil {
                player = try? AVAudioPlayer(contentsOf: url)
                player?.prepareToPlay()
                cache[url] = player
            }
            lock.unlock()

            guard let player else { return }
            player.currentTime = 0
            player.play()
        }
    }
#endif
