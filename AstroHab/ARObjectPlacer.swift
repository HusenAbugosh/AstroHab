//
//  ARObjectPlacer.swift
//  AstroHab
//
//  Created by Aboud Fialah on 04/10/2025.
//

import UIKit
import SceneKit
import ARKit

class ARObjectPlacer {
    
    // MARK: - Properties
    
    private weak var sceneView: ARSCNView?
    var selectedNode: SCNNode?
    private var highlightNode: SCNNode?
    
    // Model file names - matching your Assets folder
    private let modelFiles: [String: String] = [
        "Space Dome": "Space_Dome_Showcase",
        "Oxygen Farm": "Oxygen_Farm_1",
        "Oxygen Tank": "Oxygen_tank",
        "Sleeping Bag": "Sleeping_bag",
        "Solar Panel": "Solar_Cell_Static"
    ]
    
    // Fallback colors if model not found
    private let objectColors: [String: UIColor] = [
        "Space Dome": .systemOrange,
        "Oxygen Farm": .systemGreen,
        "Oxygen Tank": .systemBlue,
        "Sleeping Bag": .systemPurple,
        "Solar Panel": .systemYellow
    ]
    
    // MARK: - Initialization
    
    init(sceneView: ARSCNView) {
        self.sceneView = sceneView
    }
    
    // MARK: - Object Placement
    
    @discardableResult
    func placeObject(named objectName: String, at location: CGPoint) -> Bool {
        guard let sceneView = sceneView else { return false }
        
        // Perform hit test against planes
        let hitTestResultsWithPlane = sceneView.hitTest(location, types: .existingPlaneUsingExtent)
        
        if let hitTestResult = hitTestResultsWithPlane.first {
            // Place on detected plane
            placeObject(objectName, at: hitTestResult)
            return true
        } else {
            // No plane detected, place object in front of camera
            placeObjectInFrontOfCamera(objectName)
            return true
        }
    }
    
    private func placeObject(_ objectName: String, at hitTestResult: ARHitTestResult) {
        guard let sceneView = sceneView else { return }
        
        let node = createNode(for: objectName)
        node.position = SCNVector3(
            hitTestResult.worldTransform.columns.3.x,
            hitTestResult.worldTransform.columns.3.y,
            hitTestResult.worldTransform.columns.3.z
        )
        
        sceneView.scene.rootNode.addChildNode(node)
        print("✅ Placed \(objectName) on detected plane")
    }
    
    private func placeObjectInFrontOfCamera(_ objectName: String) {
        guard let sceneView = sceneView,
              let currentFrame = sceneView.session.currentFrame else { return }
        
        let node = createNode(for: objectName)
        
        // Place object 1 meter in front of camera
        var translation = matrix_identity_float4x4
        translation.columns.3.z = -1.0
        let transform = simd_mul(currentFrame.camera.transform, translation)
        
        node.position = SCNVector3(
            transform.columns.3.x,
            transform.columns.3.y,
            transform.columns.3.z
        )
        
        sceneView.scene.rootNode.addChildNode(node)
        print("✅ Placed \(objectName) in front of camera")
    }
    
    // MARK: - Node Creation
    
    private func createNode(for objectName: String) -> SCNNode {
        let node = SCNNode()
        node.name = objectName
        
        // Try to load 3D model first
        if let modelNode = load3DModel(for: objectName) {
            node.addChildNode(modelNode)
            print("✅ Loaded 3D model for \(objectName)")
        } else {
            // Fallback to dummy geometry
            print("⚠️ Model not found for \(objectName), using fallback geometry")
            let geometry = createFallbackGeometry(for: objectName)
            let color = objectColors[objectName] ?? .systemGray
            geometry.firstMaterial?.diffuse.contents = color
            geometry.firstMaterial?.specular.contents = UIColor.white
            node.geometry = geometry
        }
        
        // Add rotation animation
        let rotationAction = SCNAction.rotateBy(x: 0, y: CGFloat.pi * 2, z: 0, duration: 4)
        let repeatAction = SCNAction.repeatForever(rotationAction)
        node.runAction(repeatAction)
        
        return node
    }
    
    // MARK: - 3D Model Loading
    
    private func load3DModel(for objectName: String) -> SCNNode? {
        guard let fileName = modelFiles[objectName] else {
            print("❌ No filename mapping for \(objectName)")
            return nil
        }
        
        print("🔍 Attempting to load: \(fileName)")
        
        // Try loading .scn file
        if let scene = SCNScene(named: "\(fileName).scn") {
            print("✅ Loaded .scn file: \(fileName).scn")
            let modelNode = SCNNode()
            for child in scene.rootNode.childNodes {
                modelNode.addChildNode(child)
            }
            return modelNode
        }
        
        // Try loading .usdz file
        if let scene = SCNScene(named: "\(fileName).usdz") {
            print("✅ Loaded .usdz file: \(fileName).usdz")
            let modelNode = SCNNode()
            for child in scene.rootNode.childNodes {
                modelNode.addChildNode(child)
            }
            return modelNode
        }
        
        // Try loading .dae file
        if let scene = SCNScene(named: "\(fileName).dae") {
            print("✅ Loaded .dae file: \(fileName).dae")
            let modelNode = SCNNode()
            for child in scene.rootNode.childNodes {
                modelNode.addChildNode(child)
            }
            return modelNode
        }
        
        print("❌ Could not find \(fileName).scn, \(fileName).usdz, or \(fileName).dae")
        return nil
    }
    
    // MARK: - Fallback Geometry
    
    private func createFallbackGeometry(for objectName: String) -> SCNGeometry {
        switch objectName {
        case "Space Dome":
            return SCNCylinder(radius: 0.2, height: 0.3)
        case "Oxygen Farm":
            return SCNBox(width: 0.25, height: 0.15, length: 0.2, chamferRadius: 0.02)
        case "Oxygen Tank":
            return SCNCylinder(radius: 0.08, height: 0.25)
        case "Sleeping Bag":
            return SCNBox(width: 0.15, height: 0.05, length: 0.3, chamferRadius: 0.01)
        case "Solar Panel":
            return SCNBox(width: 0.3, height: 0.02, length: 0.2, chamferRadius: 0.005)
        default:
            return SCNBox(width: 0.15, height: 0.15, length: 0.15, chamferRadius: 0.02)
        }
    }
    
    // MARK: - Node Selection
    
    func selectNode(_ node: SCNNode) {
        deselectNode()
        selectedNode = node
        
        // Highlight selected node
        highlightNode = SCNNode()
        highlightNode?.geometry = SCNBox(width: 0.3, height: 0.3, length: 0.3, chamferRadius: 0)
        highlightNode?.geometry?.firstMaterial?.diffuse.contents = UIColor.yellow.withAlphaComponent(0.3)
        highlightNode?.name = "highlight"
        node.addChildNode(highlightNode!)
    }
    
    func deselectNode() {
        selectedNode?.childNode(withName: "highlight", recursively: false)?.removeFromParentNode()
        highlightNode = nil
        selectedNode = nil
    }
    
    // MARK: - Object Manipulation
    
    func moveNode(_ node: SCNNode, to location: CGPoint) {
        guard let sceneView = sceneView else { return }
        
        let hitTestResults = sceneView.hitTest(location, types: .existingPlaneUsingExtent)
        if let result = hitTestResults.first {
            node.position = SCNVector3(
                result.worldTransform.columns.3.x,
                result.worldTransform.columns.3.y,
                result.worldTransform.columns.3.z
            )
        }
    }
    
    func scaleNode(_ node: SCNNode, by scale: Float) {
        let currentScale = node.scale
        let newScale = SCNVector3(
            currentScale.x * scale,
            currentScale.y * scale,
            currentScale.z * scale
        )
        
        // Limit scale between 0.1 and 3.0
        let clampedScale = SCNVector3(
            max(0.1, min(3.0, newScale.x)),
            max(0.1, min(3.0, newScale.y)),
            max(0.1, min(3.0, newScale.z))
        )
        
        node.scale = clampedScale
    }
    
    func scaleNodeUp(_ node: SCNNode) {
        let newScale = node.scale.x * 1.2
        SCNTransaction.begin()
        SCNTransaction.animationDuration = 0.2
        node.scale = SCNVector3(newScale, newScale, newScale)
        SCNTransaction.commit()
    }
    
    func scaleNodeDown(_ node: SCNNode) {
        let newScale = node.scale.x * 0.8
        SCNTransaction.begin()
        SCNTransaction.animationDuration = 0.2
        node.scale = SCNVector3(newScale, newScale, newScale)
        SCNTransaction.commit()
    }
    
    func rotateNode(_ node: SCNNode, by rotation: Float) {
        node.eulerAngles.y -= rotation
    }
    
    func resetNode(_ node: SCNNode) {
        SCNTransaction.begin()
        SCNTransaction.animationDuration = 0.3
        node.scale = SCNVector3(1, 1, 1)
        node.eulerAngles = SCNVector3(0, 0, 0)
        SCNTransaction.commit()
    }
    
    func deleteNode(_ node: SCNNode) {
        // Animate removal
        SCNTransaction.begin()
        SCNTransaction.animationDuration = 0.3
        node.opacity = 0
        node.scale = SCNVector3(0.01, 0.01, 0.01)
        SCNTransaction.completionBlock = {
            node.removeFromParentNode()
        }
        SCNTransaction.commit()
        
        deselectNode()
    }
}
