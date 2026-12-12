---
name: extension-repo-selectors
description: Diagnose a source whose site answers normally but whose page no longer parses, and decide between updating the extension and retiring the source. Use when a request returns 200 and the reader still shows nothing.
---

# Stale selectors

## What the user sees

The catalogue is empty although the site is healthy and the app fetched it. This
is the quietest failure: a 200 response, a real page, zero matches.

## How to prove it

Fetch the exact URL the extension builds - not the site's home page - and count
what the extension looks for:

```
curl -s -A "Mozilla/5.0 (Linux; Android 13) Chrome/139.0 Mobile Safari/537.36" "<url>" -o /tmp/page.html
grep -c 'class="page-item-detail' /tmp/page.html
```

Zero matches with a real page means the markup moved on. Compare the selectors
in the extension with the live page: for the shared families they live in
`dart/<kind>/multisrc/<family>/`, for a single-site source in its own file next
to the source.

## Where the fix belongs

In the extension code, in this repository:

- a site that renamed its markup: update the shared parser once when the change
  applies to the whole family, or the site's own directory when it does not;
- a single site that redesigned: prefer its own directory over special-casing
  the family;
- a site whose structure no longer resembles the family at all: the source is
  not fixable by selectors - retire it to `.unused/` rather than keep a parser
  that never matches.

## Do not

- Do not relax a selector until it matches anything: an empty page is easier to
  notice than a page of wrong titles.
- Do not assume a timeout in the probe means slow markup; a timeout is a network
  answer, not a parsing one.
