// ==UserScript==
// @name         Open in my Mastodon
// @namespace    https://github.com/thillsman/open-in-my-mastodon
// @version      1.0.0
// @description  Open shared Mastodon posts on your home server automatically.
// @author       Tyler Hillsman
// @match        https://*/@*/*
// @match        https://*/users/*/statuses/*
// @inject-into  content
// @run-at       document-start
// @noframes
// @grant        none
// ==/UserScript==

// Created by Tyler Hillsman on 12/20/26.
(async () => {
  // Userscripts users can edit this domain. The native extension uses its popup.
  const userscriptHome = "mastodon.social";
  const source = new URL(location.href);
  if (window !== window.top || source.protocol !== "https:" || source.port ||
      source.username || source.password || source.hash === "#original") return;

  const match = /^\/(?:@([a-z0-9_]+)|users\/([a-z0-9_]+)\/statuses)\/(\d+)\/?$/i.exec(source.pathname);
  if (!match) return;
  const username = match[1] ?? match[2];
  const id = match[3];
  const expected = "/users/" + username.toLowerCase() + "/statuses/" + id;

  // Look only in the head. Other sites use /@name/number too.
  function confirmsPost() {
    const link = document.head?.querySelector('link[rel~="alternate"][type="application/activity+json"]');
    if (!link || !URL.canParse(link.href)) return false;
    const object = new URL(link.href);
    return object.origin === source.origin && object.pathname.toLowerCase() === expected;
  }

  function watchHead(home) {
    const observer = new MutationObserver(check);
    function check() {
      if (location.href !== source.href) {
        observer.disconnect();
      } else if (confirmsPost()) {
        observer.disconnect();
        source.search = "";
        source.hash = "";
        source.pathname = source.pathname.replace(/\/$/, "");
        const target = new URL("https://" + home + "/authorize_interaction");
        target.searchParams.set("uri", source.href);
        location.replace(target.href);
      } else if (document.body || document.readyState !== "loading") {
        observer.disconnect();
      }
    }
    observer.observe(document, { childList: true, subtree: true });
    check();
  }

  let home = userscriptHome;
  if (typeof readMastodonHome === "function") {
    try {
      home = await readMastodonHome();
    } catch {
      return; // Keep the original page if the extension cannot read its settings.
    }
  }
  if (home && source.hostname !== home) watchHead(home);
})();
