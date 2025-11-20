import SwiftUI

struct GarageView: View {
    @StateObject private var viewModel = GarageViewModel()
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        NavigationView {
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
                        // Floating circles
                        Circle()
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.blue.opacity(0.3), Color.purple.opacity(0.2)]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 200, height: 200)
                            .offset(x: geometry.size.width * 0.8, y: geometry.size.height * 0.1)
                            .blur(radius: 60)
                        
                        Circle()
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.cyan.opacity(0.2), Color.blue.opacity(0.1)]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 150, height: 150)
                            .offset(x: geometry.size.width * 0.1, y: geometry.size.height * 0.8)
                            .blur(radius: 50)
                    }
                }
                
                VStack(spacing: 0) {
                    HStack {
                        Text("My Garage")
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
                                                Button(action: { viewModel.showingSettings = true }) {
                            Image(systemName: "gearshape.fill")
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
                    .padding([.horizontal, .top])
                    
                    // Glassmorphism search bar
                    glassmorphicSearchBar
                    
                    // Vehicles list with modern cards
                    modernVehiclesList
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $viewModel.showingAddVehicle) {
                AddVehicleView { vehicle in
                    print("DEBUG: GarageView - AddVehicleView callback received")
                    viewModel.addVehicle(vehicle)
                    print("DEBUG: GarageView - Vehicle added to viewModel")
                }
            }
            .sheet(isPresented: $viewModel.showingSettings) {
                SettingsView()
            }

        }
    }
    
    private var modernHeaderView: some View {
        VStack(spacing: 20) {
            // Main stats cards
            HStack(spacing: 16) {
                // Vehicles count card
                ModernStatCard(
                    title: "Vehicles",
                    value: "\(viewModel.totalVehicles)",
                    icon: "car.fill",
                    gradient: [Color.blue, Color.cyan]
                )
                
                // Total expenses card
                ModernStatCard(
                    title: "Total Expenses",
                    value: String(format: "%.0f $", viewModel.totalCosts),
                    icon: "dollarsign.circle.fill",
                    gradient: [Color.green, Color.mint]
                )
            }
            .padding(.horizontal)
            
            // Expiring documents warning with glassmorphism
            if !viewModel.expiringDocuments.isEmpty {
                HStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.title2)
                        .foregroundStyle(
                            LinearGradient(
                                gradient: Gradient(colors: [.orange, .red]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    Text("\(viewModel.expiringDocuments.count) document(s) expiring")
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
                .padding(.horizontal)
            }
        }
        .padding(.top)
    }
    
    private var glassmorphicSearchBar: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.title3)
                .foregroundStyle(
                    LinearGradient(
                        gradient: Gradient(colors: [.white, .gray]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            TextField("Search vehicles...", text: $viewModel.searchText)
                .textFieldStyle(PlainTextFieldStyle())
                .font(.body)
                .foregroundColor(.white)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(
                            LinearGradient(
                                gradient: Gradient(colors: [.white.opacity(0.3), .clear]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
        )
        .padding(.horizontal)
        .padding(.top, 16)
    }
    

    
    private var modernVehiclesList: some View {
        ScrollView {
            LazyVStack(spacing: 20) {
                if viewModel.filteredVehicles.isEmpty {
                    modernEmptyStateView
                } else {
                    ForEach(viewModel.filteredVehicles) { vehicle in
                        ModernVehicleCardView(vehicle: vehicle)
                    }
                }
            }
            .padding()
        }
        .overlay(
            // Modern FAB
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    ModernFAB(action: { viewModel.showingAddVehicle = true })
                        .padding(.trailing, 20)
                        .padding(.bottom, 20)
                }
            }
        )
        .onAppear {
            print("DEBUG: Vehicles list updated - Count: \(viewModel.filteredVehicles.count)")
        }
    }
    
    private var modernEmptyStateView: some View {
        VStack(spacing: 24) {
            // Animated icon
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [Color.blue.opacity(0.2), Color.cyan.opacity(0.1)]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 120, height: 120)
                    .blur(radius: 20)
                
                Image(systemName: "car.fill")
                    .font(.system(size: 50, weight: .light))
                    .foregroundStyle(
                        LinearGradient(
                            gradient: Gradient(colors: [.white, .gray]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            
            VStack(spacing: 8) {
                Text("No Vehicles")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(
                        LinearGradient(
                            gradient: Gradient(colors: [.white, .gray]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                
                Text("Add your first vehicle to get started")
                    .font(.body)
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
            }
            
            ModernButton(
                title: "Add Vehicle",
                icon: "plus",
                action: { viewModel.showingAddVehicle = true }
            )
        }
        .padding(.top, 80)
    }
}

struct ModernStatCard: View {
    let title: String
    let value: String
    let icon: String
    let gradient: [Color]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(
                        LinearGradient(
                            gradient: Gradient(colors: gradient),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(value)
                    .font(.title)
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
                    .foregroundColor(.white.opacity(0.9))
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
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

struct ModernVehicleCardView: View {
    let vehicle: Vehicle
    @StateObject private var dataManager = DataManager.shared
    
    private var updatedVehicle: Vehicle? {
        dataManager.getVehicle(by: vehicle.id)
    }
    
    private var currentVehicle: Vehicle {
        updatedVehicle ?? vehicle
    }
    
    private var yearText: String {
        "\(currentVehicle.year)"
    }
    
    private var brandText: String {
        currentVehicle.brand
    }
    
    private var modelText: String {
        currentVehicle.model
    }
    
    private var fuelTypeIcon: String {
        currentVehicle.fuelType.icon
    }
    
    private var fuelTypeText: String {
        currentVehicle.fuelType.rawValue
    }
    
    private var mileageText: String {
        "\(Int(currentVehicle.mileage)) km"
    }
    
    private var totalCostsText: String {
        String(format: "%.0f $", dataManager.getTotalCosts(for: vehicle.id))
    }
    
    var body: some View {
        NavigationLink(destination: VehicleDetailView(vehicle: vehicle)) {
            VStack(alignment: .leading, spacing: 24) {
                VehicleCardHeader()
                VehicleCardStats()
            }
            .padding(24)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(
                                LinearGradient(
                                    gradient: Gradient(colors: [.white.opacity(0.4), .white.opacity(0.1)]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func VehicleCardHeader() -> some View {
        HStack(alignment: .top, spacing: 24) {
            VehiclePhotoView()
            VehicleInfoView()
            Spacer()
            VehicleDetailsView()
        }
    }
    
    @ViewBuilder
    private func VehiclePhotoView() -> some View {
        if let photoData = updatedVehicle?.photoData ?? vehicle.photoData,
           let uiImage = UIImage(data: photoData) {
            Image(uiImage: uiImage)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 80, height: 80)
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(
                            LinearGradient(
                                gradient: Gradient(colors: [.white.opacity(0.3), .clear]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
        } else {
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.blue.opacity(0.3), Color.cyan.opacity(0.2)]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 80, height: 80)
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
        }
    }
    
    @ViewBuilder
    private func VehicleInfoView() -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(brandText)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundStyle(
                    LinearGradient(
                        gradient: Gradient(colors: [.white, .gray]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Text(modelText)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(
                    LinearGradient(
                        gradient: Gradient(colors: [.white, .gray]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            HStack(spacing: 0) {
                Text("(")
                    .font(.body)
                    .foregroundColor(.white.opacity(0.9))
                Text(yearText)
                    .font(.body)
                    .fontWeight(.semibold)
                    .foregroundColor(.white.opacity(0.9))
                Text(")")
                    .font(.body)
                    .foregroundColor(.white.opacity(0.9))
            }
        }
    }
    
    @ViewBuilder
    private func VehicleDetailsView() -> some View {
        VStack(alignment: .trailing, spacing: 8) {
            Text(totalCostsText)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.green)
            Text("Total Expenses")
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.white.opacity(0.8))
            
            VStack(alignment: .trailing, spacing: 4) {
                HStack(spacing: 6) {
                    Image(systemName: fuelTypeIcon)
                        .font(.caption)
                        .foregroundStyle(
                            LinearGradient(
                                gradient: Gradient(colors: [.cyan, .blue]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    Text(fuelTypeText)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.white.opacity(0.8))
                }
                
                HStack(spacing: 6) {
                    Image(systemName: "speedometer")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.8))
                    Text("\(mileageText)")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.white.opacity(0.8))
                }
            }
        }
    }
    
    private func VehicleCardStats() -> some View {
        HStack(spacing: 40) {
            ModernStatItem(
                icon: "wrench.and.screwdriver.fill",
                value: "\(dataManager.getMaintenance(for: vehicle.id).count)",
                label: "Maintenance",
                color: .orange
            )
            ModernStatItem(
                icon: "fuelpump.fill",
                value: "\(dataManager.getFuelRecords(for: vehicle.id).count)",
                label: "Fuel",
                color: .green
            )
            ModernStatItem(
                icon: "doc.text.fill",
                value: "\(dataManager.getDocuments(for: vehicle.id).count)",
                label: "Documents",
                color: .blue
            )
        }
        .padding(.top, 12)
    }
}

struct ModernStatItem: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(
                    LinearGradient(
                        gradient: Gradient(colors: [color, color.opacity(0.7)]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            Text(value)
                .font(.body)
                .fontWeight(.bold)
                .foregroundStyle(
                    LinearGradient(
                        gradient: Gradient(colors: [.white, .gray]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            Text(label)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.white.opacity(0.8))
        }
    }
}

struct ModernFAB: View {
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [Color.blue, Color.cyan]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 60, height: 60)
                    .shadow(color: .black.opacity(0.3), radius: 12, x: 0, y: 6)
                
                Image(systemName: "plus")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
        }
    }
}

struct ModernButton: View {
    let title: String
    let icon: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.headline)
                Text(title)
                    .font(.headline)
                    .fontWeight(.semibold)
            }
            .foregroundColor(.white)
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [Color.blue, Color.cyan]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
            )
        }
    }
}



#Preview {
    GarageView()
} 
