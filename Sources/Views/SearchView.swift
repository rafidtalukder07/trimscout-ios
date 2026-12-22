import SwiftUI

struct SearchView: View {
    @Bindable var store: AppStore
    @FocusState private var isSearchFocused: Bool

    private let twoColumns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
    ]

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            LazyVStack(alignment: .leading, spacing: 18) {
                // Search Bar + VIN
                HStack(spacing: 9) {
                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(.white.opacity(0.45))

                        TextField("Brands, models, years (Skoda, Ford F-150…)", text: $store.searchQuery)
                            .font(.system(size: 15))
                            .foregroundStyle(.white)
                            .autocorrectionDisabled()
                            .submitLabel(.search)
                            .focused($isSearchFocused)
                            .onChange(of: store.searchQuery) { _, newValue in
                                store.onSearchQueryChanged(newValue)
                            }
                            .onSubmit {
                                Task {
                                    if let brand = store.activeBrand, store.brandModels.count == 1 {
                                        await store.discoverDirectoryModel(brand: brand, model: store.brandModels[0])
                                    } else {
                                        await store.discoverQuery(store.searchQuery)
                                    }
                                }
                            }

                        if !store.searchQuery.isEmpty {
                            Button {
                                Haptics.shared.tap()
                                store.searchQuery = ""
                                store.onSearchQueryChanged("")
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 16))
                                    .foregroundStyle(.white.opacity(0.4))
                            }
                        }
                    }
                    .padding(.horizontal, 12)
                    .frame(height: 44)
                    .background(Color.surfaceElevated, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.08), lineWidth: 0.6)
                    )

                    Button {
                        Haptics.shared.tap()
                        store.vinModalOpen = true
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: "barcode.viewfinder")
                                .font(.system(size: 14, weight: .semibold))
                            Text("VIN")
                                .font(.system(size: 12.5, weight: .bold))
                        }
                        .foregroundStyle(Color.iosBlue)
                        .padding(.horizontal, 13)
                        .frame(height: 44)
                        .background(Color.surfaceElevated, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(Color.white.opacity(0.08), lineWidth: 0.6)
                        )
                    }
                    .buttonStyle(TactileScaleStyle())
                }

                // Brand Chips
                if !store.brandMatches.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(store.brandMatches) { brand in
                                let selected = store.activeBrand?.href == brand.href
                                Button {
                                    Task { await store.selectBrandChip(brand) }
                                } label: {
                                    Text(brand.name)
                                        .font(.system(size: 12.5, weight: .semibold))
                                        .foregroundStyle(selected ? .white : .white.opacity(0.82))
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 7)
                                        .background(
                                            selected ? Color.iosBlue : Color.surfaceElevated,
                                            in: Capsule()
                                        )
                                }
                                .buttonStyle(TactileScaleStyle())
                            }
                        }
                    }
                }

                if store.loadingDirectory {
                    HStack(spacing: 8) {
                        ProgressView().controlSize(.small).tint(.iosBlue)
                        Text("Searching 400+ global brands…")
                            .font(.system(size: 12.5))
                            .foregroundStyle(.white.opacity(0.55))
                    }
                }

                if let err = store.discoverError {
                    Text(err)
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundStyle(Color(hex: "#FDA4AF"))
                        .padding(13)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.red.opacity(0.15), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(Color.red.opacity(0.3), lineWidth: 0.7)
                        )
                }

                // Brand Models Grid
                if let activeBrand = store.activeBrand, !store.brandModels.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("\(activeBrand.name) Models (\(store.brandModels.count))")
                                .font(.system(size: 19, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                            Spacer()
                            Text("Tap to pick year")
                                .font(.system(size: 11))
                                .foregroundStyle(.white.opacity(0.45))
                        }

                        LazyVGrid(columns: twoColumns, spacing: 14) {
                            ForEach(store.brandModels) { model in
                                Button {
                                    isSearchFocused = false
                                    Task { await store.discoverDirectoryModel(brand: activeBrand, model: model) }
                                } label: {
                                    VStack(alignment: .leading, spacing: 6) {
                                        CachedCarImage(
                                            urlString: model.imageUrl,
                                            fallbackQuery: "\(activeBrand.name) \(model.name)",
                                            size: .thumb,
                                            cornerRadius: 12
                                        )
                                        .frame(height: 106)

                                        HStack(spacing: 5) {
                                            Text(model.name)
                                                .font(.system(size: 13, weight: .semibold))
                                                .foregroundStyle(.white)
                                                .lineLimit(1)
                                            Spacer()
                                            if model.inProduction {
                                                Circle()
                                                    .fill(Color.green)
                                                    .frame(width: 6, height: 6)
                                            }
                                        }
                                        .padding(.horizontal, 2)
                                    }
                                }
                                .buttonStyle(TactileScaleStyle())
                            }
                        }
                    }
                }

                // Loaded Matches
                if !store.searchLoadedMatches.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Recently Loaded")
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                            .foregroundStyle(.white.opacity(0.8))

                        LazyVGrid(columns: twoColumns, spacing: 14) {
                            ForEach(store.searchLoadedMatches) { car in
                                Button {
                                    store.openCarDetail(car)
                                } label: {
                                    VStack(alignment: .leading, spacing: 6) {
                                        CachedCarImage(
                                            urlString: car.imageUrl,
                                            fallbackQuery: "\(car.year) \(car.make) \(car.model)",
                                            size: .thumb,
                                            cornerRadius: 12
                                        )
                                        .frame(height: 106)

                                        VStack(alignment: .leading, spacing: 1) {
                                            Text(car.displayTitle)
                                                .font(.system(size: 13, weight: .semibold))
                                                .foregroundStyle(.white)
                                                .lineLimit(1)
                                            Text("\(String(car.year)) · \(car.trims.count) trims")
                                                .font(.system(size: 11).monospacedDigit())
                                                .foregroundStyle(.white.opacity(0.5))
                                        }
                                        .padding(.horizontal, 2)
                                    }
                                }
                                .buttonStyle(TactileScaleStyle())
                            }
                        }
                    }
                }

                // Empty Query -> 20 Vehicle Categories OR Selected Category Browser
                if store.searchQuery.trimmingCharacters(in: .whitespaces).isEmpty {
                    if let category = store.activeCategory {
                        categoryDetailGrid(category)
                    } else {
                        allCategoriesGrid
                    }
                } else if store.activeBrand == nil && !store.loadingDirectory && store.searchQuery.count >= 2 {
                    VStack(spacing: 12) {
                        Text("Look up \"\(store.searchQuery)\" across 400+ global brands.")
                            .font(.system(size: 13.5))
                            .foregroundStyle(.white.opacity(0.68))
                            .multilineTextAlignment(.center)
                        Button {
                            isSearchFocused = false
                            Task { await store.discoverQuery(store.searchQuery) }
                        } label: {
                            Label("Look Up \"\(store.searchQuery)\"", systemImage: "globe")
                                .font(.system(size: 13.5, weight: .semibold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 18)
                                .padding(.vertical, 10)
                                .background(Color.iosBlue, in: Capsule())
                        }
                        .buttonStyle(TactileScaleStyle())
                    }
                    .padding(22)
                    .frame(maxWidth: .infinity)
                    .background(Color.surfaceElevated, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 6)
            .padding(.bottom, 165)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private var allCategoriesGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Browse Categories")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Spacer()
                Text("\(VehicleCatalogData.categories.count) Vehicle Types")
                    .font(.system(size: 11.5))
                    .foregroundStyle(.white.opacity(0.45))
            }

            LazyVGrid(columns: twoColumns, spacing: 12) {
                ForEach(VehicleCatalogData.categories) { cat in
                    Button {
                        Haptics.shared.tap()
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                            store.activeCategory = cat
                        }
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("\(cat.models.count) MODELS")
                                .font(.system(size: 10, weight: .bold))
                                .tracking(0.6)
                                .foregroundStyle(.white.opacity(0.72))
                            Spacer()
                            Text(cat.label)
                                .font(.system(size: 15, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                                .lineLimit(2)
                                .multilineTextAlignment(.leading)
                            Text(cat.subtitle)
                                .font(.system(size: 11))
                                .foregroundStyle(.white.opacity(0.68))
                                .lineLimit(1)
                        }
                        .padding(13)
                        .frame(maxWidth: .infinity, minHeight: 98, alignment: .leading)
                        .background(
                            LinearGradient(
                                colors: cat.colors,
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            in: RoundedRectangle(cornerRadius: 15, style: .continuous)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 15, style: .continuous)
                                .strokeBorder(Color.white.opacity(0.1), lineWidth: 0.6)
                        )
                    }
                    .buttonStyle(TactileScaleStyle())
                }
            }
        }
    }

    private func categoryDetailGrid(_ cat: VehicleCategory) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Button {
                    Haptics.shared.selection()
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) {
                        store.activeCategory = nil
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 12, weight: .bold))
                        Text("All Categories")
                            .font(.system(size: 12.5, weight: .semibold))
                    }
                    .foregroundStyle(Color.iosBlue)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.surfaceElevated, in: Capsule())
                }
                .buttonStyle(TactileScaleStyle())

                Spacer()
                Text("Tap for years & trims")
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.45))
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(cat.label)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text(cat.subtitle)
                    .font(.system(size: 12.5))
                    .foregroundStyle(.white.opacity(0.55))
            }

            LazyVGrid(columns: twoColumns, spacing: 14) {
                ForEach(cat.models) { item in
                    Button {
                        Task { await store.discoverQuery(item.query) }
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            CachedCarImage(
                                urlString: item.thumbPath,
                                fallbackQuery: "\(item.make) \(item.model)",
                                size: .thumb,
                                cornerRadius: 12
                            )
                            .frame(height: 108)

                            VStack(alignment: .leading, spacing: 1) {
                                Text("\(item.make) \(item.model)")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(.white)
                                    .lineLimit(1)
                                Text(item.tag)
                                    .font(.system(size: 11))
                                    .foregroundStyle(.white.opacity(0.52))
                                    .lineLimit(1)
                            }
                            .padding(.horizontal, 2)
                        }
                    }
                    .buttonStyle(TactileScaleStyle())
                }
            }
        }
    }
}
