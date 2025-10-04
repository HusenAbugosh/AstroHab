//
//  EducationButton.swift
//  AstroHab
//
//  Created by Aboud Fialah on 04/10/2025.
//

import UIKit

protocol EducationButtonDelegate: AnyObject {
    func educationButtonDidToggle(isActive: Bool)
}

class EducationButton: UIButton {
    
    // MARK: - Properties
    
    weak var delegate: EducationButtonDelegate?
    private var isActive = false
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupButton()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupButton()
    }
    
    // MARK: - Setup
    
    private func setupButton() {
        backgroundColor = UIColor.systemPurple.withAlphaComponent(0.9)
        layer.cornerRadius = 30
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 4)
        layer.shadowRadius = 8
        layer.shadowOpacity = 0.3
        
        updateAppearance()
        addTarget(self, action: #selector(buttonTapped), for: .touchUpInside)
    }
    
    // MARK: - Actions
    
    @objc private func buttonTapped() {
        isActive.toggle()
        updateAppearance()
        animateToggle()
        
        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
        
        delegate?.educationButtonDidToggle(isActive: isActive)
    }
    
    // MARK: - UI Updates
    
    private func updateAppearance() {
        let config = UIImage.SymbolConfiguration(pointSize: 28, weight: .bold)
        let iconName = isActive ? "book.fill" : "book"
        let image = UIImage(systemName: iconName, withConfiguration: config)
        setImage(image, for: .normal)
        tintColor = .white
        
        backgroundColor = isActive ?
            UIColor.systemGreen.withAlphaComponent(0.9) :
            UIColor.systemPurple.withAlphaComponent(0.9)
    }
    
    private func animateToggle() {
        UIView.animate(withDuration: 0.2, animations: {
            self.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        }) { _ in
            UIView.animate(withDuration: 0.2) {
                self.transform = .identity
            }
        }
    }
}
