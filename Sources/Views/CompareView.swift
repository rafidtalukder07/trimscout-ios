import SwiftUI

struct CompareView: View {
    @Bindable var store: AppStore
    @State private var differencesOnly = false

    private var shareSummaryText: String {
        let lines = store.compareEntries.map { e in
            let hp = e.trim.horsepower.map { "\($0) hp" } ?? "—"
            let zero = e.trim.zeroToSixty.map { String(format: "%.1fs 0-60", $0) } ?? "—"
            return "• \(e.car.year) \(e.car.make) \(e.car.model) \(e.trim.name): \(hp), \(zero), \(e.trim.drivetrain), \(e.trim.formattedEconomy(units: store.units))"
        }
        return "TrimScout Comparison:\n" + lines.joined(separator: "\n")
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                if store.compareEntries.isEmpty {
                    emptyState
                } else {
                    // Header Controls
                    HStack(spacing: 10) {
                        Button {
                            Haptics.shared.selection()
                            withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) {
                                differencesOnly.toggle()
                            }
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: differencesOnly ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 13))
                                Text("Differences Only")
                                    .font(.system(size: 12.5, weight: .semibold))
                            }
                            .foregroundStyle(differencesOnly ? .white : .white.opacity(0.78))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(
                                differencesOnly ? Color.iosBlue : Color.surfaceElevated,
                                in: Capsule()
                            )
                        }
                        .buttonStyle(TactileScaleStyle())

                        Spacer()

                        if store.compareEntries.count >= 2 {
                            Button {
                                store.saveCurrentComparison()
                            } label: {
                                Image(systemName: "bookmark.fill")
                                    .font(.system(size: 13.5))
                                    .foregroundStyle(.white)
                                    .frame(width: 34, height: 34)
                                    .background(Color.surfaceElevated, in: Circle())
                            }
                            .buttonStyle(TactileScaleStyle())

                            ShareLink(item: shareSummaryText) {
                                Image(systemName: "square.and.arrow.up")
                                    .font(.system(size: 13.5))
                                    .foregroundStyle(.white)
                                    .frame(width: 34, height: 34)
                                    .background(Color.surfaceElevated, in: Circle())
                            }
                        }

                        Button {
                            store.clearCompare()
                        } label: {
                            Text("Clear")
                                .font(.system(size: 12.5, weight: .semibold))
                                .foregroundStyle(Color(hex: "#FB7185"))
                                .padding(.horizontal, 11)
                                .padding(.vertical, 7)
                                .background(Color.red.opacity(0.14), in: Capsule())
                        }
                        .buttonStyle(TactileScaleStyle())
                    }

                    // Vehicle Cards Strip
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(store.compareEntries) { entry in
                                VStack(alignment: .leading, spacing: 8) {
                                    ZStack(alignment: .topTrailing) {
                                        CachedCarImage(
                                            urlString: entry.photoUrl ?? entry.car.imageUrl,
                                            fallbackQuery: "\(entry.car.year) \(entry.car.make) \(entry.car.model)",
                                            size: .thumb,
                                            cornerRadius: 13
                                        )
                                        .frame(width: 170, height: 108)

                                        Button {
                                            store.removeCompareEntry(entry.key)
                                        } label: {
                                            Image(systemName: "xmark")
                                                .font(.system(size: 10, weight: .bold))
                                                .foregroundStyle(.white)
                                                .frame(width: 24, height: 24)
                                                .background(.ultraThinMaterial, in: Circle())
                                        }
                                        .padding(6)
                                    }

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("\(String(entry.car.year)) \(entry.car.make)")
                                            .font(.system(size: 11, weight: .semibold))
                                            .foregroundStyle(.white.opacity(0.55))
                                        Text(entry.car.model)
                                            .font(.system(size: 15, weight: .bold, design: .rounded))
                                            .foregroundStyle(.white)
                                            .lineLimit(1)
                                        Text(entry.trim.name)
                                            .font(.system(size: 12, weight: .medium))
                                            .foregroundStyle(Color.iosBlue)
                                            .lineLimit(1)
                                    }
                                }
                                .frame(width: 170)
                                .padding(10)
                                .background(Color.surfaceElevated, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                            }
                        }
                    }

                    // 5-Axis Capability Radar
                    if store.compareEntries.count >= 2 {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("CAPABILITY RADAR")
                                .font(.system(size: 11, weight: .bold))
                                .tracking(0.8)
                                .foregroundStyle(.white.opacity(0.45))
                            SpecRadarView(entries: store.compareEntries)
                        }
                        .padding(16)
                        .background(Color.surfaceElevated, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    }

                    // Spec Comparison Table with Auto-Winners
                    VStack(alignment: .leading, spacing: 10) {
                        Text("SIDE-BY-SIDE NUMBERS")
                            .font(.system(size: 11, weight: .bold))
                            .tracking(0.8)
                            .foregroundStyle(.white.opacity(0.45))

                        VStack(spacing: 1) {
                            compareRow(
                                label: "Horsepower",
                                values: store.compareEntries.map { $0.trim.horsepower.map { "\($0) hp" } ?? "—" },
                                winnerIndex: bestIndex(store.compareEntries.map(\.trim.horsepower), higherIsBetter: true)
                            )
                            compareRow(
                                label: "Torque",
                                values: store.compareEntries.map { $0.trim.torqueLbFt.map { "\($0) lb-ft" } ?? "—" },
                                winnerIndex: bestIndex(store.compareEntries.map(\.trim.torqueLbFt), higherIsBetter: true)
                            )
                            compareRow(
                                label: "0–60 mph",
                                values: store.compareEntries.map { $0.trim.zeroToSixty.map { String(format: "%.1fs", $0) } ?? "—" },
                                winnerIndex: bestIndexDouble(store.compareEntries.map(\.trim.zeroToSixty), higherIsBetter: false)
                            )
                            compareRow(
                                label: store.units == .metric ? "Fuel (L/100)" : "Combined MPG",
                                values: store.compareEntries.map { $0.trim.formattedEconomy(units: store.units) },
                                winnerIndex: store.units == .metric
                                    ? bestIndexDouble(store.compareEntries.map(\.trim.lPer100Km), higherIsBetter: false)
                                    : bestIndex(store.compareEntries.map(\.trim.mpgCombined), higherIsBetter: true)
                            )
                            compareRow(
                                label: "Drivetrain",
                                values: store.compareEntries.map(\.trim.drivetrain),
                                winnerIndex: nil
                            )
                            compareRow(
                                label: "Powertrain",
                                values: store.compareEntries.map(\.trim.powertrain),
                                winnerIndex: nil
                            )
                            compareRow(
                                label: "Transmission",
                                values: store.compareEntries.map(\.trim.transmission),
                                winnerIndex: nil
                            )
                            compareRow(
                                label: "Cargo Space",
                                values: store.compareEntries.map { $0.trim.cargoCuFt.map { String(format: "%.1f cu ft", $0) } ?? "—" },
                                winnerIndex: bestIndexDouble(store.compareEntries.map(\.trim.cargoCuFt), higherIsBetter: true)
                            )
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }

                    // Garage Fit Footprint Bars
                    if store.compareEntries.contains(where: { $0.trim.lengthCm != nil }) {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("GARAGE FIT FOOTPRINT")
                                .font(.system(size: 11, weight: .bold))
                                .tracking(0.8)
                                .foregroundStyle(.white.opacity(0.45))

                            let maxLen = Double(store.compareEntries.compactMap(\.trim.lengthCm).max() ?? 520)
                            ForEach(store.compareEntries) { entry in
                                if let len = entry.trim.lengthCm {
                                    VStack(alignment: .leading, spacing: 5) {
                                        HStack {
                                            Text("\(entry.car.model) \(entry.trim.name)")
                                                .font(.system(size: 12.5, weight: .semibold))
                                                .foregroundStyle(.white)
                                                .lineLimit(1)
                                            Spacer()
                                            Text("\(len) cm long" + (entry.trim.widthCm.map { " · \($0) cm wide" } ?? ""))
                                                .font(.system(size: 11.5).monospacedDigit())
                                                .foregroundStyle(.white.opacity(0.6))
                                        }
                                        GeometryReader { geo in
                                            ZStack(alignment: .leading) {
                                                Capsule().fill(Color.white.opacity(0.08))
                                                Capsule()
                                                    .fill(Color.iosBlue)
                                                    .frame(width: max(20, geo.size.width * CGFloat(Double(len) / max(1, maxLen))))
                                            }
                                        }
                                        .frame(height: 8)
                                    }
                                }
                            }
                        }
                        .padding(16)
                        .background(Color.surfaceElevated, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 165)
        }
    }

    @ViewBuilder
    private func compareRow(label: String, values: [String], winnerIndex: Int?) -> some View {
        let allSame = Set(values).count <= 1
        if !differencesOnly || !allSame {
            VStack(alignment: .leading, spacing: 8) {
                Text(label.uppercased())
                    .font(.system(size: 10.5, weight: .bold))
                    .tracking(0.6)
                    .foregroundStyle(.white.opacity(0.45))

                HStack(spacing: 8) {
                    ForEach(Array(values.enumerated()), id: \.offset) { idx, val in
                        let isWinner = winnerIndex == idx && values.count > 1
                        HStack(spacing: 4) {
                            if isWinner {
                                Image(systemName: "crown.fill")
                                    .font(.system(size: 10))
                                    .foregroundStyle(Color.yellow)
                            }
                            Text(val)
                                .font(.system(size: 13.5, weight: isWinner ? .bold : .medium).monospacedDigit())
                                .foregroundStyle(isWinner ? Color(hex: "#34D399") : .white)
                                .lineLimit(2)
                                .minimumScaleFactor(0.8)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .padding(14)
            .background(Color.surfaceElevated)
        }
    }

    private func bestIndex(_ vals: [Int?], higherIsBetter: Bool) -> Int? {
        let valid = vals.enumerated().compactMap { i, v in v.map { (i, $0) } }
        guard valid.count >= 2 else { return nil }
        let distinct = Set(valid.map(\.1))
        guard distinct.count > 1 else { return nil }
        return higherIsBetter ? valid.max(by: { $0.1 < $1.1 })?.0 : valid.min(by: { $0.1 < $1.1 })?.0
    }

    private func bestIndexDouble(_ vals: [Double?], higherIsBetter: Bool) -> Int? {
        let valid = vals.enumerated().compactMap { i, v in v.map { (i, $0) } }
        guard valid.count >= 2 else { return nil }
        let distinct = Set(valid.map(\.1))
        guard distinct.count > 1 else { return nil }
        return higherIsBetter ? valid.max(by: { $0.1 < $1.1 })?.0 : valid.min(by: { $0.1 < $1.1 })?.0
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            Image(systemName: "arrow.left.arrow.right.circle.fill")
                .font(.system(size: 46))
                .foregroundStyle(Color.iosBlue)
            Text("Compare Trims or Rivals")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Text("Pick up to 4 trims from the same model or head-to-head rivals to see numeric upgrades, winner badges, and capability radar.")
                .font(.system(size: 13.5))
                .foregroundStyle(.white.opacity(0.6))
                .multilineTextAlignment(.center)
            Button {
                store.switchTab(.search)
            } label: {
                Text("Browse Vehicles")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 22)
                    .padding(.vertical, 12)
                    .background(Color.iosBlue, in: Capsule())
            }
            .buttonStyle(TactileScaleStyle())
            .padding(.top, 4)
        }
        .padding(28)
        .frame(maxWidth: .infinity)
        .background(Color.surfaceElevated, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .padding(.top, 24)
    }
}
