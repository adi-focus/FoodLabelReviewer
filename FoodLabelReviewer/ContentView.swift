//
//  ContentView.swift
//  FoodLabelReviewer
//
//  Created by Adi Jadhav on 10/15/25.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var items: [Item]
    @StateObject private var apiService = OpenFoodFactsService.shared
    @State private var isScanning = false
    @State private var scannedCode = ""
    @State private var nutritionData: NutritionDisplayData?
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showingError = false

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                if isScanning {
                    BarcodeScannerView(
                        scannedCode: $scannedCode,
                        isScanning: $isScanning,
                        onCodeScanned: handleBarcodeScanned
                    )
                    .ignoresSafeArea()
                } else {
                    mainContentView
                }
            }
            .navigationTitle("Food Label Reviewer")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(isScanning ? "Stop" : "Scan") {
                        if isScanning {
                            stopScanning()
                        } else {
                            startScanning()
                        }
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(isScanning ? Color.red : Color.blue)
                    .cornerRadius(8)
                }
            }
        }
        .alert("Error", isPresented: $showingError) {
            Button("OK") { }
        } message: {
            Text(errorMessage ?? "An unknown error occurred")
        }
    }
    
    private var mainContentView: some View {
        VStack(spacing: 20) {
            // Header
            VStack(spacing: 12) {
                Image(systemName: "barcode.viewfinder")
                    .font(.system(size: 60))
                    .foregroundColor(.blue)
                
                Text("Scan a barcode to get nutrition information")
                    .font(.headline)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.secondary)
                
                Text("Tap the Scan button to start")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .padding(.top, 40)
            
            Spacer()
            
            // Recent scans
            if !items.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Recent Scans")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    List {
                        ForEach(items) { item in
                            NavigationLink {
                                if let nutritionData = item.nutritionData {
                                    NutritionResultsView(nutritionData: nutritionData)
                                } else {
                                    Text("No nutrition data available")
                                        .foregroundColor(.secondary)
                                }
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(item.productName ?? "Unknown Product")
                                        .font(.headline)
                                    Text(item.barcode ?? "No barcode")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    Text(item.timestamp, format: Date.FormatStyle(date: .abbreviated, time: .shortened))
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        .onDelete(perform: deleteItems)
                    }
                    .listStyle(PlainListStyle())
                }
            }
            
            Spacer()
        }
        .padding()
    }
    
    private func startScanning() {
        isScanning = true
        errorMessage = nil
    }
    
    private func stopScanning() {
        isScanning = false
    }
    
    private func handleBarcodeScanned(_ code: String) {
        scannedCode = code
        isScanning = false
        fetchNutritionData(for: code)
    }
    
    private func fetchNutritionData(for barcode: String) {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let response = try await apiService.fetchProductInfo(barcode: barcode)
                
                await MainActor.run {
                    isLoading = false
                    
                    if let product = response.product {
                        let nutritionData = NutritionDisplayData(from: product)
                        self.nutritionData = nutritionData
                        
                        // Save to SwiftData
                        let item = Item(
                            timestamp: Date(),
                            barcode: barcode,
                            productName: product.productName,
                            nutritionData: nutritionData
                        )
                        modelContext.insert(item)
                        
                        // Navigate to nutrition results
                        // This will be handled by the NavigationLink
                    } else {
                        errorMessage = "Product not found in database"
                        showingError = true
                    }
                }
            } catch {
                await MainActor.run {
                    isLoading = false
                    errorMessage = error.localizedDescription
                    showingError = true
                }
            }
        }
    }

    private func deleteItems(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(items[index])
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Item.self, inMemory: true)
}
