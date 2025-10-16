//
//  OpenFoodFactsService.swift
//  FoodLabelReviewer
//
//  Created by Adi Jadhav on 10/15/25.
//

import Foundation
import Combine

class OpenFoodFactsService: ObservableObject {
    static let shared = OpenFoodFactsService()
    
    private let baseURL = "https://world.openfoodfacts.org/api/v0"
    private let session = URLSession.shared
    
    private init() {}
    
    func fetchProductInfo(barcode: String) async throws -> OpenFoodFactsResponse {
        guard let url = URL(string: "\(baseURL)/product/\(barcode).json") else {
            throw APIError.invalidURL
        }
        
        do {
            let (data, response) = try await session.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            guard httpResponse.statusCode == 200 else {
                throw APIError.httpError(httpResponse.statusCode)
            }
            
            let decoder = JSONDecoder()
            let productResponse = try decoder.decode(OpenFoodFactsResponse.self, from: data)
            
            return productResponse
        } catch let error as APIError {
            throw error
        } catch {
            throw APIError.networkError(error)
        }
    }
}

enum APIError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case httpError(Int)
    case networkError(Error)
    case decodingError(Error)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response"
        case .httpError(let code):
            return "HTTP error: \(code)"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .decodingError(let error):
            return "Decoding error: \(error.localizedDescription)"
        }
    }
}
