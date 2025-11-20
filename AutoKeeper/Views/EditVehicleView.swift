import SwiftUI
import PhotosUI

struct EditVehicleView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var brand: String
    @State private var model: String
    @State private var carYear: Int
    @State private var vin: String
    @State private var mileage: String
    @State private var fuelType: FuelType
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var photoData: Data?
    
    let vehicle: Vehicle
    let onSave: (Vehicle) -> Void
    
    init(vehicle: Vehicle, onSave: @escaping (Vehicle) -> Void) {
        self.vehicle = vehicle
        self.onSave = onSave
        
        _brand = State(initialValue: vehicle.brand)
        _model = State(initialValue: vehicle.model)
        _carYear = State(initialValue: vehicle.year)
        _vin = State(initialValue: vehicle.vin)
        _mileage = State(initialValue: String(Int(vehicle.mileage)))
        _fuelType = State(initialValue: vehicle.fuelType)
        _photoData = State(initialValue: vehicle.photoData)
    }
    
    var body: some View {
        if #available(iOS 17.0, *) {
            NavigationView {
                ZStack {
                    backgroundGradient
                    ScrollView {
                        VStack(spacing: 24) {
                            carPhotoSection
                            mainInfoSection
                            technicalDetailsSection
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 20)
                    }
                }
                .navigationBarTitleDisplayMode(.inline)
                .navigationTitle("Edit Vehicle")
                .navigationBarTitleDisplayMode(.inline)
                .navigationBarBackButtonHidden(true)
                .navigationBarItems(
                    leading: cancelButton,
                    trailing: saveButton
                )
            }
            .onChange(of: selectedPhoto) { newValue in
                if let newValue = newValue {
                    Task {
                        if let data = try? await newValue.loadTransferable(type: Data.self) {
                            await MainActor.run {
                                photoData = data
                            }
                        }
                    }
                }
            }
        } else {
            // Fallback on earlier versions
        }
    }
    
    private var backgroundGradient: some View {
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
    }
    

    
    private var cancelButton: some View {
        Button("Cancel") {
            dismiss()
        }
        .font(.headline)
        .fontWeight(.semibold)
        .foregroundColor(.white)
    }
    
    private var saveButton: some View {
        Button("Save") {
            saveVehicle()
        }
        .font(.headline)
        .fontWeight(.semibold)
        .foregroundColor(.blue)
        .disabled(!isFormValid)
    }
    
    private var carPhotoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("CAR PHOTO")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .textCase(.uppercase)
            
            HStack {
                Spacer()
                PhotosPicker(selection: $selectedPhoto, matching: .images) {
                    if let photoData = photoData,
                       let uiImage = UIImage(data: photoData) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 120, height: 120)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(.white.opacity(0.3), lineWidth: 1)
                            )
                    } else {
                        VStack(spacing: 8) {
                            Image(systemName: "camera")
                                .font(.title)
                                .foregroundStyle(
                                    LinearGradient(
                                        gradient: Gradient(colors: [.blue, .cyan]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                            Text("Add Photo")
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundColor(.white.opacity(0.8))
                        }
                        .frame(width: 120, height: 120)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(.ultraThinMaterial)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(.white.opacity(0.2), lineWidth: 1)
                                )
                        )
                    }
                }
                Spacer()
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(.white.opacity(0.2), lineWidth: 1)
                )
        )
    }
    
    private var mainInfoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("MAIN INFO")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .textCase(.uppercase)
            
            VStack(spacing: 16) {
                ModernTextField(title: "Brand", text: $brand, placeholder: "Enter brand", icon: "car.fill")
                ModernTextField(title: "Model", text: $model, placeholder: "Enter model", icon: "car.fill")
                yearPicker
                ModernTextField(title: "VIN", text: $vin, placeholder: "Enter VIN", icon: "number", autocapitalization: .characters)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(.white.opacity(0.2), lineWidth: 1)
                )
        )
    }
    
    private var yearPicker: some View {
        HStack {
            Text("Year")
                .font(.body)
                .fontWeight(.medium)
                .foregroundColor(.white)
            Spacer()
            Menu {
                ForEach(1990...Calendar.current.component(.year, from: Date()), id: \.self) { y in
                    Button(action: { carYear = y }) {
                        HStack {
                            Text(String(y))
                            if y == carYear {
                                Spacer()
                                Image(systemName: "checkmark")
                                    .foregroundColor(.blue)
                            }
                        }
                    }
                }
            } label: {
                HStack {
                    Text(String(carYear))
                        .foregroundColor(.white)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(.ultraThinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(.white.opacity(0.2), lineWidth: 1)
                        )
                )
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(.white.opacity(0.2), lineWidth: 1)
                )
        )
    }
    
    private var technicalDetailsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("TECHNICAL DETAILS")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .textCase(.uppercase)
            
            VStack(spacing: 16) {
                ModernTextField(title: "Mileage", text: $mileage, placeholder: "Enter mileage (km)", icon: "speedometer", keyboardType: .numberPad)
                fuelTypePicker
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(.white.opacity(0.2), lineWidth: 1)
                )
        )
    }
    
    private var fuelTypePicker: some View {
        HStack {
            Text("Fuel Type")
                .font(.body)
                .fontWeight(.medium)
                .foregroundColor(.white)
            Spacer()
            Menu {
                ForEach(FuelType.allCases, id: \.self) { type in
                    Button(action: { fuelType = type }) {
                        HStack {
                            Image(systemName: type.icon)
                            Text(type.rawValue)
                            if type == fuelType {
                                Spacer()
                                Image(systemName: "checkmark")
                                    .foregroundColor(.blue)
                            }
                        }
                    }
                }
            } label: {
                HStack {
                    Image(systemName: fuelType.icon)
                        .foregroundStyle(
                            LinearGradient(
                                gradient: Gradient(colors: [.cyan, .blue]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    Text(fuelType.rawValue)
                        .foregroundColor(.white)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(.ultraThinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(.white.opacity(0.2), lineWidth: 1)
                        )
                )
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(.white.opacity(0.2), lineWidth: 1)
                )
        )
    }
    
    private var isFormValid: Bool {
        !brand.isEmpty && !model.isEmpty && !mileage.isEmpty
    }
    
    private func saveVehicle() {
        guard let mileageValue = Double(mileage) else { return }
        
        var updatedVehicle = vehicle
        updatedVehicle.brand = brand.trimmingCharacters(in: .whitespacesAndNewlines)
        updatedVehicle.model = model.trimmingCharacters(in: .whitespacesAndNewlines)
        updatedVehicle.year = carYear
        updatedVehicle.vin = vin.trimmingCharacters(in: .whitespacesAndNewlines)
        updatedVehicle.mileage = mileageValue
        updatedVehicle.fuelType = fuelType
        updatedVehicle.photoData = photoData
        updatedVehicle.updatedAt = Date()
        
        onSave(updatedVehicle)
        dismiss()
    }
}

#Preview {
    EditVehicleView(
        vehicle: Vehicle(
            brand: "Toyota",
            model: "Camry",
            year: 2020,
            vin: "ABC123456789",
            mileage: 50000,
            fuelType: .gasoline
        )
    ) { _ in }
} 
