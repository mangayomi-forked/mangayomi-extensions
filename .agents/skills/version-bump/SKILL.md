---
name: extension-repo-version-bump
description: A published change reaches nobody unless the version is raised, because an installed extension is replaced only by a higher one. Use when a code or metadata fix is on the branch and the app still runs the old behaviour.
---

# Version bump

## What the user sees

The fix is committed, the index regenerated, the repository refreshed in the
app, and the source still behaves exactly as before. Removing the source and
installing it again gets the new code, which is the tell.

## Why it happens

The app keeps an installed extension under its source id and replaces it only
when the published `version` is **higher** than the installed one. An equal
version is not an update. A code change, a metadata change or a new base URL
published without a bump is therefore invisible to everyone who already has the
source.

## How to prove it

Read the installed version from the app's source details and the published one
from the index:

```
curl -s "https://raw.githubusercontent.com/mangayomi-forked/mangayomi-extensions/main/index.json" \
  | jq -r '.[] | select(.name=="<source name>") | "\(.lang) \(.version)"'
```

Equal numbers with different code is the whole diagnosis. A fresh install that
behaves correctly proves the code is fine and only the number is not.

## Where the fix belongs

In the definition that carries the version, never in the published JSON:

- a shared family: `dart/manga/multisrc/madara/sources.dart` sets
  `..version = madaraVersion` for every site in the family, so raise
  `madaraVersion` once. That also updates every other site of the family, which
  is correct: they run the same parser.
- a single-site Dart source: its own version constant in the site's file.
- a JavaScript source: `"version"` inside its `mangayomiSources` block.

Then regenerate with `dart run source_generator.dart` and confirm the entry
carries the new number:

```
jq -r '.[] | select(.id==<id>) | .version' index.json
```

## Do not

- Do not lower a version or reuse one already published; the app compares and
  will ignore it.
- Do not bump without a change that needs one, and do not treat a bump as the
  fix itself when the code is still wrong: the user still has to reinstall.
