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
    nonisolated func windowResizability(_: FallbackWindowResizability) -> some Scene {
        self
    }
}
#endif
