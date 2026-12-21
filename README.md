<!-- Created by Tyler Hillsman on 12/20/26. -->
<img src="Extension/icon.png" width="80" alt="">

# Open in my Mastodon

Someone texts you a post from hachyderm.io. You tap it in Safari and land on the same post on **mastodon.social**, ready to reply, favourite, boost, or bookmark. The sender shares the usual link.

## Install in Safari without Xcode

1. Get [Userscripts](https://apps.apple.com/app/id1463298887), open it once, then enable it in Safari’s Extensions settings. Allow website access on the servers you use, or all websites for links from new servers.
2. [Open this script in Safari](https://raw.githubusercontent.com/thillsman/open-in-my-mastodon/main/Extension/open-in-my-mastodon.user.js). Open the Safari page menu, choose **Userscripts**, then **Install**. If you see source code, you’re on the right page. [Userscripts setup guide](https://github.com/quoid/userscripts#usage)
3. Sign in to [mastodon.social](https://mastodon.social) in the same Safari profile. [Try a normal Hachyderm link](https://hachyderm.io/@samhenrigold/117820481475553172).

The standalone script defaults to mastodon.social. To use another server, edit `userscriptHome` in the script. For automatic server detection and a settings menu, use the full extension below. Install only one version.

## Full Safari extension

The iPhone, iPad, and Mac apps are available as source. There’s no App Store or TestFlight download yet.

1. [Download the source](https://github.com/thillsman/open-in-my-mastodon/archive/refs/heads/main.zip) and open **Open in my Mastodon.xcodeproj** on a Mac with Xcode 26.2 or later. Choose your signing team for both targets. For a personal build, give the project’s `BASE_BUNDLE_ID` setting a unique value.
2. Run **Open in my Mastodon** on an iPhone or iPad with iOS/iPadOS 26.2 or later, or a Mac with macOS 15 or later. Choose **Open Safari Settings**, enable the extension, and grant website access. [Apple’s development setup guide](https://developer.apple.com/documentation/safariservices/running-your-safari-web-extension)
3. Using mastodon.social? You’re done. Otherwise visit your signed-in Mastodon home timeline once. Open **Open in my Mastodon** in Safari’s extension menu and tap the detected domain. You can also type a server and choose **Save**.

The extension looks for Mastodon’s signed-in navigation when you visit a server’s home, notifications, bookmarks, or explore page. It suggests servers you’ve used recently. It never switches your preferred server just because you visited a site. Suggestions may be stale if you signed out elsewhere.

For a temporary Mac test, choose **Safari → Settings → Developer → Add Temporary Extension** and select the `Extension` folder. [Safari removes temporary extensions on quit or after 24 hours.](https://developer.apple.com/documentation/safariservices/running-your-safari-web-extension)

## Prefer a manual action?

[Download the signed Apple shortcut](https://raw.githubusercontent.com/thillsman/open-in-my-mastodon/main/Shortcut/Open%20in%20my%20Mastodon.shortcut), add it in Shortcuts, then choose **Share → Open in my Mastodon** on a post. This version uses mastodon.social and needs no ongoing Safari website access.

## What happens to a link?

The automatic versions check that the page advertises an ActivityPub object matching the post’s server, author, and ID. They remove query parameters and fragments, then ask your server to [resolve the original URL](https://github.com/mastodon/mastodon/blob/main/app/controllers/authorize_interactions_controller.rb). Each instance can use a different ID for the same post. The original server still receives the initial request.

- Safari must open the link. An in-app browser or a native app may intercept it first.
- The extension handles direct HTTPS post links. Profiles, feeds, embedded posts, and posts already on your home server stay put. Links opened inside an already loaded single-page app may skip the extension.
- To view the original once, append `#original` to the link before opening it. The full extension also has a pause switch.
- If your server asks you to sign in, use your home account there. If it can’t resolve a post, try [searching for the original URL](https://docs.joinmastodon.org/user/posting/). Visibility rules, deleted posts, and federation blocks still apply.

There’s no relay, tracking, or account authorization. The extension stores preferences and suggested domains with their last detection times locally. It drops suggestions older than 30 days when you open the settings menu. It doesn’t request cookies or history, read tokens, or take social actions.

## Development

The web extension lives in [Extension](Extension). The standalone script is the same file the extension uses to redirect posts. The checked-in Xcode project builds directly. After changing the target structure, regenerate it with [XcodeGen](https://github.com/yonaskolb/XcodeGen) using `xcodegen generate`.

Run `Tests/run.sh` on macOS 15.4 or later with Xcode installed. It loads the actual extension in a nonpersistent WebKit context and checks the navigation destination, settings, server detection, and independent userscript against local HTML. It cancels outbound navigation before any sign-in.

The optional shortcut is built separately. Install [its dependencies](Shortcut/requirements.txt) in a Python virtual environment, then run `python3 Shortcut/build.py` on a Mac. [Apple receives a copy of the workflow for signature validation.](https://support.apple.com/guide/shortcuts-mac/apd455c82f02/mac)
