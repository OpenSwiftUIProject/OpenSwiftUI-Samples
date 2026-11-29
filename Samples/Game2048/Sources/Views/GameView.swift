// Copyright (c) 2026 Kyle-Ye
//
// SPDX-License-Identifier: MIT
// See LICENSE for the full license text.

#if OpenSwiftUI
import OpenSwiftUI
#else
import SwiftUI
#endif

struct GameView: View {
    @Environment(GameState.self) private var game
    @Environment(\.scenePhase) private var scenePhase
    @FocusState private var isBoardFocused: Bool

    var body: some View {
        ZStack {
            Color.gameBackground
                .ignoresSafeArea()

            GeometryReader { proxy in
                #if os(macOS)
                // Reserve room for the header, footer, and stack spacing so
                // the entire column stays aligned with the square board.
                let columnWidth = max(
                    min(proxy.size.width, proxy.size.height - 140, 520),
                    0
                )
                #else
                let columnWidth = min(proxy.size.width, 520)
                #endif

                content
                    .frame(width: columnWidth)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .safeAreaPadding(.horizontal, 20)
            .safeAreaPadding(.vertical, 24)
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                isBoardFocused = true
            }
        }
    }

    private var content: some View {
        VStack(spacing: 20) {
            header

            BoardView(
                board: game.board,
                insertionEdge: game.lastMoveDirection.insertionEdge
            )
            .overlay {
                if game.isGameOver {
                    gameOverOverlay
                }
            }
            .contentShape(.rect)
            .highPriorityGesture(swipeGesture)
            .focusable(interactions: .edit)
            .focused($isBoardFocused)
            .focusEffectDisabled()
            .onKeyPress(
                keys: [.upArrow, .downArrow, .leftArrow, .rightArrow],
                phases: [.down, .repeat],
                action: handleKeyPress
            )
            .onAppear {
                isBoardFocused = true
            }
            .onTapGesture {
                isBoardFocused = true
            }

            footer
        }
        .buttonStyle(GameButtonStyle())
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 12) {
            Text("2048")
                .font(.system(size: 54, weight: .black, design: .rounded))
                .foregroundStyle(Color.tileDarkText)
                .accessibilityAddTraits(.isHeader)

            Spacer(minLength: 8)

            VStack(spacing: 0) {
                Text("SCORE")
                    .font(.caption.weight(.bold))
                    .tracking(0.8)
                    .foregroundStyle(Color.tileDarkText)
                Text(game.score.formatted())
                    .font(.system(.title2, design: .rounded, weight: .heavy).monospacedDigit())
                    .foregroundStyle(Color.gameAccent)
                    .minimumScaleFactor(0.75)
                    .contentTransition(
                        .numericText(value: Double(game.score))
                    )
            }
            .lineLimit(1)
            .padding(.horizontal, 12)
            .padding(.vertical, 4)
            .frame(minWidth: 72, minHeight: 44)
            .background(Color.gameAccent.opacity(0.12), in: .rect(cornerRadius: 12))
            .accessibilityElement(children: .combine)

            Button("New Game", systemImage: "arrow.clockwise") {
                restart()
            }
            .labelStyle(.iconOnly)
            .accessibilityLabel("New Game")
        }
    }

    @ViewBuilder
    private var footer: some View {
        if game.hasReached2048 {
            Label("You reached 2048 — keep going!", systemImage: "trophy.fill")
                .foregroundStyle(Color.tileDarkText)
                .font(.headline)
        } else {
            Label(
                "Swipe or use arrow keys",
                systemImage: "arrow.up.and.down.and.arrow.left.and.right"
            )
            .foregroundStyle(Color.tileDarkText.secondary)
            .font(.callout)
        }
    }

    private var gameOverOverlay: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.gameBackground.opacity(0.9))

            VStack(spacing: 14) {
                Text("Game Over")
                    .font(
                        .system(
                            .largeTitle,
                            design: .rounded,
                            weight: .black
                        )
                    )
                    .foregroundStyle(Color.tileDarkText)

                Button("Try Again", systemImage: "arrow.clockwise") {
                    restart()
                }
            }
        }
        .transition(.opacity)
    }

    private var swipeGesture: some Gesture {
        DragGesture(minimumDistance: 24)
            .onEnded { value in
                let translation = value.predictedEndTranslation
                guard max(
                    abs(translation.width),
                    abs(translation.height)
                ) >= 36 else {
                    return
                }

                if abs(translation.width) > abs(translation.height) {
                    performMove(translation.width > 0 ? .right : .left)
                } else {
                    performMove(translation.height > 0 ? .down : .up)
                }
            }
    }

    private func handleKeyPress(_ press: KeyPress) -> KeyPress.Result {
        guard press.modifiers.intersection([.command, .control, .option, .shift]).isEmpty else {
            return .ignored
        }

        let direction: MoveDirection
        switch press.key {
        case .upArrow:
            direction = .up
        case .downArrow:
            direction = .down
        case .leftArrow:
            direction = .left
        case .rightArrow:
            direction = .right
        default:
            return .ignored
        }

        performMove(direction)
        return .handled
    }

    private func performMove(_ direction: MoveDirection) {
        isBoardFocused = true
        withAnimation(.snappy(duration: 0.24, extraBounce: 0.04)) {
            game.move(direction)
        }
    }

    private func restart() {
        withAnimation(.snappy) {
            game.newGame()
        }
        isBoardFocused = true
    }
}

private struct GameButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.weight(.bold))
            .foregroundStyle(Color.gameBackground)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(minWidth: 44, minHeight: 44)
            .background(
                configuration.isPressed ? Color.gameAccent.mix(with: .black, by: 0.2) : Color.gameAccent,
                in: Capsule()
            )
            .contentShape(Capsule())
    }
}

private extension MoveDirection {
    var insertionEdge: Edge {
        switch self {
        case .left:
            .trailing
        case .right:
            .leading
        case .up:
            .bottom
        case .down:
            .top
        }
    }
}

#Preview {
    GameView()
        .environment(GameState())
}
