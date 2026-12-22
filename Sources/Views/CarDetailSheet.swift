import SwiftUI

struct CarDetailSheet: View {
    let car: CarModel
    @Bindable var store: AppStore
    @Environment(\.dismiss) private var dismiss

    @State private var selectedTrimId: String = ""
    @State private var trimPhotoOverrides: [String: String] = [:]
    @State private var recalls: [RecallItem] = []
    @State private var loadingRecalls = true

    private var activeTrim: CarTrim {
        car.trims.first(where: { $0.id == selectedTrimId }) ?? car.sweetSpotTrim ?? car.trims[0]
    }

    private var baseTrim: CarTrim {
        car.trims.first ?? activeTrim
    }

    private var activePhotoUrl: String? {
        trimPhotoOverrides[activeTrim.id] ?? activeTrim.imageUrl ?? car.imageUrl
    }

    private var rivals: [CarModel] {
        car.rivals.compactMap { rid in store.cars.first(where: { $0.id == rid }) }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.surfaceDeep.ignoresSafeArea()

            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    heroHeader

                    VStack(alignment: .leading, spacing: 20) {
                        // Metadata + Source Badge
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 8) {
                                if let chassis = car.chassisCode, !chassis.isEmpty {
                                    Text(chassis)
                                        .font(.system(size: 11.5, weight: .semibold))
                                        .foregroundStyle(.white.opacity(0.82))
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 4)
                                        .background(Color.white.opacity(0.08), in: Capsule())
                                }
                                Text(activeTrim.engine)
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(.white.opacity(0.58))
                                    .lineLimit(1)
                            }

                            if let sourceLabel = car.sourceLabel {
                                HStack(spacing: 5) {
                                    Image(systemName: "checkmark.seal.fill")
                                        .font(.system(size: 12))
                                        .foregroundStyle(Color(hex: "#34D399"))
                                    Text(sourceLabel)
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundStyle(Color(hex: "#34D399"))
                                }
                            }
                        }

                        // Trim Selector Section
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("SELECT TRIM (\(car.trims.count))")
                                    .font(.system(size: 11, weight: .bold))
                                    .tracking(0.8)
                                    .foregroundStyle(.white.opacity(0.45))
                                Spacer()
                                if car.trims.count > 1 {
                                    Button {
                                        store.compareAllTrims(of: car)
                                    } label: {
                                        Label("Compare All", systemImage: "arrow.left.arrow.right")
                                            .font(.system(size: 12, weight: .semibold))
                                            .foregroundStyle(Color.iosBlue)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 10) {
                                    ForEach(car.trims) { t in
                                        let isSelected = t.id == activeTrim.id
                                        Button {
                                            guard selectedTrimId != t.id else { return }
                                            Haptics.shared.selection()
                                            withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                                                selectedTrimId = t.id
                                            }
                                        } label: {
                                            VStack(alignment: .leading, spacing: 4) {
                                                HStack(spacing: 5) {
                                                    Text(t.name)
                                                        .font(.system(size: 13.5, weight: .bold))
                                                        .foregroundStyle(isSelected ? .black : .white)
                                                        .lineLimit(1)
                                                    if t.sweetSpot {
                                                        Image(systemName: "sparkles")
                                                            .font(.system(size: 10.5, weight: .bold))
                                                            .foregroundStyle(isSelected ? Color.iosBlue : Color.yellow)
                                                    }
                                                }
                                                let hpStr = t.horsepower.map { "\($0) hp" } ?? t.powertrain
                                                Text("\(hpStr) · \(t.drivetrain) · \(t.formattedEconomy(units: store.units))")
                                                    .font(.system(size: 11.5).monospacedDigit())
                                                    .foregroundStyle(isSelected ? .black.opacity(0.65) : .white.opacity(0.52))
                                                    .lineLimit(1)
                                            }
                                            .padding(.horizontal, 14)
                                            .padding(.vertical, 11)
                                            .background(
                                                isSelected ? Color.white : Color.surfaceElevated,
                                                in: RoundedRectangle(cornerRadius: 15, style: .continuous)
                                            )
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 15, style: .continuous)
                                                    .strokeBorder(
                                                        isSelected ? Color.white : Color.white.opacity(0.08),
                                                        lineWidth: 0.8
                                                    )
                                            )
                                        }
                                        .buttonStyle(TactileScaleStyle())
                                    }
                                }
                            }
                        }

                        // Bento Spec Grid
                        bentoSpecGrid

                        // Upgrade Over Base Trim
                        if !activeTrim.upgradesOverBase.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                Label("Upgrades Over \(baseTrim.name)", systemImage: "arrow.up.right.circle.fill")
                                    .font(.system(size: 14, weight: .bold, design: .rounded))
                                    .foregroundStyle(Color.iosBlue)

                                VStack(alignment: .leading, spacing: 7) {
                                    ForEach(activeTrim.upgradesOverBase, id: \.self) { diff in
                                        HStack(alignment: .top, spacing: 8) {
                                            Image(systemName: "plus.circle.fill")
                                                .font(.system(size: 12))
                                                .foregroundStyle(Color(hex: "#34D399"))
                                                .padding(.top, 2)
                                            Text(diff)
                                                .font(.system(size: 13.5, weight: .medium))
                                                .foregroundStyle(.white.opacity(0.9))
                                        }
                                    }
                                }
                            }
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.iosBlue.opacity(0.1), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .strokeBorder(Color.iosBlue.opacity(0.28), lineWidth: 0.7)
                            )
                        }

                        // Trim Highlights
                        if !activeTrim.benefits.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("TRIM HIGHLIGHTS")
                                    .font(.system(size: 11, weight: .bold))
                                    .tracking(0.8)
                                    .foregroundStyle(.white.opacity(0.45))

                                VStack(alignment: .leading, spacing: 9) {
                                    ForEach(activeTrim.benefits, id: \.self) { b in
                                        HStack(alignment: .top, spacing: 9) {
                                            Image(systemName: "checkmark.circle.fill")
                                                .font(.system(size: 13))
                                                .foregroundStyle(Color.iosBlue)
                                                .padding(.top, 1.5)
                                            Text(b)
                                                .font(.system(size: 13.5))
                                                .foregroundStyle(.white.opacity(0.86))
                                        }
                                    }
                                }
                                .padding(16)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.surfaceElevated, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                            }
                        }

                        // Rivals Quick Compare
                        if !rivals.isEmpty {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("CROSS-MODEL RIVALS")
                                    .font(.system(size: 11, weight: .bold))
                                    .tracking(0.8)
                                    .foregroundStyle(.white.opacity(0.45))

                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 10) {
                                        ForEach(rivals) { rival in
                                            Button {
                                                store.compareWithRival(car: car, trim: activeTrim, rival: rival)
                                            } label: {
                                                HStack(spacing: 10) {
                                                    CachedCarImage(
                                                        urlString: rival.imageUrl,
                                                        fallbackQuery: "\(rival.year) \(rival.make) \(rival.model)",
                                                        size: .thumb,
                                                        cornerRadius: 10
                                                    )
                                                    .frame(width: 62, height: 42)

                                                    VStack(alignment: .leading, spacing: 2) {
                                                        Text("vs \(rival.make) \(rival.model)")
                                                            .font(.system(size: 13, weight: .semibold))
                                                            .foregroundStyle(.white)
                                                        Text("Compare head-to-head")
                                                            .font(.system(size: 11))
                                                            .foregroundStyle(Color.iosBlue)
                                                    }
                                                }
                                                .padding(9)
                                                .background(Color.surfaceElevated, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                            }
                                            .buttonStyle(TactileScaleStyle())
                                        }
                                    }
                                }
                            }
                        }

                        // NHTSA Safety Recalls
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Label("NHTSA Safety Recalls", systemImage: "exclamationmark.shield.fill")
                                    .font(.system(size: 13.5, weight: .bold))
                                    .foregroundStyle(.white.opacity(0.9))
                                Spacer()
                                if loadingRecalls {
                                    ProgressView().controlSize(.mini).tint(.white.opacity(0.6))
                                } else {
                                    Text(recalls.isEmpty ? "0 Open Recalls" : "\(recalls.count) Found")
                                        .font(.system(size: 11.5, weight: .semibold))
                                        .foregroundStyle(recalls.isEmpty ? Color(hex: "#34D399") : Color.orange)
                                }
                            }

                            if !loadingRecalls && !recalls.isEmpty {
                                ForEach(recalls.prefix(4)) { r in
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(r.component)
                                            .font(.system(size: 12.5, weight: .bold))
                                            .foregroundStyle(Color.orange)
                                        Text(r.summary)
                                            .font(.system(size: 12))
                                            .foregroundStyle(.white.opacity(0.72))
                                            .lineLimit(3)
                                    }
                                    .padding(12)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(Color.orange.opacity(0.1), in: RoundedRectangle(cornerRadius: 13, style: .continuous))
                                }
                            }
                        }
                        .padding(16)
                        .background(Color.surfaceElevated, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                    .padding(.horizontal, 18)
                }
                .padding(.bottom, 118)
            }

            // Sticky Bottom Action Bar
            stickyActionBar
        }
        .onAppear {
            if selectedTrimId.isEmpty {
                selectedTrimId = car.sweetSpotTrim?.id ?? car.trims.first?.id ?? ""
            }
        }
        .task(id: car.id) {
            loadingRecalls = true
            recalls = await TrimScoutAPI.fetchRecalls(make: car.make, model: car.model, year: car.year)
            loadingRecalls = false
        }
        .task(id: activeTrim.id) {
            // Fast path: if backend already resolved a verified /api/photo URL for this trim, never overwrite it!
            if let existing = activeTrim.imageUrl, existing.hasPrefix("/api/photo") {
                return
            }
            if trimPhotoOverrides[activeTrim.id] == nil,
               let fetched = await TrimScoutAPI.fetchTrimPhoto(
                year: car.year,
                make: car.make,
                model: car.model,
                trim: activeTrim.name
               ), !fetched.isEmpty {
                trimPhotoOverrides[activeTrim.id] = fetched
            }
        }
    }

    private var heroHeader: some View {
        ZStack(alignment: .bottomLeading) {
            CachedCarImage(
                urlString: activePhotoUrl,
                fallbackQuery: "\(car.year) \(car.make) \(car.model) \(activeTrim.name)",
                size: .hero,
                cornerRadius: 0,
                showScrim: true
            )
            .frame(height: 278)

            VStack(alignment: .leading) {
                HStack {
                    Text("\(String(car.year)) \(car.make)")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 5)
                        .background(.ultraThinMaterial, in: Capsule())

                    Spacer()

                    Button {
                        Haptics.shared.tap()
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 32, height: 32)
                            .background(.ultraThinMaterial, in: Circle())
                    }
                }
                .padding(.top, 14)

                Spacer()

                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(car.model)
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                        Text("\(activeTrim.name)  ·  \(activeTrim.drivetrain)  ·  \(activeTrim.powertrain)")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(.white.opacity(0.8))
                            .lineLimit(1)
                    }

                    Spacer()

                    if let src = car.sourceUrl, let url = URL(string: src) {
                        Link(destination: url) {
                            HStack(spacing: 4) {
                                Text("Specs")
                                Image(systemName: "arrow.up.right.square")
                            }
                            .font(.system(size: 11.5, weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 11)
                            .padding(.vertical, 6)
                            .background(.ultraThinMaterial, in: Capsule())
                        }
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 16)
        }
    }

    private var bentoSpecGrid: some View {
        let hpDelta = (activeTrim.horsepower ?? 0) - (baseTrim.horsepower ?? 0)
        let zeroDelta: Double = {
            guard let a = activeTrim.zeroToSixty, let b = baseTrim.zeroToSixty else { return 0 }
            return (a - b)
        }()

        return LazyVGrid(
            columns: [GridItem(.flexible(), spacing: 11), GridItem(.flexible(), spacing: 11)],
            spacing: 11
        ) {
            specTile(
                title: "OUTPUT",
                value: activeTrim.horsepower.map { "\($0) hp" } ?? "—",
                sub: activeTrim.torqueLbFt.map { "\($0) lb-ft" } ?? activeTrim.engine,
                delta: (activeTrim.id != baseTrim.id && hpDelta != 0) ? "\(hpDelta > 0 ? "+" : "")\(hpDelta) hp" : nil,
                positive: hpDelta > 0
            )

            specTile(
                title: "0–60 MPH",
                value: activeTrim.zeroToSixty.map { String(format: "%.1fs", $0) } ?? "—",
                sub: activeTrim.transmission,
                delta: (activeTrim.id != baseTrim.id && abs(zeroDelta) >= 0.1)
                    ? String(format: "%+.1fs", zeroDelta)
                    : nil,
                positive: zeroDelta < 0
            )

            specTile(
                title: "EFFICIENCY",
                value: activeTrim.formattedEconomy(units: store.units),
                sub: "\(activeTrim.powertrain) · \(activeTrim.drivetrain)",
                delta: nil,
                positive: true
            )

            specTile(
                title: "CARGO & WEIGHT",
                value: activeTrim.cargoCuFt.map { String(format: "%.1f cu ft", $0) }
                    ?? (activeTrim.curbWeightLb.map { "\($0) lb" } ?? "—"),
                sub: activeTrim.lengthCm.map { "Length \($0) cm" } ?? car.bodyStyle.capitalized,
                delta: nil,
                positive: true
            )
        }
    }

    private func specTile(title: String, value: String, sub: String, delta: String?, positive: Bool) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                    .font(.system(size: 10.5, weight: .bold))
                    .tracking(0.7)
                    .foregroundStyle(.white.opacity(0.45))
                Spacer()
                if let delta {
                    Text(delta)
                        .font(.system(size: 10.5, weight: .bold).monospacedDigit())
                        .foregroundStyle(positive ? Color(hex: "#34D399") : Color.orange)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(
                            (positive ? Color(hex: "#34D399") : Color.orange).opacity(0.15),
                            in: Capsule()
                        )
                }
            }

            Text(value)
                .font(.system(size: 23, weight: .bold, design: .rounded).monospacedDigit())
                .foregroundStyle(.white)
                .contentTransition(.numericText())
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            Text(sub)
                .font(.system(size: 11.5))
                .foregroundStyle(.white.opacity(0.55))
                .lineLimit(1)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.surfaceElevated, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(Color.white.opacity(0.06), lineWidth: 0.6)
        )
    }

    private var stickyActionBar: some View {
        let compared = store.isCompared(carId: car.id, trimId: activeTrim.id)
        let saved = store.isSavedInGarage(carId: car.id, trimId: activeTrim.id)

        return HStack(spacing: 10) {
            Button {
                store.toggleCompare(car: car, trim: activeTrim, photoUrl: activePhotoUrl)
            } label: {
                HStack(spacing: 7) {
                    Image(systemName: compared ? "checkmark" : "arrow.left.arrow.right")
                        .font(.system(size: 14, weight: .bold))
                    Text(compared ? "In Compare" : "Add to Compare")
                        .font(.system(size: 15, weight: .bold))
                }
                .foregroundStyle(compared ? .white : .black)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(compared ? Color.iosBlue : Color.white, in: Capsule())
            }
            .buttonStyle(TactileScaleStyle())

            Button {
                store.saveToGarage(car: car, trim: activeTrim, photoUrl: activePhotoUrl)
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: saved ? "bookmark.fill" : "bookmark")
                        .font(.system(size: 14, weight: .bold))
                    Text(saved ? "Saved" : "Save")
                        .font(.system(size: 15, weight: .bold))
                }
                .foregroundStyle(saved ? Color.iosBlue : .white)
                .padding(.horizontal, 20)
                .frame(height: 50)
                .background(Color.surfaceElevated, in: Capsule())
                .overlay(
                    Capsule().strokeBorder(
                        saved ? Color.iosBlue.opacity(0.5) : Color.white.opacity(0.14),
                        lineWidth: 0.8
                    )
                )
            }
            .buttonStyle(TactileScaleStyle())
        }
        .padding(.horizontal, 18)
        .padding(.top, 12)
        .padding(.bottom, 16)
        .background(
            LinearGradient(
                colors: [Color.surfaceDeep.opacity(0), Color.surfaceDeep.opacity(0.96), Color.surfaceDeep],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea(edges: .bottom)
        )
    }
}
