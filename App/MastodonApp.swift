// Created by Tyler Hillsman on 12/20/26.

import SwiftUI

@main
struct MastodonApp: App {
    var body: some Scene {
        WindowGroup {
            SetupView()
                .tint(.indigo)
                #if os(macOS)
                .frame(minWidth: 400, minHeight: 470)
                #endif
        }
        #if os(macOS)
        .defaultSize(width: 460, height: 520)
        #endif
    }
}
