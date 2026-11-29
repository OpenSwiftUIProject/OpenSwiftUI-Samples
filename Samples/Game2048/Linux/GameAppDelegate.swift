// Copyright (c) 2026 Kyle-Ye
//
// SPDX-License-Identifier: MIT
// See LICENSE for the full license text.

import Game2048
import OpenSwiftUIUIKitCrossPlatform
import UIKit

@main
final class GameAppDelegate: UIResponder, @MainActor UIApplicationDelegate {
    var window: UIWindow?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        UIScreen.main.bounds.size = CGSize(width: 560, height: 700)
        let window = UIWindow()
        window.rootViewController = UIKitCrossPlatformHostingController(app: Game.self)
        window.makeKeyAndVisible()
        self.window = window
        return true
    }
}
