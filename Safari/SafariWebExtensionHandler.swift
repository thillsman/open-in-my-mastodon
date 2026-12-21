// Created by Tyler Hillsman on 12/20/26.

import Foundation

final class SafariWebExtensionHandler: NSObject, NSExtensionRequestHandling {
    func beginRequest(with context: NSExtensionContext) {
        // The extension runs in Safari and needs no bridge to the app.
        context.completeRequest(returningItems: nil)
    }
}
