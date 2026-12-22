import SwiftUI

struct HomeView: View {
    @Bindable var store: AppStore

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            LazyVStack(alignment: .leading, spacing: 28) {
                // Editorial Top Picks Carousel (View-aligned 120fps snapping!)
                VStack(alignment: .leading, spacing: 12) {
                    Text("Top Picks for You")
                        .font(.system(size: 21, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 18)

                    if store.loadingCars && store.cars.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 14) {
                                ForEach(0..<3, id: \.self) { _ in
                                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                                        .fill(Color.surfaceElevated)
                                        .frame(width: 266, height: 318)
                                }
                            }
                            .padding(.horizontal, 18)
                        }
                    } else {
                        ScrollView(.horizontal, showsIndicators: false) {
                            LazyHStack(spacing: 14) {
                                ForEach(store.topPicks) { car in
                                    topPickCard(car)
                                }
                            }
                            .scrollTargetLayout()
                            .padding(.horizontal, 18)
                        }
                        .scrollTargetBehavior(.viewAligned)
                    }
                }

                // Compact High-Speed Horizontal Shelves
                compactShelf(title: "Recently Viewed", items: store.recentCars) {
                    store.switchTab(.search)
                }

                compactShelf(title: "SUVs & Trucks", items: store.suvAndTrucks) {
                    store.switchTab(.search)
                }

                compactShelf(title: "Performance Picks", items: store.performanceCars) {
                    store.switchTab(.search)
                }

                compactShelf(title: "Hybrids & EVs", items: store.hybridAndEvCars) {
                    store.switchTab(.search)
                }
            }
            .padding(.top, 8)
            .padding(.bottom, 165)
        }
        .refreshable {
            Haptics.shared.tap()
            await store.loadInitialCatalog()
        }
    }

    private func topPickCard(_ car: CarModel) -> some View {
        let sweet = car.sweetSpotTrim
        return Button {
            store.openCarDetail(car)
        } label: {
            ZStack(alignment: .bottomLeading) {
                CachedCarImage(
                    urlString: car.imageUrl,
                    fallbackQuery: "\(car.year) \(car.make) \(car.model)",
                    size: .thumb,
                    cornerRadius: 20,
                    showScrim: true
                )
                .frame(width: 266, height: 318)

                VStack(alignment: .leading) {
                    Text("\(String(car.year)) · \(car.trims.count) Trims")
                        .font(.system(size: 10.5, weight: .bold))
                        .textCase(.uppercase)
                        .tracking(0.6)
                        .foregroundStyle(.white.opacity(0.92))
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(.ultraThinMaterial, in: Capsule())

                    Spacer()

                    VStack(alignment: .leading, spacing: 3) {
                        if let sweet {
                            Text("Sweet Spot · \(sweet.name)")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(.white.opacity(0.78))
                                .lineLimit(1)
                        }
                        Text(car.displayTitle)
                            .font(.system(size: 21, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                        if let sweet {
                            let hpText = sweet.horsepower.map { "\($0) hp" } ?? sweet.engine
                            Text("\(hpText) · \(sweet.drivetrain) · \(sweet.powertrain)")
                                .font(.system(size: 12).monospacedDigit())
                                .foregroundStyle(.white.opacity(0.72))
                                .lineLimit(1)
                        }
                    }
                }
                .padding(14)
            }
            .frame(width: 266, height: 318)
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.1), lineWidth: 0.6)
            )
        }
        .buttonStyle(TactileScaleStyle())
    }

    @ViewBuilder
    private func compactShelf(title: String, items: [CarModel], onSeeAll: @escaping () -> Void) -> some View {
        if !items.isEmpty {
            VStack(alignment: .leading, spacing: 11) {
                Button(action: onSeeAll) {
                    HStack(spacing: 4) {
                        Text(title)
                            .font(.system(size: 21, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(.white.opacity(0.4))
                    }
                    .padding(.horizontal, 18)
                }
                .buttonStyle(.plain)

                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: 13) {
                        ForEach(items) { car in
                            Button {
                                store.openCarDetail(car)
                            } label: {
                                VStack(alignment: .leading, spacing: 7) {
                                    CachedCarImage(
                                        urlString: car.imageUrl,
                                        fallbackQuery: "\(car.year) \(car.make) \(car.model)",
                                        size: .thumb,
                                        cornerRadius: 13
                                    )
                                    .frame(width: 158, height: 108)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                                            .strokeBorder(Color.white.opacity(0.08), lineWidth: 0.5)
                                    )

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(car.displayTitle)
                                            .font(.system(size: 13.5, weight: .semibold))
                                            .foregroundStyle(.white)
                                            .lineLimit(1)
                                        let sub = car.maxHorsepower > 0
                                            ? "\(String(car.year)) · \(car.maxHorsepower) hp"
                                            : "\(String(car.year)) · \(car.sweetSpotTrim?.drivetrain ?? "—")"
                                        Text(sub)
                                            .font(.system(size: 11.5).monospacedDigit())
                                            .foregroundStyle(.white.opacity(0.5))
                                            .lineLimit(1)
                                    }
                                    .padding(.horizontal, 2)
                                }
                                .frame(width: 158, alignment: .leading)
                            }
                            .buttonStyle(TactileScaleStyle())
                        }
                    }
                    .padding(.horizontal, 18)
                }
            }
        }
    }
}
