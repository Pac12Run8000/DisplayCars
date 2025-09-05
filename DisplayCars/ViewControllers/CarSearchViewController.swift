import UIKit

// Assumes you already have:
// protocol CarAPI { func fetchCars() async throws -> [Car] }
// struct MockCarAPI: CarAPI { /* returns 25 cars */ }
// struct Car: Hashable { let make: String; let model: String; let year: Int; let cylinders: Int; let price: Double; let id = UUID() }

final class CarSearchViewController: UIViewController, UISearchResultsUpdating {

    // MARK: - DI
    private let api: CarAPI
    init(api: CarAPI = MockCarAPI()) {
        self.api = api
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    // MARK: - UI + DS
    private enum Section { case main }
    private let tableView = UITableView(frame: .zero, style: .plain)
    private var dataSource: UITableViewDiffableDataSource<Section, Car>!
    private let searchController = UISearchController(searchResultsController: nil)
    private let spinner = UIActivityIndicatorView(style: .large)

    // Single source of truth loaded from MockAPI
    private var allCars: [Car] = []
    private var currentQuery: String = ""

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Cars"
        view.backgroundColor = .systemBackground
        setupTableView()
        setupDataSource()
        setupSearch()
        setupSpinner()
        loadCars()
    }

    // MARK: - Setup
    private func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
        tableView.keyboardDismissMode = .onDrag
        tableView.rowHeight = 60
    }

    private func setupDataSource() {
        dataSource = UITableViewDiffableDataSource<Section, Car>(tableView: tableView) { tableView, _, car in
            let cell = tableView.dequeueReusableCell(withIdentifier: "cell") ??
                UITableViewCell(style: .subtitle, reuseIdentifier: "cell")
            var cfg = cell.defaultContentConfiguration()
            cfg.text = "\(car.year) \(car.make) \(car.model)"
            cfg.secondaryText = "\(car.cylinders)-cyl • \(Self.currency(car.price))"
            cfg.secondaryTextProperties.color = .secondaryLabel
            cell.contentConfiguration = cfg
            cell.accessoryType = .disclosureIndicator
            return cell
        }
    }

    private func setupSearch() {
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search make, model, year, cylinders"
        navigationItem.searchController = searchController
        definesPresentationContext = true
    }

    private func setupSpinner() {
        spinner.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(spinner)
        NSLayoutConstraint.activate([
            spinner.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            spinner.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    // MARK: - Data
    private func loadCars() {
        spinner.startAnimating()
        Task {
            do {
                let cars = try await api.fetchCars()
                allCars = cars
                applySnapshot(showing: filtered(allCars, by: currentQuery), animated: false)
            } catch {
                showError("Failed to load cars.")
            }
            spinner.stopAnimating()
        }
    }

    // MARK: - Search
    func updateSearchResults(for searchController: UISearchController) {
        currentQuery = searchController.searchBar.text ?? ""
        Task { applySnapshot(showing: filtered(allCars, by: currentQuery), animated: true) }
    }

    private func filtered(_ cars: [Car], by query: String) -> [Car] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return cars }
        return cars.filter { car in
            "\(car.year) \(car.make) \(car.model) \(car.cylinders)"
                .lowercased()
                .contains(q)
        }
    }

    // MARK: - Snapshot
    @MainActor
    private func applySnapshot(showing cars: [Car], animated: Bool) {
        var snap = NSDiffableDataSourceSnapshot<Section, Car>()
        snap.appendSections([.main])
        snap.appendItems(cars)
        dataSource.apply(snap, animatingDifferences: animated)
        updateBackground(hasResults: !cars.isEmpty)
    }

    // MARK: - Helpers
    @MainActor
    private func updateBackground(hasResults: Bool) {
        if hasResults {
            tableView.backgroundView = nil
        } else {
            let label = UILabel()
            label.text = currentQuery.isEmpty ? "No cars available." : "No results for \"\(currentQuery)\"."
            label.textAlignment = .center
            label.textColor = .secondaryLabel
            tableView.backgroundView = label
        }
    }

    @MainActor
    private func showError(_ message: String) {
        let label = UILabel()
        label.text = message
        label.textAlignment = .center
        label.textColor = .secondaryLabel
        tableView.backgroundView = label
    }

    private static func currency(_ value: Double) -> String {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.maximumFractionDigits = 0
        return f.string(from: NSNumber(value: value)) ?? "$\(value)"
    }
}
