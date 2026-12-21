// Created by Tyler Hillsman on 12/20/26.
const preferences = globalThis.browser?.storage.local ?? chrome.storage.local;
const defaultHome = "mastodon.social";

function homeDomain(input) {
  if (typeof input !== "string") return null;
  const host = input.trim().replace(/^https:\/\//i, "").replace(/\/$/, "").toLowerCase();
  if (host.length > 253 || !/^(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z][a-z0-9-]*[a-z0-9]$/.test(host)) {
    return null;
  }
  try {
    return new URL("https://" + host).hostname === host ? host : null;
  } catch {
    return null;
  }
}

async function readMastodonHome() {
  const settings = await preferences.get({ home: defaultHome, enabled: true });
  return settings.enabled ? homeDomain(settings.home) : null;
}
