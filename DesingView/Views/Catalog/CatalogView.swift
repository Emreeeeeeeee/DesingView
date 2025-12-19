//
//  CatalogView.swift
//  DesingView
//
//  Created by Emre Kaya on 21.10.2025.
//

import SwiftUI

struct CatalogView: View {
    @StateObject private var viewModel = CatalogViewModel()
    
    var body: some View {
        NavigationStack {
            ZStack {
                if viewModel.isLoading {
                    ProgressView("Yükleniyor...")
                } else {
                    furnitureList
                }
            }
            .navigationTitle("DecorView")
            .navigationBarTitleDisplayMode(.large)
            .searchable(
                text: $viewModel.searchText,
                prompt: "Mobilya ara..."
            )
            .toolbar {
                toolbarContent
            }
            .sheet(isPresented: $viewModel.showingARView) {
                if let furniture = viewModel.selectedFurniture {
                    ARViewContainer(furniture: furniture)
                }
            }
            .refreshable {
                viewModel.refresh()
            }
        }
    }
    
    // MARK: - Furniture List
    private var furnitureList: some View {
        List {
            if viewModel.filteredFurniture.isEmpty {
                emptyState
            } else {
                ForEach(viewModel.filteredFurniture) { furniture in
                    Button {
                        viewModel.selectFurniture(furniture)
                    } label: {
                        FurnitureRow(furniture: furniture)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .listStyle(.plain)
    }
    
    // MARK: - Empty State
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 50))
                .foregroundColor(.secondary)
            
            Text("Mobilya Bulunamadı")
                .font(.headline)
            
            Text("Farklı bir arama yapmayı deneyin")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .listRowSeparator(.hidden)
    }
    
    // MARK: - Toolbar
    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .navigationBarTrailing) {
            Menu {
                Button {
                    viewModel.clearFilters()
                } label: {
                    Label("Tümü", systemImage: "square.grid.2x2")
                }
                
                Divider()
                
                // Masalar
                Section("Masalar") {
                    Button {
                        viewModel.filterByType(.table)
                    } label: {
                        Label("Masa", systemImage: "checkmark")
                    }
                    
                    Button {
                        viewModel.filterByType(.desk)
                    } label: {
                        Label("Çalışma Masası", systemImage: "checkmark")
                    }
                }
                
                // Süs Eşyaları
                Section("Süs Eşyaları") {
                    Button {
                        viewModel.filterByType(.vase)
                    } label: {
                        Label("Vazo", systemImage: "checkmark")
                    }
                    
                    Button {
                        viewModel.filterByType(.plant)
                    } label: {
                        Label("Bitki", systemImage: "checkmark")
                    }
                    
                    Button {
                        viewModel.filterByType(.lamp)
                    } label: {
                        Label("Lamba", systemImage: "checkmark")
                    }
                    
                    Button {
                        viewModel.filterByType(.frame)
                    } label: {
                        Label("Çerçeve", systemImage: "checkmark")
                    }
                }
                Section("Diğer") {
                                Button {
                                    viewModel.filterByType(.instrument)
                                } label: {
                                    Label("Müzik Aleti", systemImage: "checkmark")
                                }
                                
                                Button {
                                    viewModel.filterByType(.toy)
                                } label: {
                                    Label("Oyuncak", systemImage: "checkmark")
                                }
                            }
            } label: {
                Label("Filtre", systemImage: "line.3.horizontal.decrease.circle")
            }
        }
        
        ToolbarItem(placement: .navigationBarLeading) {
            Text("\(viewModel.furnitureCount) Mobilya")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }
}

#Preview {
    CatalogView()
}


