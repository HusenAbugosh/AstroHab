//
//  ChatBoxView.swift
//  AstroHab
//
//  Created by Aboud Fialah on 04/10/2025.
//

import UIKit

protocol ChatBoxViewDelegate: AnyObject {
    func chatBoxDidRequestNext()
    func chatBoxDidRequestPrevious()
    func chatBoxDidRequestRepeat()
    func chatBoxDidRequestGo()
}

class ChatBoxView: UIView {
    
    // MARK: - Properties
    
    weak var delegate: ChatBoxViewDelegate?
    
    private let textLabel = UILabel()
    private let previousButton = UIButton(type: .system)
    private let nextButton = UIButton(type: .system)
    private let repeatButton = UIButton(type: .system)
    private let goButton = UIButton(type: .system)
    
    var text: String = "" {
        didSet {
            textLabel.text = text
        }
    }
    
    var canGoPrevious: Bool = false {
        didSet {
            previousButton.isEnabled = canGoPrevious
            previousButton.alpha = canGoPrevious ? 1.0 : 0.3
        }
    }
    
    var canGoNext: Bool = true {
        didSet {
            nextButton.isHidden = isLastSlide
            nextButton.isEnabled = canGoNext
            nextButton.alpha = canGoNext ? 1.0 : 0.3
        }
    }
    
    var isLastSlide: Bool = false {
        didSet {
            nextButton.isHidden = isLastSlide
            goButton.isHidden = !isLastSlide
        }
    }
    
    var areButtonsEnabled: Bool = true {
        didSet {
            previousButton.isEnabled = areButtonsEnabled && canGoPrevious
            nextButton.isEnabled = areButtonsEnabled && canGoNext
            repeatButton.isEnabled = areButtonsEnabled
            goButton.isEnabled = areButtonsEnabled
        }
    }
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }
    
    // MARK: - Setup
    
    private func setupView() {
        backgroundColor = UIColor.systemBlue.withAlphaComponent(0.9)
        layer.cornerRadius = 15
        clipsToBounds = true
        
        // Text label
        textLabel.numberOfLines = 0
        textLabel.textColor = .white
        textLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        textLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(textLabel)
        
        // Previous button
        configurePreviousButton()
        
        // Repeat button
        configureRepeatButton()
        
        // Next button
        configureNextButton()
        
        // GO button
        configureGoButton()
        
        // Button stack
        let buttonStack = UIStackView(arrangedSubviews: [previousButton, repeatButton, nextButton, goButton])
        buttonStack.axis = .horizontal
        buttonStack.distribution = .fillEqually
        buttonStack.spacing = 10
        buttonStack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(buttonStack)
        
        // Initially hide GO button
        goButton.isHidden = true
        
        // Constraints
        NSLayoutConstraint.activate([
            textLabel.topAnchor.constraint(equalTo: topAnchor, constant: 15),
            textLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 15),
            textLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -15),
            
            buttonStack.topAnchor.constraint(equalTo: textLabel.bottomAnchor, constant: 15),
            buttonStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 15),
            buttonStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -15),
            buttonStack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -15),
            buttonStack.heightAnchor.constraint(equalToConstant: 40)
        ])
    }
    
    private func configurePreviousButton() {
        previousButton.setTitle("◀ Back", for: .normal)
        previousButton.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        previousButton.setTitleColor(.white, for: .normal)
        previousButton.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        previousButton.layer.cornerRadius = 8
        previousButton.addTarget(self, action: #selector(previousTapped), for: .touchUpInside)
    }
    
    private func configureRepeatButton() {
        repeatButton.setTitle("🔄", for: .normal)
        repeatButton.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        repeatButton.setTitleColor(.white, for: .normal)
        repeatButton.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        repeatButton.layer.cornerRadius = 8
        repeatButton.addTarget(self, action: #selector(repeatTapped), for: .touchUpInside)
    }
    
    private func configureNextButton() {
        nextButton.setTitle("Next ▶", for: .normal)
        nextButton.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        nextButton.setTitleColor(.white, for: .normal)
        nextButton.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        nextButton.layer.cornerRadius = 8
        nextButton.addTarget(self, action: #selector(nextTapped), for: .touchUpInside)
    }
    
    private func configureGoButton() {
        goButton.setTitle("🚀 GO!", for: .normal)
        goButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        goButton.setTitleColor(.white, for: .normal)
        goButton.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.9)
        goButton.layer.cornerRadius = 8
        goButton.addTarget(self, action: #selector(goTapped), for: .touchUpInside)
        
        // Add pulsing animation to GO button
        addPulseAnimation(to: goButton)
    }
    
    private func addPulseAnimation(to button: UIButton) {
        let pulseAnimation = CABasicAnimation(keyPath: "transform.scale")
        pulseAnimation.duration = 0.8
        pulseAnimation.fromValue = 1.0
        pulseAnimation.toValue = 1.1
        pulseAnimation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        pulseAnimation.autoreverses = true
        pulseAnimation.repeatCount = .infinity
        button.layer.add(pulseAnimation, forKey: "pulse")
    }
    
    // MARK: - Actions
    
    @objc private func previousTapped() {
        addButtonFeedback()
        delegate?.chatBoxDidRequestPrevious()
    }
    
    @objc private func nextTapped() {
        addButtonFeedback()
        delegate?.chatBoxDidRequestNext()
    }
    
    @objc private func repeatTapped() {
        addButtonFeedback()
        delegate?.chatBoxDidRequestRepeat()
    }
    
    @objc private func goTapped() {
        addButtonFeedback()
        
        // Add celebration animation
        UIView.animate(withDuration: 0.2, animations: {
            self.goButton.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        }) { _ in
            UIView.animate(withDuration: 0.2) {
                self.goButton.transform = .identity
            }
        }
        
        delegate?.chatBoxDidRequestGo()
    }
    
    private func addButtonFeedback() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
}
