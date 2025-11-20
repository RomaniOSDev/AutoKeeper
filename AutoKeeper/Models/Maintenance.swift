import Foundation
import SwiftUI

struct Maintenance: Identifiable, Codable {
    var id: UUID
    var vehicleId: UUID
    var date: Date
    var mileage: Double
    var category: MaintenanceCategory
    var description: String
    var cost: Double
    var notes: String?
    var createdAt: Date
    
    init(id: UUID = UUID(), vehicleId: UUID, date: Date, mileage: Double, category: MaintenanceCategory, description: String, cost: Double, notes: String? = nil, createdAt: Date = Date()) {
        self.id = id
        self.vehicleId = vehicleId
        self.date = date
        self.mileage = mileage
        self.category = category
        self.description = description
        self.cost = cost
        self.notes = notes
        self.createdAt = createdAt
    }
}

enum MaintenanceCategory: String, CaseIterable, Codable {
    case oil = "Oil"
    case filter = "Filter"
    case brakes = "Brakes"
    case suspension = "Suspension"
    case tires = "Tires"
    case battery = "Battery"
    case transmission = "Transmission"
    case engine = "Engine"
    case electrical = "Electrical"
    case other = "Other"
    
    var icon: String {
        switch self {
        case .oil: return "drop"
        case .filter: return "air.filter"
        case .brakes: return "brake.disc"
        case .suspension: return "car"
        case .tires: return "circle"
        case .battery: return "battery.100"
        case .transmission: return "gearshape"
        case .engine: return "engine.combustion"
        case .electrical: return "bolt"
        case .other: return "wrench.and.screwdriver"
        }
    }
    
    var color: Color {
        switch self {
        case .oil: return .customBlue
        case .filter: return .customGreen
        case .brakes: return .customRed
        case .suspension: return .customOrange
        case .tires: return .customPurple
        case .battery: return .customYellow
        case .transmission: return .gray
        case .engine: return .customBrown
        case .electrical: return .customCyan
        case .other: return .customMint
        }
    }
} 