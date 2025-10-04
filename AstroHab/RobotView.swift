//
//  RobotView.swift
//  AstroHab
//
//  Created by Aboud Fialah on 03/10/2025.
//

import UIKit

class RobotView: UIView {
    
    private let robotImageView = UIImageView()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
        startAnimation()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        robotImageView.frame = bounds
    }
    
    private func setupView() {
        backgroundColor = .clear
        
        robotImageView.image = UIImage(named: "robot")
        robotImageView.contentMode = .scaleAspectFit
        robotImageView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(robotImageView)
        
        NSLayoutConstraint.activate([
            robotImageView.topAnchor.constraint(equalTo: topAnchor),
            robotImageView.leadingAnchor.constraint(equalTo: leadingAnchor),
            robotImageView.trailingAnchor.constraint(equalTo: trailingAnchor),
            robotImageView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
    
    private func startAnimation() {
        // Bouncing animation
        UIView.animate(withDuration: 1.0, delay: 0, options: [.repeat, .autoreverse, .curveEaseInOut], animations: {
            self.robotImageView.transform = CGAffineTransform(translationX: 0, y: -10)
        })
        
        // Wiggle animation
        UIView.animate(withDuration: 0.5, delay: 0.2, options: [.repeat, .autoreverse], animations: {
            self.robotImageView.transform = self.robotImageView.transform.rotated(by: 0.05)
        })
    }
}
