//
//  FoilGrid.swift
//  Revisionist
//
//  A drag-to-reorder grid of foil cards. Cards are laid out manually in a
//  ZStack (rather than LazyVGrid) so the dragged card stays a *live* view —
//  the foil keeps gleaming while you move it. A system drag would freeze it
//  to a static snapshot.
//

import SwiftUI

struct FoilGrid: View {
    @StateObject private var motion = MotionManager()
    @State private var items: [CardItem] = FoilGrid.makeItems()

    // Active drag state.
    @State private var draggingID: UUID?
    @State private var dragLocation: CGPoint = .zero
    @State private var dragTilt: CGSize = .zero

    private let columns = 3
    private let spacing: CGFloat = 16
    private let gridSpace = "grid"

    var body: some View {
        GeometryReader { proxy in
            let cardSize = (proxy.size.width - spacing * CGFloat(columns - 1))
                / CGFloat(columns)
            let rows = Int(ceil(Double(items.count) / Double(columns)))
            let gridHeight = CGFloat(rows) * cardSize
                + CGFloat(max(0, rows - 1)) * spacing

            ZStack(alignment: .topLeading) {
                ForEach(items) { item in
                    let index = items.firstIndex(of: item) ?? 0
                    let isDragging = item.id == draggingID

                    FoilCard(
                        item: item,
                        tiltX: motion.tiltX + (isDragging ? Double(dragTilt.width) : 0),
                        tiltY: motion.tiltY + (isDragging ? Double(dragTilt.height) : 0),
                        isLifted: isDragging
                    )
                    .frame(width: cardSize, height: cardSize)
                    .scaleEffect(isDragging ? 1.12 : 1)
                    .position(
                        isDragging
                            ? dragLocation
                            : slotCenter(for: index, cardSize: cardSize)
                    )
                    .zIndex(isDragging ? 1 : 0)
                    .animation(.spring(response: 0.32, dampingFraction: 0.72),
                               value: items)
                    .gesture(
                        dragGesture(for: item, cardSize: cardSize)
                    )
                }
            }
            .frame(width: proxy.size.width, height: gridHeight, alignment: .topLeading)
            .coordinateSpace(name: gridSpace)
        }
        .padding(spacing)
    }

    // MARK: - Layout

    private func slotCenter(for index: Int, cardSize: CGFloat) -> CGPoint {
        let row = index / columns
        let col = index % columns
        let stride = cardSize + spacing
        return CGPoint(
            x: CGFloat(col) * stride + cardSize / 2,
            y: CGFloat(row) * stride + cardSize / 2
        )
    }

    /// Which slot index a point falls into, clamped to the valid range.
    private func index(at point: CGPoint, cardSize: CGFloat) -> Int {
        let stride = cardSize + spacing
        let col = Int((point.x / stride).rounded(.down)).clamped(to: 0...(columns - 1))
        let row = Int((point.y / stride).rounded(.down)).clamped(to: 0...Int.max)
        return (row * columns + col).clamped(to: 0...(items.count - 1))
    }

    // MARK: - Drag

    private func dragGesture(for item: CardItem, cardSize: CGFloat) -> some Gesture {
        DragGesture(coordinateSpace: .named(gridSpace))
            .onChanged { value in
                if draggingID == nil {
                    draggingID = item.id
                    dragLocation = value.location
                }
                guard draggingID == item.id else { return }

                // Tilt the foil toward the drag direction so it gleams as you swirl.
                dragTilt = CGSize(
                    width: (value.translation.width / 120).clamped(to: -1...1),
                    height: (value.translation.height / 120).clamped(to: -1...1)
                )
                dragLocation = value.location

                // Live reorder: if the finger is over a different slot, move there.
                let target = index(at: value.location, cardSize: cardSize)
                if let current = items.firstIndex(of: item), current != target {
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.72)) {
                        let moved = items.remove(at: current)
                        items.insert(moved, at: target)
                    }
                }
            }
            .onEnded { _ in
                withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                    draggingID = nil
                    dragTilt = .zero
                }
            }
    }

    // MARK: - Sample data

    private static func makeItems() -> [CardItem] {
        let specs: [(String, Color)] = [
            ("star.fill", .indigo),
            ("bolt.fill", .orange),
            ("flame.fill", .red),
            ("leaf.fill", .green),
            ("drop.fill", .blue),
            ("moon.fill", .purple),
            ("sparkles", .pink),
            ("crown.fill", .yellow),
            ("diamond.fill", .teal),
        ]
        return specs.map { CardItem(symbol: $0, base: $1) }
    }
}

#Preview {
    FoilGrid()
        .preferredColorScheme(.dark)
}
