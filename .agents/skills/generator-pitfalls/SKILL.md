---
name: extension-repo-generator-pitfalls
description: Run the index generator and recognise its failures - one malformed source aborts the whole build, the repository host is hardcoded, a duplicated source id is dropped at install, and entry order churns between machines. Use when the index will not regenerate or an entry installs nothing.
---

# Generator pitfalls

## How to run it

From the repository root:

```
dart run source_generator.dart
```

It writes `index.json`, `anime_index.json` and `novel_index.json` from the Dart
source lists and from every `javascript/**/*.js` file. CI runs the same command
on any push that touches `dart/`, `javascript/`, `model/` or the generator, and
commits the result as `Update extension indexes`. Never hand-edit the three
index files; the next generation overwrites them.

## Failure 1 - one malformed source stops everything

The generator reads the `mangayomiSources = [...]` block out of each JavaScript
file and decodes it as JSON. JavaScript allows unquoted keys; JSON does not. One
file written that way throws during decoding and the run stops, so no index is
written - not for that library, not for any other.

How it looks: the run ends with a decode error naming a file and an offset, and
the committed indexes are unchanged. Read the message the run prints:

```
dart run source_generator.dart 2>&1 | tail -5
```

The named file is the culprit. Fix it in that file - quote every key - not in
the generator: tolerating malformed input would hide the next one.

## Failure 2 - the host is hardcoded

`source_generator.dart` builds the JavaScript entries' `sourceCodeUrl` against
one fixed repository, and `model/source.dart` pins `branchName = "main"`. A fork
that regenerates therefore emits links back to the upstream repository and to
`main`, so a client installs code from somewhere else - or nothing, if that
branch has moved on.

How to see it:

```
grep -n 'raw.githubusercontent' source_generator.dart
jq -r '.[] | select(.sourceCodeLanguage==1) | .sourceCodeUrl' index.json | sort -u | head
```

Every URL in the second output must name this repository and this branch. A
foreign host in any entry, or in the icon URLs of the sources themselves, is
this failure. Fix it at the constant in the generator and at the sources that
carry absolute icon URLs.

## Failure 3 - a source listed twice is skipped at install

Installation is keyed on the source id, so two rows with the same id collide:
the app stores one extension, the browse list shows the source twice, and the
second row can never be installed. Nothing warns - the index accepts both.

```
jq -r '.[].id' index.json | sort | uniq -d
jq -r '.[].id' anime_index.json | sort | uniq -d
jq -r '.[].id' novel_index.json | sort | uniq -d
```

Any id printed is a duplicate. The usual cause is a source still listed under an
old site's comment in a family list (`dart/manga/multisrc/madara/sources.dart`)
after being added under its own. Remove the stale row, not the source.

## Order is not stable between machines

The JavaScript entries are emitted in the order the directories are listed, so a
regeneration on a different filesystem can reshuffle them without changing a
single source. The output is byte-stable on the same machine and different from
the file CI committed.

Compare sets, not lines:

```
jq -S 'sort_by(.id)' index.json > /tmp/new.json
git show HEAD:index.json | jq -S 'sort_by(.id)' > /tmp/old.json
diff /tmp/old.json /tmp/new.json
```

An empty diff with a large raw diff means reordering only. Read a non-empty diff
as the real change, and do not spend time on the churn.

## Check after every regeneration

1. **Counts** - `jq length` on each index; the change should equal the sources
   added or removed, and no library should drop to zero unexpectedly.
2. **No duplicate ids** - the three `uniq -d` commands above print nothing.
3. **Links resolve** - every published code and icon URL answers. Walk the list
   and report only non-200s:

```
jq -r '.[] | .sourceCodeUrl, .iconUrl' index.json | sort -u |
while read -r u; do echo "$(curl -sL -o /dev/null -w '%{http_code}' "$u") $u"; done |
grep -v '^200 '
```

Repeat for `anime_index.json` and `novel_index.json`. The command prints only
what is not a clean 200; no output is the pass. Icon URLs are often hosted
by the sites themselves and rot independently of this repository; a 404 there is
a source to repoint, not a generator bug.

## Do not

- Do not patch a generated index to make a check pass; fix the source or the
  generator and regenerate.
- Do not read a clean generator run as proof: it does not validate hosts, ids or
  reachability. Those are the checks above.
