import AppDimensDynamic
import SwiftUI

/// Replaces the window that a screen resolves its values against, to try other devices on this one.
@MainActor
final class WindowSimulator: ObservableObject {
    /// `nil` is the real window.
    @Published var window: SampleWindow?
    /// `nil` is the Dynamic Type setting of the device.
    @Published var fontScale: Double?

    func configuration(for real: DimensConfiguration) -> DimensConfiguration {
        let base = window?.configuration ?? real
        return base.with(fontScale: fontScale ?? real.fontScale)
    }
}
