// Created by Tyler Hillsman on 12/20/26.
const form = document.querySelector("form");
const server = document.querySelector("#home");
const enabled = document.querySelector("#enabled");
const statusLine = document.querySelector("output");

const suggestions = document.querySelector("section");

preferences.get(null).then(stored => {
  const settings = { home: defaultHome, enabled: true, ...stored };
  server.value = settings.home;
  enabled.checked = settings.enabled;
  form.querySelector("button").disabled = false;
  const cutoff = Date.now() - 30 * 86400000;
  const recent = Object.entries(stored)
    .filter(([key]) => key.startsWith("suggestion:"))
    .sort((a, b) => b[1] - a[1]);
  for (const [key, seen] of recent) {
    const domain = homeDomain(key.slice("suggestion:".length));
    if (!domain || seen < cutoff) {
      preferences.remove(key).catch(() => {});
      continue;
    }
    const button = document.createElement("button");
    button.textContent = domain;
    button.onclick = () => {
      server.value = domain;
      enabled.checked = true;
      form.requestSubmit();
    };
    suggestions.append(button);
    suggestions.hidden = false;
  }
}).catch(() => { statusLine.value = "Couldn’t read Safari settings. Try again."; });

form.oninput = () => { statusLine.value = ""; };
form.onsubmit = async event => {
  event.preventDefault();
  const home = homeDomain(server.value);
  if (!home) {
    statusLine.value = "Enter a domain like mastodon.social.";
    server.focus();
    return;
  }
  try {
    await preferences.set({ home, enabled: enabled.checked });
    server.value = home;
    statusLine.value = enabled.checked ? "Saved" : "Automatic opening paused";
  } catch {
    statusLine.value = "Couldn’t save changes. Try again.";
  }
};
