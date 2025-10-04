//
//  ObjectMenuView.swift
//  AstroHab
//
//  Created by Aboud Fialah on 04/10/2025.
//

import UIKit

protocol ObjectMenuViewDelegate: AnyObject {
    func objectMenuDidSelectObject(named: String)
}

class ObjectMenuView: UIView {
    
    // MARK: - Properties
    
    weak var delegate: ObjectMenuViewDelegate?
    
    private let objects = [
        ("Space Dome", "house.fill", UIColor.systemOrange),
        ("Oxygen Farm", "leaf.fill", UIColor.systemGreen),
        ("Oxygen Tank", "cylinder.fill", UIColor.systemBlue),
        ("Sleeping Bag", "bed.double.fill", UIColor.systemPurple),
        ("Solar Panel", "sun.max.fill", UIColor.systemYellow)
    ]
    
    private var stackView: UIStackView!
    private var titleLabel: UILabel!
    private var toggleButton: UIButton!
    private var contentView: UIView!
    private var selectedButton: UIButton?
    
    private var isExpanded = false
    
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
        backgroundColor = UIColor.black.withAlphaComponent(0.8)
        layer.cornerRadius = 20
        clipsToBounds = true
        
        // Add blur effect
        let blurEffect = UIBlurEffect(style: .dark)
        let blurView = UIVisualEffectView(effect: blurEffect)
        blurView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(blurView)
        
        // Header container
        let headerView = UIView()
        headerView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(headerView)
        
        // Title label
        titleLabel = UILabel()
        titleLabel.text = "🚀 Objects"
        titleLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .left
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        headerView.addSubview(titleLabel)
        
        // Toggle button
        toggleButton = UIButton(type: .system)
        toggleButton.translatesAutoresizingMaskIntoConstraints = false
        let config = UIImage.SymbolConfiguration(pointSize: 18, weight: .bold)
        let image = UIImage(systemName: "chevron.up", withConfiguration: config)
        toggleButton.setImage(image, for: .normal)
        toggleButton.tintColor = .white
        toggleButton.addTarget(self, action: #selector(toggleMenu), for: .touchUpInside)
        headerView.addSubview(toggleButton)
        
        // Content view (collapsible part)
        contentView = UIView()
        contentView.translatesAutoresizingMaskIntoConstraints = false
        contentView.clipsToBounds = true
        addSubview(contentView)
        
        // Stack view for buttons
        stackView = UIStackView()
        stackView.axis = .vertical
        stackView.distribution = .equalSpacing
        stackView.alignment = .fill
        stackView.spacing = 8
        stackView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stackView)
        
        // Create buttons for each object
        for (name, icon, color) in objects {
            let button = createObjectButton(name: name, icon: icon, color: color)
            stackView.addArrangedSubview(button)
        }
        
        // Constraints
        NSLayoutConstraint.activate([
            blurView.topAnchor.constraint(equalTo: topAnchor),
            blurView.leadingAnchor.constraint(equalTo: leadingAnchor),
            blurView.trailingAnchor.constraint(equalTo: trailingAnchor),
            blurView.bottomAnchor.constraint(equalTo: bottomAnchor),
            
            headerView.topAnchor.constraint(equalTo: topAnchor, constant: 15),
            headerView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 15),
            headerView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -15),
            headerView.heightAnchor.constraint(equalToConstant: 30),
            
            titleLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            
            toggleButton.trailingAnchor.constraint(equalTo: headerView.trailingAnchor),
            toggleButton.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            toggleButton.widthAnchor.constraint(equalToConstant: 30),
            toggleButton.heightAnchor.constraint(equalToConstant: 30),
            
            contentView.topAnchor.constraint(equalTo: headerView.bottomAnchor, constant: 10),
            contentView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 10),
            contentView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -10),
            contentView.heightAnchor.constraint(equalToConstant: 0),
            contentView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -15),
            
            stackView.topAnchor.constraint(equalTo: contentView.topAnchor),
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
        
        // Start collapsed
        toggleButton.transform = CGAffineTransform(rotationAngle: .pi)
    }
    
    private func createObjectButton(name: String, icon: String, color: UIColor) -> UIButton {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.backgroundColor = UIColor.white.withAlphaComponent(0.1)
        button.layer.cornerRadius = 12
        button.contentHorizontalAlignment = .left
        button.contentEdgeInsets = UIEdgeInsets(top: 8, left: 12, bottom: 8, right: 12)
        
        // Create icon
        let config = UIImage.SymbolConfiguration(pointSize: 20, weight: .semibold)
        let image = UIImage(systemName: icon, withConfiguration: config)
        button.setImage(image, for: .normal)
        button.tintColor = color
        button.imageView?.contentMode = .scaleAspectFit
        
        // Create label
        button.setTitle("  \(name)", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        
        // Store object name as accessibility identifier
        button.accessibilityIdentifier = name
        
        button.addTarget(self, action: #selector(objectButtonTapped(_:)), for: .touchUpInside)
        
        NSLayoutConstraint.activate([
            button.heightAnchor.constraint(equalToConstant: 36)
        ])
        
        return button
    }
    
    // MARK: - Actions
    
    @objc private func toggleMenu() {
        isExpanded.toggle()
        
        // Find the content height constraint
        guard let heightConstraint = contentView.constraints.first(where: { $0.firstAttribute == .height }) else {
            return
        }
        
        // Animate
        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.5, options: .curveEaseInOut) {
            
            // Update height
            heightConstraint.constant = self.isExpanded ? 280 : 0
            
            // Rotate button
            self.toggleButton.transform = CGAffineTransform(rotationAngle: self.isExpanded ? 0 : .pi)
            
            // Layout
            self.layoutIfNeeded()
            self.superview?.layoutIfNeeded()
        }
        
        // Haptic
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
    
    @objc private func objectButtonTapped(_ sender: UIButton) {
        guard let objectName = sender.accessibilityIdentifier else { return }
        
        // Update button states
        if let previousButton = selectedButton {
            UIView.animate(withDuration: 0.2) {
                previousButton.backgroundColor = UIColor.white.withAlphaComponent(0.1)
                previousButton.transform = .identity
            }
        }
        
        selectedButton = sender
        
        UIView.animate(withDuration: 0.2) {
            sender.backgroundColor = sender.tintColor.withAlphaComponent(0.3)
            sender.transform = CGAffineTransform(scaleX: 1.05, y: 1.05)
        }
        
        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
        
        // Notify delegate
        delegate?.objectMenuDidSelectObject(named: objectName)
        
        // Show instruction toast
        showInstructionToast()
    }
    
    private func showInstructionToast() {
        let toast = UILabel()
        toast.text = "👆 Tap anywhere to place"
        toast.textColor = .white
        toast.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        toast.textAlignment = .center
        toast.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.9)
        toast.layer.cornerRadius = 15
        toast.clipsToBounds = true
        toast.translatesAutoresizingMaskIntoConstraints = false
        
        guard let window = window else { return }
        window.addSubview(toast)
        
        NSLayoutConstraint.activate([
            toast.centerXAnchor.constraint(equalTo: window.centerXAnchor),
            toast.topAnchor.constraint(equalTo: window.safeAreaLayoutGuide.topAnchor, constant: 100),
            toast.widthAnchor.constraint(equalToConstant: 200),
            toast.heightAnchor.constraint(equalToConstant: 40)
        ])
        
        // Animate
        toast.alpha = 0
        toast.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        
        UIView.animate(withDuration: 0.3, animations: {
            toast.alpha = 1
            toast.transform = .identity
        }) { _ in
            UIView.animate(withDuration: 0.3, delay: 2.0, options: .curveEaseOut, animations: {
                toast.alpha = 0
                toast.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
            }) { _ in
                toast.removeFromSuperview()
            }
        }
    }
}
