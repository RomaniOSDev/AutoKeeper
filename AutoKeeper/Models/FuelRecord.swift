import Foundation

struct FuelRecord: Identifiable, Codable {
    var id: UUID
    var vehicleId: UUID
    var date: Date
    var liters: Double
    var pricePerLiter: Double
    var mileage: Double
    var isFullTank: Bool
    var notes: String?
    var photoData: Data?
    var createdAt: Date
    
    init(id: UUID = UUID(), vehicleId: UUID, date: Date, liters: Double, pricePerLiter: Double, mileage: Double, isFullTank: Bool = true, notes: String? = nil, photoData: Data? = nil, createdAt: Date = Date()) {
        self.id = id
        self.vehicleId = vehicleId
        self.date = date
        self.liters = liters
        self.pricePerLiter = pricePerLiter
        self.mileage = mileage
        self.isFullTank = isFullTank
        self.notes = notes
        self.photoData = photoData
        self.createdAt = createdAt
    }
    
    var totalCost: Double {
        liters * pricePerLiter
    }
    
    var fuelEfficiency: Double? {
        // Calculate consumption per 100 km (only for full tanks)
        guard isFullTank else { return nil }
        return (liters / mileage) * 100
    }
} 