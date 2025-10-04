//
//  AstroChatView.swift
//  AstroHab
//
//  Created by Aboud Fialah on 04/10/2025.
//

import UIKit

class AstroChatView: UIView {
    
    // MARK: - Properties
    
    private let containerView = UIView()
    private let messageLabel = UILabel()
    private let loadingIndicator = UIActivityIndicatorView(style: .medium)
    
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
        // Container with blur effect
        containerView.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.9)
        containerView.layer.cornerRadius = 20
        containerView.clipsToBounds = true
        containerView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(containerView)
        
        // Message label
        messageLabel.numberOfLines = 0
        messageLabel.textColor = .white
        messageLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        messageLabel.textAlignment = .left
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(messageLabel)
        
        // Loading indicator
        loadingIndicator.color = .white
        loadingIndicator.hidesWhenStopped = true
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(loadingIndicator)
        
        // Constraints
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: topAnchor),
            containerView.leadingAnchor.constraint(equalTo: leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: bottomAnchor),
            
            messageLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 15),
            messageLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 15),
            messageLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -15),
            messageLabel.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -15),
            
            loadingIndicator.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: containerView.centerYAnchor)
        ])
        
        // Start completely hidden
        alpha = 0
        isHidden = true
    }
    
    // MARK: - Public Methods
    
    func showListening() {
        isHidden = false
        messageLabel.text = "🎤 Listening..."
        messageLabel.alpha = 1
        loadingIndicator.stopAnimating()
        animateIn()
    }
    
    func showProcessing() {
        isHidden = false
        messageLabel.text = "🤔 Thinking..."
        messageLabel.alpha = 0.7
        loadingIndicator.startAnimating()
        animateIn()
    }
    
    func showResponse(_ text: String) {
        isHidden = false
        messageLabel.text = "🤖 Astro: \(text)"
        messageLabel.alpha = 1
        loadingIndicator.stopAnimating()
        animateIn()
        
        // Auto-hide after 10 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 10) {
            self.animateOut()
        }
    }
    
    func hide() {
        animateOut()
    }
    
    // MARK: - Animations
    
    private func animateIn() {
        UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseOut) {
            self.alpha = 1
            self.transform = CGAffineTransform(scaleX: 1, y: 1)
        }
    }
    
    private func animateOut() {
        UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseIn, animations: {
            self.alpha = 0
            self.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        }) { _ in
            self.isHidden = true
        }
    }
}
