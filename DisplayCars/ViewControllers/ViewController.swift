import UIKit

class ViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        loadCars()
    }
    
    
    @MainActor
    func loadCars(api: CarAPI = MockCarAPI()) {
        Task {
            do {
                let cars = try await api.fetchCars()
                print("Loaded \(cars.count) cars")
            } catch {
                print("Error: \(error)")
            }
        }
    }



}

