import SwiftUI

struct TactileScaleStyle: ButtonStyle {
    var scale: CGFloat = 0.965

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1.0)
            .animation(.spring(response: 0.24, dampingFraction: 0.78), value: configuration.isPressed)
    }
}

struct ContentView: View {
    @Bindable var store: AppStore
    @Namespace private var dockNamespace

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.black.ignoresSafeArea()

            VStack(spacing: 0) {
                headerBar

                // Tab Viewport
                ZStack {
                    switch store.activeTab {
                    case .home:
                        HomeView(store: store)
                            .transition(.opacity)
                    case .compare:
                        CompareView(store: store)
                            .transition(.opacity)
                    case .brands:
                        BrandsView(store: store)
                            .transition(.opacity)
                    case .garage:
                        GarageView(store: store)
                            .transition(.opacity)
                    case .search:
                        SearchView(store: store)
                            .transition(.opacity)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

            // Iconic iOS 26 Apple Music Dual-Glass Floating Bottom Stack
            floatingBottomStack
                .padding(.horizontal, 14)
                .padding(.bottom, 6)

            // Live Lookup Progress Overlay
            if let label = store.discoveringLabel {
                discoverOverlay(label: label)
                    .transition(.opacity.combined(with: .scale(scale: 0.96)))
                    .zIndex(40)
            }

            // Floating Dynamic Toast
            if let toast = store.toastMessage {
                VStack {
                    Text(toast)
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 9)
                        .background(.ultraThinMaterial, in: Capsule())
                        .overlay(
                            Capsule()
                                .strokeBorder(Color.white.opacity(0.18), lineWidth: 0.7)
                        )
                        .shadow(color: .black.opacity(0.55), radius: 18, y: 8)
                        .padding(.top, 8)
                    Spacer()
                }
                .transition(.move(edge: .top).combined(with: .opacity))
                .allowsHitTesting(false)
                .zIndex(50)
            }
        }
        .sheet(item: $store.selectedCar) { car in
            CarDetailSheet(car: car, store: store)
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
                .presentationBackground(Color.surfaceDeep)
        }
        .sheet(item: $store.genPicker) { ctx in
            GenerationPickerSheet(context: ctx, store: store)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
                .presentationBackground(Color.surfaceDeep)
        }
        .sheet(isPresented: $store.vinModalOpen) {
            VinDecoderSheet(store: store)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(30)
                .presentationBackground(Color.surfaceDeep)
        }
    }

    // MARK: - Large Apple Music Header
    private var headerBar: some View {
        HStack(alignment: .center, spacing: 12) {
            Text(store.activeTab.title)
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .tracking(-0.5)
                .contentTransition(.numericText())

            Spacer()

            Button {
                store.toggleUnits()
            } label: {
                Text(store.units.toggleLabel)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.85))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.surfaceElevated, in: Capsule())
                    .overlay(Capsule().strokeBorder(Color.white.opacity(0.12), lineWidth: 0.6))
            }
            .buttonStyle(TactileScaleStyle())

            Button {
                Haptics.shared.tap()
                store.vinModalOpen = true
            } label: {
                Image(systemName: "barcode.viewfinder")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Color.iosBlue)
                    .frame(width: 34, height: 34)
                    .background(Color.surfaceElevated, in: Circle())
                    .overlay(Circle().strokeBorder(Color.white.opacity(0.12), lineWidth: 0.6))
            }
            .buttonStyle(TactileScaleStyle())
        }
        .padding(.horizontal, 18)
        .padding(.top, 8)
        .padding(.bottom, 6)
        .background(Color.black)
    }

    // MARK: - Dual Liquid Glass Bottom Stack
    private var floatingBottomStack: some View {
        VStack(spacing: 8) {
            // 1. Floating Compare Mini-Pill
            Button {
                store.switchTab(store.compareEntries.isEmpty ? .search : .compare)
            } label: {
                HStack(spacing: 11) {
                    if let first = store.compareEntries.first {
                        CachedCarImage(
                            urlString: first.photoUrl ?? first.car.imageUrl,
                            fallbackQuery: "\(first.car.year) \(first.car.make) \(first.car.model)",
                            size: .thumb,
                            cornerRadius: 10
                        )
                        .frame(width: 38, height: 38)
                    } else {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(Color.white.opacity(0.1))
                            Image(systemName: "car.fill")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(.white.opacity(0.6))
                        }
                        .frame(width: 38, height: 38)
                    }

                    VStack(alignment: .leading, spacing: 1) {
                        Text(miniPillTitle)
                            .font(.system(size: 13.5, weight: .semibold))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                        if !store.compareEntries.isEmpty {
                            Text("Tap to compare specs side-by-side")
                                .font(.system(size: 11))
                                .foregroundStyle(.white.opacity(0.55))
                                .lineLimit(1)
                        }
                    }

                    Spacer()

                    Image(systemName: store.compareEntries.isEmpty ? "plus" : "arrow.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.85))
                        .frame(width: 32, height: 32)
                        .background(
                            Circle()
                                .fill(store.compareEntries.isEmpty ? Color.clear : Color.white.opacity(0.12))
                        )
                }
                .padding(.horizontal, 9)
                .frame(height: 54)
                .background(.ultraThinMaterial, in: Capsule())
                .overlay(
                    Capsule()
                        .strokeBorder(
                            LinearGradient(
                                colors: [Color.white.opacity(0.22), Color.white.opacity(0.06)],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 0.75
                        )
                )
                .shadow(color: .black.opacity(0.55), radius: 22, y: 10)
            }
            .buttonStyle(TactileScaleStyle(scale: 0.985))

            // 2. Floating 5-Tab Liquid Glass Dock
            HStack(spacing: 0) {
                ForEach(MainTab.allCases) { tab in
                    let isActive = store.activeTab == tab
                    let badge = tab == .compare
                        ? store.compareEntries.count
                        : (tab == .garage ? store.garageItems.count : 0)

                    Button {
                        store.switchTab(tab)
                    } label: {
                        VStack(spacing: 3) {
                            ZStack(alignment: .topTrailing) {
                                Image(systemName: tab.symbol)
                                    .font(.system(size: 18, weight: isActive ? .bold : .medium))
                                    .symbolEffect(.bounce, value: isActive)

                                if badge > 0 {
                                    Text("\(badge)")
                                        .font(.system(size: 9, weight: .bold).monospacedDigit())
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 4.5)
                                        .frame(minWidth: 15, minHeight: 15)
                                        .background(Color.iosBlue, in: Capsule())
                                        .offset(x: 9, y: -5)
                                }
                            }
                            Text(tab.title)
                                .font(.system(size: 10, weight: isActive ? .semibold : .medium))
                        }
                        .foregroundStyle(isActive ? Color.iosBlue : Color.white.opacity(0.88))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 7)
                        .background {
                            if isActive {
                                Capsule()
                                    .fill(Color.white.opacity(0.14))
                                    .matchedGeometryEffect(id: "activeTabPill", in: dockNamespace)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(5)
            .background(.ultraThinMaterial, in: Capsule())
            .overlay(
                Capsule()
                    .strokeBorder(
                        LinearGradient(
                            colors: [Color.white.opacity(0.24), Color.white.opacity(0.07)],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 0.8
                    )
            )
            .shadow(color: .black.opacity(0.65), radius: 26, y: 12)
        }
        .frame(maxWidth: 430)
    }

    private var miniPillTitle: String {
        switch store.compareEntries.count {
        case 0:
            return "Not Comparing"
        case 1:
            return "\(store.compareEntries[0].car.model) · Add 1 more"
        default:
            let names = store.compareEntries.prefix(2).map(\.car.model).joined(separator: " vs ")
            return "\(store.compareEntries.count) Cars · \(names)"
        }
    }

    private func discoverOverlay(label: String) -> some View {
        ZStack {
            Color.black.opacity(0.72).ignoresSafeArea()
            VStack(spacing: 12) {
                ProgressView()
                    .controlSize(.large)
                    .tint(.iosBlue)
                Text("Looking Up Online…")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text("Fetching verified trims & specs for \(label)")
                    .font(.system(size: 12.5))
                    .foregroundStyle(.white.opacity(0.65))
                    .multilineTextAlignment(.center)
            }
            .padding(24)
            .frame(maxWidth: 280)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.16), lineWidth: 0.8)
            )
        }
    }
}
