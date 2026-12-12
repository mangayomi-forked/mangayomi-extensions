---
name: extension-repo-dead-sites
description: Recognise a published extension whose site no longer exists, and retire it into .unused/ without breaking the generated indexes. Use when a source shows an empty catalogue and its host does not answer.
---

# Dead sites

## What the user sees

The extension installs and opens, the page stays empty. Nothing errors, because
the app never reaches a site: the request fails before any content exists.

## How to prove it

Probe the entry's `baseUrl` the way a browser would:

```
curl -s -o /dev/null -w '%{http_code}\n' -A "Mozilla/5.0 (Linux; Android 13) Chrome/139.0 Mobile Safari/537.36" "<baseUrl>"
```

Retired hosts fail in one of a few ways, and the difference matters:

- the name does not resolve any more - gone;
- the TLS handshake fails outright - gone, unless the certificate merely expired;
- the answer is a redirect to a parking host (a prefix such as `ww17.`) - gone,
  this is a domain for sale;
- 403, 503 or a timeout - **not** gone. The site exists; treat it as a browser
  check or a temporary outage, never as a dead site.

## Where the fix belongs

In this repository. Move the source's own directory or file into `.unused/`,
keeping the relative path, and trim the list file that named it
(`dart/<kind>/<kind>_source_list.dart`, or the shared multisrc list). Shared code
such as `madara.dart` stays in place - only the site's own directory moves.

Then regenerate with `dart run source_generator.dart`. The generator is the only
thing that writes the index files; a hand-edited index is overwritten by CI.

## Do not

- Do not delete the material. A returning site is restored by moving it back.
- Do not move a source because it answered 403 or timed out.
- Do not move a source you have not seen fail in a reader as well as in a probe.
