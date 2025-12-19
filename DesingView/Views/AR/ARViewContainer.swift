//
//  ARViewContainer.swift
//  DesingView
//
//  Created by Emre Kaya on 21.10.2025.
//

import SwiftUI

struct ARViewContainer: View {
    let furniture: Furniture
    @StateObject private var viewModel: ARViewModel
    @Environment(\.dismiss) var dismiss
    
    init(furniture: Furniture) {
        self.furniture = furniture
        _viewModel = StateObject(wrappedValue: ARViewModel(furniture: furniture))
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // AR View
                ARViewRepresentable(viewModel: viewModel)
                    .edgesIgnoringSafeArea(.all)
                
                // Overlay UI
                VStack {
                    // Top Info Bar
                    if !viewModel.isARReady {
                        topInfoBar
                    }
                    
                    // ✅ Dinamik ipucu (AR hazır ama mobilya yerleştirilmemiş)
                    if viewModel.isARReady && viewModel.placedFurnitureCount == 0 {
                        dynamicHintView
                    }
                    
                    Spacer()
                    
                    // Bottom Toolbar
                    bottomToolbar
                }
            }
            .navigationTitle(furniture.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Kapat") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Text("\(viewModel.placedFurnitureCount)")
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
            }
            .alert("Bilgi", isPresented: $viewModel.showingAlert) {
                Button("Tamam", role: .cancel) {}
            } message: {
                Text(viewModel.alertMessage)
            }
        }
    }
    
    // MARK: - Top Info Bar
    private var topInfoBar: some View {
        VStack(spacing: 8) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .white))
            
            // ✅ Mobilya tipine göre özel mesaj
            if viewModel.furniture.type == .frame {
                Text("Duvar aranıyor...")
                    .font(.subheadline)
                    .foregroundColor(.white)
                
                Text("Telefonu duvara çevirin ve yavaşça hareket ettirin")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            } else {
                Text("Yüzey aranıyor...")
                    .font(.subheadline)
                    .foregroundColor(.white)
                
                Text("Telefonu yavaşça hareket ettirin")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.8))
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(12)
        .padding()
    }
    
    // MARK: - Dynamic Hint View ✅
    private var dynamicHintView: some View {
        VStack(spacing: 4) {
            if viewModel.furniture.type == .frame {
                Label("Duvara dokunarak yerleştirin", systemImage: "hand.tap")
                    .font(.caption)
                    .foregroundColor(.white)
            } else {
                Label("Yere dokunarak yerleştirin", systemImage: "hand.tap")
                    .font(.caption)
                    .foregroundColor(.white)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.black.opacity(0.6))
        .cornerRadius(20)
        .padding(.top, 8)
    }
    
    // MARK: - Bottom Toolbar
    private var bottomToolbar: some View {
        HStack(spacing: 40) {
            // Katalog
            ToolbarButton(
                icon: "list.bullet",
                label: "Katalog",
                action: { dismiss() }
            )
            
            // Geri Al
            ToolbarButton(
                icon: "arrow.uturn.backward",
                label: "Geri Al",
                isEnabled: viewModel.canUndo,
                action: { viewModel.undoLastPlacement() }
            )
            
            // Sıfırla
            ToolbarButton(
                icon: "arrow.clockwise",
                label: "Sıfırla",
                action: { showResetConfirmation() }
            )
        }
        .padding(.vertical, 16)
        .padding(.horizontal)
        .background(.ultraThinMaterial)
        .cornerRadius(16)
        .padding()
    }
    
    // MARK: - Actions
    private func showResetConfirmation() {
        viewModel.alertMessage = "Tüm mobilyalar silinecek. Emin misiniz?"
        viewModel.showingAlert = true
        
        // TODO: Alert'te "Evet" seçilirse resetScene çağır
    }
}

// MARK: - Toolbar Button Component
struct ToolbarButton: View {
    let icon: String
    let label: String
    var isEnabled: Bool = true
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(isEnabled ? .primary : .secondary)
                
                Text(label)
                    .font(.caption)
                    .foregroundColor(isEnabled ? .primary : .secondary)
            }
            .frame(width: 80)
        }
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1.0 : 0.5)
    }
}

#Preview {
    ARViewContainer(furniture: Furniture.sampleData[0])
}
