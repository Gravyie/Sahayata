import SwiftUI

struct SignupView: View {
    @Environment(\.presentationMode) var presentationMode
    @ObservedObject var dataManager = DataManager.shared
    
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var role: String = "Donor"
    
    // NGO Verification Fields
    @State private var darpanId = ""
    @State private var isDocumentUploaded = false
    
    let roles = ["Donor", "Volunteer", "NGO"]
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Account Details")) {
                    TextField("Full Name", text: $name)
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                    SecureField("Password", text: $password)
                }
                
                Section(header: Text("Role Selection")) {
                    Picker("I am a", selection: $role) {
                        ForEach(roles, id: \.self) { role in
                            Text(role).tag(role)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }
                
                if role == "NGO" {
                    Section(header: Text("NGO Verification (Mandatory)")) {
                        TextField("NITI Aayog Darpan ID", text: $darpanId)
                        
                        Button(action: {
                            // Simulate Document Upload
                            withAnimation {
                                isDocumentUploaded = true
                            }
                        }) {
                            HStack {
                                Image(systemName: isDocumentUploaded ? "checkmark.circle.fill" : "arrow.up.doc.fill")
                                    .foregroundColor(isDocumentUploaded ? .green : .blue)
                                Text(isDocumentUploaded ? "Registration Document Uploaded" : "Upload Registration Certificate")
                                    .foregroundColor(isDocumentUploaded ? .green : .blue)
                            }
                        }
                        
                        if !isDocumentUploaded {
                            Text("Please upload your Section 80G or Registration Certificate for verification.")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                }
                
                Section {
                    Button(action: createAccount) {
                        Text("Create Account")
                            .frame(maxWidth: .infinity)
                            .foregroundColor(.blue)
                    }
                    .disabled(name.isEmpty || email.isEmpty || password.isEmpty || (role == "NGO" && (darpanId.isEmpty || !isDocumentUploaded)))
                }
            }
            .navigationBarTitle("Join Sahayata", displayMode: .inline)
            .navigationBarItems(leading: Button("Cancel") {
                presentationMode.wrappedValue.dismiss()
            })
        }
    }
    
    func createAccount() {
        // In a real app, this would hit the backend
        // For now, we simulate a successful "Pending" signup for NGOs
        presentationMode.wrappedValue.dismiss()
    }
}
