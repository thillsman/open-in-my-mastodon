// Created by Tyler Hillsman on 12/20/26.

import SafariServices
import SwiftUI

struct SetupView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var enabled: Bool?
    @State private var showDirections = false

    private let identifier = (Bundle.main.bundleIdentifier ?? "") + ".Extension"

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(spacing: 20) {
                    Image(systemName: enabled == true ? "checkmark.circle.fill" : "arrowshape.turn.up.left.circle.fill")
                        .font(.system(size: 72))
                        .foregroundStyle(.indigo.gradient)
                        .accessibilityHidden(true)
                    Text(enabled == true ? "Enabled in Safari" : "Open in my Mastodon")
                        .font(.largeTitle.bold())
                    Text("Open a Mastodon post in Safari and it’ll take you to the same post on your server.")
                    if enabled != true {
                        Text("Turn on the extension and allow it on all websites so it can recognize posts from any server.")
                            .foregroundStyle(.secondary)
                    } else {
                        Text("Make sure website access is set to Allow. The default server is mastodon.social. You can change it in Safari’s extension menu.")
                            .foregroundStyle(.secondary)
                    }
                    Button("Open Safari Settings", systemImage: "safari", action: openSettings)
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                    if showDirections {
                        #if os(iOS)
                        Text("Go to Settings → Apps → Safari → Extensions → Open in my Mastodon.")
                        #else
                        Text("Go to Safari → Settings → Extensions → Open in my Mastodon.")
                        #endif
                    }
                    if let sample = URL(string: "https://hachyderm.io/@samhenrigold/117820481475553172") {
                        Link("Try a post from hachyderm.io", destination: sample)
                            .frame(minHeight: 44)
                    }
                }
                .multilineTextAlignment(.center)
                .frame(maxWidth: 420)
                .padding(24)
                .frame(maxWidth: .infinity, minHeight: proxy.size.height)
            }
        }
        .task(id: scenePhase) { await refreshState() }
    }

    private func refreshState() async {
        guard scenePhase == .active else { return }
        #if os(iOS)
        enabled = try? await SFSafariExtensionManager.stateOfExtension(withIdentifier: identifier).isEnabled
        #else
        enabled = try? await SFSafariExtensionManager.stateOfSafariExtension(withIdentifier: identifier).isEnabled
        #endif
    }

    private func openSettings() {
        #if os(iOS)
        SFSafariSettings.openExtensionsSettings(forIdentifiers: [identifier]) { error in
            showDirections = error != nil
        }
        #else
        SFSafariApplication.showPreferencesForExtension(withIdentifier: identifier) { error in
            Task { @MainActor in showDirections = error != nil }
        }
        #endif
    }
}
