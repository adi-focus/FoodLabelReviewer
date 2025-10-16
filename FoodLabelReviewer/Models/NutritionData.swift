//
//  NutritionData.swift
//  FoodLabelReviewer
//
//  Created by Adi Jadhav on 10/15/25.
//

import Foundation

// MARK: - OpenFoodFacts API Response Models
struct OpenFoodFactsResponse: Codable {
    let status: Int
    let statusVerbose: String
    let product: Product?
    
    enum CodingKeys: String, CodingKey {
        case status
        case statusVerbose = "status_verbose"
        case product
    }
}

struct Product: Codable, Identifiable {
    let id: String
    let productName: String?
    let brands: String?
    let categories: String?
    let nutritionGrades: String?
    let nutritionDataPer: String?
    let nutriments: Nutriments?
    let imageUrl: String?
    let imageNutritionUrl: String?
    let imageIngredientsUrl: String?
    let imageFrontUrl: String?
    
    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case productName = "product_name"
        case brands
        case categories
        case nutritionGrades = "nutrition_grades"
        case nutritionDataPer = "nutrition_data_per"
        case nutriments
        case imageUrl = "image_url"
        case imageNutritionUrl = "image_nutrition_url"
        case imageIngredientsUrl = "image_ingredients_url"
        case imageFrontUrl = "image_front_url"
    }
}

struct Nutriments: Codable {
    let energyKcal: Double?
    let energyKj: Double?
    let fat: Double?
    let saturatedFat: Double?
    let carbohydrates: Double?
    let sugars: Double?
    let fiber: Double?
    let proteins: Double?
    let salt: Double?
    let sodium: Double?
    let vitaminC: Double?
    let calcium: Double?
    let iron: Double?
    let vitaminA: Double?
    let vitaminD: Double?
    let vitaminE: Double?
    let vitaminK: Double?
    let vitaminB1: Double?
    let vitaminB2: Double?
    let vitaminB6: Double?
    let vitaminB12: Double?
    let folate: Double?
    let biotin: Double?
    let pantothenicAcid: Double?
    let niacin: Double?
    let phosphorus: Double?
    let iodine: Double?
    let magnesium: Double?
    let zinc: Double?
    let selenium: Double?
    let copper: Double?
    let manganese: Double?
    let chromium: Double?
    let molybdenum: Double?
    let fluoride: Double?
    let caffeine: Double?
    let taurine: Double?
    let ph: Double?
    let fruitsVegetablesNuts: Double?
    let fruitsVegetablesNutsEstimate: Double?
    let collagenMeatProteinRatio: Double?
    let cocoa: Double?
    let chlorophyl: Double?
    let carbonFootprint: Double?
    let nutritionScoreFr: Int?
    let nutritionScoreUk: Int?
    
    enum CodingKeys: String, CodingKey {
        case energyKcal = "energy-kcal"
        case energyKj = "energy-kj"
        case fat
        case saturatedFat = "saturated-fat"
        case carbohydrates
        case sugars
        case fiber
        case proteins
        case salt
        case sodium
        case vitaminC = "vitamin-c"
        case calcium
        case iron
        case vitaminA = "vitamin-a"
        case vitaminD = "vitamin-d"
        case vitaminE = "vitamin-e"
        case vitaminK = "vitamin-k"
        case vitaminB1 = "vitamin-b1"
        case vitaminB2 = "vitamin-b2"
        case vitaminB6 = "vitamin-b6"
        case vitaminB12 = "vitamin-b12"
        case folate
        case biotin
        case pantothenicAcid = "pantothenic-acid"
        case niacin
        case phosphorus
        case iodine
        case magnesium
        case zinc
        case selenium
        case copper
        case manganese
        case chromium
        case molybdenum
        case fluoride
        case caffeine
        case taurine
        case ph
        case fruitsVegetablesNuts = "fruits-vegetables-nuts"
        case fruitsVegetablesNutsEstimate = "fruits-vegetables-nuts-estimate"
        case collagenMeatProteinRatio = "collagen-meat-protein-ratio"
        case cocoa
        case chlorophyl
        case carbonFootprint = "carbon-footprint"
        case nutritionScoreFr = "nutrition-score-fr"
        case nutritionScoreUk = "nutrition-score-uk"
    }
}

// MARK: - Nutrition Display Model
struct NutritionDisplayData: Codable {
    let productName: String
    let brand: String
    let categories: String
    let nutritionGrade: String
    let energyKcal: String
    let energyKj: String
    let fat: String
    let saturatedFat: String
    let carbohydrates: String
    let sugars: String
    let fiber: String
    let proteins: String
    let salt: String
    let sodium: String
    let nutritionScore: String
    let imageUrl: String?
    let imageNutritionUrl: String?
    let imageIngredientsUrl: String?
    let imageFrontUrl: String?
    
    init(from product: Product) {
        self.productName = product.productName ?? "Unknown Product"
        self.brand = product.brands ?? "Unknown Brand"
        self.categories = product.categories ?? "No categories"
        self.nutritionGrade = product.nutritionGrades ?? "N/A"
        self.imageUrl = product.imageUrl
        self.imageNutritionUrl = product.imageNutritionUrl
        self.imageIngredientsUrl = product.imageIngredientsUrl
        self.imageFrontUrl = product.imageFrontUrl
        
        if let nutriments = product.nutriments {
            self.energyKcal = Self.formatNutrient(nutriments.energyKcal, unit: "kcal")
            self.energyKj = Self.formatNutrient(nutriments.energyKj, unit: "kJ")
            self.fat = Self.formatNutrient(nutriments.fat, unit: "g")
            self.saturatedFat = Self.formatNutrient(nutriments.saturatedFat, unit: "g")
            self.carbohydrates = Self.formatNutrient(nutriments.carbohydrates, unit: "g")
            self.sugars = Self.formatNutrient(nutriments.sugars, unit: "g")
            self.fiber = Self.formatNutrient(nutriments.fiber, unit: "g")
            self.proteins = Self.formatNutrient(nutriments.proteins, unit: "g")
            self.salt = Self.formatNutrient(nutriments.salt, unit: "g")
            self.sodium = Self.formatNutrient(nutriments.sodium, unit: "mg")
            self.nutritionScore = Self.formatNutrient(Double(nutriments.nutritionScoreFr ?? 0), unit: "")
        } else {
            self.energyKcal = "N/A"
            self.energyKj = "N/A"
            self.fat = "N/A"
            self.saturatedFat = "N/A"
            self.carbohydrates = "N/A"
            self.sugars = "N/A"
            self.fiber = "N/A"
            self.proteins = "N/A"
            self.salt = "N/A"
            self.sodium = "N/A"
            self.nutritionScore = "N/A"
        }
    }
    
    // Convenience initializer for previews
    init(productName: String, brand: String, categories: String, nutritionGrade: String, energyKcal: String, energyKj: String, fat: String, saturatedFat: String, carbohydrates: String, sugars: String, fiber: String, proteins: String, salt: String, sodium: String, nutritionScore: String, imageUrl: String?, imageNutritionUrl: String?, imageIngredientsUrl: String?, imageFrontUrl: String?) {
        self.productName = productName
        self.brand = brand
        self.categories = categories
        self.nutritionGrade = nutritionGrade
        self.energyKcal = energyKcal
        self.energyKj = energyKj
        self.fat = fat
        self.saturatedFat = saturatedFat
        self.carbohydrates = carbohydrates
        self.sugars = sugars
        self.fiber = fiber
        self.proteins = proteins
        self.salt = salt
        self.sodium = sodium
        self.nutritionScore = nutritionScore
        self.imageUrl = imageUrl
        self.imageNutritionUrl = imageNutritionUrl
        self.imageIngredientsUrl = imageIngredientsUrl
        self.imageFrontUrl = imageFrontUrl
    }
    
    private static func formatNutrient(_ value: Double?, unit: String) -> String {
        guard let value = value else { return "N/A" }
        if unit.isEmpty {
            return String(format: "%.0f", value)
        } else {
            return String(format: "%.1f %@", value, unit)
        }
    }
}
