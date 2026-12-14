import UIKit
import Vision

protocol ReceiptTextRecognizing {
    /// Returns the receipt's text, one string per printed line, top to bottom.
    func recognizeText(in image: UIImage) async throws -> [String]
}

enum ReceiptScanError: LocalizedError {
    case unreadableImage
    case noTextFound
    case notAReceipt

    var errorDescription: String? {
        switch self {
        case .unreadableImage: String(localized: "This image couldn't be opened.")
        case .noTextFound: String(localized: "No text was found. Try again with better light and the whole receipt in view.")
        case .notAReceipt: String(localized: "We couldn't find a total on this receipt. Try again or add the expense manually.")
        }
    }
}

struct ReceiptTextRecognizer: ReceiptTextRecognizing {
    func recognizeText(in image: UIImage) async throws -> [String] {
        guard let cgImage = image.cgImage else { throw ReceiptScanError.unreadableImage }
        var request = RecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.automaticallyDetectsLanguage = true
        let observations = try await request.perform(on: cgImage, orientation: CGImagePropertyOrientation(image.imageOrientation))
        let fragments = observations.map {
            ReceiptLineAssembler.Fragment(text: $0.transcript, box: $0.boundingBox.cgRect)
        }
        return ReceiptLineAssembler.lines(from: fragments)
    }
}

/// Vision often returns a receipt's item name and price as separate pieces of text.
/// This joins pieces that sit on the same printed line, left to right.
nonisolated enum ReceiptLineAssembler {
    struct Fragment {
        let text: String
        /// Normalized rectangle with the origin at the bottom-left, as Vision reports it.
        let box: CGRect
    }

    static func lines(from fragments: [Fragment]) -> [String] {
        var rows: [[Fragment]] = []
        for fragment in fragments.sorted(by: { $0.box.midY > $1.box.midY }) {
            if let reference = rows.last?.first,
               abs(reference.box.midY - fragment.box.midY) < max(reference.box.height, fragment.box.height) * 0.5 {
                rows[rows.count - 1].append(fragment)
            } else {
                rows.append([fragment])
            }
        }
        return rows.map { row in
            row.sorted { $0.box.minX < $1.box.minX }.map(\.text).joined(separator: "  ")
        }
    }
}

private extension CGImagePropertyOrientation {
    init(_ orientation: UIImage.Orientation) {
        switch orientation {
        case .up: self = .up
        case .upMirrored: self = .upMirrored
        case .down: self = .down
        case .downMirrored: self = .downMirrored
        case .left: self = .left
        case .leftMirrored: self = .leftMirrored
        case .right: self = .right
        case .rightMirrored: self = .rightMirrored
        @unknown default: self = .up
        }
    }
}
