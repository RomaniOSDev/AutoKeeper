
import Foundation
import SwiftUI

struct Vehicle: Identifiable, Codable {
    var id: UUID
    var brand: String
    var model: String
    var year: Int
    var vin: String
    var mileage: Double
    var fuelType: FuelType
    var photoData: Data?
    var createdAt: Date
    var updatedAt: Date
    
    init(id: UUID = UUID(), brand: String, model: String, year: Int, vin: String, mileage: Double, fuelType: FuelType, photoData: Data? = nil, createdAt: Date = Date(), updatedAt: Date = Date()) {
        self.id = id
        self.brand = brand
        self.model = model
        self.year = year
        self.vin = vin
        self.mileage = mileage
        self.fuelType = fuelType
        self.photoData = photoData
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
    
    var displayName: String {
        "\(brand) \(model) (\(year))"
    }
    
    var shortName: String {
        "\(brand) \(model)"
    }
}

enum FuelType: String, CaseIterable, Codable {
    case gasoline = "Gasoline"
    case diesel = "Diesel"
    case electric = "Electric"
    case hybrid = "Hybrid"
    case lpg = "LPG"
    
    var icon: String {
        switch self {
        case .gasoline: return "fuelpump"
        case .diesel: return "fuelpump.fill"
        case .electric: return "bolt"
        case .hybrid: return "leaf"
        case .lpg: return "flame"
        }
    }
} 