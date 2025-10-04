//
//  ARViewController.swift
//  AstroHab
//
//  Created by Aboud Fialah on 03/10/2025.
//

import UIKit
import SceneKit
import ARKit

class ARViewController: UIViewController {
    
    // MARK: - Properties
    
    private var sceneView: ARSCNView!
    private let robotView = RobotView()
    private let chatBoxView = ChatBoxView()
    private let voiceButton = VoiceButton()
    private let objectMenu = ObjectMenuView()
    private var controlPanel: UIView!
    
    // Educational Mode
    private let educationButton = EducationButton()
    private let educationInfoView = EducationInfoView()
    private var isEducationalModeActive = false
    
    // Astro chat for voice responses
    private let astroChatView = AstroChatView()
    
    // Control buttons
    private var deleteButton: UIButton!
    private var scaleUpButton: UIButton!
    private var scaleDownButton: UIButton!
    private var resetButton: UIButton!
    
    private var isTutorialMode = true
    private var selectedObjectName: String?
    
    // Helper classes
    private var objectPlacer: ARObjectPlacer?
    
    // Gesture recognizers
    private var panGesture: UIPanGestureRecognizer!
    private var pinchGesture: UIPinchGestureRecognizer!
    private var rotationGesture: UIRotationGestureRecognizer!
    
    // Dialogue system
    private var dialogues: [String] = [
        "Hi, I am Astro! Your AI guide to exploring the wonders of space.",
        "Welcome to AstroHab – an educational app that brings NASA habitats and spaceships to life. No prior knowledge needed – I'll guide you step by step!",
        "Explore, experiment, and build your own virtual space habitats with me. Get ready to launch your journey into space!"
    ]
    
    private var currentDialogueIndex = 0
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupARScene()
        setupHelpers()
        setupRobot()
        setupChatBox()
        setupVoiceButton()
        setupObjectMenu()
        setupControlPanel()
        setupAstroChat()
        setupEducationButton()
        setupEducationInfoView()
        setupSpeechManager()
        showCurrentDialogue()
        
        
        // Voice button, object menu, control panel, and education button are hidden initially
        voiceButton.alpha = 0
        objectMenu.alpha = 0
        controlPanel.alpha = 0
        educationButton.alpha = 0
        
        // Astro chat is completely hidden initially
        astroChatView.isHidden = true
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        startARSession()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        sceneView.session.pause()
        SpeechManager.shared.stop()
    }
    
    // MARK: - Setup
    
    private func setupARScene() {
        sceneView = ARSCNView(frame: view.bounds)
        sceneView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        sceneView.delegate = self
        sceneView.showsStatistics = false
        sceneView.scene = SCNScene()
        sceneView.autoenablesDefaultLighting = true
        view.addSubview(sceneView)
    }
    
    private func setupHelpers() {
        objectPlacer = ARObjectPlacer(sceneView: sceneView)
        
        // Setup tap gesture for placing objects
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handlePlacementTap(_:)))
        sceneView.addGestureRecognizer(tapGesture)
        
        // Setup gestures for manipulation
        setupGestures()
    }
    
    private func setupGestures() {
        // Pan gesture for moving objects
        panGesture = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        panGesture.delegate = self
        sceneView.addGestureRecognizer(panGesture)
        
        // Pinch gesture for scaling
        pinchGesture = UIPinchGestureRecognizer(target: self, action: #selector(handlePinch(_:)))
        pinchGesture.delegate = self
        sceneView.addGestureRecognizer(pinchGesture)
        
        // Rotation gesture
        rotationGesture = UIRotationGestureRecognizer(target: self, action: #selector(handleRotation(_:)))
        rotationGesture.delegate = self
        sceneView.addGestureRecognizer(rotationGesture)
    }
    
    private func startARSession() {
        let configuration = ARWorldTrackingConfiguration()
        configuration.planeDetection = [.horizontal, .vertical]
        sceneView.session.run(configuration)
    }
    
    private func setupRobot() {
        robotView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(robotView)
        
        NSLayoutConstraint.activate([
            robotView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 10),
            robotView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            robotView.widthAnchor.constraint(equalToConstant: 140),
            robotView.heightAnchor.constraint(equalToConstant: 140)
        ])
    }
    
    private func setupChatBox() {
        chatBoxView.delegate = self
        chatBoxView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(chatBoxView)
        
        NSLayoutConstraint.activate([
            chatBoxView.leadingAnchor.constraint(equalTo: robotView.trailingAnchor, constant: 10),
            chatBoxView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -30),
            chatBoxView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -15),
            chatBoxView.heightAnchor.constraint(greaterThanOrEqualToConstant: 100)
        ])
    }
    
    private func setupVoiceButton() {
        voiceButton.delegate = self
        voiceButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(voiceButton)
        
        NSLayoutConstraint.activate([
            voiceButton.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            voiceButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            voiceButton.widthAnchor.constraint(equalToConstant: 60),
            voiceButton.heightAnchor.constraint(equalToConstant: 60)
        ])
    }
    
    private func setupObjectMenu() {
        objectMenu.delegate = self
        objectMenu.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(objectMenu)
        
        NSLayoutConstraint.activate([
            objectMenu.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            objectMenu.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            objectMenu.widthAnchor.constraint(equalToConstant: 180)
        ])
    }
    
    private func setupAstroChat() {
        astroChatView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(astroChatView)
        
        NSLayoutConstraint.activate([
            astroChatView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            astroChatView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 100),
            astroChatView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            astroChatView.heightAnchor.constraint(greaterThanOrEqualToConstant: 80)
        ])
    }
    
    private func setupEducationButton() {
        educationButton.delegate = self
        educationButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(educationButton)
        
        NSLayoutConstraint.activate([
            educationButton.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            educationButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            educationButton.widthAnchor.constraint(equalToConstant: 60),
            educationButton.heightAnchor.constraint(equalToConstant: 60)
        ])
    }
    
    private func setupEducationInfoView() {
        educationInfoView.delegate = self
        educationInfoView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(educationInfoView)
        
        NSLayoutConstraint.activate([
            educationInfoView.topAnchor.constraint(equalTo: educationButton.bottomAnchor, constant: 15),
            educationInfoView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            educationInfoView.widthAnchor.constraint(equalToConstant: 200)
        ])
    }
    
    private func setupControlPanel() {
        // Control panel container
        controlPanel = UIView()
        controlPanel.backgroundColor = UIColor.black.withAlphaComponent(0.7)
        controlPanel.layer.cornerRadius = 20
        controlPanel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(controlPanel)
        
        // Delete button
        deleteButton = createControlButton(
            icon: "trash.fill",
            color: .systemRed,
            action: #selector(deleteObject)
        )
        
        // Scale up button
        scaleUpButton = createControlButton(
            icon: "plus.magnifyingglass",
            color: .systemGreen,
            action: #selector(scaleUp)
        )
        
        // Scale down button
        scaleDownButton = createControlButton(
            icon: "minus.magnifyingglass",
            color: .systemOrange,
            action: #selector(scaleDown)
        )
        
        // Reset button
        resetButton = createControlButton(
            icon: "arrow.counterclockwise",
            color: .systemBlue,
            action: #selector(resetObject)
        )
        
        let stackView = UIStackView(arrangedSubviews: [deleteButton, scaleDownButton, scaleUpButton, resetButton])
        stackView.axis = .horizontal
        stackView.distribution = .equalSpacing
        stackView.spacing = 15
        stackView.translatesAutoresizingMaskIntoConstraints = false
        controlPanel.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            controlPanel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            controlPanel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            controlPanel.heightAnchor.constraint(equalToConstant: 80),
            
            stackView.topAnchor.constraint(equalTo: controlPanel.topAnchor, constant: 10),
            stackView.leadingAnchor.constraint(equalTo: controlPanel.leadingAnchor, constant: 15),
            stackView.trailingAnchor.constraint(equalTo: controlPanel.trailingAnchor, constant: -15),
            stackView.bottomAnchor.constraint(equalTo: controlPanel.bottomAnchor, constant: -10)
        ])
    }
    
    private func createControlButton(icon: String, color: UIColor, action: Selector) -> UIButton {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.backgroundColor = color.withAlphaComponent(0.3)
        button.layer.cornerRadius = 30
        
        let config = UIImage.SymbolConfiguration(pointSize: 25, weight: .bold)
        let image = UIImage(systemName: icon, withConfiguration: config)
        button.setImage(image, for: .normal)
        button.tintColor = .white
        
        button.addTarget(self, action: action, for: .touchUpInside)
        
        NSLayoutConstraint.activate([
            button.widthAnchor.constraint(equalToConstant: 60),
            button.heightAnchor.constraint(equalToConstant: 60)
        ])
        
        return button
    }
    
    private func setupSpeechManager() {
        SpeechManager.shared.delegate = self
    }
    
    // MARK: - Gesture Handlers
    
    @objc func handlePlacementTap(_ gesture: UITapGestureRecognizer) {
        let location = gesture.location(in: sceneView)
        
        // Check if tapping on existing object
        let hitTestResults = sceneView.hitTest(location, options: [:])
        if let result = hitTestResults.first(where: { $0.node.name != nil && $0.node.name != "highlight" }),
           let objectName = result.node.name {
            
            // EDUCATIONAL MODE CHECK
            if isEducationalModeActive {
                showObjectEducation(for: objectName)
                return  // Don't select node in educational mode
            }
            
            // Normal mode: select node
            selectNode(result.node)
            return
        }
        
        // Place new object if one is selected (only in normal mode)
        guard !isTutorialMode, !isEducationalModeActive, let objectName = selectedObjectName else {
            deselectNode()
            return
        }
        
        if objectPlacer?.placeObject(named: objectName, at: location) == true {
            selectedObjectName = nil
        }
    }
    
    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        guard let node = objectPlacer?.selectedNode else { return }
        
        let location = gesture.location(in: sceneView)
        
        switch gesture.state {
        case .changed:
            objectPlacer?.moveNode(node, to: location)
        default:
            break
        }
    }
    
    @objc private func handlePinch(_ gesture: UIPinchGestureRecognizer) {
        guard let node = objectPlacer?.selectedNode else { return }
        
        switch gesture.state {
        case .changed:
            let scale = Float(gesture.scale)
            objectPlacer?.scaleNode(node, by: scale)
            gesture.scale = 1.0
        default:
            break
        }
    }
    
    @objc private func handleRotation(_ gesture: UIRotationGestureRecognizer) {
        guard let node = objectPlacer?.selectedNode else { return }
        
        switch gesture.state {
        case .changed:
            objectPlacer?.rotateNode(node, by: Float(gesture.rotation))
            gesture.rotation = 0
        default:
            break
        }
    }
    
    // MARK: - Node Selection
    
    private func selectNode(_ node: SCNNode) {
        objectPlacer?.selectNode(node)
        
        // Show control panel
        UIView.animate(withDuration: 0.3) {
            self.controlPanel.alpha = 1
        }
    }
    
    private func deselectNode() {
        objectPlacer?.deselectNode()
        
        // Hide control panel
        UIView.animate(withDuration: 0.3) {
            self.controlPanel.alpha = 0
        }
    }
    
    // MARK: - Control Actions
    
    @objc private func deleteObject() {
        guard let node = objectPlacer?.selectedNode else { return }
        objectPlacer?.deleteNode(node)
        
        // Hide control panel
        UIView.animate(withDuration: 0.3) {
            self.controlPanel.alpha = 0
        }
    }
    
    @objc private func scaleUp() {
        guard let node = objectPlacer?.selectedNode else { return }
        objectPlacer?.scaleNodeUp(node)
    }
    
    @objc private func scaleDown() {
        guard let node = objectPlacer?.selectedNode else { return }
        objectPlacer?.scaleNodeDown(node)
    }
    
    @objc private func resetObject() {
        guard let node = objectPlacer?.selectedNode else { return }
        objectPlacer?.resetNode(node)
    }
    
    // MARK: - Dialogue Management
    
    private func showCurrentDialogue() {
        let currentText = dialogues[currentDialogueIndex]
        chatBoxView.text = currentText
        
        // Update button visibility based on position
        chatBoxView.canGoPrevious = currentDialogueIndex > 0
        chatBoxView.canGoNext = currentDialogueIndex < dialogues.count - 1
        chatBoxView.isLastSlide = currentDialogueIndex == dialogues.count - 1
        
        SpeechManager.shared.speak(currentText)
    }
    
    private func nextDialogue() {
        guard currentDialogueIndex < dialogues.count - 1 else { return }
        currentDialogueIndex += 1
        animateTextTransition()
        showCurrentDialogue()
    }
    
    private func previousDialogue() {
        guard currentDialogueIndex > 0 else { return }
        currentDialogueIndex -= 1
        animateTextTransition()
        showCurrentDialogue()
    }
    
    private func repeatDialogue() {
        SpeechManager.shared.speak(dialogues[currentDialogueIndex], delay: 0.2)
    }
    
    private func animateTextTransition() {
        UIView.animate(withDuration: 0.2, animations: {
            self.chatBoxView.alpha = 0.3
        }) { _ in
            UIView.animate(withDuration: 0.2) {
                self.chatBoxView.alpha = 1.0
            }
        }
    }
    
    private func transitionToMainMode() {
        isTutorialMode = false
        
        UIView.animate(withDuration: 0.5, animations: {
            self.robotView.alpha = 0
            self.chatBoxView.alpha = 0
        }) { _ in
            self.robotView.removeFromSuperview()
            self.chatBoxView.removeFromSuperview()
            
            // Show voice button, object menu, and education button
            UIView.animate(withDuration: 0.5) {
                self.voiceButton.alpha = 1
                self.objectMenu.alpha = 1
                self.educationButton.alpha = 1
            }
        }
    }
    
    // MARK: - Educational Mode Logic
    
    private func activateEducationalMode() {
        isEducationalModeActive = true
        
        // Check if any objects are placed
        let placedObjects = sceneView.scene.rootNode.childNodes.filter { $0.name != nil && $0.name != "highlight" }
        
        if placedObjects.isEmpty {
            // Condition A: No objects placed
            showNoObjectsWarning()
        } else {
            // Condition B: Objects exist
            showObjectSelectionInstructions()
        }
        
        // Show education info view (topics buttons)
        educationInfoView.show()
    }
    
    private func deactivateEducationalMode() {
        isEducationalModeActive = false
        educationInfoView.hide()
        
        // Clear any active educational display
        if !astroChatView.isHidden {
            astroChatView.hide()
        }
    }
    
    // MARK: - Condition A: No Objects
    
    private func showNoObjectsWarning() {
        let message = "You haven't placed any objects yet! Use the Objects menu to add some space habitat items first, then activate Educational Mode to learn about them."
        
        astroChatView.showResponse(message)
        SpeechManager.shared.speak(message, delay: 0.3)
    }
    
    // MARK: - Condition B: Has Objects
    
    private func showObjectSelectionInstructions() {
        let message = "Great! Tap on any object in your habitat to learn fascinating facts about it. I'll tell you all about its purpose and how NASA uses it in space missions!"
        
        astroChatView.showResponse(message)
        SpeechManager.shared.speak(message, delay: 0.3)
        
        // Auto-hide after 6 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 6) {
            if self.isEducationalModeActive {
                self.astroChatView.hide()
            }
        }
    }
    
    // MARK: - Condition C: Object Tapped (Show Card Info)
    
    private func showObjectEducation(for objectName: String) {
        guard isEducationalModeActive else { return }
        
        // Get educational data
        guard let info = ObjectEducationData.shared.getInfo(for: objectName) else {
            let fallbackMessage = "Sorry, I don't have educational information about \(objectName) yet!"
            astroChatView.showResponse(fallbackMessage)
            SpeechManager.shared.speak(fallbackMessage, delay: 0.3)
            return
        }
        
        // Show in Astro chat
        astroChatView.showResponse(info.fullDescription)
        
        // Speak it (condensed version for speech)
        let spokenMessage = """
        \(info.name). \(info.purpose) \(info.nasaUsage) Here's a fun fact: \(info.funFact)
        """
        SpeechManager.shared.speak(spokenMessage, delay: 0.3)
    }
}

// MARK: - ChatBoxViewDelegate

extension ARViewController: ChatBoxViewDelegate {
    
    func chatBoxDidRequestNext() {
        guard !SpeechManager.shared.isSpeaking else { return }
        nextDialogue()
    }
    
    func chatBoxDidRequestPrevious() {
        guard !SpeechManager.shared.isSpeaking else { return }
        previousDialogue()
    }
    
    func chatBoxDidRequestRepeat() {
        guard !SpeechManager.shared.isSpeaking else { return }
        repeatDialogue()
    }
    
    func chatBoxDidRequestGo() {
        guard !SpeechManager.shared.isSpeaking else { return }
        transitionToMainMode()
    }
}

// MARK: - ObjectMenuViewDelegate

extension ARViewController: ObjectMenuViewDelegate {
    
    func objectMenuDidSelectObject(named: String) {
        selectedObjectName = named
        print("Selected object: \(named) - Tap anywhere to place it!")
    }
}

// MARK: - SpeechManagerDelegate

extension ARViewController: SpeechManagerDelegate {
    
    func speechDidStart() {
        chatBoxView.areButtonsEnabled = false
    }
    
    func speechDidFinish() {
        chatBoxView.areButtonsEnabled = true
    }
}

// MARK: - VoiceButtonDelegate

extension ARViewController: VoiceButtonDelegate {
    
    func voiceButtonDidStartRecording() {
        print("🎤 Recording started...")
        
        // Show "listening" state in Astro chat
        astroChatView.showListening()
    }
    
    func voiceButtonDidStopRecording(audioURL: URL) {
        print("✅ Recording stopped. Sending to API...")
        
        // Show "processing" state
        astroChatView.showProcessing()
        
        // Send to transcription API
        Task {
            do {
                let response = try await TranscriptionService.shared.transcribe(
                    audioURL: audioURL,
                    language: ""
                )
                
                // Print to console (minimal logging)
                print("✅ Response received - Language: \(response.language ?? "?"), Duration: \(response.duration_sec ?? 0)s")
                
                // Display AI response in Astro chat
                if let aiResponse = response.AI_response, !aiResponse.isEmpty {
                    DispatchQueue.main.async {
                        self.astroChatView.showResponse(aiResponse)
                        
                        // Make Astro SPEAK the response!
                        SpeechManager.shared.speak(aiResponse, delay: 0.5)
                    }
                } else {
                    DispatchQueue.main.async {
                        self.astroChatView.showResponse("I didn't catch that. Could you try again?")
                        SpeechManager.shared.speak("I didn't catch that. Could you try again?", delay: 0.5)
                    }
                }
                
            } catch {
                print("❌ Transcription failed: \(error.localizedDescription)")
                DispatchQueue.main.async {
                    self.astroChatView.showResponse("Sorry, I encountered an error. Please try again.")
                    SpeechManager.shared.speak("Sorry, I encountered an error. Please try again.", delay: 0.5)
                }
            }
        }
    }
    
    func voiceButtonDidFailWithError(_ error: Error) {
        print("❌ Recording error: \(error.localizedDescription)")
        astroChatView.showResponse("Recording failed. Please check microphone permissions.")
    }
}

// MARK: - EducationButtonDelegate

extension ARViewController: EducationButtonDelegate {
    
    func educationButtonDidToggle(isActive: Bool) {
        if isActive {
            activateEducationalMode()
        } else {
            deactivateEducationalMode()
        }
    }
}

// MARK: - EducationInfoViewDelegate

extension ARViewController: EducationInfoViewDelegate {
    
    func educationInfoViewDidSelectTopic(_ topic: String) {
        let content = ObjectEducationData.shared.getTopic(topic)
        
        // Show in Astro chat
        astroChatView.showResponse(content)
        
        // Speak it
        SpeechManager.shared.speak(content, delay: 0.3)
    }
}

// MARK: - UIGestureRecognizerDelegate

extension ARViewController: UIGestureRecognizerDelegate {
    
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer,
                          shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        // Allow pinch and rotation to work together
        return true
    }
}

// MARK: - ARSCNViewDelegate

extension ARViewController: ARSCNViewDelegate {
    
    func renderer(_ renderer: SCNSceneRenderer, didAdd node: SCNNode, for anchor: ARAnchor) {
        guard let planeAnchor = anchor as? ARPlaneAnchor else { return }
        
        // Optionally visualize detected planes
        let plane = SCNPlane(width: CGFloat(planeAnchor.planeExtent.width),
                            height: CGFloat(planeAnchor.planeExtent.height))
        plane.firstMaterial?.diffuse.contents = UIColor.blue.withAlphaComponent(0.1)
        
        let planeNode = SCNNode(geometry: plane)
        planeNode.position = SCNVector3(planeAnchor.center.x, 0, planeAnchor.center.z)
        planeNode.eulerAngles.x = -.pi / 2
        
        node.addChildNode(planeNode)
    }
    
    func session(_ session: ARSession, didFailWithError error: Error) {
        let alert = UIAlertController(
            title: "AR Session Failed",
            message: error.localizedDescription,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
            self.dismiss(animated: true)
        })
        present(alert, animated: true)
    }
    
    func sessionWasInterrupted(_ session: ARSession) {
        print("AR Session was interrupted")
    }
    
    func sessionInterruptionEnded(_ session: ARSession) {
        print("AR Session interruption ended")
    }
}
