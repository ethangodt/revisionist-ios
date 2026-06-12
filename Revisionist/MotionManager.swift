//
//  MotionManager.swift
//  Revisionist
//
//  Publishes device tilt so the foil cards can gleam as you move the phone.
//

import SwiftUI
import Combine
import CoreMotion

/// Reads the device's attitude (tilt) and exposes it as two normalized
/// values in roughly -1...1. The foil effect uses these to slide its
/// rainbow sheen and specular highlight around as you tilt the phone.
@MainActor
final class MotionManager: ObservableObject {
    private let manager = CMMotionManager()

    /// Left/right tilt, normalized to about -1...1.
    @Published var tiltX: Double = 0
    /// Front/back tilt, normalized to about -1...1.
    @Published var tiltY: Double = 0

    init() {
        start()
    }

    private func start() {
        guard manager.isDeviceMotionAvailable else { return }
        manager.deviceMotionUpdateInterval = 1.0 / 60.0
        manager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
            guard let self, let attitude = motion?.attitude else { return }

            // Radians -> normalized. ~35° of tilt maps to the full range.
            let maxTilt = 0.6
            let targetX = (attitude.roll / maxTilt).clamped(to: -1...1)
            let targetY = (attitude.pitch / maxTilt).clamped(to: -1...1)

            // Light smoothing so the gleam glides instead of jittering.
            self.tiltX += (targetX - self.tiltX) * 0.15
            self.tiltY += (targetY - self.tiltY) * 0.15
        }
    }

    deinit {
        manager.stopDeviceMotionUpdates()
    }
}

extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}
