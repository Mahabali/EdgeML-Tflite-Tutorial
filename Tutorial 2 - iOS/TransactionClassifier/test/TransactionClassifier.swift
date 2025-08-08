import TensorFlowLite
import Foundation

class TextClassifier {
    private var interpreter: Interpreter?
    private let inputTensorIndex = 0
    private let outputTensorIndex = 0
    private let labels = ["normal", "avoidable", "regrettable"]
    private var vocabulary: [String: Int] = [:]

    init(modelPath: String) throws {
        do {
            guard let modelURL = Bundle.main.url(forResource: modelPath, withExtension: "tflite") else {
                fatalError("Model file not found.")
            }
            vocabulary = loadVocabulary()

            let modelPath = modelURL.path
            interpreter = try Interpreter(modelPath: modelPath)
            try interpreter?.allocateTensors()
        } catch {
            print("Error loading TFLite model: \(error)")
        }
    }

    func classify(text: String) throws -> String {
        guard let interpreter = interpreter else {
            throw NSError(domain: "InterpreterError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Interpreter not initialized"])
        }
        
        let tokenIds = preprocessText(text)
        
        let inputData = Data(bytes: tokenIds, count: tokenIds.count * MemoryLayout<Float32>.size)
        
        do {
            try interpreter.allocateTensors()
            
            try interpreter.copy(inputData, toInputAt: inputTensorIndex)
            try interpreter.invoke()
            
            let outputTensor = try interpreter.output(at: outputTensorIndex)
            let outputData = [Float32](unsafeData: outputTensor.data)
            
            print("Probabilities - Normal: \(outputData[0]), Avoidable: \(outputData[1]), Regrettable: \(outputData[2])")
            
            guard let maxIndex = outputData.indices.max(by: { outputData[$0] < outputData[$1] }) else {
                return "Unknown"
            }
            
            return labels[maxIndex]
        } catch {
            print("Error details: \(error)")
            throw error
        }
    }
    
    private func loadVocabulary() -> [String: Int] {
        guard let path = Bundle.main.path(forResource: "vocabulary", ofType: "json"),
              let data = NSData(contentsOfFile: path) else {
            print("Failed to load vocabulary.json")
            return [:]
        }
        
        do {
            let json = try JSONSerialization.jsonObject(with: data as Data, options: [])
            return json as? [String: Int] ?? [:]
        } catch {
            print("Error parsing vocabulary: \(error)")
            return [:]
        }
    }

    private func preprocessText(_ text: String) -> [Float32] {
        let maxSequenceLength = 20
        let lowercaseText = text.lowercased()
        let cleanedText = lowercaseText.replacingOccurrences(of: "[^a-z0-9\\s]", with: " ", options: .regularExpression)
        let tokens = cleanedText.components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty }
        
        var tokenIds: [Float32] = []
        
        for token in tokens {
            if let tokenId = vocabulary[token] {
                tokenIds.append(Float32(tokenId))
            } else {
                tokenIds.append(1.0)
            }
        }
        
        // Pad or truncate to exact sequence length
        if tokenIds.count < maxSequenceLength {
            tokenIds.append(contentsOf: Array(repeating: 0.0, count: maxSequenceLength - tokenIds.count))
        } else if tokenIds.count > maxSequenceLength {
            tokenIds = Array(tokenIds.prefix(maxSequenceLength))
        }
        
        print("Token IDs (Float32): \(tokenIds)")
        return tokenIds
    }

    private func normalizeTransactionText(_ text: String) -> String {
        // Remove common transaction formatting
        var normalized = text.lowercased()
        normalized = normalized.replacingOccurrences(of: " - chf ", with: " chf ")
        normalized = normalized.replacingOccurrences(of: "-", with: " ")
        normalized = normalized.replacingOccurrences(of: ".", with: "")
        return normalized
    }
}
extension Array where Element == Float32 {
    init(unsafeData: Data) {
        let count = unsafeData.count / MemoryLayout<Float32>.stride
        self = unsafeData.withUnsafeBytes {
            Array(UnsafeBufferPointer<Float32>(start: $0.baseAddress!.assumingMemoryBound(to: Float32.self), count: count))
        }
    }
}
