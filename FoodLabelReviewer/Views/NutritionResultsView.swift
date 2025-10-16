//
//  NutritionResultsView.swift
//  FoodLabelReviewer
//
//  Created by Adi Jadhav on 10/15/25.
//

import SwiftUI

struct NutritionResultsView: View {
    let nutritionData: NutritionDisplayData
    @State private var showingImage = false
    @State private var selectedImageURL: String?
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Product Header
                VStack(alignment: .leading, spacing: 8) {
                    Text(nutritionData.productName)
                        .font(.title2)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.leading)
                    
                    Text(nutritionData.brand)
                        .font(.headline)
                        .foregroundColor(.secondary)
                    
                    if !nutritionData.categories.isEmpty {
                        Text("Categories: \(nutritionData.categories)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.leading)
                    }
                }
                .padding(.horizontal)
                
                // Nutrition Grade
                HStack {
                    Text("Nutrition Grade:")
                        .font(.headline)
                    Spacer()
                    Text(nutritionData.nutritionGrade)
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(gradeColor(nutritionData.nutritionGrade))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(gradeColor(nutritionData.nutritionGrade).opacity(0.2))
                        .cornerRadius(8)
                }
                .padding(.horizontal)
                
                // Images Section
                if hasImages() {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Product Images")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                if let frontImage = nutritionData.imageFrontUrl {
                                    ImageButtonView(
                                        title: "Front",
                                        imageURL: frontImage,
                                        action: { showImage(frontImage) }
                                    )
                                }
                                
                                if let nutritionImage = nutritionData.imageNutritionUrl {
                                    ImageButtonView(
                                        title: "Nutrition",
                                        imageURL: nutritionImage,
                                        action: { showImage(nutritionImage) }
                                    )
                                }
                                
                                if let ingredientsImage = nutritionData.imageIngredientsUrl {
                                    ImageButtonView(
                                        title: "Ingredients",
                                        imageURL: ingredientsImage,
                                        action: { showImage(ingredientsImage) }
                                    )
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                }
                
                // Nutrition Facts
                VStack(alignment: .leading, spacing: 16) {
                    Text("Nutrition Facts")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 12) {
                        NutritionCard(title: "Energy (kcal)", value: nutritionData.energyKcal, color: .orange)
                        NutritionCard(title: "Energy (kJ)", value: nutritionData.energyKj, color: .orange)
                        NutritionCard(title: "Fat", value: nutritionData.fat, color: .red)
                        NutritionCard(title: "Saturated Fat", value: nutritionData.saturatedFat, color: .red)
                        NutritionCard(title: "Carbohydrates", value: nutritionData.carbohydrates, color: .blue)
                        NutritionCard(title: "Sugars", value: nutritionData.sugars, color: .blue)
                        NutritionCard(title: "Fiber", value: nutritionData.fiber, color: .green)
                        NutritionCard(title: "Proteins", value: nutritionData.proteins, color: .purple)
                        NutritionCard(title: "Salt", value: nutritionData.salt, color: .gray)
                        NutritionCard(title: "Sodium", value: nutritionData.sodium, color: .gray)
                    }
                    .padding(.horizontal)
                }
                
                // Nutrition Score
                if nutritionData.nutritionScore != "N/A" {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Nutrition Score")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        HStack {
                            Text("Score: \(nutritionData.nutritionScore)")
                                .font(.title2)
                                .fontWeight(.semibold)
                            Spacer()
                            Text("(French system)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 12)
                        .background(Color(.systemGray6))
                        .cornerRadius(8)
                        .padding(.horizontal)
                    }
                }
            }
            .padding(.vertical)
        }
        .navigationTitle("Nutrition Info")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingImage) {
            if let imageURL = selectedImageURL {
                ImageViewerView(imageURL: imageURL)
            }
        }
    }
    
    private func hasImages() -> Bool {
        return nutritionData.imageFrontUrl != nil ||
               nutritionData.imageNutritionUrl != nil ||
               nutritionData.imageIngredientsUrl != nil
    }
    
    private func showImage(_ imageURL: String) {
        selectedImageURL = imageURL
        showingImage = true
    }
    
    private func gradeColor(_ grade: String) -> Color {
        switch grade.uppercased() {
        case "A": return .green
        case "B": return .yellow
        case "C": return .orange
        case "D": return .red
        case "E": return .red
        default: return .gray
        }
    }
}

struct NutritionCard: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Text(value)
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(color)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(color.opacity(0.1))
        .cornerRadius(12)
    }
}

struct ImageButtonView: View {
    let title: String
    let imageURL: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                AsyncImage(url: URL(string: imageURL)) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(.systemGray5))
                        .overlay(
                            ProgressView()
                        )
                }
                .frame(width: 120, height: 120)
                .cornerRadius(8)
                
                Text(title)
                    .font(.caption)
                    .fontWeight(.medium)
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct ImageViewerView: View {
    let imageURL: String
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            AsyncImage(url: URL(string: imageURL)) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            } placeholder: {
                ProgressView()
            }
            .navigationTitle("Product Image")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    NavigationView {
        NutritionResultsView(nutritionData: NutritionDisplayData(
            productName: "Sample Product",
            brand: "Sample Brand",
            categories: "Beverages, Soft drinks",
            nutritionGrade: "B",
            energyKcal: "150.0 kcal",
            energyKj: "630.0 kJ",
            fat: "2.5 g",
            saturatedFat: "1.2 g",
            carbohydrates: "35.0 g",
            sugars: "32.0 g",
            fiber: "0.0 g",
            proteins: "1.0 g",
            salt: "0.1 g",
            sodium: "40.0 mg",
            nutritionScore: "8",
            imageUrl: nil,
            imageNutritionUrl: nil,
            imageIngredientsUrl: nil,
            imageFrontUrl: nil
        ))
    }
}
