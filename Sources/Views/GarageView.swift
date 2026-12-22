import SwiftUI

struct GarageView: View {
    @Bindable var store: AppStore
    @State private var editingItemId: String?
    @State private var noteDraft: String = ""

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                if store.garageItems.isEmpty && store.savedComparisons.isEmpty {
                    emptyState
                } else {
                    if !store.garageItems.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("SAVED VEHICLES (\(store.garageItems.count))")
                                .font(.system(size: 11, weight: .bold))
                                .tracking(0.8)
                                .foregroundStyle(.white.opacity(0.45))

                            ForEach(store.garageItems) { item in
                                garageCard(item)
                            }
                        }
                    }

                    if !store.savedComparisons.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("SAVED COMPARISONS (\(store.savedComparisons.count))")
                                .font(.system(size: 11, weight: .bold))
                                .tracking(0.8)
                                .foregroundStyle(.white.opacity(0.45))

                            ForEach(store.savedComparisons) { comp in
                                HStack {
                                    Button {
                                        store.loadSavedComparison(comp)
                                    } label: {
                                        VStack(alignment: .leading, spacing: 3) {
                                            Text(comp.title)
                                                .font(.system(size: 14.5, weight: .bold))
                                                .foregroundStyle(.white)
                                                .lineLimit(1)
                                            Text("\(comp.entryKeys.count) vehicles · Tap to open")
                                                .font(.system(size: 11.5))
                                                .foregroundStyle(Color.iosBlue)
                                        }
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                    }
                                    .buttonStyle(.plain)

                                    Button {
                                        store.deleteSavedComparison(comp.id)
                                    } label: {
                                        Image(systemName: "trash")
                                            .font(.system(size: 14))
                                            .foregroundStyle(.white.opacity(0.45))
                                            .frame(width: 34, height: 34)
                                    }
                                }
                                .padding(14)
                                .background(Color.surfaceElevated, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 165)
        }
    }

    private func garageCard(_ item: GarageItem) -> some View {
        let matchedCar = store.cars.first(where: { $0.id == item.carId }) ?? item.cachedCar

        return VStack(alignment: .leading, spacing: 11) {
            HStack(spacing: 12) {
                Button {
                    if let car = matchedCar {
                        store.openCarDetail(car)
                    }
                } label: {
                    HStack(spacing: 12) {
                        CachedCarImage(
                            urlString: item.imageUrl ?? matchedCar?.imageUrl,
                            fallbackQuery: item.carTitle,
                            size: .thumb,
                            cornerRadius: 11
                        )
                        .frame(width: 82, height: 56)

                        VStack(alignment: .leading, spacing: 3) {
                            Text(item.carTitle)
                                .font(.system(size: 14.5, weight: .bold))
                                .foregroundStyle(.white)
                                .lineLimit(1)
                            Text(item.trimName)
                                .font(.system(size: 12.5, weight: .semibold))
                                .foregroundStyle(Color.iosBlue)
                                .lineLimit(1)
                        }
                        Spacer()
                    }
                }
                .buttonStyle(.plain)

                Button {
                    store.deleteGarageItem(item.id)
                } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 14))
                        .foregroundStyle(.white.opacity(0.45))
                        .frame(width: 34, height: 34)
                }
            }

            if editingItemId == item.id {
                HStack(spacing: 8) {
                    TextField("Add personal note (dealer, color, test drive…)", text: $noteDraft)
                        .font(.system(size: 13))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 8)
                        .background(Color.black.opacity(0.45), in: RoundedRectangle(cornerRadius: 10, style: .continuous))

                    Button("Save") {
                        store.updateGarageNotes(id: item.id, notes: noteDraft)
                        editingItemId = nil
                    }
                    .font(.system(size: 12.5, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.iosBlue, in: Capsule())
                }
            } else {
                Button {
                    Haptics.shared.tap()
                    noteDraft = item.notes
                    editingItemId = item.id
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "note.text")
                            .font(.system(size: 11.5))
                        Text(item.notes.isEmpty ? "Add a note…" : item.notes)
                            .font(.system(size: 12.5))
                            .lineLimit(2)
                    }
                    .foregroundStyle(item.notes.isEmpty ? .white.opacity(0.4) : .white.opacity(0.75))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(13)
        .background(Color.surfaceElevated, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            Image(systemName: "bookmark.circle.fill")
                .font(.system(size: 46))
                .foregroundStyle(Color.iosBlue)
            Text("Your Garage is Empty")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Text("Save favorite trims, write personal notes, and keep head-to-head comparisons right on your iPhone — works offline too.")
                .font(.system(size: 13.5))
                .foregroundStyle(.white.opacity(0.6))
                .multilineTextAlignment(.center)
            Button {
                store.switchTab(.home)
            } label: {
                Text("Explore Vehicles")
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
