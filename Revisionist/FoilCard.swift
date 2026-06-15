//
//  FoilCard.swift
//  Revisionist
//
//  A rounded square with a Balatro-style holographic "foil" finish.
//  The sheen and specular highlight slide around based on tilt.
//

import SwiftUI

/// One item shown in the grid. `id` is stable so reordering animates cleanly.
struct CardItem: Identifiable, Equatable {
    let id = UUID()
    let symbol: String
    let base: Color
}

struct FoilCard: View {
    let item: CardItem
    /// Combined tilt (device motion + drag), each component ~-1...1.
    var tiltX: Double
    var tiltY: Double
    var isLifted: Bool

    private let corner: CGFloat = 24

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: corner, style: .continuous)
        let dx = CGFloat(tiltX)
        let dy = CGFloat(tiltY)

        ZStack {
            // 1. Base card.
            shape.fill(
                LinearGradient(
                    colors: [item.base.opacity(0.95), item.base.opacity(0.55)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )

            // 2. Symbol (item.symbol is an SF Symbol name).
            Image(systemName: item.symbol)
                .font(.system(size: 46, weight: .heavy))
                .foregroundStyle(.white.opacity(0.92))
                .shadow(color: .black.opacity(0.25), radius: 2, y: 1)

            // 3. Holographic rainbow sheen. The gradient slides with tilt, and
            //    a tilt-driven hue rotation makes the colors shift like real foil.
            shape.fill(
                LinearGradient(
                    colors: [.pink, .purple, .blue, .cyan, .green, .yellow, .pink],
                    startPoint: UnitPoint(x: -0.3 + dx * 0.5, y: -0.3 + dy * 0.5),
                    endPoint: UnitPoint(x: 1.3 + dx * 0.5, y: 1.3 + dy * 0.5)
                )
            )
            .hueRotation(.degrees(Double(dx + dy) * 120))
            .blendMode(.overlay)
            .opacity(0.55)

            // 4. A second, finer diagonal band for that oily holo depth.
            shape.fill(
                LinearGradient(
                    colors: [.clear, .white.opacity(0.5), .clear, .cyan.opacity(0.4), .clear],
                    startPoint: UnitPoint(x: dx * 0.8, y: 0),
                    endPoint: UnitPoint(x: 1 + dx * 0.8, y: 1)
                )
            )
            .blendMode(.plusLighter)
            .opacity(0.6)

            // 5. Moving specular gleam — the bright spot that tracks your tilt.
            shape.fill(
                RadialGradient(
                    colors: [.white.opacity(0.85), .white.opacity(0.1), .clear],
                    center: UnitPoint(x: 0.5 + dx * 0.6, y: 0.5 + dy * 0.6),
                    startRadius: 0,
                    endRadius: 150
                )
            )
            .blendMode(.plusLighter)
            .opacity(0.5)
        }
        .clipShape(shape)
        .overlay(
            shape.strokeBorder(.white.opacity(0.18), lineWidth: 1)
        )
        .shadow(
            color: .black.opacity(isLifted ? 0.35 : 0.18),
            radius: isLifted ? 18 : 6,
            y: isLifted ? 12 : 4
        )
    }
}

#Preview {
    ZStack {
        Color(white: 0.05).ignoresSafeArea()
        FoilCard(
            item: CardItem(symbol: "star.fill", base: .indigo),
            tiltX: 0.3,
            tiltY: -0.2,
            isLifted: false
        )
        .frame(width: 160, height: 160)
    }
    .preferredColorScheme(.dark)
}
