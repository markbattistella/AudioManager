//
// Project: AudioManager
// Author: Mark Battistella
// Website: https://markbattistella.com
//

#if canImport(AVFAudio) && !os(watchOS)
import AVFAudio
import Foundation

/// Plays short, bundled sound effects that may overlap, each with its own volume, without blocking the caller.
///
/// Use this for games and other high-rate effects. Unlike ``AudioFeedbackPerformer`` it keeps several voices per
/// sound, so a repeat does not cut off the one still playing, and all loading, session work and playback happen
/// on the actor rather than the calling thread.
///
/// It does not read ``AudioUserDefaultsKey/audioEffectsEnabled``; decide whether to play before calling.
public actor SoundEffectPlayer {
    /// How the shared audio session is set up on platforms that have one.
    public enum Session: Sendable {
        /// Respects the silent switch and mixes with whatever else is playing.
        case ambient

        /// Leaves the session as the app configured it.
        case unmanaged
    }

    private let voices: Int
    private let bundle: Bundle
    private let session: Session
    private var players: [String: [AVAudioPlayer]] = [:]
    private var nextVoice: [String: Int] = [:]
    private var sessionConfigured = false

    /// - Parameters:
    ///   - voices: How many copies of each sound can play at once. At least one.
    ///   - bundle: Where the sound files are.
    ///   - session: How to set up the audio session before the first sound.
    public init(voices: Int = 3, bundle: Bundle = .main, session: Session = .ambient) {
        self.voices = max(voices, 1)
        self.bundle = bundle
        self.session = session
    }

    /// Loads sounds ahead of time, so the first play has no delay.
    public func prepare(_ sounds: [any CustomSoundRepresentable]) {
        configureSessionIfNeeded()
        for sound in sounds { _ = load(sound.soundFile) }
    }

    /// Plays a sound on the next free voice, loading it first if needed.
    ///
    /// - Parameters:
    ///   - sound: The sound to play.
    ///   - volume: From 0 to 1.
    /// - Returns: `false` when the file is missing or playback could not start.
    @discardableResult
    public func play(_ sound: any CustomSoundRepresentable, volume: Float = 1) -> Bool {
        configureSessionIfNeeded()
        let file = sound.soundFile
        let pool = load(file)
        guard !pool.isEmpty else { return false }
        let key = Self.key(file)
        let index = (nextVoice[key] ?? 0) % pool.count
        nextVoice[key] = index + 1
        let player = pool[index]
        player.currentTime = 0
        player.volume = min(max(volume, 0), 1)
        return player.play()
    }

    internal func voiceCount(for sound: any CustomSoundRepresentable) -> Int {
        players[Self.key(sound.soundFile)]?.count ?? 0
    }

    private static func key(_ file: SoundFile) -> String {
        "\(file.name).\(file.extension.rawValue)"
    }

    private func load(_ file: SoundFile) -> [AVAudioPlayer] {
        let key = Self.key(file)
        if let loaded = players[key] { return loaded }
        guard let url = bundle.url(forResource: file.name, withExtension: file.extension.rawValue)
        else { return [] }
        let pool = (0..<voices).compactMap { _ -> AVAudioPlayer? in
            let player = try? AVAudioPlayer(contentsOf: url)
            player?.prepareToPlay()
            return player
        }
        players[key] = pool
        return pool
    }

    private func configureSessionIfNeeded() {
        guard !sessionConfigured else { return }
        sessionConfigured = true
        #if !os(macOS)
        guard session == .ambient else { return }
        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        #endif
    }
}
#endif
