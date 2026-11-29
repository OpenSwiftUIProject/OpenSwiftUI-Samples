// Copyright (c) 2026 Kyle-Ye
//
// SPDX-License-Identifier: MIT
// See LICENSE for the full license text.

#if OpenSwiftUI
import OpenSwiftUI

// Prefer upstream overloads so a newer local checkout can supply missing APIs.
// When upgrading OpenSwiftUI, temporarily remove @_disfavoredOverload
// and rebuild. If a call is ambiguous, remove the shim and rebuild against the
// new version. Keep the attribute on the remaining fallbacks.

// MARK: - Accessibility

extension View {
    @_disfavoredOverload
    nonisolated func accessibilityLabel<S: StringProtocol>(_: S) -> some View {
        self
    }

    @_disfavoredOverload
    nonisolated func accessibilityElement(
        children _: AccessibilityChildBehavior = .ignore
    ) -> some View {
        self
    }

    @_disfavoredOverload
    nonisolated func accessibilityHidden(_: Bool) -> some View {
        self
    }
}

// MARK: - Content transitions

extension View {
    @_disfavoredOverload
    nonisolated func contentTransition(_: ContentTransition) -> some View {
        self
    }
}

extension ContentTransition {
    @_disfavoredOverload
    static func numericText(value _: some BinaryFloatingPoint) -> ContentTransition {
        .identity
    }
}

// MARK: - Gradients

@_disfavoredOverload
func LinearGradient(colors: [Color], startPoint _: UnitPoint, endPoint _: UnitPoint) -> Color {
    colors.first ?? .clear
}

// MARK: - Window title

extension WindowGroup {
    // A distinct closure label keeps the upstream init(_:content:) in overload resolution.
    @_disfavoredOverload
    nonisolated init(_: LocalizedStringKey, @ViewBuilder fallbackContent: () -> Content) {
        self.init(content: fallbackContent)
    }
}

// MARK: - Window sizing

struct FallbackWindowResizability: Sendable {
    @_disfavoredOverload
    static let contentSize = Self()
}

extension Scene {
    @_disfavoredOverload
    nonisolated func defaultSize(width _: CGFloat, height _: CGFloat) -> some Scene {
        self
    }

    @_disfavoredOverload
    nonisolated func windowResizability(_: FallbackWindowResizability) -> some Scene {
        self
    }
}

// MARK: - Commands

struct FallbackCommandGroupPlacement: Sendable {
    @_disfavoredOverload
    static let newItem = Self()
}

struct FallbackCommandGroup {}

// A local type named CommandGroup would hide the upstream type during lookup.
@_disfavoredOverload
nonisolated func CommandGroup<Content: View>(
    replacing _: FallbackCommandGroupPlacement,
    @ViewBuilder addition _: () -> Content
) -> FallbackCommandGroup {
    FallbackCommandGroup()
}

extension Scene {
    // Do not evaluate command content or create unsupported menu graph nodes.
    @_disfavoredOverload
    nonisolated func commands(_ content: () -> FallbackCommandGroup) -> some Scene {
        self
    }
}
#endif
