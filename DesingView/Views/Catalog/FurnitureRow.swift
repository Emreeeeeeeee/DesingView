//
//  FurnitureRow.swift
//  DesingView
//
//  Created by Emre Kaya on 21.10.2025.
//

import SwiftUI

struct FurnitureRow: View {
    let furniture: Furniture
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon with background
            ZStack {
                Circle()
                    .fill(furniture.color.opacity(0.2))
                    .frame(width: 60, height: 60)
                
                Text(furniture.icon)
                    .font(.system(size: 30))
            }
            
            // Text Content
            VStack(alignment: .leading, spacing: 6) {
                Text(furniture.name)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text(furniture.dimensions)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Text(furniture.material)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(furniture.color.opacity(0.1))
                    .cornerRadius(4)
            }
            
            Spacer()
            
            // Chevron
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle())
    }
}

#Preview {
    List {
        FurnitureRow(furniture: Furniture.sampleData[0])
        FurnitureRow(furniture: Furniture.sampleData[1])
        FurnitureRow(furniture: Furniture.sampleData[2])
    }
}
