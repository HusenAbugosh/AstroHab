//
//  LaunchViewController.swift
//  AstroHab
//
//  Created by Aboud Fialah on 03/10/2025.
//

import UIKit

class LaunchViewController: UIViewController {
    
    private let starryBackground = StarryBackgroundView()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupBackground()
        setupTitleLabel()
        setupExploreButton()
    }
    
    private func setupBackground() {
        starryBackground.frame = view.bounds
        starryBackground.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(starryBackground)
    }
    
    private func setupTitleLabel() {
        let titleLabel = UILabel()
        titleLabel.text = "AstroHab"
        titleLabel.font = UIFont(name: "LEGOBRIX", size: 56) ?? UIFont.systemFont(ofSize: 56, weight: .black)
        titleLabel.textColor = UIColor(red: 0.2, green: 1.0, blue: 0.4, alpha: 1.0)
        titleLabel.textAlignment = .center
        
        // Glow effect
        titleLabel.layer.shadowColor = UIColor(red: 0.2, green: 1.0, blue: 0.4, alpha: 1.0).cgColor
        titleLabel.layer.shadowRadius = 10
        titleLabel.layer.shadowOpacity = 0.8
        titleLabel.layer.shadowOffset = .zero
        
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -60)
        ])
    }
    
    private func setupExploreButton() {
        let exploreButton = UIButton(type: .system)
        exploreButton.setTitle("Explore", for: .normal)
        exploreButton.setTitleColor(.white, for: .normal)
        exploreButton.titleLabel?.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        exploreButton.backgroundColor = UIColor(red: 0.6, green: 0.2, blue: 0.8, alpha: 1.0)
        exploreButton.layer.cornerRadius = 15
        
        // Glow effect
        exploreButton.layer.shadowColor = UIColor(red: 0.6, green: 0.2, blue: 0.8, alpha: 1.0).cgColor
        exploreButton.layer.shadowRadius = 15
        exploreButton.layer.shadowOpacity = 0.6
        exploreButton.layer.shadowOffset = .zero
        
        exploreButton.translatesAutoresizingMaskIntoConstraints = false
        exploreButton.addTarget(self, action: #selector(exploreTapped), for: .touchUpInside)
        view.addSubview(exploreButton)
        
        NSLayoutConstraint.activate([
            exploreButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            exploreButton.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: 60),
            exploreButton.widthAnchor.constraint(equalToConstant: 200),
            exploreButton.heightAnchor.constraint(equalToConstant: 60)
        ])
    }
    
    @objc private func exploreTapped() {
        let arViewController = ARViewController()
        arViewController.modalPresentationStyle = .fullScreen
        present(arViewController, animated: true)
    }
}
