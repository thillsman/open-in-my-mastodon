# Created by Tyler Hillsman on 12/20/26.
"""Build the Open in my Mastodon share sheet shortcut on macOS."""

from pathlib import Path
from tempfile import TemporaryDirectory

from shortcutkit import Shortcut, actions, ref, shortcut_input, text

ROOT = Path(__file__).resolve().parent
NAME = "Open in my Mastodon"
HOME = "mastodon.social"

# Match only the permalink. Discard the query, fragment and optional trailing slash.
LABEL = r"[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?"
DOMAIN = rf"(?:{LABEL}\.)+[a-z][a-z0-9-]*[a-z0-9]"
POST = (
    rf"^https://{DOMAIN}/"
    rf"(?:@[a-z0-9_]+(?:@{DOMAIN})?/|users/[a-z0-9_]+/statuses/)"
    r"[0-9]+(?=/?(?:[?#]|$))"
)


def make_shortcut():
    flow = Shortcut(
        NAME, color="Violet", glyph=59403,  # Two speech bubbles
        types=["ActionExtension"],
        input_classes=["WFURLContentItem", "WFSafariWebPageContentItem"],
    )
    urls = flow.action(actions.DETECT_LINK, WFInput=shortcut_input())
    first = flow.action(actions.GETITEMFROMLIST, WFInput=ref(urls), WFItemSpecifier="First Item")
    post = flow.action(
        actions.TEXT_MATCH, text=text(ref(first)),
        WFMatchTextPattern=POST, WFMatchTextCaseSensitive=False,
    )
    valid = flow.if_(ref(post), "has_any_value")
    encoded = flow.action(actions.URLENCODE, WFInput=ref(post), WFEncodeMode="Encode")
    flow.action(
        actions.OPENURL,
        WFInput=text(f"https://{HOME}/authorize_interaction?uri=", ref(encoded)),
    )
    flow.otherwise(valid)
    flow.action(
        actions.ALERT,
        WFAlertActionTitle="Share a Mastodon post",
        WFAlertActionMessage="Open the post in Safari, tap Share, then choose Open in my Mastodon.",
        WFAlertActionCancelButtonShown=False,
    )
    flow.end_if(valid)
    return flow


if __name__ == "__main__":
    with TemporaryDirectory(dir=ROOT) as folder:
        unsigned = make_shortcut().write(Path(folder) / f"{NAME}.unsigned.shortcut")
        signed = Shortcut.sign(unsigned, Path(folder) / f"{NAME}.shortcut")
        print(signed.replace(ROOT / signed.name))
