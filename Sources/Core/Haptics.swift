import UIKit

@MainActor
final class Haptics {
    static let shared = Haptics()

    private let lightImpact = UIImpactFeedbackGenerator(style: .light)
    private let mediumImpact = UIImpactFeedbackGenerator(style: .medium)
    private let rigidImpact = UIImpactFeedbackGenerator(style: .rigid)
    private let softImpact = UIImpactFeedbackGenerator(style: .soft)
    private let selectionGen = UISelectionFeedbackGenerator()
    private let notificationGen = UINotificationFeedbackGenerator()

    private init() {
        prepareAll()
    }

    func prepareAll() {
        lightImpact.prepare()
        mediumImpact.prepare()
        rigidImpact.prepare()
        softImpact.prepare()
        selectionGen.prepare()
        notificationGen.prepare()
    }

    func tabSwitch() {
        lightImpact.impactOccurred(intensity: 0.72)
        lightImpact.prepare()
    }

    func selection() {
        selectionGen.selectionChanged()
        selectionGen.prepare()
    }

    func tap() {
        softImpact.impactOccurred(intensity: 0.78)
        softImpact.prepare()
    }

    func impactMedium() {
        mediumImpact.impactOccurred(intensity: 0.9)
        mediumImpact.prepare()
    }

    func rigid() {
        rigidImpact.impactOccurred(intensity: 0.85)
        rigidImpact.prepare()
    }

    func success() {
        notificationGen.notificationOccurred(.success)
        notificationGen.prepare()
    }

    func warning() {
        notificationGen.notificationOccurred(.warning)
        notificationGen.prepare()
    }

    func error() {
        notificationGen.notificationOccurred(.error)
        notificationGen.prepare()
    }
}
