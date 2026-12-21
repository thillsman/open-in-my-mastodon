<!-- Created by Tyler Hillsman on 12/20/26. -->
<img src="Extension/icon.png" width="80" alt="">

# Open in my Mastodon

Someone texts you a post from hachyderm.io. You tap it in Safari and land on the same post on **mastodon.social**, ready to reply, favourite, boost, or bookmark. The sender shares the usual link.

## Try Safari’s Describe Extension

On an iPhone with Apple Intelligence and iOS 27 or later, you can try [creating an extension in Safari](https://support.apple.com/guide/iphone/get-extensions-iphab0432bf6/27/ios/27) without installing an app. **This is experimental.** We haven’t verified whether Safari allows generated extensions to redirect automatically between websites.

Sign in to your home server in Safari. Open [this Hachyderm post](https://hachyderm.io/@samhenrigold/117821545698170244), tap **Page Menu → Describe Extension**, and paste the prompt below. If you use a different home server, replace every occurrence of `mastodon.social` with its domain.

```text
Create an extension called “Open in my Mastodon” that runs automatically on all websites.

Whenever I open a Mastodon post on a server other than mastodon.social,
immediately redirect me to the same post on mastodon.social, where I’m already signed in.

Detect Mastodon posts by matching URLs like https://example.com/@username/123456789
and confirming the page contains a link element with type="application/activity+json".

Use this JavaScript for the redirect
window.location.replace(
  "https://mastodon.social/authorize_interaction?uri=" +
  encodeURIComponent(location.origin + location.pathname)
)

Never redirect pages already on mastodon.social. Ignore profiles, timelines,
and non-Mastodon websites.

Run automatically as early as possible, with no buttons, prompts, banners,
or visible interface. Require no external services or libraries.
```

Tap **Create** if offered, then **Try**. Check that the same post opens on your home server and that you can reply. Tap the checkmark to save.

## Install the Safari extension

Open in my Mastodon includes everything Safari needs. There are no third-party apps, packages, or services to install. The app currently requires a build from source on iPhone or iPad. There’s no App Store or TestFlight download yet.

1. [Download the source](https://github.com/thillsman/open-in-my-mastodon/archive/refs/heads/main.zip) and open **Open in my Mastodon.xcodeproj** on a Mac with Xcode 26.2 or later. Choose your signing team for both targets. For a personal build, give the project’s `BASE_BUNDLE_ID` setting a unique value.
2. Run **Open in my Mastodon** on an iPhone or iPad with iOS/iPadOS 26.2 or later, or a Mac with macOS 15 or later. Choose **Open Safari Settings**, enable the extension, and grant access to your Mastodon servers. Choose **Allow** for all websites to handle links from new servers automatically. [Apple’s development setup guide](https://developer.apple.com/documentation/safariservices/running-your-safari-web-extension)
3. Sign in to your home server in Safari. Using mastodon.social? [Try a Hachyderm post](https://hachyderm.io/@samhenrigold/117820481475553172). Otherwise visit your signed-in Mastodon home timeline once. Open **Open in my Mastodon** in Safari’s extension menu and tap the detected domain. You can also type a server and choose **Save**.

The extension looks for Mastodon’s signed-in navigation when you visit a server’s home, notifications, bookmarks, or explore page. It suggests servers you’ve used recently. It never switches your preferred server just because you visited a site. Suggestions may be stale if you signed out elsewhere.

For a temporary Mac test, choose **Safari → Settings → Developer → Add Temporary Extension** and select the `Extension` folder. [Safari removes temporary extensions on quit or after 24 hours.](https://developer.apple.com/documentation/safariservices/running-your-safari-web-extension)

## Prefer a manual action?

[Download the signed Apple shortcut](https://raw.githubusercontent.com/thillsman/open-in-my-mastodon/main/Shortcut/Open%20in%20my%20Mastodon.shortcut), add it in Shortcuts, then choose **Share → Open in my Mastodon** on a post. This version uses mastodon.social and needs no ongoing Safari website access.

## What happens to a link?

The extension checks that the page advertises an ActivityPub object matching the post’s server, author, and ID. It removes query parameters and fragments, then asks your server to [resolve the original URL](https://github.com/mastodon/mastodon/blob/main/app/controllers/authorize_interactions_controller.rb). Each instance can use a different ID for the same post. The original server still receives the initial request.

- Safari must open the link. An in-app browser or a native app may intercept it first.
- The extension handles direct HTTPS post links. Profiles, feeds, embedded posts, and posts already on your home server stay put. Links opened inside an already loaded single-page app may skip the extension.
- To view the original once, append `#original` to the link before opening it. The extension also has a pause switch.
- If your server asks you to sign in, use your home account there. If it can’t resolve a post, try [searching for the original URL](https://docs.joinmastodon.org/user/posting/). Visibility rules, deleted posts, and federation blocks still apply.

There’s no relay, tracking, or account authorization. The extension stores preferences and suggested domains with their last detection times locally. It drops suggestions older than 30 days when you open the settings menu. It doesn’t request cookies or history, read tokens, or take social actions.

## Development

The [extension](Extension) is bundled with the app. Build the checked-in Xcode project directly with Apple’s tools. No package installation or project generation is needed.

Run `Tests/run.sh` on macOS 15.4 or later with Xcode installed. It loads the actual extension in a nonpersistent WebKit context and checks the navigation destination, settings, and server detection against local HTML. It cancels outbound navigation before any sign-in.

The optional shortcut is independent of the app. Its [editable workflow](Shortcut/Workflow.plist) uses built-in Shortcuts actions. To sign a copy on macOS, use the commands below. [Apple receives the workflow for validation.](https://support.apple.com/guide/shortcuts-mac/apd455c82f02/mac)

```sh
plutil -convert binary1 Shortcut/Workflow.plist -o Shortcut/Workflow.unsigned.shortcut
shortcuts sign --mode anyone --input Shortcut/Workflow.unsigned.shortcut --output "Shortcut/Open in my Mastodon.shortcut"
```
