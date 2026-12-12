---
name: extension-repo-stale-published-copy
description: Recognise a client reading an old static copy of the index instead of the file on the branch, and point every link at the file. Use when a retired source is still offered or a published fix is invisible.
---

# Stale published copy

## What the user sees

Sources that were retired weeks ago are still offered. A fix that is on `main`
changes nothing after the repository is refreshed. Entry counts never move, no
matter how often the app updates.

## Why it happens

A static copy of the index - a generated site or a published folder - is written
by a pipeline nobody runs on a schedule. Pushing to `main` does not update it.
The app reads whatever address it was given, so it keeps serving the list from
the day that copy was built: retired sources back, fixes nowhere.

The file in the repository is the authority. The copy is a snapshot of it.

## How to prove it

Ask the address the app is configured with when it was last written, and compare
the list it serves with the committed one:

```
curl -sI "<index-url>" | grep -i last-modified
curl -s "<index-url>" | jq length
jq length index.json
```

A `last-modified` well behind the newest commit that touched `index.json` is the
snapshot refusing to move. Some hosts serve the index without that header at
all, which is why the counts are the check that always works: a served count
that differs from the committed count means the address is not reading the
branch.

Do not mistake a browser or CDN cache for this: a cached response reflects the
stored object, and a cache would return the current file once bypassed, while a
snapshot never will.

## Where the fix belongs

In this repository: the links handed out must address the file on the branch
directly, one per library:

```
https://raw.githubusercontent.com/mangayomi-forked/mangayomi-extensions/main/index.json
https://raw.githubusercontent.com/mangayomi-forked/mangayomi-extensions/main/anime_index.json
https://raw.githubusercontent.com/mangayomi-forked/mangayomi-extensions/main/novel_index.json
```

The add-repository buttons and the manual entry in `README.md` must carry these
exact addresses. A repository whose links still name a static site is the bug.

Users who already added the old address keep the stale list until they remove
the repository and add it again with the current address.

## Do not

- Do not keep a static copy in step by hand. A copy that must be rebuilt will be
  forgotten again.
- Do not conclude that a source is missing or retired from a list served by a
  copy; check the committed index first.
