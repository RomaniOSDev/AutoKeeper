import SwiftUI
import Combine

struct VehicleDetailView: View {
    let vehicle: Vehicle
    @StateObject private var viewModel: VehicleDetailViewModel
    @StateObject private var dataManager = DataManager.shared
    @Environment(\.colorScheme) var colorScheme
    
    // Detail view states
    @State private var showingPartDetail: Part?
    @State private var showingFuelDetail: FuelRecord?
    @State private var showingDocumentDetail: Document?
    
    init(vehicle: Vehicle) {
        self.vehicle = vehicle
        self._viewModel = StateObject(wrappedValue: VehicleDetailViewModel(vehicle: vehicle))
    }
    
    var body: some View {
        ZStack {
            // Modern gradient background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.1, green: 0.1, blue: 0.2),
                    Color(red: 0.05, green: 0.05, blue: 0.1),
                    Color(red: 0.02, green: 0.02, blue: 0.05)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Animated background elements
            GeometryReader { geometry in
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.blue.opacity(0.2), Color.purple.opacity(0.1)]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 150, height: 150)
                        .offset(x: geometry.size.width * 0.8, y: geometry.size.height * 0.2)
                        .blur(radius: 40)
                    
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.cyan.opacity(0.15), Color.blue.opacity(0.1)]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 100, height: 100)
                        .offset(x: geometry.size.width * 0.1, y: geometry.size.height * 0.7)
                        .blur(radius: 30)
                }
            }
            
            VStack(spacing: 0) {
                // Modern vehicle header
                modernVehicleHeader
                
                // Modern tab view
                modernTabView
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
        .toolbarBackground(.hidden, for: .tabBar)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(viewModel.vehicle.shortName)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { viewModel.showingEditVehicle = true }) {
                    Image(systemName: "pencil.circle.fill")
                        .font(.title2)
                        .foregroundStyle(
                            LinearGradient(
                                gradient: Gradient(colors: [.white, .gray]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
            }
        }
        .sheet(isPresented: $viewModel.showingEditVehicle) {
            EditVehicleView(vehicle: viewModel.vehicle) { updatedVehicle in
                viewModel.updateVehicle(updatedVehicle)
            }
        }
        .sheet(item: $showingPartDetail) { part in
            PartDetailView(part: part) {
                viewModel.deletePart(part)
            }
        }
        .sheet(item: $showingFuelDetail) { fuelRecord in
            FuelRecordDetailView(fuelRecord: fuelRecord) {
                viewModel.deleteFuelRecord(fuelRecord)
            }
        }
        .sheet(item: $showingDocumentDetail) { document in
            DocumentDetailView(document: document) {
                viewModel.deleteDocument(document)
            }
        }
        .onReceive(dataManager.$vehicles) { _ in
            viewModel.refreshVehicle()
        }
    }
    
    private var modernVehicleHeader: some View {
        VStack(spacing: 20) {
            // Vehicle photo and basic info with glassmorphism
            HStack(spacing: 20) {
                if let photoData = viewModel.vehicle.photoData,
                   let uiImage = UIImage(data: photoData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 90, height: 90)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(
                                    LinearGradient(
                                        gradient: Gradient(colors: [.white.opacity(0.4), .clear]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 1
                                )
                        )
                        .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
                } else {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.blue.opacity(0.4), Color.cyan.opacity(0.3)]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 90, height: 90)
                        .overlay(
                            Image(systemName: "car.fill")
                                .font(.title)
                                .foregroundStyle(
                                    LinearGradient(
                                        gradient: Gradient(colors: [.white, .gray]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        )
                        .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text(viewModel.vehicle.displayName)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(
                            LinearGradient(
                                gradient: Gradient(colors: [.white, .gray]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    HStack(spacing: 8) {
                        Image(systemName: viewModel.vehicle.fuelType.icon)
                            .font(.subheadline)
                            .foregroundStyle(
                                LinearGradient(
                                    gradient: Gradient(colors: [.cyan, .blue]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        Text(viewModel.vehicle.fuelType.rawValue)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    
                    Text("VIN: \(viewModel.vehicle.vin)")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.white.opacity(0.6))
                }
                
                Spacer()
            }
            .padding(.horizontal, 20)
            
            // Modern stats cards
            HStack(spacing: 16) {
                ModernDetailStatCard(
                    title: "Mileage",
                    value: "\(Int(viewModel.vehicle.mileage)) km",
                    icon: "speedometer",
                    gradient: [Color.blue, Color.cyan]
                )
                
                ModernDetailStatCard(
                    title: "Expenses",
                    value: String(format: "%.0f $", viewModel.totalCosts),
                    icon: "creditcard.fill",
                    gradient: [Color.green, Color.mint]
                )
                
                if let avgConsumption = viewModel.averageFuelConsumption {
                    ModernDetailStatCard(
                        title: "Fuel Cons.",
                        value: String(format: "%.1f L/100km", avgConsumption),
                        icon: "drop.fill",
                        gradient: [Color.orange, Color.red]
                    )
                }
            }
            .padding(.horizontal, 20)
            
            // Expiring documents warning with glassmorphism
            if !viewModel.expiringDocuments.isEmpty {
                HStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.title3)
                        .foregroundStyle(
                            LinearGradient(
                                gradient: Gradient(colors: [.orange, .red]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    Text("\(viewModel.expiringDocuments.count) document(s) expiring soon")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                    
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(.ultraThinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(
                                    LinearGradient(
                                        gradient: Gradient(colors: [.orange.opacity(0.6), .red.opacity(0.6)]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 1
                                )
                        )
                )
                .padding(.horizontal, 20)
            }
        }
        .padding(.top, 20)
    }
    
    private var modernTabView: some View {
        TabView(selection: $viewModel.selectedTab) {
            ModernMaintenanceTabView(viewModel: viewModel)
                .tabItem {
                    Image(systemName: "wrench.and.screwdriver.fill")
                    Text("Maintenance")
                }
                .tag(0)
            
            ModernFuelTabView(viewModel: viewModel, showingFuelDetail: $showingFuelDetail)
                .tabItem {
                    Image(systemName: "fuelpump.fill")
                    Text("Fuel")
                }
                .tag(1)
            
            ModernPartsTabView(viewModel: viewModel, showingPartDetail: $showingPartDetail)
                .tabItem {
                    Image(systemName: "gearshape.fill")
                    Text("Parts")
                }
                .tag(2)
            
            ModernDocumentsTabView(viewModel: viewModel, showingDocumentDetail: $showingDocumentDetail)
                .tabItem {
                    Image(systemName: "doc.text.fill")
                    Text("Documents")
                }
                .tag(3)
        }
        .accentColor(.blue)
    }
}

struct ModernDetailStatCard: View {
    let title: String
    let value: String
    let icon: String
    let gradient: [Color]
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(
                    LinearGradient(
                        gradient: Gradient(colors: gradient),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            Text(value)
                .font(.headline)
                .fontWeight(.bold)
                .foregroundStyle(
                    LinearGradient(
                        gradient: Gradient(colors: [.white, .gray]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(
                            LinearGradient(
                                gradient: Gradient(colors: [.white.opacity(0.2), .clear]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
        )
    }
}

// MARK: - Modern Tab Views

struct ModernMaintenanceTabView: View {
    @ObservedObject var viewModel: VehicleDetailViewModel
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.1, green: 0.1, blue: 0.2),
                        Color(red: 0.05, green: 0.05, blue: 0.1)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    HStack {
                        Text("Maintenance")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color.white, Color.gray.opacity(0.7)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .shadow(color: .black.opacity(0.4), radius: 2, x: 0, y: 1)
                        Spacer()
                        Button(action: { viewModel.showingAddMaintenance = true }) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                                .foregroundStyle(
                                    LinearGradient(
                                        gradient: Gradient(colors: [.blue, .cyan]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }
                    }
                    .padding([.horizontal, .top])
                    
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            if viewModel.maintenanceRecords.isEmpty {
                                ModernEmptyStateView(
                                    icon: "wrench.and.screwdriver",
                                    title: "No Maintenance Records",
                                    subtitle: "Add your first maintenance record"
                                )
                            } else {
                                ForEach(viewModel.maintenanceRecords) { maintenance in
                                    ModernMaintenanceRowView(maintenance: maintenance) {
                                        print("DEBUG: Delete maintenance tapped")
                                        viewModel.deleteMaintenance(maintenance)
                                        DispatchQueue.main.async {
                                            viewModel.objectWillChange.send()
                                        }
                                    }
                                }
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $viewModel.showingAddMaintenance) {
            AddMaintenanceView(vehicleId: viewModel.vehicle.id) { maintenance in
                viewModel.addMaintenance(maintenance)
                DispatchQueue.main.async {
                    viewModel.objectWillChange.send()
                }
            }
        }
    }
}

struct ModernFuelTabView: View {
    @ObservedObject var viewModel: VehicleDetailViewModel
    @Binding var showingFuelDetail: FuelRecord?
    
    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.1, green: 0.1, blue: 0.2),
                        Color(red: 0.05, green: 0.05, blue: 0.1)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    HStack {
                        Text("Fuel")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color.white, Color.gray.opacity(0.7)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .shadow(color: .black.opacity(0.4), radius: 2, x: 0, y: 1)
                        Spacer()
                        Button(action: { viewModel.showingAddFuel = true }) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                                .foregroundStyle(
                                    LinearGradient(
                                        gradient: Gradient(colors: [.green, .mint]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }
                    }
                    .padding([.horizontal, .top])
                    
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            if viewModel.fuelRecords.isEmpty {
                                ModernEmptyStateView(
                                    icon: "fuelpump",
                                    title: "No Fuel Records",
                                    subtitle: "Add your first fuel record"
                                )
                            } else {
                                ForEach(viewModel.fuelRecords) { fuelRecord in
                                    ModernFuelRowView(fuelRecord: fuelRecord, onDelete: {
                                        print("DEBUG: Delete fuel record tapped")
                                        viewModel.deleteFuelRecord(fuelRecord)
                                        DispatchQueue.main.async {
                                            viewModel.objectWillChange.send()
                                        }
                                    }, onTap: {
                                        showingFuelDetail = fuelRecord
                                    })
                                }
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $viewModel.showingAddFuel) {
            AddFuelRecordView(vehicleId: viewModel.vehicle.id) { fuelRecord in
                viewModel.addFuelRecord(fuelRecord)
                DispatchQueue.main.async {
                    viewModel.objectWillChange.send()
                }
            }
        }
    }
}

struct ModernPartsTabView: View {
    @ObservedObject var viewModel: VehicleDetailViewModel
    @Binding var showingPartDetail: Part?
    
    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.1, green: 0.1, blue: 0.2),
                        Color(red: 0.05, green: 0.05, blue: 0.1)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    HStack {
                        Text("Parts")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color.white, Color.gray.opacity(0.7)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .shadow(color: .black.opacity(0.4), radius: 2, x: 0, y: 1)
                        Spacer()
                        Button(action: { viewModel.showingAddPart = true }) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                                .foregroundStyle(
                                    LinearGradient(
                                        gradient: Gradient(colors: [.orange, .red]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }
                    }
                    .padding([.horizontal, .top])
                    
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            if viewModel.parts.isEmpty {
                                ModernEmptyStateView(
                                    icon: "gearshape",
                                    title: "No Parts Installed",
                                    subtitle: "Add your first part"
                                )
                            } else {
                                ForEach(viewModel.parts) { part in
                                    ModernPartRowView(part: part, onDelete: {
                                        print("DEBUG: Delete part tapped")
                                        viewModel.deletePart(part)
                                        DispatchQueue.main.async {
                                            viewModel.objectWillChange.send()
                                        }
                                    }, onTap: {
                                        showingPartDetail = part
                                    })
                                }
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $viewModel.showingAddPart) {
            AddPartView(vehicleId: viewModel.vehicle.id) { part in
                viewModel.addPart(part)
                DispatchQueue.main.async {
                    viewModel.objectWillChange.send()
                }
            }
        }
    }
}

struct ModernDocumentsTabView: View {
    @ObservedObject var viewModel: VehicleDetailViewModel
    @Binding var showingDocumentDetail: Document?
    
    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.1, green: 0.1, blue: 0.2),
                        Color(red: 0.05, green: 0.05, blue: 0.1)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    HStack {
                        Text("Documents")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color.white, Color.gray.opacity(0.7)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .shadow(color: .black.opacity(0.4), radius: 2, x: 0, y: 1)
                        Spacer()
                        Button(action: { viewModel.showingAddDocument = true }) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                                .foregroundStyle(
                                    LinearGradient(
                                        gradient: Gradient(colors: [.purple, .pink]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }
                    }
                    .padding([.horizontal, .top])
                    
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            if viewModel.documents.isEmpty {
                                ModernEmptyStateView(
                                    icon: "doc.text",
                                    title: "No Documents",
                                    subtitle: "Add your first document"
                                )
                            } else {
                                ForEach(viewModel.documents) { document in
                                    ModernDocumentRowView(document: document, onDelete: {
                                        print("DEBUG: Delete document tapped")
                                        viewModel.deleteDocument(document)
                                        DispatchQueue.main.async {
                                            viewModel.objectWillChange.send()
                                        }
                                    }, onTap: {
                                        showingDocumentDetail = document
                                    })
                                }
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $viewModel.showingAddDocument) {
            AddDocumentView(vehicleId: viewModel.vehicle.id) { document in
                viewModel.addDocument(document)
                DispatchQueue.main.async {
                    viewModel.objectWillChange.send()
                }
            }
        }
    }
}

struct ModernEmptyStateView: View {
    let icon: String
    let title: String
    let subtitle: String
    
    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [Color.blue.opacity(0.2), Color.cyan.opacity(0.1)]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 80, height: 80)
                    .blur(radius: 15)
                
                Image(systemName: icon)
                    .font(.system(size: 30, weight: .light))
                    .foregroundStyle(
                        LinearGradient(
                            gradient: Gradient(colors: [.white, .gray]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            
            VStack(spacing: 8) {
                Text(title)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundStyle(
                        LinearGradient(
                            gradient: Gradient(colors: [.white, .gray]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                
                Text(subtitle)
                    .font(.body)
                    .foregroundColor(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.top, 60)
    }
}

// Placeholder for modern row views (these would need to be implemented based on your existing row views)
struct ModernMaintenanceRowView: View {
    let maintenance: Maintenance
    let onDelete: () -> Void
    @State private var showingDeleteAlert = false
    
    var body: some View {
        HStack(alignment: .center, spacing: 0) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: maintenance.category.icon)
                        .font(.title2)
                        .foregroundColor(maintenance.category.color)
                        .frame(width: 32, height: 32)
                        .background(
                            Circle()
                                .fill(maintenance.category.color.opacity(0.12))
                        )
                    VStack(alignment: .leading, spacing: 2) {
                        Text(maintenance.category.rawValue)
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        Text(maintenance.date, style: .date)
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    Spacer()
                    Text("\(maintenance.cost, specifier: "%.0f") ₽")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }
                Text(maintenance.description)
                    .font(.body)
                    .foregroundColor(.white)
                HStack {
                    Text("Mileage: \(Int(maintenance.mileage)) km")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                    Spacer()
                    if let notes = maintenance.notes, !notes.isEmpty {
                        Text(notes)
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.7))
                            .lineLimit(2)
                    }
                }
            }
            .padding(.vertical, 8)
            .padding(.leading, 12)
            Spacer(minLength: 0)
            Button(action: { showingDeleteAlert = true }) {
                Image(systemName: "trash.fill")
                    .foregroundColor(.red)
                    .font(.system(size: 18, weight: .bold))
                    .padding(8)
                    .background(Color.red.opacity(0.1))
                    .clipShape(Circle())
            }
            .buttonStyle(PlainButtonStyle())
            .padding(.trailing, 12)
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(maintenance.category.color.opacity(0.18), lineWidth: 1)
                )
        )
        .alert("Delete Maintenance Record", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                onDelete()
            }
        } message: {
            Text("Are you sure you want to delete this maintenance record?")
        }
    }
}

struct ModernFuelRowView: View {
    let fuelRecord: FuelRecord
    let onDelete: () -> Void
    let onTap: () -> Void
    @State private var showingDeleteAlert = false
    
    var body: some View {
        HStack(alignment: .center, spacing: 0) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "fuelpump")
                        .foregroundColor(.blue)
                        .frame(width: 24)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(fuelRecord.liters, specifier: "%.1f") L")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                        Text("\(fuelRecord.pricePerLiter, specifier: "%.2f") $/L")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("\(fuelRecord.totalCost, specifier: "%.0f") $")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.blue)
                        Text("\(Int(fuelRecord.mileage)) km")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
                HStack {
                    Text(fuelRecord.date, style: .date)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                    if fuelRecord.isFullTank {
                        Text("Full tank")
                            .font(.caption)
                            .foregroundColor(.green)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.green.opacity(0.1))
                            .cornerRadius(4)
                    }
                    Spacer()
                }
                if let notes = fuelRecord.notes, !notes.isEmpty {
                    Text(notes)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                        .padding(.top, 4)
                }
            }
            .padding(.vertical, 8)
            .padding(.leading, 12)
            Spacer(minLength: 0)
            Button(action: { showingDeleteAlert = true }) {
                Image(systemName: "trash.fill")
                    .foregroundColor(.red)
                    .font(.system(size: 18, weight: .bold))
                    .padding(8)
                    .background(Color.red.opacity(0.1))
                    .clipShape(Circle())
            }
            .buttonStyle(PlainButtonStyle())
            .padding(.trailing, 12)
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.blue.opacity(0.18), lineWidth: 1)
                )
        )
        .contentShape(Rectangle())
        .onTapGesture {
            onTap()
        }
        .alert("Delete Fuel Record", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                onDelete()
            }
        } message: {
            Text("Are you sure you want to delete this fuel record?")
        }
    }
}

struct ModernPartRowView: View {
    let part: Part
    let onDelete: () -> Void
    let onTap: () -> Void
    @State private var showingDeleteAlert = false
    
    var body: some View {
        HStack(alignment: .center, spacing: 0) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "wrench.and.screwdriver.fill")
                        .foregroundColor(.orange)
                        .frame(width: 24)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(part.name)
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                        Text(part.manufacturer)
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("\(part.cost, specifier: "%.0f") $")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.orange)
                        Text("\(Int(part.installationMileage)) km")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
                HStack {
                    Text(part.installationDate, style: .date)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                    if !part.partNumber.isEmpty {
                        Text("PN: \(part.partNumber)")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.orange.opacity(0.1))
                            .cornerRadius(4)
                    }
                    Spacer()
                }
                if let notes = part.notes, !notes.isEmpty {
                    Text(notes)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                        .padding(.top, 4)
                }
            }
            .padding(.vertical, 8)
            .padding(.leading, 12)
            Spacer(minLength: 0)
            Button(action: { showingDeleteAlert = true }) {
                Image(systemName: "trash.fill")
                    .foregroundColor(.red)
                    .font(.system(size: 18, weight: .bold))
                    .padding(8)
                    .background(Color.red.opacity(0.1))
                    .clipShape(Circle())
            }
            .buttonStyle(PlainButtonStyle())
            .padding(.trailing, 12)
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.orange.opacity(0.18), lineWidth: 1)
                )
        )
        .contentShape(Rectangle())
        .onTapGesture {
            onTap()
        }
        .alert("Delete Part", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                onDelete()
            }
        } message: {
            Text("Are you sure you want to delete this part?")
        }
    }
}

struct ModernDocumentRowView: View {
    let document: Document
    let onDelete: () -> Void
    let onTap: () -> Void
    @State private var showingDeleteAlert = false
    
    var body: some View {
        HStack(alignment: .center, spacing: 0) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: document.type.icon)
                        .foregroundColor(document.type.color)
                        .frame(width: 24)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(document.title)
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                        Text(document.type.rawValue)
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        if let expiryDate = document.expiryDate {
                            let daysUntilExpiry = document.daysUntilExpiry ?? 0
                            Text("\(daysUntilExpiry) days")
                                .font(.headline)
                                .fontWeight(.semibold)
                                .foregroundColor(daysUntilExpiry <= 30 ? .red : .green)
                        }
                        Text(document.issueDate, style: .date)
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
                HStack {
                    if let expiryDate = document.expiryDate {
                        Text("Expires: \(expiryDate, style: .date)")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    if document.isExpired {
                        Text("EXPIRED")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.red)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(4)
                    }
                    Spacer()
                }
                if let notes = document.notes, !notes.isEmpty {
                    Text(notes)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                        .padding(.top, 4)
                }
            }
            .padding(.vertical, 8)
            .padding(.leading, 12)
            Spacer(minLength: 0)
            Button(action: { showingDeleteAlert = true }) {
                Image(systemName: "trash.fill")
                    .foregroundColor(.red)
                    .font(.system(size: 18, weight: .bold))
                    .padding(8)
                    .background(Color.red.opacity(0.1))
                    .clipShape(Circle())
            }
            .buttonStyle(PlainButtonStyle())
            .padding(.trailing, 12)
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(document.type.color.opacity(0.18), lineWidth: 1)
                )
        )
        .contentShape(Rectangle())
        .onTapGesture {
            onTap()
        }
        .alert("Delete Document", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                onDelete()
            }
        } message: {
            Text("Are you sure you want to delete this document?")
        }
    }
}

#Preview {
    NavigationView {
        VehicleDetailView(vehicle: Vehicle(
            brand: "Toyota",
            model: "Camry",
            year: 2020,
            vin: "ABC123456789",
            mileage: 50000,
            fuelType: .gasoline
        ))
    }
} 
