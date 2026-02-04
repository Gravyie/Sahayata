import PDFKit
import UIKit

@MainActor
class PDFCreator {
    
    static let shared = PDFCreator()
    
    private init() {}
    
    func createCertificate(data: TaxCertificate) -> Data? {
        // 1. Setup PDF Metadata
        let pdfMetaData = [
            kCGPDFContextCreator: "Sahayata Platform",
            kCGPDFContextAuthor: "Sahayata Trust",
            kCGPDFContextTitle: "Donation Certificate \(data.certificateNumber)"
        ]
        
        // 2. Define Page Format (A4 Standard)
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]
        
        let pageWidth = 595.2 // A4 Width
        let pageHeight = 841.8 // A4 Height
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
        
        // 3. Create Renderer
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
        
        // 4. Draw Content
        let data = renderer.pdfData { (context) in
            context.beginPage()
            
            drawBackground(pageRect)
            drawHeader(pageRect, certificateNumber: data.certificateNumber)
            drawDetailsTable(pageRect, data: data)
            drawFooter(pageRect)
            
            if let image = data.proofImage {
                drawProofImage(pageRect, image: image)
            }
        }
        
        return data
    }
    
    // MARK: - Drawing Methods
    
    private func drawBackground(_ rect: CGRect) {
        // Watermark / Border
        let borderPath = UIBezierPath(rect: rect.insetBy(dx: 20, dy: 20))
        UIColor.black.setStroke()
        borderPath.lineWidth = 2.0
        borderPath.stroke()
        
        // Subtle Watermark
        let watermarkText = "SAHAYATA VERIFIED"
        let attributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 50, weight: .bold),
            .foregroundColor: UIColor.gray.withAlphaComponent(0.05)
        ]
        
        let textSize = watermarkText.size(withAttributes: attributes)
        
        // Save state, rotate, draw, restore
        let context = UIGraphicsGetCurrentContext()
        context?.saveGState()
        context?.translateBy(x: rect.midX, y: rect.midY)
        context?.rotate(by: -CGFloat.pi / 4)
        
        (watermarkText as NSString).draw(at: CGPoint(x: -textSize.width / 2, y: -textSize.height / 2), withAttributes: attributes)
        
        context?.restoreGState()
    }
    
    private func drawHeader(_ rect: CGRect, certificateNumber: String) {
        let title = "CERTIFICATE OF DONATION"
        let subtitle = "Under Section 80G of IT Act, 1961"
        let certNum = "Certificate No: \(certificateNumber)"
        
        let titleAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 24, weight: .heavy),
            .foregroundColor: UIColor.black,
            .paragraphStyle: centeredParagraphStyle()
        ]
        
        let subtitleAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 14, weight: .regular),
            .foregroundColor: UIColor.darkGray,
            .paragraphStyle: centeredParagraphStyle()
        ]
        
        let certNumAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.monospacedSystemFont(ofSize: 12, weight: .semibold),
            .foregroundColor: UIColor.black,
            .paragraphStyle: rightAlignedParagraphStyle()
        ]
        
        (title as NSString).draw(in: CGRect(x: 0, y: 60, width: rect.width, height: 40), withAttributes: titleAttributes)
        (subtitle as NSString).draw(in: CGRect(x: 0, y: 90, width: rect.width, height: 30), withAttributes: subtitleAttributes)
        
        (certNum as NSString).draw(in: CGRect(x: 0, y: 40, width: rect.width - 40, height: 20), withAttributes: certNumAttributes)
        
        // Logo Placeholder (Using system image for now if real logo loading fails)
        if let logo = UIImage(named: "AppLogo") { 
             logo.draw(in: CGRect(x: 40, y: 40, width: 40, height: 40))
        }
    }
    
    private func drawDetailsTable(_ rect: CGRect, data: TaxCertificate) {
        let startY: CGFloat = 160
        let leftMargin: CGFloat = 50
        let contentWidth = rect.width - 100
        
        // Helper to draw row
        func drawRow(label: String, value: String, y: CGFloat, isHeader: Bool = false) {
            let labelFont = isHeader ? UIFont.boldSystemFont(ofSize: 14) : UIFont.systemFont(ofSize: 12)
            let valueFont = isHeader ? UIFont.boldSystemFont(ofSize: 14) : UIFont.systemFont(ofSize: 12)
            
            let labelRect = CGRect(x: leftMargin, y: y, width: 150, height: 20)
            let valueRect = CGRect(x: leftMargin + 160, y: y, width: contentWidth - 160, height: 20)
            
            (label as NSString).draw(in: labelRect, withAttributes: [.font: labelFont])
            (value as NSString).draw(in: valueRect, withAttributes: [.font: valueFont])
        }
        
        // Section 1: Donor Details
        drawRow(label: "DONOR DETAILS", value: "", y: startY, isHeader: true)
        drawRow(label: "Name:", value: data.donorName, y: startY + 25)
        drawRow(label: "PAN Number:", value: data.donorPAN, y: startY + 45)
        drawRow(label: "Address:", value: data.location, y: startY + 65)
        
        // Section 2: Receiver Details
        let section2Y = startY + 110
        drawRow(label: "RECEIVER DETAILS", value: "", y: section2Y, isHeader: true)
        drawRow(label: "NGO Name:", value: data.receiverName, y: section2Y + 25)
        drawRow(label: "80G Reg. No:", value: data.receiver80GNumber, y: section2Y + 45)
        
        // Section 3: Transaction Details
        let section3Y = section2Y + 90
        drawRow(label: "TRANSACTION", value: "", y: section3Y, isHeader: true)
        drawRow(label: "Date:", value: data.formattedDate, y: section3Y + 25)
        drawRow(label: "Type:", value: data.donationType, y: section3Y + 45)
        
        // Highlighted Amount
        let amountY = section3Y + 80
        let amountRect = CGRect(x: leftMargin, y: amountY, width: contentWidth, height: 40)
        let amountStyle = NSMutableParagraphStyle()
        amountStyle.alignment = .center
        
        let boxPath = UIBezierPath(roundedRect: amountRect, cornerRadius: 8)
        UIColor.black.withAlphaComponent(0.05).setFill()
        boxPath.fill()
        
        let amountString = "Confirmed Value: \(data.formattedValue)"
        let amountAttr: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 18, weight: .bold),
            .foregroundColor: UIColor.black,
            .paragraphStyle: amountStyle
        ]
        
        (amountString as NSString).draw(in: CGRect(x: leftMargin, y: amountY + 10, width: contentWidth, height: 40), withAttributes: amountAttr)
        
        // Legal Text
        let legalText = "This donation qualifies for tax deduction under relevant sections of the Income Tax Act. The receiver acknowledges receipt of the donations described above."
        let legalRect = CGRect(x: leftMargin, y: amountY + 60, width: contentWidth, height: 60)
        (legalText as NSString).draw(in: legalRect, withAttributes: [
            .font: UIFont.italicSystemFont(ofSize: 10),
            .foregroundColor: UIColor.darkGray
        ])
    }
    
    private func drawFooter(_ rect: CGRect) {
        let footerY = rect.height - 80
        let timestamp = "Timestamp: \(Date().formatted())"
        let signature = "Digitally Generated by Sahayata Trust Layer"
        
        let style = centeredParagraphStyle()
        
        (signature as NSString).draw(in: CGRect(x: 0, y: footerY, width: rect.width, height: 20), withAttributes: [
            .font: UIFont.systemFont(ofSize: 12, weight: .semibold),
            .paragraphStyle: style
        ])
        
        (timestamp as NSString).draw(in: CGRect(x: 0, y: footerY + 20, width: rect.width, height: 20), withAttributes: [
            .font: UIFont.systemFont(ofSize: 10),
            .foregroundColor: UIColor.lightGray,
            .paragraphStyle: style
        ])
    }
    
    private func drawProofImage(_ rect: CGRect, image: UIImage) {
        let footerY = rect.height - 80
        let imageAreaY = rect.height / 2 + 50
        let imageAreaHeight = footerY - imageAreaY - 20
        
        let caption = "ANNEXURE: PROOF OF DELIVERY"
        let captionRect = CGRect(x: 50, y: imageAreaY, width: rect.width - 100, height: 20)
        (caption as NSString).draw(in: captionRect, withAttributes: [
            .font: UIFont.boldSystemFont(ofSize: 12),
            .foregroundColor: UIColor.darkGray
        ])
        
        let imageRect = CGRect(x: 50, y: imageAreaY + 25, width: rect.width - 100, height: imageAreaHeight)
        image.draw(in: imageRect)
    }
    
    // MARK: - Format Helpers
    private func centeredParagraphStyle() -> NSMutableParagraphStyle {
        let style = NSMutableParagraphStyle()
        style.alignment = .center
        return style
    }
    
    private func rightAlignedParagraphStyle() -> NSMutableParagraphStyle {
        let style = NSMutableParagraphStyle()
        style.alignment = .right
        return style
    }
}
