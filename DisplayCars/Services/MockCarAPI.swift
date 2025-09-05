import Foundation

struct MockCarAPI: CarAPI {
    /// Simulated network latency in nanoseconds (default 0.5s).
    var delay: UInt64 = 500_000_000
    /// The payload returned by the mock (defaults to 25 cars).
    var payload: [Car] = Self.defaultPayload

    func fetchCars() async throws -> [Car] {
        try await Task.sleep(nanoseconds: delay)
        return payload
    }

    // Default 25-car dataset
    private static let defaultPayload: [Car] = [
        .init(make: "Toyota",      model: "Camry",           year: 2022, cylinders: 4, price: 27950),
        .init(make: "Honda",       model: "Accord",          year: 2021, cylinders: 4, price: 28500),
        .init(make: "Ford",        model: "F-150",           year: 2024, cylinders: 6, price: 45200),
        .init(make: "Chevrolet",   model: "Silverado 1500",  year: 2023, cylinders: 8, price: 48900),
        .init(make: "BMW",         model: "330i",            year: 2020, cylinders: 4, price: 41500),
        .init(make: "Audi",        model: "A4",              year: 2021, cylinders: 4, price: 39950),
        .init(make: "Mercedes-Benz", model: "C300",          year: 2022, cylinders: 4, price: 43500),
        .init(make: "Lexus",       model: "RX 350",          year: 2023, cylinders: 6, price: 51750),
        .init(make: "Subaru",      model: "Outback",         year: 2022, cylinders: 4, price: 31400),
        .init(make: "Mazda",       model: "CX-5",            year: 2023, cylinders: 4, price: 29900),
        .init(make: "Nissan",      model: "Altima",          year: 2021, cylinders: 4, price: 25900),
        .init(make: "Hyundai",     model: "Sonata",          year: 2022, cylinders: 4, price: 26100),
        .init(make: "Kia",         model: "Sorento",         year: 2023, cylinders: 4, price: 32350),
        .init(make: "Jeep",        model: "Wrangler",        year: 2021, cylinders: 6, price: 37950),
        .init(make: "Dodge",       model: "Charger R/T",     year: 2020, cylinders: 8, price: 38900),
        .init(make: "Chevrolet",   model: "Camaro SS",       year: 2019, cylinders: 8, price: 41900),
        .init(make: "Volkswagen",  model: "Golf GTI",        year: 2021, cylinders: 4, price: 31250),
        .init(make: "Acura",       model: "RDX",             year: 2022, cylinders: 4, price: 41100),
        .init(make: "Infiniti",    model: "Q50",             year: 2020, cylinders: 6, price: 39400),
        .init(make: "GMC",         model: "Sierra 1500",     year: 2024, cylinders: 8, price: 51200),
        .init(make: "Toyota",      model: "4Runner",         year: 2021, cylinders: 6, price: 38950),
        .init(make: "Subaru",      model: "WRX",             year: 2023, cylinders: 4, price: 30995),
        .init(make: "BMW",         model: "X5 xDrive40i",    year: 2024, cylinders: 6, price: 65900),
        .init(make: "Ford",        model: "Mustang GT",      year: 2022, cylinders: 8, price: 41995),
        .init(make: "Honda",       model: "Civic",           year: 2024, cylinders: 4, price: 24500)
    ]
}
