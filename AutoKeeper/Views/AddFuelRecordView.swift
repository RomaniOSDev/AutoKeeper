import SwiftUI
import PhotosUI

struct AddFuelRecordView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var date = Date()
    @State private var liters = ""
    @State private var pricePerLiter = ""
    @State private var mileage = ""
    @State private var isFullTank = true
    @State private var notes = ""
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var photoData: Data?
    
    let vehicleId: UUID
    let onSave: (FuelRecord) -> Void
    
    var body: some View {
        NavigationView {
            Form {
                Section("Date & Mileage") {
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                    
                    TextField("Mileage (km)", text: $mileage)
                        .keyboardType(.numberPad)
                }
                
                Section("Fuel Up") {
                    TextField("Liters", text: $liters)
                        .keyboardType(.decimalPad)
                    
                    TextField("Price per liter ($)", text: $pricePerLiter)
                        .keyboardType(.decimalPad)
                    
                    Toggle("Full tank", isOn: $isFullTank)
                }
                
                Section("Photo") {
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        HStack {
                            if let photoData = photoData,
                               let uiImage = UIImage(data: photoData) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 60, height: 60)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            } else {
                                Image(systemName: "camera")
                                    .font(.title2)
                                    .foregroundColor(.blue)
                            }
                            
                            VStack(alignment: .leading) {
                                Text(photoData == nil ? "Add Photo" : "Change Photo")
                                    .foregroundColor(.white)
                                Text("Tap to select a photo")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.7))
                            }
                            
                            Spacer()
                        }
                    }
                }
                
                Section("Notes") {
                    TextField("Additional notes", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                
                if let totalCost = calculateTotalCost() {
                    Section("Total") {
                        HStack {
                            Text("Total cost:")
                            Spacer()
                            Text("\(totalCost, specifier: "%.2f") $")
                                .fontWeight(.semibold)
                                .foregroundColor(.blue)
                        }
                    }
                }
            }
            .navigationTitle("New Fuel Record")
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
                    Button(action: saveFuelRecord) {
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
        .onChange(of: selectedPhoto) { newValue in
            Task {
                if let newValue = newValue {
                    if let data = try? await newValue.loadTransferable(type: Data.self) {
                        await MainActor.run {
                            photoData = data
                        }
                    }
                }
            }
        }
    }
    
    private var isFormValid: Bool {
        !liters.isEmpty && !pricePerLiter.isEmpty && !mileage.isEmpty
    }
    
    private func calculateTotalCost() -> Double? {
        guard let litersValue = Double(liters),
              let priceValue = Double(pricePerLiter) else { return nil }
        return litersValue * priceValue
    }
    
    private func saveFuelRecord() {
        print("Save tapped (AddFuelRecordView)")
        guard let mileageValue = Double(mileage), let litersValue = Double(liters), let priceValue = Double(pricePerLiter) else { print("Invalid input"); return }
        
        let fuelRecord = FuelRecord(
            vehicleId: vehicleId,
            date: date,
            liters: litersValue,
            pricePerLiter: priceValue,
            mileage: mileageValue,
            isFullTank: isFullTank,
            notes: notes.isEmpty ? nil : notes.trimmingCharacters(in: .whitespacesAndNewlines),
            photoData: photoData
        )
        print("Calling onSave (AddFuelRecordView)")
        onSave(fuelRecord)
        dismiss()
    }
}

struct FuelRowView: View {
    let fuelRecord: FuelRecord
    let onDelete: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "fuelpump")
                    .foregroundColor(.blue)
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(fuelRecord.liters, specifier: "%.1f") L")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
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
                
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
            }
            
            if let notes = fuelRecord.notes, !notes.isEmpty {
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
    AddFuelRecordView(vehicleId: UUID()) { _ in }
} 