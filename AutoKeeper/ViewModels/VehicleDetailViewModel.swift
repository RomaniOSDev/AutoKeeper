import Foundation
import SwiftUI
import Combine

class VehicleDetailViewModel: ObservableObject {
    @Published var vehicle: Vehicle
    @Published var dataManager = DataManager.shared
    @Published var selectedTab = 0
    @Published var showingAddMaintenance = false
    @Published var showingAddFuel = false
    @Published var showingAddPart = false
    @Published var showingAddDocument = false
    @Published var showingEditVehicle = false
    
    init(vehicle: Vehicle) {
        self.vehicle = vehicle
    }
    
    var maintenanceRecords: [Maintenance] {
        dataManager.getMaintenance(for: vehicle.id)
    }
    
    var fuelRecords: [FuelRecord] {
        dataManager.getFuelRecords(for: vehicle.id)
    }
    
    var parts: [Part] {
        dataManager.getParts(for: vehicle.id)
    }
    
    var documents: [Document] {
        dataManager.getDocuments(for: vehicle.id)
    }
    
    var totalCosts: Double {
        dataManager.getTotalCosts(for: vehicle.id)
    }
    
    var averageFuelConsumption: Double? {
        dataManager.calculateAverageFuelConsumption(for: vehicle.id)
    }
    
    var costsByCategory: [MaintenanceCategory: Double] {
        dataManager.getCostsByCategory(for: vehicle.id)
    }
    
    var expiringDocuments: [Document] {
        documents.filter { $0.shouldShowReminder }
    }
    
    func updateMileage(_ newMileage: Double) {
        vehicle.mileage = newMileage
        vehicle.updatedAt = Date()
        dataManager.updateVehicle(vehicle)
    }
    
    func addMaintenance(_ maintenance: Maintenance) {
        dataManager.addMaintenance(maintenance)
        updateMileage(maintenance.mileage)
        DispatchQueue.main.async {
            self.objectWillChange.send()
        }
    }
    
    func addFuelRecord(_ fuelRecord: FuelRecord) {
        dataManager.addFuelRecord(fuelRecord)
        updateMileage(fuelRecord.mileage)
        DispatchQueue.main.async {
            self.objectWillChange.send()
        }
    }
    
    func addPart(_ part: Part) {
        dataManager.addPart(part)
        updateMileage(part.installationMileage)
        DispatchQueue.main.async {
            self.objectWillChange.send()
        }
    }
    
    func addDocument(_ document: Document) {
        dataManager.addDocument(document)
        DispatchQueue.main.async {
            self.objectWillChange.send()
        }
    }
    
    func deleteMaintenance(_ maintenance: Maintenance) {
        dataManager.deleteMaintenance(maintenance)
        DispatchQueue.main.async {
            self.objectWillChange.send()
        }
    }
    
    func deleteFuelRecord(_ fuelRecord: FuelRecord) {
        dataManager.deleteFuelRecord(fuelRecord)
        DispatchQueue.main.async {
            self.objectWillChange.send()
        }
    }
    
    func deletePart(_ part: Part) {
        dataManager.deletePart(part)
        DispatchQueue.main.async {
            self.objectWillChange.send()
        }
    }
    
    func deleteDocument(_ document: Document) {
        dataManager.deleteDocument(document)
        DispatchQueue.main.async {
            self.objectWillChange.send()
        }
    }
    
    func refreshVehicle() {
        if let updatedVehicle = dataManager.getVehicle(by: vehicle.id) {
            vehicle = updatedVehicle
        }
    }
    
    func updateVehicle(_ updatedVehicle: Vehicle) {
        self.vehicle = updatedVehicle
        dataManager.updateVehicle(updatedVehicle)
    }
} 
