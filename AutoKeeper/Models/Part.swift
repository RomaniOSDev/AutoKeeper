import Foundation

struct Part: Identifiable, Codable {
    var id: UUID
    var vehicleId: UUID
    var partNumber: String
    var name: String
    var manufacturer: String
    var installationDate: Date
    var installationMileage: Double
    var cost: Double
    var photoData: Data?
    var notes: String?
    var createdAt: Date
    
    init(id: UUID = UUID(), vehicleId: UUID, partNumber: String, name: String, manufacturer: String, installationDate: Date, installationMileage: Double, cost: Double, photoData: Data? = nil, notes: String? = nil, createdAt: Date = Date()) {
        self.id = id
        self.vehicleId = vehicleId
        self.partNumber = partNumber
        self.name = name
        self.manufacturer = manufacturer
        self.installationDate = installationDate
        self.installationMileage = installationMileage
        self.cost = cost
        self.photoData = photoData
        self.notes = notes
        self.createdAt = createdAt
    }
    
    var displayName: String {
        "\(name) (\(manufacturer))"
    }
} 