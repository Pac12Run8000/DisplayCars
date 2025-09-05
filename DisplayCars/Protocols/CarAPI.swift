import Foundation

protocol CarAPI {
    func fetchCars() async throws -> [Car]
}
