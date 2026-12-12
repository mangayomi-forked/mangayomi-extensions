---
name: extension-repo-cloudflare
description: Recognise a Cloudflare browser check behind an empty catalogue, and understand why this repository cannot fix it while the app can. Use when a source's site answers 403 or 503 with a challenge.
---

# Cloudflare browser checks

## What the user sees

The extension installs, the page stays empty or shows a spinner that ends in
nothing. The site itself is alive and a browser opens it without asking
anything.

## How to prove it

The challenge is visible in the response, not in the page:

```
curl -sD - -o /dev/null "<site>"
```

Markers, any of which means a challenge:

- `cf-mitigated: challenge` - often repeated, so the header value can read
  `challenge, challenge`; compare on parts, never on the whole string;
- the body carries `_cf_chl_opt`, `challenge-platform/scripts`,
  `cf-browser-verification`, or the words `just a moment`.

A page titled `Attention Required! | Cloudflare` is a **block**, not a
challenge: no browser can pass it. A 200 page that merely loads a challenge
script is a normal page. Neither should be treated as a challenge.

## Why this repository cannot fix it

The check is answered with a cookie the browser obtains by running JavaScript.
The extension runs inside the app and receives whatever the app's HTTP client
receives; it cannot solve a challenge by changing its own code. Sources must not
ship a workaround for it.

## Where the fix belongs

In the app that reads this repository: detect the challenge on any response,
clear it once per host through its browser path or a bypass proxy, reuse the
cookie for that host, retry once, and - when neither is available - tell the
user that this source needs a browser check instead of showing an empty list.

## Do not

- Do not mark a source as unsupported only because it is challenged.
- Do not publish a source whose only content is the challenge page.
