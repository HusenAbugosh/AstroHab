//
//  StarryBackgroundView.swift
//  AstroHab
//
//  Created by Aboud Fialah on 03/10/2025.
//

import UIKit

class StarryBackgroundView: UIView {
    
    private var gradientLayer: CAGradientLayer?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupGradient()
        addTwinklingStars()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer?.frame = bounds
    }
    
    private func setupGradient() {
        let gradient = CAGradientLayer()
        gradient.frame = bounds
        gradient.colors = [
            UIColor(red: 0.05, green: 0.1, blue: 0.2, alpha: 1.0).cgColor,
            UIColor(red: 0.1, green: 0.05, blue: 0.15, alpha: 1.0).cgColor,
            UIColor(red: 0.02, green: 0.02, blue: 0.08, alpha: 1.0).cgColor
        ]
        gradient.locations = [0.0, 0.5, 1.0]
        layer.insertSublayer(gradient, at: 0)
        gradientLayer = gradient
    }
    
    private func addTwinklingStars() {
        // Small stars
        for _ in 0..<80 {
            let starView = createStar(size: CGFloat.random(in: 1...3), brightness: CGFloat.random(in: 0.3...1.0))
            addSubview(starView)
            animateStar(starView, duration: Double.random(in: 1.0...3.0))
        }
        
        // Bright stars
        for _ in 0..<15 {
            let starView = createStar(size: CGFloat.random(in: 3...5), brightness: 1.0, withGlow: true)
            addSubview(starView)
            animateStar(starView, duration: Double.random(in: 2.0...4.0))
        }
    }
    
    private func createStar(size: CGFloat, brightness: CGFloat, withGlow: Bool = false) -> UIView {
        let starView = UIView()
        starView.frame = CGRect(
            x: CGFloat.random(in: 0...bounds.width),
            y: CGFloat.random(in: 0...bounds.height),
            width: size,
            height: size
        )
        starView.backgroundColor = .white
        starView.layer.cornerRadius = size / 2
        starView.alpha = brightness
        
        if withGlow {
            starView.layer.shadowColor = UIColor.white.cgColor
            starView.layer.shadowRadius = 4
            starView.layer.shadowOpacity = 0.8
            starView.layer.shadowOffset = .zero
        }
        
        return starView
    }
    
    private func animateStar(_ star: UIView, duration: TimeInterval) {
        let animation = CABasicAnimation(keyPath: "opacity")
        animation.fromValue = star.alpha
        animation.toValue = CGFloat.random(in: 0.2...1.0)
        animation.duration = duration
        animation.autoreverses = true
        animation.repeatCount = .infinity
        animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        star.layer.add(animation, forKey: "twinkle")
    }
}
