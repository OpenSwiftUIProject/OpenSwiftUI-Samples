# Game2048

A modern, universal OpenSwiftUI implementation of 2048.

Swipe the board or press the arrow keys to move tiles.

Run from the repository root:

```sh
make apple_setup
make macOS_run SAMPLE=Game2048
```

Use `iOS_run` or `visionOS_run` for a simulator.

To run the board tests on macOS from the repository root:

```sh
mise exec -- xcodebuild test -workspace OpenSwiftUISamples.xcworkspace \
    -scheme Game2048App -destination 'platform=macOS' -only-testing:Game2048Tests
```

## Linux

The Linux app uses the UIKit backend. Install Swift 6.3 and Python 3. Use an X11 display with OpenGL 3 support.

Place these OpenSwiftUIProject checkouts in the same parent directory.

| Branch | Repositories |
| --- | --- |
| `linux/dev` | OpenSwiftUI-Samples, OpenSwiftUI, UIKit-cross-platform, Compute |
| `android/dev` | OpenRenderBox |
| `main` | DarwinPrivateFrameworks, OpenAttributeGraph, OpenCoreGraphics, OpenObservation |

On Ubuntu, run these commands from the OpenSwiftUI-Samples repository root.

```sh
sudo apt-get install pkg-config libsdl2-dev libgl-dev zlib1g-dev
../OpenSwiftUI/Scripts/linux-demo.sh game2048
```

Drag across the board to move tiles. Two equal tiles merge and add their combined value to the score.

## Credits

Game2048 is inspired by [OpenSwiftUI-2048](https://github.com/OpenSwiftUIProject/OpenSwiftUI-2048).
