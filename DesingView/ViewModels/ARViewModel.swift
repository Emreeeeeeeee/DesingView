//
//  ARViewModel.swift
//  DesingView
//
//  Created by Emre Kaya on 21.10.2025.
//

import Foundation
import ARKit
import SceneKit
import Combine

@MainActor
class ARViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var isPlacementEnabled: Bool = true
    @Published var placedFurnitureCount: Int = 0
    @Published var canUndo: Bool = false
    @Published var showingAlert: Bool = false
    @Published var alertMessage: String = ""
    @Published var isARReady: Bool = false
    
    // MARK: - Properties
    let furniture: Furniture
    private var placedNodes: [SCNNode] = []
    private let maxPlacedItems: Int = 20
    
    // MARK: - Initialization
    init(furniture: Furniture) {
        self.furniture = furniture
        print("📱 ARViewModel oluşturuldu: \(furniture.name)")
    }
    
    // MARK: - AR Actions
    func onARSessionReady() {
        isARReady = true
        print("✅ AR Session hazır")
    }
    
    func placeFurniture(at position: SCNVector3, in sceneView: ARSCNView, isVertical: Bool = false) {
        print("🔵 placeFurniture çağrıldı!")
        print("📍 Pozisyon: \(position)")
        print("🪑 Mobilya: \(furniture.name)")
        print("📏 Yüzey tipi: \(isVertical ? "Dikey (Duvar)" : "Yatay (Yer)")")
        
        guard placedFurnitureCount < maxPlacedItems else {
            showAlert(message: "Maksimum \(maxPlacedItems) mobilya yerleştirebilirsiniz!")
            return
        }
        
        let node = createFurnitureNode()
        node.position = position
        
        if isVertical && (furniture.type == .frame) {
            if let cameraNode = sceneView.pointOfView {
                let cameraPosition = cameraNode.position
                node.look(at: cameraPosition)
                print("🖼️ Çerçeve duvara döndürüldü")
            }
        }
        
        sceneView.scene.rootNode.addChildNode(node)
        placedNodes.append(node)
        placedFurnitureCount += 1
        canUndo = true
        
        print("✅✅✅ Mobilya başarıyla yerleştirildi! Toplam: \(placedFurnitureCount)")
        
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }
    
    func undoLastPlacement() {
        guard let lastNode = placedNodes.popLast() else { return }
        lastNode.removeFromParentNode()
        placedFurnitureCount -= 1
        canUndo = !placedNodes.isEmpty
        print("↩️ Son mobilya kaldırıldı")
    }
    
    func resetScene(in sceneView: ARSCNView) {
        placedNodes.forEach { $0.removeFromParentNode() }
        placedNodes.removeAll()
        placedFurnitureCount = 0
        canUndo = false
        print("🔄 Sahne sıfırlandı")
    }
    
    func deleteSelected(node: SCNNode) {
        if let index = placedNodes.firstIndex(of: node) {
            placedNodes.remove(at: index)
            node.removeFromParentNode()
            placedFurnitureCount -= 1
            canUndo = !placedNodes.isEmpty
            print("🗑️ Mobilya silindi")
        }
    }
    
    // MARK: - Node Creation
    private func createFurnitureNode() -> SCNNode {
        print("🔨 Node oluşturuluyor: \(furniture.type.rawValue)")
        
        if furniture.hasCustomModel, let modelFileName = furniture.modelFileName {
            if let customNode = loadCustomModel(fileName: modelFileName) {
                print("✅ Custom model yüklendi: \(modelFileName)")
                return customNode
            } else {
                print("⚠️ Custom model yüklenemedi, varsayılana dönülüyor")
            }
        }
        
        switch furniture.type {
        case .table, .desk:
            return createTableNode()
        case .vase:
            return createVaseNode()
        case .plant:
            return createPlantNode()
        case .lamp:
            return createLampNode()
        case .frame:
            return createFrameNode()
        case .instrument, .toy:
            return createDefaultNode()
        default:
            return createTableNode()
        }
    }
    
    // MARK: - Custom Model Loading
    private func loadCustomModel(fileName: String) -> SCNNode? {
        let name = fileName.replacingOccurrences(of: ".usdz", with: "")
        
        guard let url = Bundle.main.url(forResource: name, withExtension: "usdz") else {
            print("❌ Model dosyası bulunamadı: \(fileName)")
            return nil
        }
        
        do {
            let scene = try SCNScene(url: url, options: nil)
            let modelNode = SCNNode()
            
            for child in scene.rootNode.childNodes {
                modelNode.addChildNode(child)
            }
            
            let boundingBox = modelNode.boundingBox
            let minVec = boundingBox.min
            let maxVec = boundingBox.max
            
            let width = CGFloat(maxVec.x - minVec.x)
            let height = CGFloat(maxVec.y - minVec.y)
            let depth = CGFloat(maxVec.z - minVec.z)
            
            print("📏 Orijinal: W:\(width) H:\(height) D:\(depth)")
            
            let targetWidth = CGFloat(furniture.width)
            let targetHeight = CGFloat(furniture.height)
            let targetDepth = CGFloat(furniture.depth)
            
            let maxOriginal = Swift.max(width, Swift.max(height, depth))
            let maxTarget = Swift.max(targetWidth, Swift.max(targetHeight, targetDepth))
            
            guard maxOriginal > 0 else {
                print("⚠️ Model boyutu 0")
                modelNode.scale = SCNVector3(x: 1, y: 1, z: 1)
                return modelNode
            }
            
            let scale = Float(maxTarget / maxOriginal)
            modelNode.scale = SCNVector3(x: scale, y: scale, z: scale)
            
            print("✅ Ölçek: x\(scale)")
            
            modelNode.castsShadow = true
            modelNode.enumerateChildNodes { (child, _) in
                child.castsShadow = true
            }
            
            return modelNode
            
        } catch {
            print("❌ Hata: \(error.localizedDescription)")
            return nil
        }
    }
    
    // MARK: - Table Node
    private func createTableNode() -> SCNNode {
        let tableTop = SCNBox(width: CGFloat(furniture.width), height: 0.03, length: CGFloat(furniture.depth), chamferRadius: 0.01)
        let material = SCNMaterial()
        material.diffuse.contents = furniture.uiColor
        material.roughness.contents = 0.8
        material.metalness.contents = 0.1
        tableTop.materials = [material]
        
        let tableTopNode = SCNNode(geometry: tableTop)
        let legHeight = CGFloat(furniture.height - 0.03)
        let legWidth: CGFloat = 0.05
        
        let legPositions: [(Float, Float)] = [
            (Float(furniture.width / 2 - 0.05), Float(furniture.depth / 2 - 0.05)),
            (Float(-furniture.width / 2 + 0.05), Float(furniture.depth / 2 - 0.05)),
            (Float(furniture.width / 2 - 0.05), Float(-furniture.depth / 2 + 0.05)),
            (Float(-furniture.width / 2 + 0.05), Float(-furniture.depth / 2 + 0.05))
        ]
        
        for (x, z) in legPositions {
            let leg = SCNBox(width: legWidth, height: legHeight, length: legWidth, chamferRadius: 0.005)
            leg.materials = [material]
            let legNode = SCNNode(geometry: leg)
            legNode.position = SCNVector3(x: x, y: -Float(legHeight / 2 + 0.015), z: z)
            tableTopNode.addChildNode(legNode)
        }
        
        tableTopNode.castsShadow = true
        return tableTopNode
    }
    
    // MARK: - Vase Node
    private func createVaseNode() -> SCNNode {
        let vase = SCNCylinder(radius: CGFloat(furniture.width / 2), height: CGFloat(furniture.height))
        let material = SCNMaterial()
        material.diffuse.contents = furniture.uiColor
        material.roughness.contents = 0.3
        material.metalness.contents = 0.2
        vase.materials = [material]
        
        let vaseNode = SCNNode(geometry: vase)
        vaseNode.castsShadow = true
        return vaseNode
    }
    
    // MARK: - Plant Node
    private func createPlantNode() -> SCNNode {
        let parentNode = SCNNode()
        
        let pot = SCNCylinder(radius: CGFloat(furniture.width / 2), height: CGFloat(furniture.height * 0.3))
        let potMaterial = SCNMaterial()
        potMaterial.diffuse.contents = furniture.uiColor
        pot.materials = [potMaterial]
        
        let potNode = SCNNode(geometry: pot)
        potNode.position = SCNVector3(x: 0, y: Float(furniture.height * 0.15), z: 0)
        parentNode.addChildNode(potNode)
        
        let stem = SCNCylinder(radius: CGFloat(furniture.width / 4), height: CGFloat(furniture.height * 0.7))
        let stemMaterial = SCNMaterial()
        stemMaterial.diffuse.contents = UIColor.systemGreen
        stem.materials = [stemMaterial]
        
        let stemNode = SCNNode(geometry: stem)
        stemNode.position = SCNVector3(x: 0, y: Float(furniture.height * 0.65), z: 0)
        parentNode.addChildNode(stemNode)
        
        let leaves = SCNSphere(radius: CGFloat(furniture.width * 0.4))
        let leavesMaterial = SCNMaterial()
        leavesMaterial.diffuse.contents = UIColor(red: 0.0, green: 0.6, blue: 0.2, alpha: 1.0)
        leaves.materials = [leavesMaterial]
        
        let leavesNode = SCNNode(geometry: leaves)
        leavesNode.position = SCNVector3(x: 0, y: Float(furniture.height), z: 0)
        parentNode.addChildNode(leavesNode)
        
        parentNode.castsShadow = true
        return parentNode
    }
    
    // MARK: - Lamp Node
    private func createLampNode() -> SCNNode {
        let parentNode = SCNNode()
        
        let stand = SCNCylinder(radius: CGFloat(furniture.width / 2), height: CGFloat(furniture.height * 0.7))
        let standMaterial = SCNMaterial()
        standMaterial.diffuse.contents = furniture.uiColor
        standMaterial.metalness.contents = 0.6
        stand.materials = [standMaterial]
        
        let standNode = SCNNode(geometry: stand)
        standNode.position = SCNVector3(x: 0, y: Float(furniture.height * 0.35), z: 0)
        parentNode.addChildNode(standNode)
        
        let shade = SCNCone(topRadius: 0, bottomRadius: CGFloat(furniture.width * 1.2), height: CGFloat(furniture.height * 0.3))
        let shadeMaterial = SCNMaterial()
        shadeMaterial.diffuse.contents = UIColor(white: 0.9, alpha: 1.0)
        shadeMaterial.emission.contents = UIColor(white: 0.3, alpha: 1.0)
        shade.materials = [shadeMaterial]
        
        let shadeNode = SCNNode(geometry: shade)
        shadeNode.position = SCNVector3(x: 0, y: Float(furniture.height * 0.85), z: 0)
        parentNode.addChildNode(shadeNode)
        
        parentNode.castsShadow = true
        return parentNode
    }
    
    // MARK: - Frame Node
    private func createFrameNode() -> SCNNode {
        let frame = SCNBox(width: CGFloat(furniture.width), height: CGFloat(furniture.height), length: CGFloat(furniture.depth), chamferRadius: 0.01)
        let material = SCNMaterial()
        material.diffuse.contents = furniture.uiColor
        material.roughness.contents = 0.5
        frame.materials = [material]
        
        let frameNode = SCNNode(geometry: frame)
        
        let canvas = SCNBox(width: CGFloat(furniture.width * 0.9), height: CGFloat(furniture.height * 0.9), length: CGFloat(furniture.depth * 0.5), chamferRadius: 0)
        let canvasMaterial = SCNMaterial()
        canvasMaterial.diffuse.contents = UIColor.white
        canvas.materials = [canvasMaterial]
        
        let canvasNode = SCNNode(geometry: canvas)
        canvasNode.position = SCNVector3(x: 0, y: 0, z: Float(furniture.depth * 0.25))
        frameNode.addChildNode(canvasNode)
        
        frameNode.castsShadow = true
        return frameNode
    }
    
    // MARK: - Default Node
    private func createDefaultNode() -> SCNNode {
        let box = SCNBox(width: CGFloat(furniture.width), height: CGFloat(furniture.height), length: CGFloat(furniture.depth), chamferRadius: 0.01)
        let material = SCNMaterial()
        material.diffuse.contents = furniture.uiColor
        material.roughness.contents = 0.6
        box.materials = [material]
        
        let node = SCNNode(geometry: box)
        node.castsShadow = true
        return node
    }
    
    // MARK: - Helper
    private func showAlert(message: String) {
        alertMessage = message
        showingAlert = true
    }
}
