//
//  ARGestureHandler.swift
//  AstroHab
//
//  Created by Aboud Fialah on 03/10/2025.
//

import UIKit
import ARKit
import SceneKit

class ARGestureHandler {
    
    weak var sceneView: ARSCNView?
    var selectedNode: SCNNode?
    var onObjectSelected: ((String) -> Void)?
    
    init(sceneView: ARSCNView) {
        self.sceneView = sceneView
        setupGestures()
    }
    
    private func setupGestures() {
        guard let sceneView = sceneView else { return }
        
        // Tap to place object
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
        sceneView.addGestureRecognizer(tapGesture)
        
        // Pan to move object
        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        sceneView.addGestureRecognizer(panGesture)
        
        // Pinch to scale object
        let pinchGesture = UIPinchGestureRecognizer(target: self, action: #selector(handlePinch(_:)))
        sceneView.addGestureRecognizer(pinchGesture)
        
        // Rotation to rotate object
        let rotationGesture = UIRotationGestureRecognizer(target: self, action: #selector(handleRotation(_:)))
        sceneView.addGestureRecognizer(rotationGesture)
    }
    
    @objc func handleTap(_ gesture: UITapGestureRecognizer) {
        guard let sceneView = sceneView else { return }
        let location = gesture.location(in: sceneView)
        
        // Check if tapping on existing object
        let hitTestResults = sceneView.hitTest(location, options: [:])
        if let firstNode = hitTestResults.first?.node.parent, firstNode.name != nil {
            onObjectSelected?(firstNode.name ?? "")
            return
        }
    }
    
    @objc func handlePan(_ gesture: UIPanGestureRecognizer) {
        guard let sceneView = sceneView else { return }
        let location = gesture.location(in: sceneView)
        
        switch gesture.state {
        case .began:
            // Select node
            let hitTestResults = sceneView.hitTest(location, options: [:])
            if let firstNode = hitTestResults.first?.node.parent {
                selectedNode = firstNode
                // Highlight selected node
                firstNode.geometry?.firstMaterial?.emission.contents = UIColor.yellow
            }
            
        case .changed:
            // Move node
            guard let node = selectedNode else { return }
            
            guard let query = sceneView.raycastQuery(from: location, allowing: .estimatedPlane, alignment: .any) else {
                return
            }
            
            let results = sceneView.session.raycast(query)
            if let result = results.first {
                node.position = SCNVector3(
                    result.worldTransform.columns.3.x,
                    result.worldTransform.columns.3.y,
                    result.worldTransform.columns.3.z
                )
            }
            
        case .ended, .cancelled:
            // Deselect node
            if let node = selectedNode {
                node.geometry?.firstMaterial?.emission.contents = UIColor.black
                selectedNode = nil
            }
            
        default:
            break
        }
    }
    
    @objc func handlePinch(_ gesture: UIPinchGestureRecognizer) {
        guard let node = selectedNode else { return }
        
        if gesture.state == .changed {
            let scale = Float(gesture.scale)
            node.scale = SCNVector3(scale, scale, scale)
        }
        
        if gesture.state == .ended {
            gesture.scale = 1.0
        }
    }
    
    @objc func handleRotation(_ gesture: UIRotationGestureRecognizer) {
        guard let node = selectedNode else { return }
        
        if gesture.state == .changed {
            node.eulerAngles.y -= Float(gesture.rotation)
            gesture.rotation = 0
        }
    }
}
