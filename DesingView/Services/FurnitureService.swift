//
//  FurnitureService.swift
//  DesingView
//
//  Created by Emre Kaya on 21.10.2025.
//

import Foundation

// MARK: - Furniture Service Protocol
protocol FurnitureServiceProtocol {
    func getAllFurniture() -> [Furniture]
    func getFurniture(by id: String) -> Furniture?
    func getFurniture(by type: FurnitureType) -> [Furniture]
    func searchFurniture(query: String) -> [Furniture]
}

// MARK: - Furniture Service Implementation
class FurnitureService: FurnitureServiceProtocol {
    
    // Singleton pattern
    static let shared = FurnitureService()  // ✅ @MainActor yok
    
    private init() {}
    
    // Şimdilik hardcoded data
    private let furnitureData = Furniture.sampleData
    
    func getAllFurniture() -> [Furniture] {
        return furnitureData
    }
    
    func getFurniture(by id: String) -> Furniture? {
        return furnitureData.first { $0.id == id }
    }
    
    func getFurniture(by type: FurnitureType) -> [Furniture] {
        return furnitureData.filter { $0.type == type }
    }
    
    func searchFurniture(query: String) -> [Furniture] {
        guard !query.isEmpty else { return furnitureData }
        
        let lowercasedQuery = query.lowercased()
        return furnitureData.filter {
            $0.name.lowercased().contains(lowercasedQuery) ||
            $0.material.lowercased().contains(lowercasedQuery) ||
            $0.type.rawValue.lowercased().contains(lowercasedQuery)
        }
    }
}
