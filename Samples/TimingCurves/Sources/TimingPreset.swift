#if OpenSwiftUI
import OpenSwiftUI
#else
import SwiftUI
#endif

enum TimingPreset: String, CaseIterable {
    case linear = "Linear"
    case easeIn = "Ease In"
    case easeOut = "Ease Out"
    case easeInOut = "Ease In-Out"

    var firstControl: UnitPoint {
        switch self {
        case .linear, .easeOut: .init(x: 0, y: 0)
        case .easeIn, .easeInOut: .init(x: 0.42, y: 0)
        }
    }

    var secondControl: UnitPoint {
        switch self {
        case .linear, .easeIn: .init(x: 1, y: 1)
        case .easeOut, .easeInOut: .init(x: 0.58, y: 1)
        }
    }

    var curve: UnitCurve {
        .bezier(startControlPoint: firstControl, endControlPoint: secondControl)
    }
}
