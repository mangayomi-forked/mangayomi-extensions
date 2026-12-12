---
name: extension-repo-metadata
description: Check that a published entry carries everything its extension needs before blaming the site. Use when a source opens, its site answers, and the catalogue is still empty.
---

# Published metadata

## What the user sees

An empty catalogue on a site that answers a browser perfectly. Nothing in the
repository looks broken: the entry exists, the icon loads, the source installs.

## Why it happens

Extensions of the shared families (`madara`, `mangareader` and friends) do not
use a fixed address. They read it from their own preferences:

```dart
String get baseUrl => getPreferenceValue(source.id, "override_baseurl");
```

and build requests from further preference values such as the manga directory.
If the published entry carries no preferences, the extension builds a URL the
site cannot answer, parses an unrelated page, and finds nothing. The same
applies to any field the app copies from the entry into the source record:
`baseUrl`, `apiUrl`, `additionalParams`, `typeSource`, `itemType`, the source
code language and the minimum app version.

## How to prove it

Compare one entry with what its extension actually reads: fetch the source file
from `sourceCodeUrl` and list every `getPreferenceValue` / `source.<field>` it
uses. A field the extension reads that the entry does not carry is the bug.

Also check, before blaming the entry:

- the source id is unique across the index - a duplicate id makes installs
  overwrite one another;
- `itemType` matches the list the entry lives in (manga, anime, novel);
- the app is not refusing the entry for an unmet minimum version.

## Where the fix belongs

In this repository, at the generator and the per-site definitions, so every
regeneration keeps the field. Never patch the published JSON.

## Verification

A metadata fix is only proven by the catalogue rendering, in the app, from a
fresh install of that source.
