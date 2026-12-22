import Foundation
import SwiftUI

enum UnitSystem: String, Codable, CaseIterable {
    case metric
    case imperial

    var toggleLabel: String {
        self == .metric ? "L/100" : "MPG"
    }
}

struct CarColor: Codable, Hashable, Identifiable {
    var id: String { name }
    let name: String
    let hex: String
}

struct TrimScores: Codable, Hashable {
    let power: Int
    let efficiency: Int
    let space: Int
    let tech: Int
    let value: Int

    init(power: Int = 65, efficiency: Int = 65, space: Int = 70, tech: Int = 80, value: Int = 80) {
        self.power = power
        self.efficiency = efficiency
        self.space = space
        self.tech = tech
        self.value = value
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        power = (try? c.decode(Int.self, forKey: .power)) ?? 65
        efficiency = (try? c.decode(Int.self, forKey: .efficiency)) ?? 65
        space = (try? c.decode(Int.self, forKey: .space)) ?? 70
        tech = (try? c.decode(Int.self, forKey: .tech)) ?? 80
        value = (try? c.decode(Int.self, forKey: .value)) ?? 80
    }
}

struct CarTrim: Codable, Hashable, Identifiable {
    let id: String
    let name: String
    let imageUrl: String?
    let horsepower: Int?
    let torqueLbFt: Int?
    let zeroToSixty: Double?
    let lPer100Km: Double?
    let mpgCombined: Int?
    let drivetrain: String
    let powertrain: String
    let engine: String
    let transmission: String
    let cargoCuFt: Double?
    let lengthCm: Int?
    let widthCm: Int?
    let curbWeightLb: Int?
    let groundClearanceCm: Double?
    let warrantyYears: Int?
    let scores: TrimScores
    let sweetSpot: Bool
    let sportAccent: Bool
    let benefits: [String]
    let upgradesOverBase: [String]

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = (try? c.decode(String.self, forKey: .id)) ?? UUID().uuidString
        name = (try? c.decode(String.self, forKey: .name)) ?? "Base"
        imageUrl = try? c.decode(String.self, forKey: .imageUrl)
        horsepower = try? c.decode(Int.self, forKey: .horsepower)
        torqueLbFt = try? c.decode(Int.self, forKey: .torqueLbFt)
        zeroToSixty = try? c.decode(Double.self, forKey: .zeroToSixty)
        lPer100Km = try? c.decode(Double.self, forKey: .lPer100Km)
        mpgCombined = try? c.decode(Int.self, forKey: .mpgCombined)
        drivetrain = (try? c.decode(String.self, forKey: .drivetrain)) ?? "—"
        powertrain = (try? c.decode(String.self, forKey: .powertrain)) ?? "Gas"
        engine = (try? c.decode(String.self, forKey: .engine)) ?? "—"
        transmission = (try? c.decode(String.self, forKey: .transmission)) ?? "Automatic"
        cargoCuFt = try? c.decode(Double.self, forKey: .cargoCuFt)
        lengthCm = try? c.decode(Int.self, forKey: .lengthCm)
        widthCm = try? c.decode(Int.self, forKey: .widthCm)
        curbWeightLb = try? c.decode(Int.self, forKey: .curbWeightLb)
        groundClearanceCm = try? c.decode(Double.self, forKey: .groundClearanceCm)
        warrantyYears = try? c.decode(Int.self, forKey: .warrantyYears)
        scores = (try? c.decode(TrimScores.self, forKey: .scores)) ?? TrimScores()
        sweetSpot = (try? c.decode(Bool.self, forKey: .sweetSpot)) ?? false
        sportAccent = (try? c.decode(Bool.self, forKey: .sportAccent)) ?? false
        benefits = (try? c.decode([String].self, forKey: .benefits)) ?? []
        upgradesOverBase = (try? c.decode([String].self, forKey: .upgradesOverBase)) ?? []
    }

    func formattedEconomy(units: UnitSystem) -> String {
        if units == .metric {
            if let l = lPer100Km {
                return String(format: "%.1f L/100", l)
            }
            return "—"
        } else {
            if let m = mpgCombined {
                return "\(m) MPG"
            }
            return "—"
        }
    }
}

struct CarModel: Codable, Hashable, Identifiable {
    let id: String
    let year: Int
    let make: String
    let model: String
    let bodyStyle: String
    let chassisCode: String?
    let tagline: String
    let imageUrl: String?
    let sourceUrl: String?
    let sourceLabel: String?
    let source: String?
    let rivals: [String]
    let colors: [CarColor]
    let trims: [CarTrim]

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = (try? c.decode(String.self, forKey: .id)) ?? UUID().uuidString
        year = (try? c.decode(Int.self, forKey: .year)) ?? 2026
        make = (try? c.decode(String.self, forKey: .make)) ?? ""
        model = (try? c.decode(String.self, forKey: .model)) ?? ""
        bodyStyle = (try? c.decode(String.self, forKey: .bodyStyle)) ?? "sedan"
        chassisCode = try? c.decode(String.self, forKey: .chassisCode)
        tagline = (try? c.decode(String.self, forKey: .tagline)) ?? ""
        imageUrl = try? c.decode(String.self, forKey: .imageUrl)
        sourceUrl = try? c.decode(String.self, forKey: .sourceUrl)
        sourceLabel = try? c.decode(String.self, forKey: .sourceLabel)
        source = try? c.decode(String.self, forKey: .source)
        rivals = (try? c.decode([String].self, forKey: .rivals)) ?? []
        colors = (try? c.decode([CarColor].self, forKey: .colors)) ?? []
        trims = (try? c.decode([CarTrim].self, forKey: .trims)) ?? []
    }

    var sweetSpotTrim: CarTrim? {
        trims.first(where: { $0.sweetSpot }) ?? trims.first
    }

    var maxHorsepower: Int {
        trims.compactMap(\.horsepower).max() ?? 0
    }

    var displayTitle: String {
        "\(make) \(model)"
    }
}

struct CompareEntry: Identifiable, Hashable {
    var id: String { key }
    let key: String
    let car: CarModel
    let trim: CarTrim
    let photoUrl: String?
}

struct GarageItem: Codable, Identifiable, Hashable {
    let id: String
    let carId: String
    let trimId: String
    let carTitle: String
    let trimName: String
    let imageUrl: String?
    var notes: String
    let createdAt: Date
    let cachedCar: CarModel?
}

struct SavedComparison: Codable, Identifiable, Hashable {
    let id: String
    let title: String
    let entryKeys: [String]
    let createdAt: Date
}

struct DirectoryBrand: Codable, Hashable, Identifiable {
    var id: String { href }
    let name: String
    let href: String
}

struct DirectoryModel: Codable, Hashable, Identifiable {
    var id: String { href }
    let name: String
    let href: String
    let inProduction: Bool
    let imageUrl: String

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name = (try? c.decode(String.self, forKey: .name)) ?? ""
        href = (try? c.decode(String.self, forKey: .href)) ?? UUID().uuidString
        inProduction = (try? c.decode(Bool.self, forKey: .inProduction)) ?? false
        imageUrl = (try? c.decode(String.self, forKey: .imageUrl)) ?? ""
    }
}

struct DirectoryGeneration: Codable, Hashable, Identifiable {
    var id: String { href }
    let href: String
    let label: String
    let startYear: Int?
    let endYear: Int?
    let yearRange: String
    let inProduction: Bool
    let powerRange: String
    let bodyType: String
    let imageUrl: String

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        href = (try? c.decode(String.self, forKey: .href)) ?? UUID().uuidString
        label = (try? c.decode(String.self, forKey: .label)) ?? ""
        startYear = try? c.decode(Int.self, forKey: .startYear)
        endYear = try? c.decode(Int.self, forKey: .endYear)
        yearRange = (try? c.decode(String.self, forKey: .yearRange)) ?? ""
        inProduction = (try? c.decode(Bool.self, forKey: .inProduction)) ?? false
        powerRange = (try? c.decode(String.self, forKey: .powerRange)) ?? ""
        bodyType = (try? c.decode(String.self, forKey: .bodyType)) ?? ""
        imageUrl = (try? c.decode(String.self, forKey: .imageUrl)) ?? ""
    }
}

struct GenerationPickerContext: Identifiable {
    let id = UUID()
    let brandName: String
    let modelName: String
    let generations: [DirectoryGeneration]
}

struct RecallItem: Codable, Hashable, Identifiable {
    var id: String { campaignNumber + component }
    let campaignNumber: String
    let component: String
    let summary: String
    let remedy: String

    enum CodingKeys: String, CodingKey {
        case campaignNumber = "NHTSACampaignNumber"
        case component = "Component"
        case summary = "Summary"
        case remedy = "Remedy"
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        campaignNumber = (try? c.decode(String.self, forKey: .campaignNumber)) ?? ""
        component = (try? c.decode(String.self, forKey: .component)) ?? "Safety Recall"
        summary = (try? c.decode(String.self, forKey: .summary)) ?? ""
        remedy = (try? c.decode(String.self, forKey: .remedy)) ?? ""
    }
}

extension Color {
    init(hex: String) {
        let clean = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: clean).scanHexInt64(&int)
        let r, g, b: UInt64
        switch clean.count {
        case 6:
            (r, g, b) = (int >> 16, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (r, g, b) = (10, 132, 255)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255.0,
            green: Double(g) / 255.0,
            blue: Double(b) / 255.0,
            opacity: 1
        )
    }

    static let iosBlue = Color(red: 10/255, green: 132/255, blue: 255/255)
    static let surfaceElevated = Color(red: 28/255, green: 28/255, blue: 30/255)
    static let surfaceDeep = Color(red: 17/255, green: 17/255, blue: 19/255)
}
