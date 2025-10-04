//
//  VoiceButton.swift
//  AstroHab
//
//  Created by Aboud Fialah on 04/10/2025.
//

import UIKit
import AVFoundation

protocol VoiceButtonDelegate: AnyObject {
    func voiceButtonDidStartRecording()
    func voiceButtonDidStopRecording(audioURL: URL)
    func voiceButtonDidFailWithError(_ error: Error)
}

class VoiceButton: UIButton {
    
    // MARK: - Properties
    
    weak var delegate: VoiceButtonDelegate?
    
    private var audioRecorder: AVAudioRecorder?
    private var isRecording = false
    private var recordingStartTime: Date?
    private var audioLevelTimer: Timer?
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupButton()
        requestMicrophonePermission()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupButton()
        requestMicrophonePermission()
    }
    
    // MARK: - Setup
    
    private func setupButton() {
        backgroundColor = UIColor.systemBlue.withAlphaComponent(0.9)
        layer.cornerRadius = 30
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 4)
        layer.shadowRadius = 8
        layer.shadowOpacity = 0.3
        
        updateButtonAppearance(recording: false)
        
        let longPress = UILongPressGestureRecognizer(target: self, action: #selector(handleLongPress(_:)))
        longPress.minimumPressDuration = 0.2
        addGestureRecognizer(longPress)
    }
    
    private func requestMicrophonePermission() {
        AVAudioSession.sharedInstance().requestRecordPermission { granted in
            DispatchQueue.main.async {
                if granted {
                    print("✅ Microphone permission GRANTED")
                } else {
                    print("❌ Microphone permission DENIED")
                    self.showPermissionAlert()
                }
            }
        }
    }
    
    // MARK: - Gesture Handler
    
    @objc private func handleLongPress(_ gesture: UILongPressGestureRecognizer) {
        switch gesture.state {
        case .began:
            startRecording()
        case .ended, .cancelled, .failed:
            stopRecording()
        default:
            break
        }
    }
    
    // MARK: - Recording
    
    private func startRecording() {
        guard !isRecording else {
            print("⚠️ Already recording")
            return
        }
        
        // Check permission
        switch AVAudioSession.sharedInstance().recordPermission {
        case .granted:
            print("✅ Permission granted")
        case .denied:
            print("❌ Permission denied")
            showPermissionAlert()
            return
        case .undetermined:
            print("⚠️ Permission undetermined")
            requestMicrophonePermission()
            return
        @unknown default:
            print("⚠️ Unknown permission state")
            return
        }
        
        // Configure audio session
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(.record, mode: .default)
            try audioSession.setActive(true)
            print("✅ Audio session configured for recording")
        } catch {
            print("❌ Audio session setup failed: \(error.localizedDescription)")
            delegate?.voiceButtonDidFailWithError(error)
            return
        }
        
        // Create file URL
        let fileName = "recording_\(UUID().uuidString).m4a"
        let audioURL = getDocumentsDirectory().appendingPathComponent(fileName)
        
        print("📁 Will record to: \(audioURL.path)")
        
        // Delete if exists
        try? FileManager.default.removeItem(at: audioURL)
        
        // Simple, guaranteed-working settings
        let settings: [String: Any] = [
            AVFormatIDKey: kAudioFormatMPEG4AAC,
            AVSampleRateKey: 44100.0,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        
        print("🎛️ Settings: \(settings)")
        
        do {
            // Create recorder
            audioRecorder = try AVAudioRecorder(url: audioURL, settings: settings)
            
            guard let recorder = audioRecorder else {
                print("❌ Recorder is nil after creation")
                return
            }
            
            recorder.delegate = self
            recorder.isMeteringEnabled = true
            
            print("✅ Recorder created successfully")
            
            // Prepare
            let prepareSuccess = recorder.prepareToRecord()
            print("📋 Prepare result: \(prepareSuccess)")
            
            if !prepareSuccess {
                print("❌ prepareToRecord() returned false")
                
                // Try without prepare
                print("🔄 Attempting to record without prepare...")
            }
            
            // Start recording
            let recordSuccess = recorder.record()
            print("🎙️ record() result: \(recordSuccess)")
            
            if !recordSuccess {
                print("❌ record() returned false")
                delegate?.voiceButtonDidFailWithError(
                    NSError(domain: "Recording", code: -1,
                           userInfo: [NSLocalizedDescriptionKey: "Failed to start recording"])
                )
                return
            }
            
            isRecording = true
            recordingStartTime = Date()
            updateButtonAppearance(recording: true)
            startPulseAnimation()
            delegate?.voiceButtonDidStartRecording()
            
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()
            
            print("✅ Recording started!")
            
            // Monitor levels
            startAudioLevelMonitoring()
            
        } catch let error as NSError {
            print("❌ Recorder creation failed:")
            print("   Error: \(error.localizedDescription)")
            print("   Domain: \(error.domain)")
            print("   Code: \(error.code)")
            print("   UserInfo: \(error.userInfo)")
            delegate?.voiceButtonDidFailWithError(error)
        }
    }
    
    private func stopRecording() {
        guard let recorder = audioRecorder, isRecording else {
            print("⚠️ Not recording or recorder is nil")
            return
        }
        
        audioLevelTimer?.invalidate()
        audioLevelTimer = nil
        
        // Check duration
        if let startTime = recordingStartTime {
            let duration = Date().timeIntervalSince(startTime)
            print("⏱️ Recording duration: \(duration) seconds")
            
            if duration < 0.5 {
                print("⚠️ Recording too short, cancelling")
                recorder.stop()
                recorder.deleteRecording()
                
                // IMPORTANT: Reset audio session
                try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
                
                resetRecordingState()
                showShortRecordingAlert()
                return
            }
        }
        
        let audioURL = recorder.url
        print("🛑 Stopping recorder...")
        recorder.stop()
        
        // CRITICAL: Deactivate recording session to allow playback
        do {
            try AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
            print("✅ Recording audio session deactivated - playback now available")
        } catch {
            print("⚠️ Could not deactivate recording session: \(error)")
        }
        
        // Wait for file
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            guard let self = self else { return }
            
            // Check file
            let fileManager = FileManager.default
            guard fileManager.fileExists(atPath: audioURL.path) else {
                print("❌ File does not exist at path!")
                self.resetRecordingState()
                self.delegate?.voiceButtonDidFailWithError(
                    NSError(domain: "Recording", code: -2,
                           userInfo: [NSLocalizedDescriptionKey: "Recording file not found"])
                )
                return
            }
            
            do {
                let attributes = try fileManager.attributesOfItem(atPath: audioURL.path)
                let fileSize = attributes[.size] as? Int64 ?? 0
                print("📊 File size: \(fileSize) bytes")
                
                if fileSize < 1000 {
                    print("❌ File too small!")
                    try? fileManager.removeItem(at: audioURL)
                    self.resetRecordingState()
                    self.delegate?.voiceButtonDidFailWithError(
                        NSError(domain: "Recording", code: -3,
                               userInfo: [NSLocalizedDescriptionKey: "Recording file too small - microphone may not be working"])
                    )
                    return
                }
                
                print("✅ Recording saved successfully!")
                
            } catch {
                print("❌ Error checking file: \(error)")
            }
            
            self.resetRecordingState()
            self.delegate?.voiceButtonDidStopRecording(audioURL: audioURL)
            
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()
            
            self.showSavedConfirmation()
        }
    }
    
    private func startAudioLevelMonitoring() {
        audioLevelTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] timer in
            guard let self = self, self.isRecording, let recorder = self.audioRecorder else {
                timer.invalidate()
                return
            }
            recorder.updateMeters()
            let avgPower = recorder.averagePower(forChannel: 0)
            let peakPower = recorder.peakPower(forChannel: 0)
            let isRecording = recorder.isRecording
            print("🎚️ Avg: \(String(format: "%.1f", avgPower))dB | Peak: \(String(format: "%.1f", peakPower))dB | Active: \(isRecording)")
        }
    }
    
    private func resetRecordingState() {
        audioRecorder = nil
        isRecording = false
        recordingStartTime = nil
        audioLevelTimer?.invalidate()
        audioLevelTimer = nil
        updateButtonAppearance(recording: false)
        stopPulseAnimation()
    }
    
    // MARK: - UI Updates
    
    private func updateButtonAppearance(recording: Bool) {
        let config = UIImage.SymbolConfiguration(pointSize: 28, weight: .bold)
        let iconName = recording ? "stop.fill" : "mic.fill"
        let image = UIImage(systemName: iconName, withConfiguration: config)
        setImage(image, for: .normal)
        tintColor = .white
        
        backgroundColor = recording ?
            UIColor.systemRed.withAlphaComponent(0.9) :
            UIColor.systemBlue.withAlphaComponent(0.9)
    }
    
    private func startPulseAnimation() {
        let pulseAnimation = CABasicAnimation(keyPath: "transform.scale")
        pulseAnimation.duration = 0.8
        pulseAnimation.fromValue = 1.0
        pulseAnimation.toValue = 1.15
        pulseAnimation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        pulseAnimation.autoreverses = true
        pulseAnimation.repeatCount = .infinity
        layer.add(pulseAnimation, forKey: "pulse")
    }
    
    private func stopPulseAnimation() {
        layer.removeAnimation(forKey: "pulse")
    }
    
    private func showSavedConfirmation() {
        let checkmark = UIImageView(image: UIImage(systemName: "checkmark.circle.fill"))
        checkmark.tintColor = .systemGreen
        checkmark.frame = CGRect(x: bounds.width - 20, y: -5, width: 25, height: 25)
        checkmark.alpha = 0
        addSubview(checkmark)
        
        UIView.animate(withDuration: 0.3, animations: {
            checkmark.alpha = 1
        }) { _ in
            UIView.animate(withDuration: 0.3, delay: 1.0, options: [], animations: {
                checkmark.alpha = 0
            }) { _ in
                checkmark.removeFromSuperview()
            }
        }
    }
    
    private func showPermissionAlert() {
        guard let viewController = window?.rootViewController else { return }
        
        let alert = UIAlertController(
            title: "Microphone Access Required",
            message: "Please enable microphone access in Settings to use voice features.",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Settings", style: .default) { _ in
            if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(settingsURL)
            }
        })
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        viewController.present(alert, animated: true)
    }
    
    private func showShortRecordingAlert() {
        guard let viewController = window?.rootViewController else { return }
        
        let alert = UIAlertController(
            title: "Recording Too Short",
            message: "Please hold the button for at least 0.5 seconds.",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        
        viewController.present(alert, animated: true)
    }
    
    // MARK: - Helper
    
    private func getDocumentsDirectory() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
}

// MARK: - AVAudioRecorderDelegate

extension VoiceButton: AVAudioRecorderDelegate {
    
    func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
        print("🏁 Recording finished - Success: \(flag)")
        if !flag {
            print("❌ Recording was unsuccessful")
        }
    }
    
    func audioRecorderEncodeErrorDidOccur(_ recorder: AVAudioRecorder, error: Error?) {
        if let error = error {
            print("❌ Encode error: \(error.localizedDescription)")
            delegate?.voiceButtonDidFailWithError(error)
        }
    }
}
