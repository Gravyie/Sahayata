import SwiftUI
import PDFKit

struct TaxVaultView: View {
    @State private var certificates: [TaxCertificate] = []
    @State private var selectedCertificate: TaxCertificate? = nil
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.edgesIgnoringSafeArea(.all) // Dark Theme Background
                
                VStack(alignment: .leading, spacing: 0) {
                    // Custom Navigation Header
                    HStack {
                        Button(action: { presentationMode.wrappedValue.dismiss() }) {
                            Image(systemName: "arrow.left.circle.fill")
                                .font(.system(size: 32))
                                .foregroundColor(.white.opacity(0.8))
                        }
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Tax Certificates")
                                .font(.title2.bold())
                                .foregroundColor(.white)
                            Text("Section 80G Exemptions")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        .padding(.leading, 12)
                        
                        Spacer()
                        
                        // Optional Info Button
                        Button(action: {}) {
                            Image(systemName: "info.circle")
                                .font(.title3)
                                .foregroundColor(.gray)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 20)
                    .padding(.bottom, 20)
                    
                    if certificates.isEmpty {
                        VStack(spacing: 20) {
                            Spacer()
                            Image(systemName: "lock.doc.fill")
                                .font(.system(size: 60))
                                .foregroundColor(.gray.opacity(0.3))
                            
                            Text("No Certificates Yet")
                                .font(.title3.bold())
                                .foregroundColor(.white)
                            
                            Text("Your Section 80G tax exemption certificates will appear here after your first verified donation.")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 40)
                            
                            Spacer()
                        }
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 16) {
                                ForEach(certificates) { cert in
                                    CertificateRow(certificate: cert)
                                        .onTapGesture {
                                            selectedCertificate = cert
                                        }
                                }
                            }
                            .padding()
                        }
                    }
                }
            }
            .navigationBarHidden(true)
            .onAppear(perform: loadMockData)
            .sheet(item: $selectedCertificate) { cert in
                PDFPreviewSheet(certificate: cert)
            }
        }
    }
    
    func loadMockData() {
        // Mock Data Generator
        let cert1 = TaxCertificate(
            certificateNumber: "CSR-2025-DEL-0042",
            donorName: "Garv Shah",
            donorPAN: "ABCDE1234F",
            receiverName: "Sahayata Foundation",
            receiver80GNumber: "AAAA1234B",
            date: Date(),
            donationType: "In-Kind Food",
            estimatedValue: 15000.0,
            location: "New Delhi, India",
            proofImageData: UIImage(named: "photo1")?.pngData()
        )
        
        let cert2 = TaxCertificate(
            certificateNumber: "CSR-2024-MUM-8821",
            donorName: "Garv Shah",
            donorPAN: "ABCDE1234F",
            receiverName: "Care India Trust",
            receiver80GNumber: "BBBB8888C",
            date: Date().addingTimeInterval(-86400 * 30),
            donationType: "Edu Material",
            estimatedValue: 5000.0,
            location: "Mumbai, India",
            proofImageData: UIImage(named: "photo2")?.pngData()
        )
        
        let cert3 = TaxCertificate(
            certificateNumber: "CSR-2024-BLR-1011",
            donorName: "Garv Shah",
            donorPAN: "ABCDE1234F",
            receiverName: "Green Earth NGO",
            receiver80GNumber: "CCCC9999D",
            date: Date().addingTimeInterval(-86400 * 120),
            donationType: "Tree Plantation",
            estimatedValue: 2500.0,
            location: "Bangalore, India",
            proofImageData: nil // No image case
        )
        
        certificates = [cert1, cert2, cert3]
    }
}

// MARK: - Subviews

struct CertificateRow: View {
    let certificate: TaxCertificate
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text(certificate.receiverName)
                    .font(.headline)
                    .foregroundColor(.white)
                Text(certificate.certificateNumber)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 6) {
                Text(certificate.formattedValue)
                    .font(.system(.title3, design: .rounded).bold())
                    .foregroundColor(.green)
                Text(certificate.formattedDate)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(Color(UIColor.secondarySystemBackground).opacity(0.15))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
    }
}

struct PDFPreviewSheet: View {
    let certificate: TaxCertificate
    @State private var pdfData: Data? = nil
    @State private var pdfURL: URL? = nil
    @State private var showShareSheet = false
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            Group {
                if let data = pdfData {
                    PDFKitRepresentedView(data: data)
                } else {
                    ProgressView("Generating Certificate...")
                }
            }
            .navigationBarTitle("Certificate", displayMode: .inline)
            .navigationBarItems(
                leading: Button("Close") {
                    presentationMode.wrappedValue.dismiss()
                },
                trailing: Button(action: {
                    showShareSheet = true
                }) {
                    Image(systemName: "square.and.arrow.up")
                }
            )
            .onAppear {
                generatePDF()
            }
            .sheet(isPresented: $showShareSheet) {
                if let url = pdfURL {
                    ShareSheet(items: [url])
                }
            }
        }
    }
    
    func generatePDF() {
        // Off-main thread generation
        DispatchQueue.global(qos: .userInitiated).async {
            if let data = PDFCreator.shared.createCertificate(data: certificate) {
                // Save to temporary file for safer sharing
                let fileName = "Certificate_\(certificate.certificateNumber).pdf"
                let tempDir = FileManager.default.temporaryDirectory
                let fileURL = tempDir.appendingPathComponent(fileName)
                
                do {
                    try data.write(to: fileURL)
                    DispatchQueue.main.async {
                        self.pdfData = data
                        self.pdfURL = fileURL
                    }
                } catch {
                    print("Failed to save PDF: \(error)")
                }
            }
        }
    }
}

// MARK: - UIKit Wrappers

struct PDFKitRepresentedView: UIViewRepresentable {
    let data: Data
    
    func makeUIView(context: Context) -> PDFView {
        let pdfView = PDFView()
        pdfView.autoScales = true
        return pdfView
    }
    
    func updateUIView(_ uiView: PDFView, context: Context) {
        uiView.document = PDFDocument(data: data)
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    var items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct TaxVaultView_Previews: PreviewProvider {
    static var previews: some View {
        TaxVaultView()
    }
}
