import Foundation
import SwiftUI
import Combine

class DataManager: ObservableObject {
    static let shared = DataManager()
    
    @Published var vehicles: [Vehicle] = []
    @Published var maintenanceRecords: [Maintenance] = []
    @Published var fuelRecords: [FuelRecord] = []
    @Published var parts: [Part] = []
    @Published var documents: [Document] = []
    
    private let vehiclesKey = "vehicles"
    private let maintenanceKey = "maintenance"
    private let fuelKey = "fuel"
    private let partsKey = "parts"
    private let documentsKey = "documents"
    
    private init() {
        loadData()
    }
    
    // MARK: - Vehicles
    func addVehicle(_ vehicle: Vehicle) {
        print("DEBUG: DataManager.addVehicle called")
        print("DEBUG: Current vehicles count: \(vehicles.count)")
        
        vehicles.append(vehicle)
        print("DEBUG: Vehicle added to array, new count: \(vehicles.count)")
        
        saveVehicles()
        DispatchQueue.main.async {
            self.objectWillChange.send()
        }
        print("DEBUG: saveVehicles completed")
    }
    
    func updateVehicle(_ vehicle: Vehicle) {
        if let index = vehicles.firstIndex(where: { $0.id == vehicle.id }) {
            vehicles[index] = vehicle
            saveVehicles()
            DispatchQueue.main.async {
                self.objectWillChange.send()
            }
        }
    }
    
    func deleteVehicle(_ vehicle: Vehicle) {
        vehicles.removeAll { $0.id == vehicle.id }
        // Remove related records
        maintenanceRecords.removeAll { $0.vehicleId == vehicle.id }
        fuelRecords.removeAll { $0.vehicleId == vehicle.id }
        parts.removeAll { $0.vehicleId == vehicle.id }
        documents.removeAll { $0.vehicleId == vehicle.id }
        
        saveVehicles()
        saveMaintenance()
        saveFuelRecords()
        saveParts()
        saveDocuments()
        DispatchQueue.main.async {
            self.objectWillChange.send()
        }
    }
    
    func getVehicle(by id: UUID) -> Vehicle? {
        vehicles.first { $0.id == id }
    }
    
    // MARK: - Maintenance
    func addMaintenance(_ maintenance: Maintenance) {
        maintenanceRecords.append(maintenance)
        saveMaintenance()
        DispatchQueue.main.async {
            self.objectWillChange.send()
        }
    }
    
    func updateMaintenance(_ maintenance: Maintenance) {
        if let index = maintenanceRecords.firstIndex(where: { $0.id == maintenance.id }) {
            maintenanceRecords[index] = maintenance
            saveMaintenance()
            DispatchQueue.main.async {
                self.objectWillChange.send()
            }
        }
    }
    
    func deleteMaintenance(_ maintenance: Maintenance) {
        print("DEBUG: DataManager.deleteMaintenance called")
        maintenanceRecords.removeAll { $0.id == maintenance.id }
        saveMaintenance()
        DispatchQueue.main.async {
            self.objectWillChange.send()
        }
        print("DEBUG: DataManager.deleteMaintenance completed")
    }
    
    func getMaintenance(for vehicleId: UUID) -> [Maintenance] {
        maintenanceRecords.filter { $0.vehicleId == vehicleId }
            .sorted { $0.date > $1.date }
    }
    
    // MARK: - Fuel Records
    func addFuelRecord(_ fuelRecord: FuelRecord) {
        fuelRecords.append(fuelRecord)
        saveFuelRecords()
        DispatchQueue.main.async {
            self.objectWillChange.send()
        }
    }
    
    func updateFuelRecord(_ fuelRecord: FuelRecord) {
        if let index = fuelRecords.firstIndex(where: { $0.id == fuelRecord.id }) {
            fuelRecords[index] = fuelRecord
            saveFuelRecords()
            DispatchQueue.main.async {
                self.objectWillChange.send()
            }
        }
    }
    
    func deleteFuelRecord(_ fuelRecord: FuelRecord) {
        print("DEBUG: DataManager.deleteFuelRecord called")
        fuelRecords.removeAll { $0.id == fuelRecord.id }
        saveFuelRecords()
        DispatchQueue.main.async {
            self.objectWillChange.send()
        }
        print("DEBUG: DataManager.deleteFuelRecord completed")
    }
    
    func getFuelRecords(for vehicleId: UUID) -> [FuelRecord] {
        fuelRecords.filter { $0.vehicleId == vehicleId }
            .sorted { $0.date > $1.date }
    }
    
    func calculateAverageFuelConsumption(for vehicleId: UUID) -> Double? {
        let records = getFuelRecords(for: vehicleId)
            .filter { $0.isFullTank }
        
        guard records.count >= 2 else { return nil }
        
        let totalLiters = records.reduce(0) { $0 + $1.liters }
        let totalMileage = records.last!.mileage - records.first!.mileage
        
        guard totalMileage > 0 else { return nil }
        
        return (totalLiters / totalMileage) * 100
    }
    
    // MARK: - Parts
    func addPart(_ part: Part) {
        parts.append(part)
        saveParts()
        DispatchQueue.main.async {
            self.objectWillChange.send()
        }
    }
    
    func updatePart(_ part: Part) {
        if let index = parts.firstIndex(where: { $0.id == part.id }) {
            parts[index] = part
            saveParts()
            DispatchQueue.main.async {
                self.objectWillChange.send()
            }
        }
    }
    
    func deletePart(_ part: Part) {
        print("DEBUG: DataManager.deletePart called")
        parts.removeAll { $0.id == part.id }
        saveParts()
        DispatchQueue.main.async {
            self.objectWillChange.send()
        }
        print("DEBUG: DataManager.deletePart completed")
    }
    
    func getParts(for vehicleId: UUID) -> [Part] {
        parts.filter { $0.vehicleId == vehicleId }
            .sorted { $0.installationDate > $1.installationDate }
    }
    
    // MARK: - Documents
    func addDocument(_ document: Document) {
        documents.append(document)
        saveDocuments()
        DispatchQueue.main.async {
            self.objectWillChange.send()
        }
    }
    
    func updateDocument(_ document: Document) {
        if let index = documents.firstIndex(where: { $0.id == document.id }) {
            documents[index] = document
            saveDocuments()
            DispatchQueue.main.async {
                self.objectWillChange.send()
            }
        }
    }
    
    func deleteDocument(_ document: Document) {
        print("DEBUG: DataManager.deleteDocument called")
        documents.removeAll { $0.id == document.id }
        saveDocuments()
        DispatchQueue.main.async {
            self.objectWillChange.send()
        }
        print("DEBUG: DataManager.deleteDocument completed")
    }
    
    func getDocuments(for vehicleId: UUID) -> [Document] {
        documents.filter { $0.vehicleId == vehicleId }
            .sorted { $0.issueDate > $1.issueDate }
    }
    
    func getExpiringDocuments() -> [Document] {
        documents.filter { $0.shouldShowReminder }
            .sorted { $0.expiryDate ?? Date.distantFuture < $1.expiryDate ?? Date.distantFuture }
    }
    
    // MARK: - Statistics
    func getTotalCosts(for vehicleId: UUID) -> Double {
        let maintenanceCost = getMaintenance(for: vehicleId).reduce(0) { $0 + $1.cost }
        let fuelCost = getFuelRecords(for: vehicleId).reduce(0) { $0 + $1.totalCost }
        let partsCost = getParts(for: vehicleId).reduce(0) { $0 + $1.cost }
        
        return maintenanceCost + fuelCost + partsCost
    }
    
    func getCostsByCategory(for vehicleId: UUID) -> [MaintenanceCategory: Double] {
        let maintenance = getMaintenance(for: vehicleId)
        var costs: [MaintenanceCategory: Double] = [:]
        
        for record in maintenance {
            costs[record.category, default: 0] += record.cost
        }
        
        return costs
    }
    
    // MARK: - Persistence
    private func saveVehicles() {
        print("DEBUG: saveVehicles called")
        print("DEBUG: Vehicles to save: \(vehicles.count)")
        
        do {
            let data = try JSONEncoder().encode(vehicles)
            UserDefaults.standard.set(data, forKey: vehiclesKey)
            print("DEBUG: Vehicles saved successfully to UserDefaults")
        } catch {
            print("ERROR: Failed to encode vehicles: \(error)")
        }
    }
    
    private func saveMaintenance() {
        if let data = try? JSONEncoder().encode(maintenanceRecords) {
            UserDefaults.standard.set(data, forKey: maintenanceKey)
        }
    }
    
    private func saveFuelRecords() {
        if let data = try? JSONEncoder().encode(fuelRecords) {
            UserDefaults.standard.set(data, forKey: fuelKey)
        }
    }
    
    private func saveParts() {
        if let data = try? JSONEncoder().encode(parts) {
            UserDefaults.standard.set(data, forKey: partsKey)
        }
    }
    
    private func saveDocuments() {
        if let data = try? JSONEncoder().encode(documents) {
            UserDefaults.standard.set(data, forKey: documentsKey)
        }
    }
    
    private func loadData() {
        // Load vehicles
        if let data = UserDefaults.standard.data(forKey: vehiclesKey),
           let decoded = try? JSONDecoder().decode([Vehicle].self, from: data) {
            vehicles = decoded
        }
        
        // Load maintenance
        if let data = UserDefaults.standard.data(forKey: maintenanceKey),
           let decoded = try? JSONDecoder().decode([Maintenance].self, from: data) {
            maintenanceRecords = decoded
        }
        
        // Load fuel records
        if let data = UserDefaults.standard.data(forKey: fuelKey),
           let decoded = try? JSONDecoder().decode([FuelRecord].self, from: data) {
            fuelRecords = decoded
        }
        
        // Load parts
        if let data = UserDefaults.standard.data(forKey: partsKey),
           let decoded = try? JSONDecoder().decode([Part].self, from: data) {
            parts = decoded
        }
        
        // Load documents
        if let data = UserDefaults.standard.data(forKey: documentsKey),
           let decoded = try? JSONDecoder().decode([Document].self, from: data) {
            documents = decoded
        }
    }
    
    // MARK: - Export/Import
    func exportData() -> Data? {
        let exportData = ExportData(
            vehicles: vehicles,
            maintenance: maintenanceRecords,
            fuelRecords: fuelRecords,
            parts: parts,
            documents: documents
        )
        
        return try? JSONEncoder().encode(exportData)
    }
    
    func importData(_ data: Data) -> Bool {
        guard let importData = try? JSONDecoder().decode(ExportData.self, from: data) else {
            return false
        }
        
        vehicles = importData.vehicles
        maintenanceRecords = importData.maintenance
        fuelRecords = importData.fuelRecords
        parts = importData.parts
        documents = importData.documents
        
        saveVehicles()
        saveMaintenance()
        saveFuelRecords()
        saveParts()
        saveDocuments()
        
        return true
    }
    
    func resetAllData() {
        vehicles.removeAll()
        maintenanceRecords.removeAll()
        fuelRecords.removeAll()
        parts.removeAll()
        documents.removeAll()
        
        saveVehicles()
        saveMaintenance()
        saveFuelRecords()
        saveParts()
        saveDocuments()
    }
}

struct ExportData: Codable {
    let vehicles: [Vehicle]
    let maintenance: [Maintenance]
    let fuelRecords: [FuelRecord]
    let parts: [Part]
    let documents: [Document]
} 
