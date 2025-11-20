import SwiftUI

struct FuelRecordDetailView: View {
    @Environment(\.dismiss) private var dismiss
    let fuelRecord: FuelRecord
    let onDelete: () -> Void
    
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
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Header Card
                        VStack(spacing: 16) {
                            if let photoData = fuelRecord.photoData,
                               let uiImage = UIImage(data: photoData) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 120, height: 120)
                                    .clipShape(RoundedRectangle(cornerRadius: 20))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(
                                                LinearGradient(
                                                    gradient: Gradient(colors: [.white.opacity(0.3), .clear]),
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                ),
                                                lineWidth: 2
                                            )
                                    )
                                    .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
                            } else {
                                Image(systemName: "fuelpump.fill")
                                    .font(.system(size: 50))
                                    .foregroundStyle(
                                        LinearGradient(
                                            gradient: Gradient(colors: [.blue, .cyan]),
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                            }
                            
                            Text("Fuel Record")
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundStyle(
                                    LinearGradient(
                                        gradient: Gradient(colors: [.white, .gray]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                            
                            Text(fuelRecord.date.formatted(date: .long, time: .omitted))
                                .font(.headline)
                                .foregroundColor(.white.opacity(0.8))
                        }
                        .padding()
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
                        
                        // Fuel Details Cards
                        VStack(spacing: 16) {
                            DetailCard(
                                title: "Fuel Amount",
                                value: String(format: "%.1f L", fuelRecord.liters),
                                icon: "drop.fill",
                                gradient: [.blue, .cyan]
                            )
                            
                            DetailCard(
                                title: "Price per Liter",
                                value: String(format: "%.2f $/L", fuelRecord.pricePerLiter),
                                icon: "dollarsign.circle.fill",
                                gradient: [.green, .mint]
                            )
                            
                            DetailCard(
                                title: "Total Cost",
                                value: String(format: "%.0f $", fuelRecord.totalCost),
                                icon: "creditcard.fill",
                                gradient: [.orange, .red]
                            )
                            
                            DetailCard(
                                title: "Mileage",
                                value: "\(Int(fuelRecord.mileage)) km",
                                icon: "speedometer",
                                gradient: [.purple, .pink]
                            )
                            
                            if fuelRecord.isFullTank {
                                DetailCard(
                                    title: "Tank Status",
                                    value: "Full Tank",
                                    icon: "checkmark.circle.fill",
                                    gradient: [.green, .mint]
                                )
                            }
                        }
                        
                        // Notes
                        if let notes = fuelRecord.notes, !notes.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Notes")
                                    .font(.headline)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                
                                Text(notes)
                                    .font(.body)
                                    .foregroundColor(.white.opacity(0.8))
                                    .padding()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(.ultraThinMaterial)
                                    )
                            }
                        }
                        
                        // Delete Button
                        Button(action: {
                            onDelete()
                            dismiss()
                        }) {
                            HStack(spacing: 8) {
                                Image(systemName: "trash.fill")
                                Text("Delete Record")
                                    .fontWeight(.bold)
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(
                                        LinearGradient(
                                            gradient: Gradient(colors: [.red, .orange]),
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                            )
                        }
                    }
                    .padding()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
            .toolbarBackground(.hidden, for: .tabBar)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Fuel Details")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
        }
    }
}

#Preview {
    FuelRecordDetailView(
        fuelRecord: FuelRecord(
            vehicleId: UUID(),
            date: Date(),
            liters: 45.5,
            pricePerLiter: 1.85,
            mileage: 50000,
            isFullTank: true,
            notes: "Regular fuel up"
        )
    ) {}
} 
