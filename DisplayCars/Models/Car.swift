import Foundation

// MARK: - Model
struct Car: Hashable {
    let id = UUID()
    let make: String
    let model: String
    let year: Int
    let cylinders: Int   // 4, 6, or 8
    let price: Double
}


