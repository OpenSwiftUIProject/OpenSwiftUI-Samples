import Foundation
#if OpenSwiftUI
import OpenSwiftUI
#else
import SwiftUI
#endif

struct CurvePlot: View {
    let preset: TimingPreset
    let time: Double
    let position: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Position")
            GeometryReader { geometry in
                plot(in: geometry.size)
            }
            Text("Time")
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .font(.callout.weight(.semibold))
        .foregroundStyle(Color.curveLavender)
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .background(Color.plotInk, in: RoundedRectangle(cornerRadius: 12))
    }

    private func plot(in size: CGSize) -> some View {
        func point(_ unit: UnitPoint) -> CGPoint {
            CGPoint(x: unit.x * size.width, y: (1 - unit.y) * size.height)
        }

        let baseline = size.height
        let curve = Path { path in
            path.move(to: CGPoint(x: 0, y: baseline))
            path.addCurve(
                to: CGPoint(x: size.width, y: 0),
                control1: point(preset.firstControl),
                control2: point(preset.secondControl)
            )
        }
        // Keep the gradient rectangular so OpenSwiftUI can draw it with a gradient layer.
        var aboveCurve = curve
        aboveCurve.addLine(to: .zero)
        aboveCurve.closeSubpath()

        let marker = point(UnitPoint(x: time, y: position))
        return ZStack(alignment: .topLeading) {
            LinearGradient(
                colors: [.curveLavender.opacity(0.38), .curveLavender.opacity(0.04)],
                startPoint: .top,
                endPoint: .bottom
            )
            aboveCurve.fill(Color.plotInk)
            Path { path in
                for index in 0...4 {
                    let fraction = CGFloat(index) / 4
                    let x = fraction * size.width
                    let y = fraction * size.height
                    path.move(to: CGPoint(x: x, y: 0))
                    path.addLine(to: CGPoint(x: x, y: baseline))
                    path.move(to: CGPoint(x: 0, y: y))
                    path.addLine(to: CGPoint(x: size.width, y: y))
                }
            }
            .stroke(Color.curveLavender.opacity(0.60), lineWidth: 0.7)
            Path { path in
                path.move(to: CGPoint(x: marker.x, y: baseline))
                path.addLine(to: marker)
            }
            .stroke(Color.white.opacity(0.9), lineWidth: 1)
            curve.stroke(Color.curveLavender, style: StrokeStyle(lineWidth: 3, lineCap: .round))
            Circle()
                .fill(Color.motionPeach)
                .frame(width: 14, height: 14)
                .position(marker)
        }
    }
}
