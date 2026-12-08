//
// Project: AudioManager
// Author: Mark Battistella
// Website: https://markbattistella.com
//

import Foundation
import Testing

@testable import AudioManager

private struct Effect: CustomSoundRepresentable {
    let name: String
    var soundFile: SoundFile { SoundFile(name: name, extension: .wav) }
}

@Suite
struct SoundEffectPlayerTests {
    @Test("Preparing loads the requested number of voices")
    func voices() async {
        let player = SoundEffectPlayer(voices: 4, bundle: .module, session: .unmanaged)
        await player.prepare([Effect(name: "blip")])
        #expect(await player.voiceCount(for: Effect(name: "blip")) == 4)
    }

    @Test("There is always at least one voice")
    func atLeastOneVoice() async {
        let player = SoundEffectPlayer(voices: 0, bundle: .module, session: .unmanaged)
        await player.prepare([Effect(name: "blip")])
        #expect(await player.voiceCount(for: Effect(name: "blip")) == 1)
    }

    @Test("A missing file is skipped, not a crash")
    func missingFile() async {
        let player = SoundEffectPlayer(bundle: .module, session: .unmanaged)
        #expect(await player.play(Effect(name: "nothing")) == false)
    }
}
