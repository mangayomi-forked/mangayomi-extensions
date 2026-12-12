---
name: extension-repo-add-repository-url
description: Recognise a repository added by its base address, which loads repo.json and yields no extensions, and always hand out the full index address instead. Use when a client shows a repository with zero sources of every kind.
---

# Add repository URL

## What the user sees

The app accepts the address, the repository appears in the list under its name,
and every library is empty: no manga, no anime, no novel. Nothing errors,
because nothing failed - the app read a valid file that lists no sources.

## Why it happens

Adding by the base address makes the client fetch `repo.json` at the root, which
carries a name and a website:

```
curl -s https://raw.githubusercontent.com/mangayomi-forked/mangayomi-extensions/main/repo.json
```

That file is a description of the repository, not its contents. The app settles
on it, shows the repository as added, and has nothing to install. Only an index
file - a JSON array of sources, one per library - fills a library.

## How to prove it

The signature is a repository present with a zero count for **all three**
kinds. Compare the object the address serves with an index:

```
curl -s https://raw.githubusercontent.com/mangayomi-forked/mangayomi-extensions/main/repo.json \
  | jq 'if type=="array" then "index" else "not an index" end'
curl -s https://raw.githubusercontent.com/mangayomi-forked/mangayomi-extensions/main/index.json | jq length
```

The first prints `not an index`; the second prints a number of sources. In the
app, open the repository entry and read the address it stores: a base address
with no index file at the end is the bug.

## Where the fix belongs

In what this repository publishes and hands out: always the full index address,
one per library, never the base:

```
https://raw.githubusercontent.com/mangayomi-forked/mangayomi-extensions/main/index.json
https://raw.githubusercontent.com/mangayomi-forked/mangayomi-extensions/main/anime_index.json
https://raw.githubusercontent.com/mangayomi-forked/mangayomi-extensions/main/novel_index.json
```

The `repo_url` parameter of an add-repo link is metadata for the entry's name and
logo; the three index parameters are what actually deliver sources. A link that
carries `repo_url` alone adds an empty repository.

For a user already in this state: remove the repository and add the index
addresses. Adding the correct address beside the broken one leaves both.

## Do not

- Do not explain this as an empty or broken category; a category with zero of
  every kind is an address problem, not a content problem.
- Do not fix it by making `repo.json` into an index. The app expects a
  description there; the index is a separate file per library.
