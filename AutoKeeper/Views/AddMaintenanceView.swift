import SwiftUI

struct AddMaintenanceView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var date = Date()
    @State private var mileage = ""
    @State private var category = MaintenanceCategory.oil
    @State private var description = ""
    @State private var cost = ""
    @State private var notes = ""
    
    let vehicleId: UUID
    let onSave: (Maintenance) -> Void
    
    var body: some View {
        NavigationView {
            Form {
                Section("Date & Mileage") {
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                    
                    TextField("Mileage (km)", text: $mileage)
                        .keyboardType(.numberPad)
                }
                
                Section("Category") {
                    Picker("Category", selection: $category) {
                        ForEach(MaintenanceCategory.allCases, id: \.self) { category in
                            HStack {
                                Image(systemName: category.icon)
                                    .foregroundColor(category.color)
                                Text(category.rawValue)
                            }
                            .tag(category)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                }
                
                Section("Description") {
                    TextField("Work description", text: $description)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                
                Section("Cost") {
                    TextField("Cost ($)", text: $cost)
                        .keyboardType(.decimalPad)
                }
                
                Section("Notes") {
                    TextField("Additional notes", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
            }
            .navigationTitle("New Maintenance")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
            }
            .safeAreaInset(edge: .bottom) {
                HStack(spacing: 20) {
                    Button(action: { dismiss() }) {
                        HStack(spacing: 8) {
                            Image(systemName: "xmark.circle.fill").font(.title2)
                            Text("Cancel")
                                .font(.headline)
                                .fontWeight(.bold)
                                .shadow(color: .black.opacity(0.5), radius: 1, x: 0, y: 1)
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 28)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color(red:0.7,green:0,blue:0), Color.orange]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .shadow(color: .black.opacity(0.25), radius: 8, x: 0, y: 4)
                        )
                    }
                    Button(action: saveMaintenance) {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.circle.fill").font(.title2)
                            Text("Save")
                                .font(.headline)
                                .fontWeight(.bold)
                                .shadow(color: .black.opacity(0.5), radius: 1, x: 0, y: 1)
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 28)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(
                                    isFormValid ?
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color(red:0,green:0.2,blue:0.7), Color(red:0,green:0.5,blue:1)]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ) :
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color(red:0.2,green:0.2,blue:0.2), Color(red:0.1,green:0.1,blue:0.1)]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .shadow(color: isFormValid ? .black.opacity(0.3) : .clear, radius: 8, x: 0, y: 4)
                        )
                    }
                    .disabled(!isFormValid)
                }
                .padding(.vertical, 16)
                .background(Color.clear)
            }
        }
    }
    
    private var isFormValid: Bool {
        !description.isEmpty && !mileage.isEmpty && !cost.isEmpty
    }
    
    private func saveMaintenance() {
        print("Save tapped (AddMaintenanceView)")
        guard let mileageValue = Double(mileage),
              let costValue = Double(cost) else { print("Mileage or Cost invalid"); return }
        
        let maintenance = Maintenance(
            vehicleId: vehicleId,
            date: date,
            mileage: mileageValue,
            category: category,
            description: description.trimmingCharacters(in: .whitespacesAndNewlines),
            cost: costValue,
            notes: notes.isEmpty ? nil : notes.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        print("Calling onSave (AddMaintenanceView)")
        onSave(maintenance)
        dismiss()
    }
}

struct MaintenanceRowView: View {
    let maintenance: Maintenance
    let onDelete: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: maintenance.category.icon)
                    .foregroundColor(maintenance.category.color)
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(maintenance.description)
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text(maintenance.category.rawValue)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(maintenance.cost, specifier: "%.0f") $")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                    
                    Text("\(Int(maintenance.mileage)) km")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                }
            }
            
            HStack {
                Text(maintenance.date, style: .date)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
                
                Spacer()
                
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
            }
            
            if let notes = maintenance.notes, !notes.isEmpty {
                Text(notes)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
                    .padding(.top, 4)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    AddMaintenanceView(vehicleId: UUID()) { _ in }
} 