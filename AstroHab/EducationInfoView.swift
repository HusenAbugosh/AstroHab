//
//  EducationInfoView.swift
//  AstroHab
//
//  Created by Aboud Fialah on 04/10/2025.
//

import UIKit

protocol EducationInfoViewDelegate: AnyObject {
    func educationInfoViewDidSelectTopic(_ topic: String)
}

class EducationInfoView: UIView {
    
    // MARK: - Properties
    
    weak var delegate: EducationInfoViewDelegate?
    
    private let titleLabel = UILabel()
    private let foodButton = UIButton()
    private let capacityButton = UIButton()
    private let stackView = UIStackView()
    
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
        backgroundColor = UIColor.systemPurple.withAlphaComponent(0.9)
        layer.cornerRadius = 20
        clipsToBounds = true
        translatesAutoresizingMaskIntoConstraints = false
        
        // Title
        titleLabel.text = "📚 Learn About:"
        titleLabel.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(titleLabel)
        
        // Food button
        foodButton.setTitle("🍽️ Food in Space", for: .normal)
        foodButton.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        foodButton.setTitleColor(.white, for: .normal)
        foodButton.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        foodButton.layer.cornerRadius = 10
        foodButton.addTarget(self, action: #selector(foodTapped), for: .touchUpInside)
        
        // Capacity button
        capacityButton.setTitle("👥 Habitat Capacity", for: .normal)
        capacityButton.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        capacityButton.setTitleColor(.white, for: .normal)
        capacityButton.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        capacityButton.layer.cornerRadius = 10
        capacityButton.addTarget(self, action: #selector(capacityTapped), for: .touchUpInside)
        
        // Stack view
        stackView.axis = .vertical
        stackView.distribution = .fillEqually
        stackView.spacing = 10
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.addArrangedSubview(foodButton)
        stackView.addArrangedSubview(capacityButton)
        addSubview(stackView)
        
        // Constraints
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: topAnchor, constant: 15),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 15),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -15),
            
            stackView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 10),
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 15),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -15),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -15),
            
            foodButton.heightAnchor.constraint(equalToConstant: 40),
            capacityButton.heightAnchor.constraint(equalToConstant: 40)
        ])
        
        // Start hidden
        alpha = 0
        isHidden = true
    }
    
    // MARK: - Actions
    
    @objc private func foodTapped() {
        animateButton(foodButton)
        delegate?.educationInfoViewDidSelectTopic("food")
    }
    
    @objc private func capacityTapped() {
        animateButton(capacityButton)
        delegate?.educationInfoViewDidSelectTopic("capacity")
    }
    
    private func animateButton(_ button: UIButton) {
        UIView.animate(withDuration: 0.1, animations: {
            button.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                button.transform = .identity
            }
        }
        
        // Haptic
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
    
    // MARK: - Public Methods
    
    func show() {
        isHidden = false
        UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseOut) {
            self.alpha = 1
            self.transform = .identity
        }
    }
    
    func hide() {
        UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseIn, animations: {
            self.alpha = 0
            self.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        }) { _ in
            self.isHidden = true
        }
    }
}
