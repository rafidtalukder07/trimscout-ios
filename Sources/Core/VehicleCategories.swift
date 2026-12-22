import SwiftUI

struct CategoryModelPick: Identifiable, Hashable {
    var id: String { "\(make)-\(model)" }
    let make: String
    let model: String
    let query: String
    let tag: String

    var thumbPath: String {
        let mEnc = make.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? make
        let qEnc = "\(make) \(model)".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? model
        return "/api/photo?oem=1&make=\(mEnc)&q=\(qEnc)&size=thumb"
    }
}

struct VehicleCategory: Identifiable, Hashable {
    let id: String
    let label: String
    let subtitle: String
    let colors: [Color]
    let models: [CategoryModelPick]

    static func == (lhs: VehicleCategory, rhs: VehicleCategory) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

struct FeaturedBrandTile: Identifiable {
    var id: String { name }
    let name: String
    let display: String
    let sub: String
    let accentHex: String
}

enum VehicleCatalogData {
    static let featuredBrands: [FeaturedBrandTile] = [
        .init(name: "Porsche", display: "PORSCHE", sub: "Stuttgart", accentHex: "#EF4444"),
        .init(name: "BMW", display: "BMW", sub: "M · Series", accentHex: "#0A84FF"),
        .init(name: "Ford", display: "FORD", sub: "Trucks · GT", accentHex: "#2563EB"),
        .init(name: "Toyota", display: "TOYOTA", sub: "Hybrid · GR", accentHex: "#DC2626"),
        .init(name: "Skoda", display: "ŠKODA", sub: "Europe", accentHex: "#16A34A"),
        .init(name: "Honda", display: "HONDA", sub: "Type R · Si", accentHex: "#111827"),
        .init(name: "Audi", display: "AUDI", sub: "Quattro · RS", accentHex: "#334155"),
        .init(name: "Mercedes-Benz", display: "AMG", sub: "Mercedes-Benz", accentHex: "#0284C7"),
        .init(name: "Jeep", display: "JEEP", sub: "4x4 · Trail", accentHex: "#15803D"),
        .init(name: "Mazda", display: "MAZDA", sub: "Skyactiv", accentHex: "#B91C1C"),
        .init(name: "Volkswagen", display: "VW", sub: "GTI · R", accentHex: "#1D4ED8"),
        .init(name: "Hyundai", display: "IONIQ", sub: "Hyundai · N", accentHex: "#0F766E"),
    ]

    static let categories: [VehicleCategory] = [
        // PICKUPS
        VehicleCategory(
            id: "fullsize-pickups",
            label: "Full-Size Pickups",
            subtitle: "Half-ton work & tow trucks",
            colors: [Color(hex: "#2563EB"), Color(hex: "#1E3A8A"), Color(hex: "#090D16")],
            models: [
                .init(make: "Ford", model: "F-150", query: "Ford f150", tag: "Half-Ton"),
                .init(make: "Chevrolet", model: "Silverado 1500", query: "Chevrolet Silverado", tag: "V8 · Diesel"),
                .init(make: "Ram", model: "1500", query: "Ram 1500", tag: "Luxury Ride"),
                .init(make: "Toyota", model: "Tundra", query: "Toyota Tundra", tag: "i-FORCE MAX"),
                .init(make: "GMC", model: "Sierra 1500", query: "GMC Sierra", tag: "Denali · AT4"),
                .init(make: "Nissan", model: "Titan", query: "Nissan Titan", tag: "V8 Standard"),
            ]
        ),
        VehicleCategory(
            id: "midsize-pickups",
            label: "Midsize & Compact Pickups",
            subtitle: "Trail-ready & city-sized trucks",
            colors: [Color(hex: "#0891B2"), Color(hex: "#075985"), Color(hex: "#090D16")],
            models: [
                .init(make: "Toyota", model: "Tacoma", query: "Toyota Tacoma", tag: "TRD Pro"),
                .init(make: "Ford", model: "Ranger", query: "Ford Ranger", tag: "Raptor · XLT"),
                .init(make: "Ford", model: "Maverick", query: "Ford Maverick", tag: "Compact Hybrid"),
                .init(make: "Chevrolet", model: "Colorado", query: "Chevrolet Colorado", tag: "ZR2 Trail"),
                .init(make: "Honda", model: "Ridgeline", query: "Honda Ridgeline", tag: "Unibody AWD"),
                .init(make: "Hyundai", model: "Santa Cruz", query: "Hyundai Santa Cruz", tag: "Sport Utility"),
            ]
        ),
        VehicleCategory(
            id: "heavy-duty-pickups",
            label: "Heavy-Duty Pickups",
            subtitle: "3/4-ton & 1-ton max towing",
            colors: [Color(hex: "#475569"), Color(hex: "#27272A"), Color(hex: "#09090B")],
            models: [
                .init(make: "Ford", model: "F-250 Super Duty", query: "Ford f250", tag: "Power Stroke"),
                .init(make: "Ford", model: "F-350 Super Duty", query: "Ford f350", tag: "1-Ton Tow"),
                .init(make: "Chevrolet", model: "Silverado HD", query: "Chevrolet Silverado", tag: "Duramax"),
                .init(make: "GMC", model: "Sierra HD", query: "GMC Sierra", tag: "Denali HD"),
                .init(make: "Ram", model: "2500", query: "Ram 2500", tag: "Cummins Diesel"),
                .init(make: "Ram", model: "3500", query: "Ram 3500", tag: "Dually Max"),
            ]
        ),

        // SUVs & CROSSOVERS
        VehicleCategory(
            id: "subcompact-crossovers",
            label: "Subcompact Crossovers",
            subtitle: "Nimble city crossovers",
            colors: [Color(hex: "#0D9488"), Color(hex: "#065F46"), Color(hex: "#090D16")],
            models: [
                .init(make: "Subaru", model: "Crosstrek", query: "Subaru Crosstrek", tag: "Standard AWD"),
                .init(make: "Honda", model: "HR-V", query: "Honda hrv", tag: "City Crossover"),
                .init(make: "Mazda", model: "CX-30", query: "Mazda cx30", tag: "Turbo AWD"),
                .init(make: "Toyota", model: "Corolla Cross", query: "Toyota Corolla Cross", tag: "Hybrid"),
                .init(make: "Hyundai", model: "Kona", query: "Hyundai Kona", tag: "Gas · EV"),
                .init(make: "Volkswagen", model: "Taos", query: "Volkswagen Taos", tag: "4Motion"),
            ]
        ),
        VehicleCategory(
            id: "compact-suvs",
            label: "Compact SUVs & Crossovers",
            subtitle: "Everyday all-weather favorites",
            colors: [Color(hex: "#059669"), Color(hex: "#166534"), Color(hex: "#090D16")],
            models: [
                .init(make: "Toyota", model: "RAV4", query: "Toyota RAV4", tag: "Hybrid · Prime"),
                .init(make: "Honda", model: "CR-V", query: "Honda crv", tag: "Hybrid AWD"),
                .init(make: "Mazda", model: "CX-50", query: "Mazda cx50", tag: "Meridian · Turbo"),
                .init(make: "Subaru", model: "Forester", query: "Subaru Forester", tag: "Wilderness"),
                .init(make: "Hyundai", model: "Tucson", query: "Hyundai Tucson", tag: "Hybrid · PHEV"),
                .init(make: "Kia", model: "Sportage", query: "Kia Sportage", tag: "X-Pro"),
                .init(make: "Ford", model: "Escape", query: "Ford Escape", tag: "ST-Line"),
                .init(make: "Volkswagen", model: "Tiguan", query: "Volkswagen Tiguan", tag: "R-Line"),
            ]
        ),
        VehicleCategory(
            id: "midsize-3row-suvs",
            label: "Midsize & 3-Row SUVs",
            subtitle: "Family space & road-trip comfort",
            colors: [Color(hex: "#4F46E5"), Color(hex: "#5B21B6"), Color(hex: "#090D16")],
            models: [
                .init(make: "Kia", model: "Telluride", query: "Kia Telluride", tag: "3-Row V6"),
                .init(make: "Jeep", model: "Grand Cherokee", query: "Jeep Grand Cherokee", tag: "2 & 3 Row"),
                .init(make: "Honda", model: "Pilot", query: "Honda Pilot", tag: "TrailSport"),
                .init(make: "Toyota", model: "Highlander", query: "Toyota Highlander", tag: "Hybrid 3-Row"),
                .init(make: "Mazda", model: "CX-90", query: "Mazda cx90", tag: "Inline-6 · PHEV"),
                .init(make: "Hyundai", model: "Palisade", query: "Hyundai Palisade", tag: "Calligraphy"),
                .init(make: "Ford", model: "Explorer", query: "Ford Explorer", tag: "ST · 400 hp"),
                .init(make: "Skoda", model: "Kodiaq", query: "Skoda Kodiaq", tag: "7-Seat Euro"),
            ]
        ),
        VehicleCategory(
            id: "fullsize-luxury-suvs",
            label: "Full-Size & Luxury SUVs",
            subtitle: "Flagship comfort & presence",
            colors: [Color(hex: "#9333EA"), Color(hex: "#701A75"), Color(hex: "#090D16")],
            models: [
                .init(make: "Porsche", model: "Macan", query: "Porsche Macan", tag: "Sport SUV"),
                .init(make: "Porsche", model: "Cayenne", query: "Porsche Cayenne", tag: "Turbo GT"),
                .init(make: "BMW", model: "X5", query: "BMW X5", tag: "xDrive · M60i"),
                .init(make: "Mercedes-Benz", model: "GLE", query: "Mercedes-Benz GLE", tag: "AMG 53 / 63"),
                .init(make: "Audi", model: "Q7", query: "Audi Q7", tag: "Quattro 3-Row"),
                .init(make: "Cadillac", model: "Escalade", query: "Cadillac Escalade", tag: "Full-Size V8"),
                .init(make: "Land Rover", model: "Range Rover", query: "Land Rover Range Rover", tag: "Flagship"),
                .init(make: "Chevrolet", model: "Tahoe", query: "Chevrolet Tahoe", tag: "Full-Size"),
            ]
        ),
        VehicleCategory(
            id: "offroad-4x4",
            label: "Off-Road & 4x4",
            subtitle: "Locking diffs & trail icons",
            colors: [Color(hex: "#D97706"), Color(hex: "#9A3412"), Color(hex: "#090D16")],
            models: [
                .init(make: "Jeep", model: "Wrangler", query: "Jeep Wrangler", tag: "Rubicon 4x4"),
                .init(make: "Ford", model: "Bronco", query: "Ford Bronco", tag: "Sasquatch · Raptor"),
                .init(make: "Toyota", model: "4Runner", query: "Toyota 4Runner", tag: "TRD Pro"),
                .init(make: "Toyota", model: "Land Cruiser", query: "Toyota Land Cruiser", tag: "Heritage 4x4"),
                .init(make: "Land Rover", model: "Defender", query: "Land Rover Defender", tag: "90 · 110 · 130"),
                .init(make: "Mercedes-Benz", model: "G-Class", query: "Mercedes-Benz G-Class", tag: "G 550 · G 63"),
            ]
        ),

        // SEDANS
        VehicleCategory(
            id: "compact-sedans",
            label: "Compact Sedans",
            subtitle: "Efficient everyday commuters",
            colors: [Color(hex: "#0284C7"), Color(hex: "#1E40AF"), Color(hex: "#090D16")],
            models: [
                .init(make: "Honda", model: "Civic", query: "Honda Civic", tag: "Hybrid · Si"),
                .init(make: "Toyota", model: "Corolla", query: "Toyota Corolla", tag: "Hybrid AWD"),
                .init(make: "Mazda", model: "Mazda3", query: "Mazda 3", tag: "Turbo AWD"),
                .init(make: "Hyundai", model: "Elantra", query: "Hyundai Elantra", tag: "N · Hybrid"),
                .init(make: "Volkswagen", model: "Jetta", query: "Volkswagen Jetta", tag: "GLI"),
                .init(make: "Skoda", model: "Octavia", query: "Skoda Octavia", tag: "RS · Liftback"),
            ]
        ),
        VehicleCategory(
            id: "midsize-sedans",
            label: "Midsize Sedans",
            subtitle: "Spacious highway cruisers",
            colors: [Color(hex: "#3B82F6"), Color(hex: "#3730A3"), Color(hex: "#090D16")],
            models: [
                .init(make: "Toyota", model: "Camry", query: "Toyota Camry", tag: "All-Hybrid"),
                .init(make: "Honda", model: "Accord", query: "Honda Accord", tag: "Touring Hybrid"),
                .init(make: "Hyundai", model: "Sonata", query: "Hyundai Sonata", tag: "N Line"),
                .init(make: "Kia", model: "K5", query: "Kia K5", tag: "GT 290 hp"),
                .init(make: "Subaru", model: "Legacy", query: "Subaru Legacy", tag: "Standard AWD"),
                .init(make: "Skoda", model: "Superb", query: "Skoda Superb", tag: "Executive"),
            ]
        ),
        VehicleCategory(
            id: "luxury-sport-sedans",
            label: "Luxury & Sport Sedans",
            subtitle: "Rear-bias handling & refinement",
            colors: [Color(hex: "#E11D48"), Color(hex: "#7F1D1D"), Color(hex: "#090D16")],
            models: [
                .init(make: "BMW", model: "3 Series", query: "BMW 3 Series", tag: "M340i · M3"),
                .init(make: "Mercedes-Benz", model: "C-Class", query: "Mercedes-Benz C-Class", tag: "AMG C43 / C63"),
                .init(make: "Audi", model: "A4", query: "Audi A4", tag: "Quattro · S4"),
                .init(make: "Lexus", model: "IS", query: "Lexus IS", tag: "IS 500 V8"),
                .init(make: "Alfa Romeo", model: "Giulia", query: "Alfa Romeo Giulia", tag: "Quadrifoglio"),
                .init(make: "Genesis", model: "G70", query: "Genesis G70", tag: "3.3T Twin-Turbo"),
            ]
        ),
        VehicleCategory(
            id: "flagship-sedans",
            label: "Full-Size & Flagship Sedans",
            subtitle: "Executive & autobahn flagships",
            colors: [Color(hex: "#52525B"), Color(hex: "#1E293B"), Color(hex: "#09090B")],
            models: [
                .init(make: "BMW", model: "5 Series", query: "BMW 5 Series", tag: "M5 · i5"),
                .init(make: "Mercedes-Benz", model: "E-Class", query: "Mercedes-Benz E-Class", tag: "AMG E53"),
                .init(make: "Mercedes-Benz", model: "S-Class", query: "Mercedes-Benz S-Class", tag: "S580 · Maybach"),
                .init(make: "BMW", model: "7 Series", query: "BMW 7 Series", tag: "760i · i7"),
                .init(make: "Audi", model: "A6", query: "Audi A6", tag: "S6 · RS6"),
                .init(make: "Porsche", model: "Panamera", query: "Porsche Panamera", tag: "Turbo E-Hybrid"),
            ]
        ),

        // HATCHBACKS, COUPES, EXOTICS, CONVERTIBLES, WAGONS
        VehicleCategory(
            id: "hatchbacks-hot-hatches",
            label: "Hatchbacks & Hot Hatches",
            subtitle: "Practicality meets backroad fun",
            colors: [Color(hex: "#DC2626"), Color(hex: "#9A3412"), Color(hex: "#090D16")],
            models: [
                .init(make: "Volkswagen", model: "Golf", query: "Volkswagen Golf", tag: "GTI · Golf R"),
                .init(make: "Honda", model: "Civic Type R", query: "Honda Civic", tag: "315 hp Manual"),
                .init(make: "Toyota", model: "GR Corolla", query: "Toyota Corolla", tag: "300 hp AWD"),
                .init(make: "Mazda", model: "Mazda3", query: "Mazda 3", tag: "Sport Turbo"),
                .init(make: "MINI", model: "Cooper", query: "MINI Cooper", tag: "JCW"),
                .init(make: "Audi", model: "A3", query: "Audi A3", tag: "S3 · RS3"),
            ]
        ),
        VehicleCategory(
            id: "coupes-sports",
            label: "Coupes & Sports Cars",
            subtitle: "Pure driver engagement",
            colors: [Color(hex: "#DB2777"), Color(hex: "#881337"), Color(hex: "#090D16")],
            models: [
                .init(make: "Porsche", model: "911", query: "Porsche 911", tag: "Carrera · GT3"),
                .init(make: "Ford", model: "Mustang", query: "Ford Mustang", tag: "GT · Dark Horse"),
                .init(make: "Chevrolet", model: "Corvette", query: "Chevrolet Corvette", tag: "Stingray · Z06"),
                .init(make: "BMW", model: "M4", query: "BMW 4 Series", tag: "Competition"),
                .init(make: "Toyota", model: "GR Supra", query: "Toyota Supra", tag: "3.0 Inline-6"),
                .init(make: "Toyota", model: "GR86", query: "Toyota GR86", tag: "Lightweight RWD"),
            ]
        ),
        VehicleCategory(
            id: "supercars-exotics",
            label: "Supercars & Exotics",
            subtitle: "Mid-engine & track legends",
            colors: [Color(hex: "#CA8A04"), Color(hex: "#92400E"), Color(hex: "#090D16")],
            models: [
                .init(make: "Ferrari", model: "296 GTB", query: "Ferrari 296", tag: "V6 Hybrid"),
                .init(make: "Lamborghini", model: "Huracan", query: "Lamborghini Huracan", tag: "V10"),
                .init(make: "McLaren", model: "750S", query: "McLaren 750S", tag: "Twin-Turbo V8"),
                .init(make: "Aston Martin", model: "Vantage", query: "Aston Martin Vantage", tag: "656 hp V8"),
                .init(make: "Porsche", model: "718 Cayman", query: "Porsche 718", tag: "GT4 RS"),
                .init(make: "Audi", model: "R8", query: "Audi R8", tag: "V10 Performance"),
            ]
        ),
        VehicleCategory(
            id: "convertibles-roadsters",
            label: "Convertibles & Roadsters",
            subtitle: "Open-top grand touring",
            colors: [Color(hex: "#EA580C"), Color(hex: "#9F1239"), Color(hex: "#090D16")],
            models: [
                .init(make: "Mazda", model: "MX-5 Miata", query: "Mazda MX-5", tag: "Pure Roadster"),
                .init(make: "BMW", model: "Z4", query: "BMW Z4", tag: "M40i Manual"),
                .init(make: "Porsche", model: "718 Boxster", query: "Porsche 718", tag: "Mid-Engine"),
                .init(make: "Ford", model: "Mustang", query: "Ford Mustang", tag: "Convertible"),
                .init(make: "Mercedes-Benz", model: "SL", query: "Mercedes-Benz SL", tag: "AMG SL 63"),
                .init(make: "Chevrolet", model: "Corvette", query: "Chevrolet Corvette", tag: "Hardtop Conv."),
            ]
        ),
        VehicleCategory(
            id: "wagons-estates",
            label: "Wagons & Estates",
            subtitle: "Long-roof cargo + sedan handling",
            colors: [Color(hex: "#047857"), Color(hex: "#115E59"), Color(hex: "#090D16")],
            models: [
                .init(make: "Subaru", model: "Outback", query: "Subaru Outback", tag: "Wilderness"),
                .init(make: "Audi", model: "RS6 Avant", query: "Audi A6", tag: "621 hp Wagon"),
                .init(make: "Volvo", model: "V60", query: "Volvo V60", tag: "Cross Country"),
                .init(make: "Volvo", model: "V90", query: "Volvo V90", tag: "Luxury Estate"),
                .init(make: "Porsche", model: "Taycan Cross Turismo", query: "Porsche Taycan", tag: "Electric Wagon"),
                .init(make: "Skoda", model: "Octavia", query: "Skoda Octavia", tag: "Combi Estate"),
            ]
        ),

        // ELECTRIFIED & VANS
        VehicleCategory(
            id: "electric-vehicles",
            label: "Electric Vehicles (EVs)",
            subtitle: "Zero-emission instant torque",
            colors: [Color(hex: "#06B6D4"), Color(hex: "#1E40AF"), Color(hex: "#090D16")],
            models: [
                .init(make: "Tesla", model: "Model 3", query: "Tesla Model 3", tag: "Performance"),
                .init(make: "Tesla", model: "Model Y", query: "Tesla Model Y", tag: "Long Range"),
                .init(make: "Hyundai", model: "IONIQ 5", query: "Hyundai IONIQ 5", tag: "800V · 5 N"),
                .init(make: "Porsche", model: "Taycan", query: "Porsche Taycan", tag: "Turbo GT"),
                .init(make: "Rivian", model: "R1S", query: "Rivian R1S", tag: "3-Row Adventure"),
                .init(make: "Kia", model: "EV6", query: "Kia EV6", tag: "GT 576 hp"),
                .init(make: "BMW", model: "i4", query: "BMW i4", tag: "M50 Gran Coupe"),
                .init(make: "Lucid", model: "Air", query: "Lucid Air", tag: "500+ mi Range"),
            ]
        ),
        VehicleCategory(
            id: "hybrids-phevs",
            label: "Hybrids & Plug-In Hybrids",
            subtitle: "Maximum range & low fuel burn",
            colors: [Color(hex: "#65A30D"), Color(hex: "#065F46"), Color(hex: "#090D16")],
            models: [
                .init(make: "Toyota", model: "Prius", query: "Toyota Prius", tag: "Hybrid · Prime"),
                .init(make: "Toyota", model: "RAV4", query: "Toyota RAV4", tag: "Hybrid · Prime"),
                .init(make: "Toyota", model: "Camry", query: "Toyota Camry", tag: "4.6 L/100km"),
                .init(make: "Honda", model: "CR-V", query: "Honda crv", tag: "204 hp Hybrid"),
                .init(make: "Honda", model: "Civic", query: "Honda Civic", tag: "200 hp Hybrid"),
                .init(make: "Lexus", model: "RX", query: "Lexus RX", tag: "350h · 500h"),
            ]
        ),
        VehicleCategory(
            id: "minivans-vans",
            label: "Minivans & Cargo Vans",
            subtitle: "Sliding doors & maximum utility",
            colors: [Color(hex: "#7C3AED"), Color(hex: "#312E81"), Color(hex: "#090D16")],
            models: [
                .init(make: "Toyota", model: "Sienna", query: "Toyota Sienna", tag: "Hybrid AWD"),
                .init(make: "Honda", model: "Odyssey", query: "Honda Odyssey", tag: "V6 Family"),
                .init(make: "Kia", model: "Carnival", query: "Kia Carnival", tag: "VIP Lounge"),
                .init(make: "Chrysler", model: "Pacifica", query: "Chrysler Pacifica", tag: "PHEV · AWD"),
                .init(make: "Ford", model: "Transit", query: "Ford Transit", tag: "Cargo · AWD"),
                .init(make: "Mercedes-Benz", model: "Sprinter", query: "Mercedes-Benz Sprinter", tag: "Commercial"),
            ]
        ),
    ]
}
