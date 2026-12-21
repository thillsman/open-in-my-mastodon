// Created by Tyler Hillsman on 12/20/26.
(async () => {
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

  let home;
  try {
    home = await readMastodonHome();
  } catch {
    return; // Leave the original open when Safari settings are unavailable.
  }
  if (home && source.hostname !== home) watchHead(home);
})();
