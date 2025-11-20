import Foundation
import SwiftUI
import Combine

class GarageViewModel: ObservableObject {
    @Published var dataManager = DataManager.shared
    @Published var showingAddVehicle = false
    @Published var showingSettings = false
    @Published var searchText = ""
    
    var filteredVehicles: [Vehicle] {
        if searchText.isEmpty {
            return dataManager.vehicles
        } else {
            return dataManager.vehicles.filter { vehicle in
                vehicle.brand.localizedCaseInsensitiveContains(searchText) ||
                vehicle.model.localizedCaseInsensitiveContains(searchText) ||
                vehicle.vin.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    var totalVehicles: Int {
        dataManager.vehicles.count
    }
    
    var totalCosts: Double {
        dataManager.vehicles.reduce(0) { total, vehicle in
            total + dataManager.getTotalCosts(for: vehicle.id)
        }
    }
    
    var expiringDocuments: [Document] {
        dataManager.getExpiringDocuments()
    }
    
    func addVehicle(_ vehicle: Vehicle) {
        print("DEBUG: GarageViewModel.addVehicle called")
        print("DEBUG: Vehicle to add - Brand: \(vehicle.brand), Model: \(vehicle.model)")
        
        dataManager.addVehicle(vehicle)
        
        print("DEBUG: GarageViewModel.addVehicle completed")
        print("DEBUG: Current vehicles count: \(dataManager.vehicles.count)")
    }
    
    func deleteVehicle(_ vehicle: Vehicle) {
        dataManager.deleteVehicle(vehicle)
    }
    
    func updateVehicle(_ vehicle: Vehicle) {
        dataManager.updateVehicle(vehicle)
    }
} 
