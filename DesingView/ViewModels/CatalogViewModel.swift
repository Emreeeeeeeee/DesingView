//
//  CatalogViewModel.swift
//  DesingView
//
//  Created by Emre Kaya on 21.10.2025.
//

import Foundation
import SwiftUI
import Combine

@MainActor
class CatalogViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var furnitureList: [Furniture] = []
    @Published var searchText: String = ""
    @Published var selectedType: FurnitureType?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var showingARView: Bool = false
    @Published var selectedFurniture: Furniture?
    
    // MARK: - Dependencies
    private let furnitureService: FurnitureServiceProtocol
    
    // MARK: - Computed Properties
    var filteredFurniture: [Furniture] {
        var result = furnitureList
        
        // Tip filtreleme
        if let selectedType = selectedType {
            result = result.filter { $0.type == selectedType }
        }
        
        // Arama filtreleme
        if !searchText.isEmpty {
            result = furnitureService.searchFurniture(query: searchText)
        }
        
        return result
    }
    
    var furnitureCount: Int {
        filteredFurniture.count
    }
    
    // MARK: - Initialization
    init(furnitureService: FurnitureServiceProtocol = FurnitureService.shared) {
        self.furnitureService = furnitureService
        loadFurniture()
    }
    
    // MARK: - Actions
    func loadFurniture() {
        isLoading = true
        errorMessage = nil
        
        // Simulate loading delay (gerçek uygulamada API çağrısı olur)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.furnitureList = self.furnitureService.getAllFurniture()
            self.isLoading = false
            print("✅ \(self.furnitureList.count) mobilya yüklendi")
        }
    }
    
    func selectFurniture(_ furniture: Furniture) {
        selectedFurniture = furniture
        showingARView = true
        print("🪑 Seçilen mobilya: \(furniture.name)")
    }
    
    func filterByType(_ type: FurnitureType?) {
        selectedType = type
        print("🔍 Filtre: \(type?.rawValue ?? "Tümü")")
    }
    
    func clearFilters() {
        selectedType = nil
        searchText = ""
        print("🧹 Filtreler temizlendi")
    }
    
    func refresh() {
        print("🔄 Yenileniyor...")
        loadFurniture()
    }
}

