//
//  ARViewReoresentable.swift
//  DesingView
//
//  Created by Emre Kaya on 21.10.2025.
//
import SwiftUI
import ARKit
import SceneKit

struct ARViewRepresentable: UIViewRepresentable {
    @ObservedObject var viewModel: ARViewModel
    
    func makeUIView(context: Context) -> ARSCNView {
        let arView = ARSCNView()
        
        // Delegate
        arView.delegate = context.coordinator
        
        // ✅ Gelişmiş AR Configuration
        let configuration = ARWorldTrackingConfiguration()
        configuration.planeDetection = [.horizontal, .vertical]
        configuration.isLightEstimationEnabled = true
        
        // ✅ Dikey yüzey algılamayı güçlendir
        configuration.environmentTexturing = .automatic
        
        // ✅ Daha hassas yüzey algılama (iOS 13.4+)
        if ARWorldTrackingConfiguration.supportsSceneReconstruction(.mesh) {
            configuration.sceneReconstruction = .mesh
        }
        
        arView.session.run(configuration, options: [.resetTracking, .removeExistingAnchors])
        arView.autoenablesDefaultLighting = true
        arView.isUserInteractionEnabled = true
        
        // ❌ Debug options kapalı (XYZ çubukları yok)
        // Gerekirse sadece feature points için aç:
         #if DEBUG
         arView.debugOptions = [.showFeaturePoints]
         #endif
        
        // Tap Gesture Recognizer ekle
        let tapGesture = UITapGestureRecognizer(
            target: context.coordinator,
            action: #selector(Coordinator.handleTapGesture(_:))
        )
        tapGesture.numberOfTapsRequired = 1
        arView.addGestureRecognizer(tapGesture)
        
        print("📱 AR Session başlatıldı - Gelişmiş mod")
        print("🪑 Yerleştirilecek: \(viewModel.furniture.name)")
        print("✅ Yatay ve dikey düzlem algılama aktif")
        
        // ViewModel'e AR hazır olduğunu bildir
        DispatchQueue.main.async {
            viewModel.onARSessionReady()
        }
        
        return arView
    }
    
    func updateUIView(_ uiView: ARSCNView, context: Context) {
        // Gerekirse güncelleme burada yapılır
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(viewModel: viewModel)
    }
    
    // MARK: - Coordinator
    class Coordinator: NSObject, ARSCNViewDelegate {
        var viewModel: ARViewModel
        
        init(viewModel: ARViewModel) {
            self.viewModel = viewModel
            super.init()
        }
        
        // MARK: - Gesture Handler
        @objc func handleTapGesture(_ gesture: UITapGestureRecognizer) {
            guard let sceneView = gesture.view as? ARSCNView else {
                print("❌ SceneView bulunamadı")
                return
            }
            
            print("👆 DOKUNULDU!")
            
            let location = gesture.location(in: sceneView)
            print("📍 Touch location: \(location)")
            
            handleTap(at: location, in: sceneView)
        }
        
        // MARK: - Handle Tap (Gelişmiş Raycast)
        private func handleTap(at location: CGPoint, in sceneView: ARSCNView) {
            print("🔵 handleTap çağrıldı")
            
            // ✅ Strateji 1: Önce yatay yüzeyleri dene (mevcut düzlemler)
            var query = sceneView.raycastQuery(
                from: location,
                allowing: .existingPlaneGeometry,
                alignment: .horizontal
            )
            
            var results = query.flatMap { sceneView.session.raycast($0) } ?? []
            var isVertical = false
            
            // ✅ Strateji 2: Yatay bulunamadıysa dikey dene (mevcut düzlemler)
            if results.isEmpty {
                print("⚠️ Yatay yüzey bulunamadı, dikey deneniyor...")
                query = sceneView.raycastQuery(
                    from: location,
                    allowing: .existingPlaneGeometry,
                    alignment: .vertical
                )
                results = query.flatMap { sceneView.session.raycast($0) } ?? []
                isVertical = true
            }
            
            // ✅ Strateji 3: Hala bulamadıysa tahmine dayalı dene
            if results.isEmpty {
                print("⚠️ Mevcut yüzey yok, tahmine dayalı deneniyor...")
                query = sceneView.raycastQuery(
                    from: location,
                    allowing: .estimatedPlane,
                    alignment: .any
                )
                results = query.flatMap { sceneView.session.raycast($0) } ?? []
                
                // Eğer bulduysak, yüzey tipini kontrol et
                if let result = results.first,
                   let planeAnchor = result.anchor as? ARPlaneAnchor {
                    isVertical = (planeAnchor.alignment == .vertical)
                }
            }
            
            print("📊 Raycast sonuçları: \(results.count) adet")
            
            if let result = results.first {
                let position = SCNVector3(
                    result.worldTransform.columns.3.x,
                    result.worldTransform.columns.3.y,
                    result.worldTransform.columns.3.z
                )
                
                // Yüzey tipi kontrolü
                if let planeAnchor = result.anchor as? ARPlaneAnchor {
                    if planeAnchor.alignment == .vertical {
                        print("🧱 Dikey yüzey (duvar) tespit edildi")
                        isVertical = true
                    } else if planeAnchor.alignment == .horizontal {
                        print("📐 Yatay yüzey (yer/masa) tespit edildi")
                        isVertical = false
                    }
                }
                
                print("🎯 Pozisyon bulundu: \(position)")
                
                Task { @MainActor in
                    viewModel.placeFurniture(at: position, in: sceneView, isVertical: isVertical)
                }
            } else {
                print("❌ Hiçbir yüzey bulunamadı. Daha fazla hareket ettirin.")
            }
        }
        
        // MARK: - ARSCNViewDelegate Methods
        func renderer(_ renderer: SCNSceneRenderer, didAdd node: SCNNode, for anchor: ARAnchor) {
            guard let planeAnchor = anchor as? ARPlaneAnchor else { return }
            
            let width = planeAnchor.planeExtent.width
            let height = planeAnchor.planeExtent.height
            
            if planeAnchor.alignment == .horizontal {
                print("✅ Yatay yüzey algılandı: \(width) x \(height)")
            } else if planeAnchor.alignment == .vertical {
                print("🧱 Dikey yüzey (duvar) algılandı: \(width) x \(height)")
                
                // ✅ Duvar görselleştirmesi (test için - opsiyonel)
                // createPlaneVisualization(for: planeAnchor, on: node)
            }
        }
        
        func renderer(_ renderer: SCNSceneRenderer, didUpdate node: SCNNode, for anchor: ARAnchor) {
            // Yüzey güncellendiğinde (opsiyonel)
            guard let planeAnchor = anchor as? ARPlaneAnchor else { return }
            
            // Eski görselleştirme varsa güncelle
            node.enumerateChildNodes { (childNode, _) in
                childNode.removeFromParentNode()
            }
            
            // Yeni görselleştirme ekle (opsiyonel)
            // if planeAnchor.alignment == .vertical {
            //     createPlaneVisualization(for: planeAnchor, on: node)
            // }
        }
        
        // ✅ Duvar görselleştirme (test için - opsiyonel)
        private func createPlaneVisualization(for anchor: ARPlaneAnchor, on node: SCNNode) {
            let plane = SCNPlane(
                width: CGFloat(anchor.planeExtent.width),
                height: CGFloat(anchor.planeExtent.height)
            )
            
            let material = SCNMaterial()
            material.diffuse.contents = UIColor.cyan.withAlphaComponent(0.3)  // Mavi yarı şeffaf
            plane.materials = [material]
            
            let planeNode = SCNNode(geometry: plane)
            planeNode.position = SCNVector3(
                anchor.center.x,
                anchor.center.y,
                anchor.center.z
            )
            
            // Düzlemi döndür (ARKit'te düzlemler yatık gelir)
            planeNode.eulerAngles.x = -.pi / 2
            
            node.addChildNode(planeNode)
            print("👁️ Duvar görselleştirildi")
        }
        
        func session(_ session: ARSession, didFailWithError error: Error) {
            print("❌ AR Session hatası: \(error.localizedDescription)")
        }
        
        func sessionWasInterrupted(_ session: ARSession) {
            print("⚠️ AR Session kesintiye uğradı")
        }
        
        func sessionInterruptionEnded(_ session: ARSession) {
            print("✅ AR Session devam ediyor")
        }
        
        func session(_ session: ARSession, cameraDidChangeTrackingState camera: ARCamera) {
            // Kamera tracking durumu
            switch camera.trackingState {
            case .normal:
                print("📹 Tracking: Normal")
            case .notAvailable:
                print("⚠️ Tracking: Kullanılamıyor")
            case .limited(let reason):
                switch reason {
                case .excessiveMotion:
                    print("⚠️ Tracking: Çok hızlı hareket - Yavaşlayın")
                case .insufficientFeatures:
                    print("⚠️ Tracking: Yetersiz özellik - Daha düz yüzey bulun")
                case .initializing:
                    print("⏳ Tracking: Başlatılıyor...")
                case .relocalizing:
                    print("🔄 Tracking: Yeniden konumlanıyor")
                @unknown default:
                    print("⚠️ Tracking: Bilinmeyen durum")
                }
            }
        }
    }
}

// MARK: - Preview
#Preview {
    ARViewRepresentable(viewModel: ARViewModel(furniture: Furniture.sampleData[0]))
}
