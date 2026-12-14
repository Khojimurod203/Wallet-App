import UIKit
import Observation

@Observable
final class ReceiptScannerViewModel {
    enum Phase: Equatable {
        case idle
        case processing
        case failed(String)
    }

    private(set) var phase = Phase.idle

    @ObservationIgnored private let recognizer: any ReceiptTextRecognizing
    @ObservationIgnored private let parser: ReceiptParser

    init(recognizer: any ReceiptTextRecognizing = ReceiptTextRecognizer(), parser: ReceiptParser = ReceiptParser()) {
        self.recognizer = recognizer
        self.parser = parser
    }

    /// Reads the receipt in `image`. Returns `nil` and sets `.failed` when it can't.
    func process(_ image: UIImage) async -> Receipt? {
        phase = .processing
        do {
            let lines = try await recognizer.recognizeText(in: image)
            guard !lines.isEmpty else { throw ReceiptScanError.noTextFound }
            guard let receipt = parser.parse(lines: lines) else { throw ReceiptScanError.notAReceipt }
            phase = .idle
            return receipt
        } catch {
            phase = .failed(error.localizedDescription)
            return nil
        }
    }

    func reportFailure(_ message: String) {
        phase = .failed(message)
    }
}
