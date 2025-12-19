//
//  Furniture.swift
//  DesingView
//
//  Created by Emre Kaya on 21.10.2025.
//

// Models/Furniture.swift

import UIKit
import SwiftUI

enum FurnitureType: String, Codable {
    case table = "Masa"
    case chair = "Sandalye"
    case sofa = "Koltuk"
    case shelf = "Raf"
    case desk = "Çalışma Masası"
    case decoration = "Süs Eşyası"
    case vase = "Vazo"
    case plant = "Bitki"
    case lamp = "Lamba"
    case frame = "Çerçeve"
    case instrument = "Müzik Aleti"
    case toy = "Oyuncak"
}

struct Furniture: Identifiable, Codable {
    let id: String
    let name: String
    let type: FurnitureType
    let dimensions: String
    let material: String
    let colorHex: String
    let icon: String
    
    // 3D boyutlar (metre - ARKit için)
    let width: Float
    let height: Float
    let depth: Float
    
    // ✅ Model dosya adı (opsiyonel)
    let modelFileName: String?
    
    // Computed property - SwiftUI Color
    var color: Color {
        Color(hex: colorHex)
    }
    
    // Computed property - UIColor (ARKit için)
    var uiColor: UIColor {
        UIColor(hex: colorHex) ?? .brown
    }
    
    // ✅ Custom model var mı kontrolü
    var hasCustomModel: Bool {
        modelFileName != nil
    }
}

// MARK: - Sample Data
extension Furniture {
    static let sampleData: [Furniture] = [
        // MASALAR
        Furniture(
            id: UUID().uuidString,
            name: "Yemek Masası",
            type: .table,
            dimensions: "120 x 80 cm",
            material: "Ahşap",
            colorHex: "#996633",
            icon: "🪑",
            width: 1.2,
            height: 0.75,
            depth: 0.8,
            modelFileName: nil
        ),
        Furniture(
            id: UUID().uuidString,
            name: "Çalışma Masası",
            type: .desk,
            dimensions: "140 x 70 cm",
            material: "Modern - Beyaz",
            colorHex: "#FFFFFF",
            icon: "💼",
            width: 1.4,
            height: 0.75,
            depth: 0.7,
            modelFileName: nil
        ),
        Furniture(
            id: UUID().uuidString,
            name: "Kahve Masası",
            type: .table,
            dimensions: "90 x 90 cm",
            material: "Metal - Siyah",
            colorHex: "#333333",
            icon: "☕️",
            width: 0.9,
            height: 0.45,
            depth: 0.9,
            modelFileName: nil
        ),
        Furniture(
            id: UUID().uuidString,
            name: "Konsol Masa",
            type: .table,
            dimensions: "100 x 35 cm",
            material: "Ceviz",
            colorHex: "#8B4513",
            icon: "🎨",
            width: 1.0,
            height: 0.75,
            depth: 0.35,
            modelFileName: nil
        ),
        Furniture(
            id: UUID().uuidString,
            name: "Yuvarlak Masa",
            type: .table,
            dimensions: "Ø 100 cm",
            material: "Cam - Şeffaf",
            colorHex: "#E6E6E6",
            icon: "⭕️",
            width: 1.0,
            height: 0.75,
            depth: 1.0,
            modelFileName: nil
        ),
        Furniture(
            id: UUID().uuidString,
            name: "Bar Masası",
            type: .table,
            dimensions: "120 x 60 cm",
            material: "Endüstriyel",
            colorHex: "#808080",
            icon: "🍺",
            width: 1.2,
            height: 1.05,
            depth: 0.6,
            modelFileName: nil
        ),
        Furniture(
            id: UUID().uuidString,
            name: "Laptop Masası",
            type: .desk,
            dimensions: "80 x 50 cm",
            material: "Bambu",
            colorHex: "#D2B48C",
            icon: "💻",
            width: 0.8,
            height: 0.75,
            depth: 0.5,
            modelFileName: nil
        ),
        Furniture(
            id: UUID().uuidString,
            name: "Çocuk Masası",
            type: .table,
            dimensions: "70 x 50 cm",
            material: "Renkli",
            colorHex: "#FF69B4",
            icon: "🧸",
            width: 0.7,
            height: 0.55,
            depth: 0.5,
            modelFileName: nil
        ),
        Furniture(
            id: UUID().uuidString,
            name: "Piknik Masası",
            type: .table,
            dimensions: "180 x 75 cm",
            material: "Çam - Doğal",
            colorHex: "#CD853F",
            icon: "🏕️",
            width: 1.8,
            height: 0.75,
            depth: 0.75,
            modelFileName: nil
        ),
        Furniture(
            id: UUID().uuidString,
            name: "Toplantı Masası",
            type: .table,
            dimensions: "240 x 120 cm",
            material: "Meşe - Koyu",
            colorHex: "#654321",
            icon: "👔",
            width: 2.4,
            height: 0.75,
            depth: 1.2,
            modelFileName: nil
        ),
        Furniture(
            id: UUID().uuidString,
            name: "Sehpa",
            type: .table,
            dimensions: "50 x 50 cm",
            material: "Mermer - Beyaz",
            colorHex: "#F5F5F5",
            icon: "🔲",
            width: 0.5,
            height: 0.45,
            depth: 0.5,
            modelFileName: nil
        ),
        
        // SÜS EŞYALARI
        Furniture(
            id: UUID().uuidString,
            name: "Dekoratif Vazo",
            type: .vase,
            dimensions: "Ø 20 cm, H: 40 cm",
            material: "Seramik - Mavi",
            colorHex: "#4169E1",
            icon: "🏺",
            width: 0.2,
            height: 0.4,
            depth: 0.2,
            modelFileName: nil
        ),
        Furniture(
            id: UUID().uuidString,
            name: "Saksı",
            type: .plant,
            dimensions: "Ø 30 cm, H: 50 cm",
            material: "Terracotta - Turuncu",
            colorHex: "#E97451",
            icon: "🪴",
            width: 0.3,
            height: 0.5,
            depth: 0.3,
            modelFileName: nil
        ),
        Furniture(
            id: UUID().uuidString,
            name: "Büyük Monstera",
            type: .plant,
            dimensions: "Ø 40 cm, H: 120 cm",
            material: "Bitki - Yeşil",
            colorHex: "#228B22",
            icon: "🌿",
            width: 0.4,
            height: 1.2,
            depth: 0.4,
            modelFileName: nil
        ),
        Furniture(
            id: UUID().uuidString,
            name: "Masa Lambası",
            type: .lamp,
            dimensions: "Ø 15 cm, H: 45 cm",
            material: "Metal - Altın",
            colorHex: "#FFD700",
            icon: "💡",
            width: 0.15,
            height: 0.45,
            depth: 0.15,
            modelFileName: nil
        ),
        Furniture(
            id: UUID().uuidString,
            name: "Ayaklı Lamba",
            type: .lamp,
            dimensions: "Ø 30 cm, H: 150 cm",
            material: "Ahşap - Siyah",
            colorHex: "#1C1C1C",
            icon: "🕯️",
            width: 0.3,
            height: 1.5,
            depth: 0.3,
            modelFileName: nil
        ),
        Furniture(
            id: UUID().uuidString,
            name: "Duvar Tablosu",
            type: .frame,
            dimensions: "80 x 60 cm",
            material: "Çerçeve - Ahşap",
            colorHex: "#8B4513",
            icon: "🖼️",
            width: 0.8,
            height: 0.6,
            depth: 0.05,
            modelFileName: nil
        ),
        Furniture(
            id: UUID().uuidString,
            name: "Büyük Ayna",
            type: .frame,
            dimensions: "120 x 180 cm",
            material: "Çerçeve - Gümüş",
            colorHex: "#C0C0C0",
            icon: "🪞",
            width: 1.2,
            height: 1.8,
            depth: 0.05,
            modelFileName: nil
        ),
        
        // ✅ CUSTOM 3D MODELLER
        Furniture(
            id: UUID().uuidString,
            name: "Fender Stratocaster",
            type: .instrument,
            dimensions: "100 x 35 x 5 cm",
            material: "Ahşap & Metal",
            colorHex: "#D4A574",
            icon: "🎸",
            width: 1.0,
            height: 0.05,
            depth: 0.35,
            modelFileName: "fender_stratocaster.usdz"
        ),
        Furniture(
            id: UUID().uuidString,
            name: "Oyuncak Uçak",
            type: .toy,
            dimensions: "40 x 15 x 40 cm",
            material: "Ahşap - Vintage",
            colorHex: "#8B4513",
            icon: "✈️",
            width: 0.40,
            height: 0.15,
            depth: 0.40,
            modelFileName: "toy_biplane_realistic.usdz"
        )
    ]
}
