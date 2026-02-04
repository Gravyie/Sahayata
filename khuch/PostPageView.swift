import SwiftUI
import PhotosUI
import MapKit

struct PostPageView: View {
    @ObservedObject var dataManager = DataManager.shared
    
    // Form State
    @State private var postType: PostType = .need
    @State private var title: String = ""
    @State private var description: String = ""
    @State private var selectedCategory: NeedCategory = .food
    
    // Need Specific
    @State private var urgency: UrgencyLevel = .moderate
    
    // Donation Specific
    @State private var condition: String = ""
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var selectedImageData: Data? = nil
    
    // Location
    @State private var useCurrentLocation: Bool = true
    @State private var showLocationPicker: Bool = false
    @State private var customLocation: LocationCoordinate? = nil
    
    @State private var showSuccess: Bool = false
    @State private var isSubmitting: Bool = false
    @State private var showValidationErrors: Bool = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Segmented Control
                    Picker("Post Type", selection: $postType) {
                        ForEach(PostType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .padding(.horizontal)
                    
                    // Photo Uploader (Donation Only)
                    if postType == .donation {
                        PhotosPicker(selection: $selectedItem, matching: .images) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.gray.opacity(0.3), style: StrokeStyle(lineWidth: 1, dash: [5]))
                                    .frame(height: 200)
                                    .background(Color.gray.opacity(0.05))
                                
                                if let selectedImageData, let uiImage = UIImage(data: selectedImageData) {
                                    Image(uiImage: uiImage)
                                        .resizable()
                                        .aspectRatio(contentMode: .fill)
                                        .frame(height: 200)
                                        .cornerRadius(12)
                                        .clipped()
                                } else {
                                    VStack {
                                        Image(systemName: "camera.fill")
                                            .font(.system(size: 40))
                                            .foregroundColor(.gray)
                                        Text("Add Photo")
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                        .onChange(of: selectedItem) { newItem in
                            Task {
                                if let data = try? await newItem?.loadTransferable(type: Data.self) {
                                    selectedImageData = data
                                }
                            }
                        }
                    }
                    
                    // Location Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("LOCATION")
                            .font(.caption.bold())
                            .foregroundColor(.gray)
                        
                        HStack {
                            Button(action: { useCurrentLocation = true }) {
                                HStack {
                                    Image(systemName: useCurrentLocation ? "location.fill" : "location")
                                    Text("Current Location")
                                }
                                .font(.system(size: 14, weight: .semibold))
                                .padding(.vertical, 8)
                                .padding(.horizontal, 12)
                                .background(useCurrentLocation ? Color.black : Color.white)
                                .foregroundColor(useCurrentLocation ? .white : .black)
                                .cornerRadius(8)
                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.black.opacity(0.1), lineWidth: 1))
                            }
                            
                            Button(action: {
                                useCurrentLocation = false
                                showLocationPicker = true
                            }) {
                                HStack {
                                    Image(systemName: "map")
                                    Text(customLocation == nil ? "Select on Map" : "Pinned")
                                }
                                .font(.system(size: 14, weight: .semibold))
                                .padding(.vertical, 8)
                                .padding(.horizontal, 12)
                                .background(!useCurrentLocation ? Color.black : Color.white)
                                .foregroundColor(!useCurrentLocation ? .white : .black)
                                .cornerRadius(8)
                                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.black.opacity(0.1), lineWidth: 1))
                            }
                        }
                    }
                    .padding(.horizontal)
                    
                    VStack(spacing: 8) {
                        // Form Fields
                        VStack(spacing: 0) {
                            // Title
                            VStack(alignment: .leading, spacing: 0) {
                                TextField("Title (e.g., 50 Meals needed)", text: $title)
                                    .padding(.horizontal)
                                    .padding(.vertical, 12)
                                    .background(Color.white)
                                
                                Divider().padding(.leading)
                                
                                if showValidationErrors && title.isEmpty {
                                    Text("Title is required")
                                        .font(.caption)
                                        .foregroundColor(.red)
                                        .padding(.leading)
                                        .padding(.bottom, 4)
                                        .background(Color.white)
                                }
                            }
                            
                            // Description
                            VStack(alignment: .leading, spacing: 0) {
                                TextField("Description", text: $description)
                                    .padding(.horizontal)
                                    .padding(.vertical, 12)
                                    .background(Color.white)
                                
                                if showValidationErrors && description.isEmpty {
                                    Text("Description is required")
                                        .font(.caption)
                                        .foregroundColor(.red)
                                        .padding(.leading)
                                        .padding(.bottom, 4)
                                        .background(Color.white)
                                }
                            }
                            
                            Divider().padding(.leading)
                            
                            // Category Picker
                            HStack {
                                Text("Category")
                                    .font(.body)
                                Spacer()
                                Picker("Category", selection: $selectedCategory) {
                                    ForEach(NeedCategory.allCases, id: \.self) { category in
                                        Text(category.rawValue).tag(category)
                                    }
                                }
                                .pickerStyle(MenuPickerStyle())
                                .labelsHidden()
                            }
                            .padding(.horizontal)
                            .padding(.vertical, 12)
                            .background(Color.white)
                            
                            Divider().padding(.leading)
                            
                            // Dynamic Fields based on Type
                            if postType == .need {
                                HStack {
                                    Text("Urgency")
                                        .font(.body)
                                    Spacer()
                                    Picker("Urgency", selection: $urgency) {
                                        ForEach(UrgencyLevel.allCases, id: \.self) { level in
                                            Text(level.rawValue).tag(level)
                                        }
                                    }
                                    .pickerStyle(MenuPickerStyle())
                                    .labelsHidden()
                                }
                                .padding(.horizontal)
                                .padding(.vertical, 12)
                                .background(Color.white)
                            } else {
                                TextField("Condition (e.g. New, Used-Good)", text: $condition)
                                    .padding(.horizontal)
                                    .padding(.vertical, 12)
                                    .background(Color.white)
                            }
                        }
                        .background(Color.white)
                        .cornerRadius(12)
                        
                        // Submit Button
                        Button(action: submitPost) {
                            HStack {
                                if isSubmitting {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                } else {
                                    Text(postType == .need ? "Request Help" : "List Donation")
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.black)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        }
                        .disabled(isSubmitting)
                        .alert(isPresented: $showSuccess) {
                            Alert(title: Text("Success"), message: Text("Your post has been added to the local feed."), dismissButton: .default(Text("OK")))
                        }
                    }
                    .padding(.horizontal)
                    
                    Spacer()
                }
                .padding(.top)
            }
            .navigationTitle(postType == .need ? "Post a Need" : "Donate Items")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showLocationPicker) {
                LocationPickerView(selectedLocation: $customLocation)
            }
        }
    }
    
    func submitPost() {
        if title.isEmpty || description.isEmpty {
            withAnimation {
                showValidationErrors = true
            }
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.error)
            return
        }
        
        isSubmitting = true
        showValidationErrors = false
        
        // Simulate Network Delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            
            var finalLocation = LocationCoordinate(latitude: 28.6139, longitude: 77.2090) // Default Fallback
            
            if useCurrentLocation {
                if let userLoc = LocationManager.shared.userLocation {
                    finalLocation = LocationCoordinate(latitude: userLoc.coordinate.latitude, longitude: userLoc.coordinate.longitude)
                }
            } else if let custom = customLocation {
                finalLocation = custom
            }
            
            let newPost = PostItem(
                type: postType,
                title: title,
                description: description,
                category: selectedCategory,
                urgency: urgency,
                location: finalLocation, // Use selected or current
                distance: 0.0, // Initial distance from creator is 0. Recalculated for others.
                requesterId: dataManager.currentUser?.id ?? UUID(),
                requesterName: dataManager.currentUser?.name ?? "Anonymous",
                status: .open,
                acceptedByUserId: nil,
                acceptedByName: nil,
                timestamp: Date(),
                condition: postType == .donation ? condition : nil,
                imageUrl: nil // Image data handling would go here
            )
            
            dataManager.addPost(newPost)
            isSubmitting = false
            showSuccess = true
            resetForm()
            
            // Haptic Feedback
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
        }
    }
    
    func resetForm() {
        title = ""
        description = ""
        condition = ""
        selectedImageData = nil
        selectedItem = nil
        useCurrentLocation = true
        customLocation = nil
    }
}

// Simple Location Picker Sheet
struct LocationPickerView: View {
    @Binding var selectedLocation: LocationCoordinate?
    @Environment(\.presentationMode) var presentationMode
    
    // Default to Delhi
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 28.6139, longitude: 77.2090),
        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
    )
    
    var body: some View {
        NavigationView {
            ZStack {
                Map(coordinateRegion: $region, interactionModes: .all, showsUserLocation: true)
                
                Image(systemName: "mappin")
                    .font(.largeTitle)
                    .foregroundColor(.red)
                    .offset(y: -15) // Adjust for pin centering
                
                VStack {
                    Spacer()
                    Button(action: {
                        selectedLocation = LocationCoordinate(
                            latitude: region.center.latitude,
                            longitude: region.center.longitude
                        )
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Text("Confirm Location")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.black)
                            .cornerRadius(12)
                            .padding()
                    }
                }
            }
            .navigationTitle("Select Location")
            .navigationBarItems(leading: Button("Cancel") {
                presentationMode.wrappedValue.dismiss()
            })
        }
    }
}

struct PostPageView_Previews: PreviewProvider {
    static var previews: some View {
        PostPageView()
    }
}
