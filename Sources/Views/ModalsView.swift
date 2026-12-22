import SwiftUI

struct GenerationPickerSheet: View {
    let context: GenerationPickerContext
    @Bindable var store: AppStore
    @Environment(\.dismiss) private var dismiss

    @State private var yearFilter: String = ""

    private var filteredGenerations: [DirectoryGeneration] {
        let q = yearFilter.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return context.generations }
        if let yearNum = Int(q), yearNum >= 1950 && yearNum <= 2030 {
            return context.generations.filter { g in
                if let start = g.startYear {
                    return start <= yearNum && (g.endYear == nil || yearNum <= g.endYear!)
                }
                return g.yearRange.contains(q)
            }
        }
        return context.generations.filter { g in
            "\(g.label) \(g.yearRange) \(g.bodyType)".lowercased().contains(q)
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Year filter input
                HStack(spacing: 8) {
                    Image(systemName: "calendar")
                        .font(.system(size: 14))
                        .foregroundStyle(.white.opacity(0.45))
                    TextField("Filter by year (e.g. 2019, 2024)…", text: $yearFilter)
                        .font(.system(size: 14.5))
                        .foregroundStyle(.white)
                        .keyboardType(.numbersAndPunctuation)
                }
                .padding(.horizontal, 13)
                .frame(height: 42)
                .background(Color.surfaceElevated, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .padding(.horizontal, 18)
                .padding(.bottom, 12)

                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: 14) {
                        ForEach(filteredGenerations) { gen in
                            Button {
                                Task {
                                    await store.discoverGeneration(
                                        brandName: context.brandName,
                                        modelName: context.modelName,
                                        gen: gen,
                                        yearFilter: yearFilter
                                    )
                                }
                            } label: {
                                VStack(alignment: .leading, spacing: 0) {
                                    ZStack(alignment: .topLeading) {
                                        CachedCarImage(
                                            urlString: gen.imageUrl,
                                            fallbackQuery: "\(gen.startYear.map(String.init) ?? "") \(context.brandName) \(gen.label)",
                                            size: .thumb,
                                            cornerRadius: 0
                                        )
                                        .frame(height: 185)

                                        if !gen.yearRange.isEmpty {
                                            Text(gen.yearRange)
                                                .font(.system(size: 12, weight: .bold).monospacedDigit())
                                                .foregroundStyle(.white)
                                                .padding(.horizontal, 10)
                                                .padding(.vertical, 5)
                                                .background(.ultraThinMaterial, in: Capsule())
                                                .padding(10)
                                        }
                                    }

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(gen.label)
                                            .font(.system(size: 16, weight: .bold, design: .rounded))
                                            .foregroundStyle(.white)
                                            .lineLimit(1)
                                        HStack {
                                            Text(gen.bodyType.isEmpty ? "All Trims" : gen.bodyType)
                                                .font(.system(size: 12.5))
                                                .foregroundStyle(.white.opacity(0.55))
                                            Spacer()
                                            if !gen.powerRange.isEmpty {
                                                Text(gen.powerRange)
                                                    .font(.system(size: 12.5, weight: .semibold).monospacedDigit())
                                                    .foregroundStyle(Color.iosBlue)
                                            }
                                        }
                                    }
                                    .padding(14)
                                }
                                .background(Color.surfaceElevated, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                                        .strokeBorder(Color.white.opacity(0.08), lineWidth: 0.6)
                                )
                            }
                            .buttonStyle(TactileScaleStyle())
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.bottom, 30)
                }
            }
            .background(Color.surfaceDeep.ignoresSafeArea())
            .navigationTitle("\(context.brandName) \(context.modelName)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") {
                        Haptics.shared.tap()
                        dismiss()
                    }
                    .foregroundStyle(Color.iosBlue)
                }
            }
        }
    }
}

struct VinDecoderSheet: View {
    @Bindable var store: AppStore
    @Environment(\.dismiss) private var dismiss

    @State private var vinText: String = ""
    @State private var loading = false
    @State private var errorMsg: String?

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Text("Paste any 17-character VIN to decode the exact model year, generation, and verified trims.")
                    .font(.system(size: 13.5))
                    .foregroundStyle(.white.opacity(0.65))

                TextField("e.g. 2T3P1RFV8RC412345", text: $vinText)
                    .font(.system(size: 16, weight: .semibold, design: .monospaced))
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .foregroundStyle(.white)
                    .padding(14)
                    .background(Color.black.opacity(0.5), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.14), lineWidth: 0.8)
                    )

                if let errorMsg {
                    Text(errorMsg)
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundStyle(Color(hex: "#FDA4AF"))
                }

                Button {
                    Task { await decodeNow() }
                } label: {
                    HStack {
                        if loading {
                            ProgressView().controlSize(.small).tint(.white)
                        }
                        Text(loading ? "Decoding VIN…" : "Decode Vehicle")
                            .font(.system(size: 15, weight: .bold))
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(
                        vinText.trimmingCharacters(in: .whitespaces).count >= 11 ? Color.iosBlue : Color.iosBlue.opacity(0.35),
                        in: Capsule()
                    )
                }
                .disabled(loading || vinText.trimmingCharacters(in: .whitespaces).count < 11)
                .buttonStyle(TactileScaleStyle())

                Spacer()
            }
            .padding(20)
            .background(Color.surfaceDeep.ignoresSafeArea())
            .navigationTitle("VIN Decoder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Color.iosBlue)
                }
            }
        }
    }

    private func decodeNow() async {
        loading = true
        errorMsg = nil
        Haptics.shared.tap()
        do {
            let car = try await TrimScoutAPI.decodeVIN(vinText)
            Haptics.shared.success()
            store.cars = [car] + store.cars.filter { $0.id != car.id }
            dismiss()
            store.openCarDetail(car)
            store.showToast("Decoded \(car.year) \(car.make) \(car.model)")
        } catch {
            Haptics.shared.error()
            errorMsg = error.localizedDescription
        }
        loading = false
    }
}
