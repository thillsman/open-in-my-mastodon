// Created by Tyler Hillsman on 12/20/26.
(() => {
  const domain = homeDomain(location.hostname);
  const root = document.querySelector("#mastodon");
  if (!domain || location.port || !root || !document.querySelector("script#initial-state[type='application/json']")) return;

  // Use rendered controls, never the session data inside Mastodon's bootstrap script.
  // Pages can imitate these controls, so this can only suggest their own hostname.
  const key = "suggestion:" + domain;
  const observer = new MutationObserver(check);
  const timeout = setTimeout(stop, 15000);

  function stop() {
    observer.disconnect();
    clearTimeout(timeout);
  }

  function check() {
    if (root.querySelector('a[href="/home"]') && root.querySelector('a[href="/notifications"]')) {
      stop();
      preferences.set({ [key]: Date.now() }).catch(() => {});
    } else if (root.querySelector('a[href="/auth/sign_in"]')) {
      stop();
      preferences.remove(key).catch(() => {});
    }
  }

  observer.observe(root, { childList: true, subtree: true });
  check();
})();
