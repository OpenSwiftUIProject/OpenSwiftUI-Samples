import Foundation
#if OpenSwiftUI
import OpenSwiftUI
#else
import SwiftUI
#endif

public struct TimingCurves: App {
    public init() {}

    public var body: some Scene {
        WindowGroup {
            TimingCurveView()
        }
        #if os(macOS)
        .defaultSize(width: 560, height: 560)
        #endif
    }
}

private struct TimingCurveView: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var preset = TimingPreset.easeOut
    @State private var time = 0.35
    @State private var isPlaying = false

    var body: some View {
        let position = preset.curve.value(at: time)
        VStack(alignment: .leading, spacing: 16) {
            Text("Timing Curves")
                .font(.largeTitle.weight(.bold))

            Picker("Timing curve", selection: $preset) {
                ForEach(TimingPreset.allCases, id: \.self) { preset in
                    Text(preset.rawValue).tag(preset)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()

            CurvePlot(preset: preset, time: time, position: position)
                .frame(minHeight: 125, idealHeight: 300, maxHeight: 360)

            HStack(spacing: 12) {
                Text("Position")
                GeometryReader { geometry in
                    let side: CGFloat = 16
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.curveLavender.opacity(0.65))
                            .frame(height: 4)
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.motionPeach)
                            .frame(width: side, height: side)
                            .offset(x: max(0, geometry.size.width - side) * position)
                    }
                    .frame(maxHeight: .infinity)
                }
                .frame(height: 24)
                percent(position)
            }

            HStack(spacing: 12) {
                Button {
                    if time >= 1 { time = 0 }
                    isPlaying.toggle()
                } label: {
                    Label(isPlaying ? "Pause" : "Play", systemImage: isPlaying ? "pause.fill" : "play.fill")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(colorScheme == .dark ? Color.white : Color.plotInk)
                        .frame(minWidth: 62)
                }
                .buttonStyle(.borderedProminent)
                .tint(colorScheme == .dark ? Color.motionIndigo : Color.curveLavender)
                .controlSize(.large)
                Text("Time")
                Slider(value: Binding(get: { time }, set: { value in
                    isPlaying = false
                    time = value
                })) {
                    Text("Time")
                }
                .labelsHidden()
                percent(time)
            }
        }
        .tint(Color.motionIndigo)
        .padding(20)
        .frame(maxWidth: 680)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .task(id: isPlaying) {
            if isPlaying { await play() }
        }
    }

    private func percent(_ value: Double) -> some View {
        Text(value.formatted(.percent.precision(.fractionLength(0))))
            .monospacedDigit()
            .frame(minWidth: 42, alignment: .trailing)
    }

    private func play() async {
        let start = ContinuousClock.now
        let initialTime = time
        while isPlaying && !Task.isCancelled {
            time = min(1, initialTime + start.duration(to: .now) / .seconds(2))
            if time >= 1 {
                isPlaying = false
                return
            }
            try? await Task.sleep(for: .milliseconds(16))
        }
    }
}

extension Color {
    static let plotInk = Color(red: 0.12, green: 0.12, blue: 0.22)
    static let curveLavender = Color(red: 0.74, green: 0.64, blue: 0.99)
    static let motionPeach = Color(red: 1, green: 0.70, blue: 0.49)
    static let motionIndigo = Color(red: 0.24, green: 0.20, blue: 0.59)
}
