import Foundation
import Observation
import SwiftUI

enum MainTab: String, CaseIterable, Identifiable {
    case home, compare, brands, garage, search

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: return "Home"
        case .compare: return "Compare"
        case .brands: return "Brands"
        case .garage: return "Garage"
        case .search: return "Search"
        }
    }

    var symbol: String {
        switch self {
        case .home: return "house.fill"
        case .compare: return "square.grid.2x2.fill"
        case .brands: return "dot.radiowaves.left.and.right"
        case .garage: return "bookmark.fill"
        case .search: return "magnifyingglass"
        }
    }
}

@MainActor
@Observable
final class AppStore {
    var activeTab: MainTab = .home
    var units: UnitSystem = .metric

    var cars: [CarModel] = []
    var recentIds: [String] = []
    var loadingCars: Bool = true

    var searchQuery: String = ""
    var activeCategory: VehicleCategory?
    var brandMatches: [DirectoryBrand] = []
    var activeBrand: DirectoryBrand?
    var brandModels: [DirectoryModel] = []
    var loadingDirectory: Bool = false

    var genPicker: GenerationPickerContext?
    var discoveringLabel: String?
    var discoverError: String?

    var selectedCar: CarModel?
    var vinModalOpen: Bool = false

    var compareEntries: [CompareEntry] = []
    var garageItems: [GarageItem] = []
    var savedComparisons: [SavedComparison] = []

    var toastMessage: String?

    private var searchTask: Task<Void, Never>?
    private var toastTask: Task<Void, Never>?

    private let garageFileURL: URL
    private let comparisonsFileURL: URL
    private let catalogCacheURL: URL

    init() {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        garageFileURL = dir.appendingPathComponent("trimscout_garage.json")
        comparisonsFileURL = dir.appendingPathComponent("trimscout_comparisons.json")
        catalogCacheURL = dir.appendingPathComponent("trimscout_catalog_cache.json")

        loadLocalPersistence()
    }

    // MARK: - Computed Shelves
    var topPicks: [CarModel] {
        let ids = ["2026-porsche-911", "2026-bmw-3-series", "2026-toyota-rav4", "2026-ford-mustang", "2026-hyundai-ioniq-5"]
        let picked = ids.compactMap { id in cars.first(where: { $0.id == id }) }
        return picked.isEmpty ? Array(cars.prefix(5)) : picked
    }

    var recentCars: [CarModel] {
        if !recentIds.isEmpty {
            return recentIds.compactMap { id in cars.first(where: { $0.id == id }) }
        }
        return Array(cars.prefix(8))
    }

    var suvAndTrucks: [CarModel] {
        cars.filter { ["suv", "truck", "offroad"].contains($0.bodyStyle) }
    }

    var performanceCars: [CarModel] {
        cars.filter { $0.bodyStyle == "coupe" || $0.bodyStyle == "hatchback" || $0.maxHorsepower >= 310 }
    }

    var hybridAndEvCars: [CarModel] {
        cars.filter { car in
            car.trims.contains { t in
                let p = t.powertrain.lowercased()
                return p.contains("hybrid") || p.contains("ev") || p.contains("phev")
            }
        }
    }

    var searchLoadedMatches: [CarModel] {
        let trimmed = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }
        let tokens = trimmed.lowercased().split(separator: " ").map(String.init)
        return cars.filter { car in
            let hay = [
                String(car.year),
                car.make,
                car.model,
                car.bodyStyle,
                car.chassisCode ?? "",
            ].joined(separator: " ").lowercased()
            return tokens.allSatisfy { hay.contains($0) }
        }
    }

    // MARK: - Actions
    func loadInitialCatalog() async {
        if cars.isEmpty { loadingCars = true }
        do {
            let fetched = try await TrimScoutAPI.fetchCatalog()
            self.cars = fetched
            saveCatalogCache(fetched)
        } catch {
            if cars.isEmpty {
                showToast("Offline — showing cached vehicles")
            }
        }
        loadingCars = false
    }

    func switchTab(_ tab: MainTab) {
        guard activeTab != tab else { return }
        Haptics.shared.tabSwitch()
        withAnimation(.spring(response: 0.32, dampingFraction: 0.84)) {
            activeTab = tab
        }
    }

    func toggleUnits() {
        Haptics.shared.selection()
        units = (units == .metric) ? .imperial : .metric
    }

    func showToast(_ message: String) {
        toastTask?.cancel()
        withAnimation(.spring(response: 0.3, dampingFraction: 0.82)) {
            toastMessage = message
        }
        toastTask = Task {
            try? await Task.sleep(for: .seconds(2.3))
            if !Task.isCancelled {
                withAnimation(.easeOut(duration: 0.22)) {
                    toastMessage = nil
                }
            }
        }
    }

    func openCarDetail(_ car: CarModel) {
        Haptics.shared.tap()
        selectedCar = car
        recentIds = [car.id] + recentIds.filter { $0 != car.id }
        if recentIds.count > 12 { recentIds = Array(recentIds.prefix(12)) }
    }

    func jumpToBrandSearch(_ brandName: String) {
        Haptics.shared.tap()
        activeCategory = nil
        searchQuery = brandName
        activeTab = .search
        onSearchQueryChanged(brandName)
    }

    func onSearchQueryChanged(_ text: String) {
        discoverError = nil
        if !text.trimmingCharacters(in: .whitespaces).isEmpty {
            activeCategory = nil
        }
        searchTask?.cancel()
        let q = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard q.count >= 2 else {
            brandMatches = []
            activeBrand = nil
            brandModels = []
            loadingDirectory = false
            return
        }
        loadingDirectory = true
        searchTask = Task {
            try? await Task.sleep(for: .milliseconds(210))
            guard !Task.isCancelled else { return }
            do {
                let res = try await TrimScoutAPI.searchBrands(query: q)
                guard !Task.isCancelled else { return }
                self.brandMatches = res.brands
                self.activeBrand = res.activeBrand
                self.brandModels = res.models
            } catch {
                // Keep UI calm while typing
            }
            if !Task.isCancelled {
                self.loadingDirectory = false
            }
        }
    }

    func selectBrandChip(_ brand: DirectoryBrand) async {
        Haptics.shared.selection()
        activeBrand = brand
        discoverError = nil
        loadingDirectory = true
        do {
            brandModels = try await TrimScoutAPI.fetchBrandModels(href: brand.href, brand: brand.name)
        } catch {
            discoverError = "Could not load models for \(brand.name)."
        }
        loadingDirectory = false
    }

    func discoverQuery(_ rawQuery: String) async {
        let q = rawQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return }
        Haptics.shared.tap()
        discoveringLabel = q
        discoverError = nil
        do {
            let res = try await TrimScoutAPI.discover(payload: ["query": q])
            handleDiscoverResponse(res, fallbackQuery: q)
        } catch {
            Haptics.shared.error()
            discoverError = error.localizedDescription
        }
        discoveringLabel = nil
    }

    func discoverDirectoryModel(brand: DirectoryBrand, model: DirectoryModel) async {
        Haptics.shared.tap()
        let explicitYear = extractYear(from: searchQuery)
        discoveringLabel = explicitYear != nil
            ? "\(explicitYear!) \(brand.name) \(model.name)"
            : "\(brand.name) \(model.name) model years"
        discoverError = nil
        var payload: [String: Any] = [
            "brandName": brand.name,
            "modelName": model.name,
            "modelHref": model.href,
        ]
        if let yr = explicitYear { payload["year"] = yr }
        do {
            let res = try await TrimScoutAPI.discover(payload: payload)
            handleDiscoverResponse(res, fallbackQuery: "\(brand.name) \(model.name)")
        } catch {
            Haptics.shared.error()
            discoverError = error.localizedDescription
        }
        discoveringLabel = nil
    }

    func discoverGeneration(brandName: String, modelName: String, gen: DirectoryGeneration, yearFilter: String) async {
        Haptics.shared.impactMedium()
        genPicker = nil
        discoveringLabel = "\(brandName) \(gen.label) (\(gen.yearRange))"
        discoverError = nil
        let yr = extractYear(from: yearFilter) ?? gen.startYear
        var payload: [String: Any] = [
            "brandName": brandName,
            "modelName": modelName,
            "generationHref": gen.href,
            "generationLabel": gen.label,
            "generationYearRange": gen.yearRange,
            "generationImageUrl": gen.imageUrl,
            "generationBodyType": gen.bodyType,
        ]
        if let s = gen.startYear { payload["generationStartYear"] = s }
        if let y = yr { payload["year"] = y }

        do {
            let res = try await TrimScoutAPI.discover(payload: payload)
            handleDiscoverResponse(res, fallbackQuery: "\(brandName) \(gen.label)")
        } catch {
            Haptics.shared.error()
            discoverError = error.localizedDescription
        }
        discoveringLabel = nil
    }

    private func handleDiscoverResponse(_ res: DiscoverResponse, fallbackQuery: String) {
        if res.brandOnly == true, let brand = res.brand {
            activeCategory = nil
            searchQuery = fallbackQuery
            activeBrand = brand
            brandModels = res.models ?? []
            return
        }
        if res.chooseGeneration == true, let gens = res.generations, !gens.isEmpty {
            Haptics.shared.selection()
            genPicker = GenerationPickerContext(
                brandName: res.brandName ?? "",
                modelName: res.modelName ?? fallbackQuery,
                generations: gens
            )
            return
        }
        if let found = res.car {
            Haptics.shared.success()
            cars = [found] + cars.filter { $0.id != found.id }
            openCarDetail(found)
            showToast("Loaded \(found.year) \(found.make) \(found.model)")
        }
    }

    // MARK: - Compare
    func isCompared(carId: String, trimId: String) -> Bool {
        compareEntries.contains { $0.key == "\(carId)::\(trimId)" }
    }

    func toggleCompare(car: CarModel, trim: CarTrim, photoUrl: String? = nil) {
        let key = "\(car.id)::\(trim.id)"
        if let idx = compareEntries.firstIndex(where: { $0.key == key }) {
            Haptics.shared.rigid()
            compareEntries.remove(at: idx)
            return
        }
        if compareEntries.count >= 4 {
            Haptics.shared.warning()
            showToast("Compare holds up to 4 vehicles")
            return
        }
        Haptics.shared.success()
        compareEntries.append(
            CompareEntry(key: key, car: car, trim: trim, photoUrl: photoUrl ?? trim.imageUrl ?? car.imageUrl)
        )
        showToast("Added \(car.model) \(trim.name)")
    }

    func compareAllTrims(of car: CarModel) {
        Haptics.shared.impactMedium()
        compareEntries = car.trims.prefix(4).map { trim in
            CompareEntry(
                key: "\(car.id)::\(trim.id)",
                car: car,
                trim: trim,
                photoUrl: trim.imageUrl ?? car.imageUrl
            )
        }
        selectedCar = nil
        activeTab = .compare
    }

    func compareWithRival(car: CarModel, trim: CarTrim, rival: CarModel) {
        guard let rivalTrim = rival.sweetSpotTrim else { return }
        Haptics.shared.impactMedium()
        compareEntries = [
            CompareEntry(key: "\(car.id)::\(trim.id)", car: car, trim: trim, photoUrl: trim.imageUrl ?? car.imageUrl),
            CompareEntry(key: "\(rival.id)::\(rivalTrim.id)", car: rival, trim: rivalTrim, photoUrl: rivalTrim.imageUrl ?? rival.imageUrl),
        ]
        selectedCar = nil
        activeTab = .compare
    }

    func removeCompareEntry(_ key: String) {
        Haptics.shared.rigid()
        compareEntries.removeAll { $0.key == key }
    }

    func clearCompare() {
        Haptics.shared.rigid()
        compareEntries.removeAll()
    }

    // MARK: - Garage (Local-First Instant Persistence)
    func isSavedInGarage(carId: String, trimId: String) -> Bool {
        garageItems.contains { $0.carId == carId && $0.trimId == trimId }
    }

    func saveToGarage(car: CarModel, trim: CarTrim, photoUrl: String? = nil) {
        if isSavedInGarage(carId: car.id, trimId: trim.id) {
            Haptics.shared.selection()
            showToast("Already in Garage")
            return
        }
        Haptics.shared.success()
        let item = GarageItem(
            id: UUID().uuidString,
            carId: car.id,
            trimId: trim.id,
            carTitle: "\(car.year) \(car.make) \(car.model)",
            trimName: trim.name,
            imageUrl: photoUrl ?? trim.imageUrl ?? car.imageUrl,
            notes: "",
            createdAt: Date(),
            cachedCar: car
        )
        garageItems.insert(item, at: 0)
        persistGarage()
        showToast("Saved \(car.model) \(trim.name)")
    }

    func deleteGarageItem(_ id: String) {
        Haptics.shared.rigid()
        garageItems.removeAll { $0.id == id }
        persistGarage()
        showToast("Removed from Garage")
    }

    func updateGarageNotes(id: String, notes: String) {
        guard let idx = garageItems.firstIndex(where: { $0.id == id }) else { return }
        garageItems[idx].notes = notes
        persistGarage()
        showToast("Note saved")
    }

    func saveCurrentComparison() {
        guard compareEntries.count >= 2 else { return }
        Haptics.shared.success()
        let title = compareEntries.map { "\($0.car.model) \($0.trim.name)" }.prefix(2).joined(separator: " vs ")
        let item = SavedComparison(
            id: UUID().uuidString,
            title: compareEntries.count > 2 ? "\(title) +\(compareEntries.count - 2)" : title,
            entryKeys: compareEntries.map(\.key),
            createdAt: Date()
        )
        savedComparisons.insert(item, at: 0)
        persistComparisons()
        showToast("Comparison saved to Garage")
    }

    func deleteSavedComparison(_ id: String) {
        Haptics.shared.rigid()
        savedComparisons.removeAll { $0.id == id }
        persistComparisons()
    }

    func loadSavedComparison(_ comp: SavedComparison) {
        var loaded: [CompareEntry] = []
        for key in comp.entryKeys {
            let parts = key.components(separatedBy: "::")
            guard parts.count == 2 else { continue }
            if let car = cars.first(where: { $0.id == parts[0] })
                ?? garageItems.compactMap(\.cachedCar).first(where: { $0.id == parts[0] }),
               let trim = car.trims.first(where: { $0.id == parts[1] }) {
                loaded.append(
                    CompareEntry(key: key, car: car, trim: trim, photoUrl: trim.imageUrl ?? car.imageUrl)
                )
            }
        }
        if !loaded.isEmpty {
            Haptics.shared.impactMedium()
            compareEntries = loaded
            activeTab = .compare
        }
    }

    // MARK: - Helpers
    private func extractYear(from text: String) -> Int? {
        guard let regex = try? NSRegularExpression(pattern: "\\b(19[5-9]\\d|20[0-2]\\d)\\b") else { return nil }
        let ns = text as NSString
        guard let match = regex.firstMatch(in: text, range: NSRange(location: 0, length: ns.length)) else { return nil }
        return Int(ns.substring(with: match.range))
    }

    private func loadLocalPersistence() {
        if let data = try? Data(contentsOf: catalogCacheURL),
           let cached = try? JSONDecoder().decode([CarModel].self, from: data) {
            self.cars = cached
            self.loadingCars = false
        }
        if let data = try? Data(contentsOf: garageFileURL),
           let saved = try? JSONDecoder().decode([GarageItem].self, from: data) {
            self.garageItems = saved
        }
        if let data = try? Data(contentsOf: comparisonsFileURL),
           let saved = try? JSONDecoder().decode([SavedComparison].self, from: data) {
            self.savedComparisons = saved
        }
    }

    private func saveCatalogCache(_ list: [CarModel]) {
        if let data = try? JSONEncoder().encode(list) {
            try? data.write(to: catalogCacheURL, options: .atomic)
        }
    }

    private func persistGarage() {
        if let data = try? JSONEncoder().encode(garageItems) {
            try? data.write(to: garageFileURL, options: .atomic)
        }
    }

    private func persistComparisons() {
        if let data = try? JSONEncoder().encode(savedComparisons) {
            try? data.write(to: comparisonsFileURL, options: .atomic)
        }
    }
}
