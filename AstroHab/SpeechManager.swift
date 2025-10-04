//
//  SpeechManager.swift
//  AstroHab
//
//  Created by Aboud Fialah on 04/10/2025.
//

import AVFoundation

protocol SpeechManagerDelegate: AnyObject {
    func speechDidStart()
    func speechDidFinish()
}

class SpeechManager: NSObject {
    
    // MARK: - Singleton
    
    static let shared = SpeechManager()
    
    // MARK: - Properties
    
    weak var delegate: SpeechManagerDelegate?
    private let synthesizer = AVSpeechSynthesizer()
    
    var isSpeaking: Bool {
        return synthesizer.isSpeaking
    }
    
    // MARK: - Initialization
    
    private override init() {
        super.init()
        synthesizer.delegate = self
        configureAudioSession()
    }
    
    // MARK: - Audio Session
    
    private func configureAudioSession() {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
            print("✅ Speech audio session configured")
        } catch {
            print("❌ Failed to configure speech audio session: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Public Methods
    
    func speak(_ text: String, delay: TimeInterval = 0) {
        // Stop any current speech
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        
        // FORCE audio session for playback
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
            print("✅ Playback audio session activated")
        } catch {
            print("❌ Failed to activate playback session: \(error)")
        }
        
        // Wait for delay if specified
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            guard let self = self else { return }
            
            let utterance = AVSpeechUtterance(string: text)
            utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
            utterance.rate = 0.5
            utterance.pitchMultiplier = 1.1
            utterance.volume = 1.0
            
            print("🗣️ Speaking: \(text.prefix(50))...")
            
            self.synthesizer.speak(utterance)
        }
    }
    
    func stop() {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
            print("🛑 Speech stopped")
        }
    }
    
    func pause() {
        if synthesizer.isSpeaking {
            synthesizer.pauseSpeaking(at: .immediate)
            print("⏸️ Speech paused")
        }
    }
    
    func resume() {
        if synthesizer.isPaused {
            synthesizer.continueSpeaking()
            print("▶️ Speech resumed")
        }
    }
}

// MARK: - AVSpeechSynthesizerDelegate

extension SpeechManager: AVSpeechSynthesizerDelegate {
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        print("🎤 Speech started")
        delegate?.speechDidStart()
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        print("✅ Speech finished")
        delegate?.speechDidFinish()
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didPause utterance: AVSpeechUtterance) {
        print("⏸️ Speech paused")
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didContinue utterance: AVSpeechUtterance) {
        print("▶️ Speech continued")
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        print("❌ Speech cancelled")
        delegate?.speechDidFinish()
    }
}
