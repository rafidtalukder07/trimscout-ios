import SwiftUI

struct BrandsView: View {
    @Bindable var store: AppStore

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
    ]

    private let collections: [(title: String, sub: String, q: String, colors: [Color])] = [
        ("European Icons", "Skoda · Audi · BMW · VW", "Skoda", [Color(hex: "#059669"), Color(hex: "#0F766E")]),
        ("JDM & Japanese", "Toyota · Honda · Mazda", "Toyota", [Color(hex: "#E11D48"), Color(hex: "#991B1B")]),
        ("American Muscle", "Ford · Jeep · Chevy", "Ford", [Color(hex: "#2563EB"), Color(hex: "#3730A3")]),
    ]

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            LazyVStack(alignment: .leading, spacing: 26) {
                // Regional Collections
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Global Directory")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                        Spacer()
                        Button("Search all 400+") {
                            store.switchTab(.search)
                        }
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundStyle(Color.iosBlue)
                    }
                    .padding(.horizontal, 18)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(collections, id: \.title) { card in
                                Button {
                                    store.jumpToBrandSearch(card.q)
                                } label: {
                                    VStack(alignment: .leading, spacing: 6) {
                                        ZStack(alignment: .bottomLeading) {
                                            LinearGradient(
                                                colors: card.colors,
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                            VStack(alignment: .leading) {
                                                HStack {
                                                    Spacer()
                                                    Text("LIVE")
                                                        .font(.system(size: 9, weight: .heavy))
                                                        .tracking(0.8)
                                                        .foregroundStyle(.white)
                                                        .padding(.horizontal, 6)
                                                        .padding(.vertical, 2.5)
                                                        .background(Color.black.opacity(0.35), in: RoundedRectangle(cornerRadius: 5, style: .continuous))
                                                }
                                                Spacer()
                                                Text(card.title)
                                                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                                                    .foregroundStyle(.white)
                                            }
                                            .padding(12)
                                        }
                                        .frame(width: 176, height: 104)
                                        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))

                                        Text(card.sub)
                                            .font(.system(size: 12))
                                            .foregroundStyle(.white.opacity(0.58))
                                            .lineLimit(1)
                                    }
                                    .frame(width: 176, alignment: .leading)
                                }
                                .buttonStyle(TactileScaleStyle())
                            }
                        }
                        .padding(.horizontal, 18)
                    }
                }

                // 3-Column Apple Music Squircle Brand Grid
                VStack(alignment: .leading, spacing: 12) {
                    Text("Popular Brands")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)

                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(VehicleCatalogData.featuredBrands) { brand in
                            Button {
                                store.jumpToBrandSearch(brand.name)
                            } label: {
                                VStack(spacing: 6) {
                                    Spacer()
                                    Text(brand.display)
                                        .font(.system(size: 18, weight: .black, design: .rounded))
                                        .foregroundStyle(Color(hex: brand.accentHex))
                                        .minimumScaleFactor(0.75)
                                        .lineLimit(1)
                                    Spacer()
                                    Text(brand.sub)
                                        .font(.system(size: 10.5, weight: .semibold))
                                        .foregroundStyle(.black.opacity(0.52))
                                        .lineLimit(1)
                                }
                                .padding(12)
                                .frame(maxWidth: .infinity)
                                .aspectRatio(1, contentMode: .fit)
                                .background(Color(white: 0.96), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                            }
                            .buttonStyle(TactileScaleStyle(scale: 0.94))
                        }
                    }
                }
                .padding(.horizontal, 18)
            }
            .padding(.top, 8)
            .padding(.bottom, 165)
        }
    }
}
