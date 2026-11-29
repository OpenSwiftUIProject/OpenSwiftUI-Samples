// Copyright (c) 2026 Kyle-Ye
//
// SPDX-License-Identifier: MIT
// See LICENSE for the full license text.

#if OpenSwiftUI
import OpenSwiftUI
#else
import SwiftUI
#endif

struct BoardView: View {
    let board: Board
    let insertionEdge: Edge

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            let grid = BoardGrid(side: side)

            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.boardBackground)

                grid.fill(Color.tileEmpty)
                    .accessibilityHidden(true)

                ForEach(board.positionedTiles) { positionedTile in
                    TileView(value: positionedTile.tile.value)
                        .frame(width: grid.tileSize, height: grid.tileSize)
                        .offset(
                            x: grid.offset(for: positionedTile.position.column),
                            y: grid.offset(for: positionedTile.position.row)
                        )
                        .transition(
                            .asymmetric(
                                insertion: .move(edge: insertionEdge)
                                    .combined(with: .scale(scale: 0.5))
                                    .combined(with: .opacity),
                                removal: .scale(scale: 0.7)
                                    .combined(with: .opacity)
                            )
                        )
                        .zIndex(1)
                }
            }
            .frame(width: side, height: side)
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
            .clipShape(.rect(cornerRadius: 14))
            .animation(
                .snappy(duration: 0.24, extraBounce: 0.04),
                value: board
            )
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityLabel("2048 board")
    }
}

private struct BoardGrid: Shape {
    let tileSize: CGFloat
    private let spacing: CGFloat

    init(side: CGFloat) {
        spacing = min(max(side * 0.025, 6), 14)
        tileSize = max((side - spacing * CGFloat(Board.size + 1)) / CGFloat(Board.size), 0)
    }

    nonisolated func offset(for index: Int) -> CGFloat {
        spacing + CGFloat(index) * (tileSize + spacing)
    }

    nonisolated func path(in rect: CGRect) -> Path {
        Path { path in
            for row in 0..<Board.size {
                for column in 0..<Board.size {
                    let cell = CGRect(
                        x: rect.minX + offset(for: column),
                        y: rect.minY + offset(for: row),
                        width: tileSize,
                        height: tileSize
                    )
                    path.addPath(Path(roundedRect: cell, cornerRadius: TileView.cornerRadius))
                }
            }
        }
    }
}

#Preview("Board") {
    BoardView(
        board: Board(rows: [
            [2, 4, 8, 16],
            [32, 64, 128, 256],
            [512, 1024, 2048, nil],
            [nil, nil, nil, nil],
        ]),
        insertionEdge: .bottom
    )
    .frame(width: 420, height: 420)
    .padding()
    .background(Color.gameBackground)
}
