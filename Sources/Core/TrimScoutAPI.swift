import Foundation

enum TrimScoutAPIError: LocalizedError {
    case badResponse(String)
    case network(Error)

    var errorDescription: String? {
        switch self {
        case .badResponse(let msg): return msg
        case .network(let err): return err.localizedDescription
        }
    }
}

struct CarsResponse: Codable {
    let cars: [CarModel]
}

struct BrandSearchResponse: Codable {
    let brands: [DirectoryBrand]
    let activeBrand: DirectoryBrand?
    let models: [DirectoryModel]
    let year: Int?

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        brands = (try? c.decode([DirectoryBrand].self, forKey: .brands)) ?? []
        activeBrand = try? c.decode(DirectoryBrand.self, forKey: .activeBrand)
        models = (try? c.decode([DirectoryModel].self, forKey: .models)) ?? []
        year = try? c.decode(Int.self, forKey: .year)
    }
}

struct BrandModelsResponse: Codable {
    let models: [DirectoryModel]
}

struct DiscoverResponse: Codable {
    let car: CarModel?
    let brandOnly: Bool?
    let brand: DirectoryBrand?
    let models: [DirectoryModel]?
    let chooseGeneration: Bool?
    let brandName: String?
    let modelName: String?
    let generations: [DirectoryGeneration]?
    let error: String?
}

struct VinResponse: Codable {
    let car: CarModel?
    let error: String?
}

struct RecallsResponse: Codable {
    let results: [RecallItem]?
}

struct TrimPhotoResponse: Codable {
    let imageUrl: String?
}

enum TrimScoutAPI {
    static let baseURL = "https://trimscout-868648029296.us-east1.run.app"

    private static let session: URLSession = {
        let cfg = URLSessionConfiguration.default
        cfg.timeoutIntervalForRequest = 18
        cfg.timeoutIntervalForResource = 25
        cfg.waitsForConnectivity = true
        return URLSession(configuration: cfg)
    }()

    static func resolveURL(_ pathOrUrl: String) -> URL? {
        if pathOrUrl.hasPrefix("http://") || pathOrUrl.hasPrefix("https://") {
            return URL(string: pathOrUrl)
        }
        let prefix = pathOrUrl.hasPrefix("/") ? "" : "/"
        return URL(string: baseURL + prefix + pathOrUrl)
    }

    static func fetchCatalog() async throws -> [CarModel] {
        guard let url = resolveURL("/api/cars") else { throw TrimScoutAPIError.badResponse("Invalid URL") }
        let (data, resp) = try await session.data(from: url)
        guard let http = resp as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw TrimScoutAPIError.badResponse("Catalog unavailable")
        }
        let decoded = try JSONDecoder().decode(CarsResponse.self, from: data)
        return decoded.cars
    }

    static func searchBrands(query: String) async throws -> BrandSearchResponse {
        let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        guard let url = resolveURL("/api/brands/search?q=\(encoded)") else {
            throw TrimScoutAPIError.badResponse("Invalid URL")
        }
        let (data, _) = try await session.data(from: url)
        return try JSONDecoder().decode(BrandSearchResponse.self, from: data)
    }

    static func fetchBrandModels(href: String, brand: String) async throws -> [DirectoryModel] {
        let h = href.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? href
        let b = brand.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? brand
        guard let url = resolveURL("/api/brands/models?href=\(h)&brand=\(b)") else {
            throw TrimScoutAPIError.badResponse("Invalid URL")
        }
        let (data, _) = try await session.data(from: url)
        return try JSONDecoder().decode(BrandModelsResponse.self, from: data).models
    }

    static func discover(payload: [String: Any]) async throws -> DiscoverResponse {
        guard let url = resolveURL("/api/cars/discover") else {
            throw TrimScoutAPIError.badResponse("Invalid URL")
        }
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONSerialization.data(withJSONObject: payload)
        let (data, resp) = try await session.data(for: req)
        let decoded = try JSONDecoder().decode(DiscoverResponse.self, from: data)
        if let http = resp as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            throw TrimScoutAPIError.badResponse(decoded.error ?? "Could not find verified specs.")
        }
        return decoded
    }

    static func decodeVIN(_ vin: String) async throws -> CarModel {
        let clean = vin.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        let encoded = clean.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? clean
        guard let url = resolveURL("/api/vin/\(encoded)") else {
            throw TrimScoutAPIError.badResponse("Invalid VIN URL")
        }
        let (data, resp) = try await session.data(from: url)
        let decoded = try JSONDecoder().decode(VinResponse.self, from: data)
        if let http = resp as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            throw TrimScoutAPIError.badResponse(decoded.error ?? "VIN decode failed.")
        }
        guard let car = decoded.car else {
            throw TrimScoutAPIError.badResponse(decoded.error ?? "No vehicle found for that VIN.")
        }
        return car
    }

    static func fetchRecalls(make: String, model: String, year: Int) async -> [RecallItem] {
        let cleanModel = model.split(separator: "/").first.map(String.init)?.trimmingCharacters(in: .whitespaces) ?? model
        let mk = make.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? make
        let md = cleanModel.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? cleanModel
        guard let url = resolveURL("/api/recalls?make=\(mk)&model=\(md)&year=\(year)") else { return [] }
        do {
            let (data, _) = try await session.data(from: url)
            return (try? JSONDecoder().decode(RecallsResponse.self, from: data).results) ?? []
        } catch {
            return []
        }
    }

    static func fetchTrimPhoto(year: Int, make: String, model: String, trim: String) async -> String? {
        var comps = URLComponents(string: baseURL + "/api/trim-photo")
        comps?.queryItems = [
            URLQueryItem(name: "year", value: String(year)),
            URLQueryItem(name: "make", value: make),
            URLQueryItem(name: "model", value: model),
            URLQueryItem(name: "trim", value: trim),
        ]
        guard let url = comps?.url else { return nil }
        do {
            let (data, _) = try await session.data(from: url)
            return try? JSONDecoder().decode(TrimPhotoResponse.self, from: data).imageUrl
        } catch {
            return nil
        }
    }
}
