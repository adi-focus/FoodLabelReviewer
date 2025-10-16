//
//  Item.swift
//  FoodLabelReviewer
//
//  Created by Adi Jadhav on 10/15/25.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    var barcode: String?
    var productName: String?
    var nutritionData: NutritionDisplayData?
    
    init(timestamp: Date, barcode: String? = nil, productName: String? = nil, nutritionData: NutritionDisplayData? = nil) {
        self.timestamp = timestamp
        self.barcode = barcode
        self.productName = productName
        self.nutritionData = nutritionData
    }
}
