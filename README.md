# MoonFeed

**RSS 2.0, Atom 1.0 and JSON Feed 1.1 — one typed MoonBit model.**

[Try the online Playground](https://jojochensmart-lab.github.io/moonfeed/) · [Mooncakes 0.4.0](https://mooncakes.io/docs/joanna/moonfeed%400.4.0) · [API and compatibility](docs/API_COMPATIBILITY.md) · [0.4.1 release notes and acceptance checklist](docs/RELEASE_0.4.1.md)

MoonFeed handles the differences between feed formats so readers, aggregators and developer tools can work with a common `Feed`. It parses supplied text without HTTP requests or third-party packages. The browser Playground uses the actual compiled MoonBit implementation; files stay on your device.

## Support

| Capability | Scope |
| --- | --- |
| JSON Feed 1.1 | Core fields, authors/legacy author, language inheritance, tags, attachments and exact UInt64 sizes |
| RSS 2.0 | Channel/items, optional guid/link, body-only or title-only items, enclosures, categories and dates |
| Podcast metadata | Apple/iTunes namespace URI, arbitrary prefixes/default namespace and nested scope |
| Atom 1.0 | Feed normalization; distinct strict Feed/Entry document APIs, XML Base/lang, text/HTML/XHTML/XML/Base64, source and metadata |
| Detection / dates | Automatic format detection; raw dates retained with best-effort UTC Unix seconds |
| Diagnostics | Typed errors and field paths; XML cursor line/column and a bounded excerpt in CLI/Playground |
| Targets | wasm-gc, wasm, JS; native library/examples on Linux and macOS |
| CLI | Node.js: detect, inspect, normalize; UTF-8 file or stdin |

Atom is **not fully RFC 4287 conformant**: [25 PASS / 2 PARTIAL / 0 FAIL](docs/ATOM_RFC4287_COMPLIANCE.md) for the explicitly stated matrix rows. Normalized Feed APIs retain common fields; strict document APIs preserve Atom-specific semantics.

## Requirements

Development, acceptance and CI use **Moonc `v1.0.0-rc3+59b6157b9`**, Moon CLI `0.1.20261218` and the matching official core. Use RC3 or a compatible newer toolchain. Older 0.10.x results are historical evidence for earlier releases, not substitutes for December acceptance. Node.js 20+ runs CLI/build verification; a system C compiler is required for native. Existing SDKs and Mooncakes login state need not be replaced.

## Install and first call

Install the current Mooncakes release in your MoonBit project:

```sh
moon add joanna/moonfeed@0.4.0
```

Add to `moon.pkg`:

```moonbit
import { "joanna/moonfeed" }
```

Then put this in a test file and run `moon test`:

```mbt check
///|
test "parse a JSON Feed" {
  let input = "{\"version\":\"https://jsonfeed.org/version/1.1\",\"title\":\"News\",\"items\":[{\"id\":\"one\",\"content_text\":\"Hello\"}]}"
  let feed = @moonfeed.parse(input)
  assert_eq(feed.title, "News")
  assert_eq(feed.items[0].content_text, Some("Hello"))
}
```

To try the 0.4.1 fixes from the GitHub release:

```sh
git clone --branch v0.4.1 https://github.com/jojochensmart-lab/moonfeed.git
cd moonfeed
moon run examples/rss --target wasm-gc
```

## Three inputs, one model

```mbt check
///|
test "RSS body-only items need no invented identity" {
  let input = "<rss version='2.0'><channel><title>News</title><link>https://example.org/</link><description>Updates</description><item><description>Body only</description></item></channel></rss>"
  let feed = @moonfeed.parse(input)
  assert_eq(feed.title, "News")
  assert_eq(feed.items[0].content_html, Some("Body only"))
  assert_eq(feed.items[0].id, "")
  assert_eq(feed.items[0].url, None)
}
```

```mbt check
///|
test "Atom normalizes into Feed" {
  let input = "<feed xmlns='http://www.w3.org/2005/Atom'><id>urn:news</id><title>News</title><updated>2026-12-30T10:30:00Z</updated><author><name>A</name></author><entry><id>urn:one</id><title>One</title><updated>2026-12-30T10:30:00Z</updated><content>Hello</content></entry></feed>"
  let feed = @moonfeed.parse(input)
  assert_eq(feed.title, "News")
  assert_eq(feed.items[0].content_text, Some("Hello"))
}
```

All return `Feed` with `title`, optional description/URLs/language, authors, categories, dates and ordered items. Each `FeedItem` has an ID string, optional URLs/title/text/HTML/summary, authors, tags, raw/normalized dates and attachments. RSS has no required ID: absent identity is `""`, absent URL is `None`; callers must not use an empty ID as a deduplication key. The parser never invents an ID or silently removes entries. Attachments retain media type, byte size and duration when supplied.

```mbt check
///|
test "standalone Entry stays an Entry Document" {
  let input = "<a:entry xmlns:a='http://www.w3.org/2005/Atom'><a:id>urn:one</a:id><a:title>One</a:title><a:updated>2026-12-30T10:30:00Z</a:updated><a:author><a:name>A</a:name></a:author><a:content>Hello</a:content></a:entry>"
  match @moonfeed.parse_atom_document(input) {
    EntryDocument(entry) => assert_eq(entry.metadata.title.unwrap().value, "One")
    _ => fail("expected Entry Document")
  }
}
```

## Public entry points and errors

- `parse(text) -> Feed`: detect and normalize a JSON Feed, RSS or Atom Feed.
- `detect_format(text)`: prefix classification, **not** complete validation.
- `parse_json_feed`, `parse_rss`, `parse_atom`: explicit format, same normalized model.
- `parse_podcast_rss` provides show and episode metadata with a normalized Feed. Import `joanna/moonfeed/src/rss` to use `@rss.parse_raw` for RSS-specific metadata.
- `parse_atom_document` / `parse_atom_document_with_base`: strict Feed or standalone Entry, preserving Atom constructs and original/resolved IRI references.
- `parse_datetime`: date parsing; invalid optional source dates retain their original string without inventing an instant. Strict Atom mandatory dates are validated.

```mbt check
///|
test "typed errors are catchable" {
  let failed = try {
    ignore(@moonfeed.parse("{\"version\":\"https://jsonfeed.org/version/1.1\",\"items\":[]}"))
    false
  } catch {
    @moonfeed.JsonFeed(_) => true
    _ => false
  }
  assert_true(failed)
}
```

Explicit parsers raise their format-specific typed errors. Unified parsing wraps failures as `Detect`, `JsonFeed`, `Rss` or `Atom`; field diagnostics identify paths such as `$.items[0].id` and `entry.updated`. Signatures and migration details are in [API compatibility](docs/API_COMPATIBILITY.md). Generated `pkg.generated.mbti` files are the authoritative interface.

## CLI

From a checkout, using the same compiler/core:

```sh
moon run cli --target js -- detect fixtures/rss/full.xml
moon run cli --target js -- inspect fixtures/atom/full.xml
moon run cli --target js -- normalize fixtures/jsonfeed/full.json
moon run cli --target js -- normalize -
```

`-` reads UTF-8 stdin. `--help` and `--version` are available. Invalid input exits with code 2, reports the typed error on stderr and emits no JSON. `normalize` produces the common JSON representation, preserving 64-bit numeric lexemes. It is not a serializer back into RSS/Atom. Native file-I/O CLI is not currently supported.

## Online Playground

[Open Feed Inspector](https://jojochensmart-lab.github.io/moonfeed/). Paste text, open a UTF-8 file or select the original RSS/Podcast, Atom, JSON and invalid examples. Compare metadata/items with the source, copy exact JSON or download it. Auto-detect and explicit format modes use the same MoonBit APIs.

There is no server, telemetry, URL downloader or external feed rendering. HTML is inert text. Parsing runs in a disposable Worker; the browser UI limits input to 2 MiB and execution to 5 seconds. The list displays the first 100 items; downloaded JSON retains all parsed items. Standalone Entry uses the library/example API above; the Playground's Atom mode currently accepts Feed Documents.

```sh
node scripts/build-playground.mjs
node scripts/verify-playground.mjs
# Serve _build/playground-site with any static HTTP server.
```

The Pages workflow builds the parser from a successful main CI commit. Nothing precompiled is checked in.

## Architecture and development

`src/xmlmini` (XML + scoped namespaces + resource budgets) → `src/detect` → `src/rss`, `src/atom`, `src/jsonfeed` → `src/model` → `src/output` → CLI / Playground. The core library performs no filesystem or network I/O. [Architecture](https://github.com/jojochensmart-lab/moonfeed/blob/main/docs/ARCHITECTURE.md) and [December acceptance evidence](https://github.com/jojochensmart-lab/moonfeed/blob/main/docs/FINAL_ACCEPTANCE_2026_12.md) provide details.

```sh
moon info
moon fmt
moon check --deny-warn
moon test --deny-warn
moon build --deny-warn
node scripts/verify-targets.mjs wasm-gc wasm js
node scripts/verify.mjs --cli-only
node scripts/build-playground.mjs
node scripts/verify-playground.mjs
# With a system C compiler, on supported native hosts:
node scripts/verify-targets.mjs native
```

Version 0.4.1 has 250 tests per target and mode. The target script runs check/test/build in debug **and release**, rejects warnings and runs six examples. CI covers Linux/Windows/macOS for the portable targets and Linux/macOS for native. The six runnable examples are `examples/jsonfeed`, `rss`, `atom_feed`, `atom` (independent Entry), `basic` (detection/model), and `errors`.

To verify the Mooncakes package in a fresh MoonBit project, run `node scripts/verify-registry.mjs <new-directory>` from the matching Git tag. The v0.4.0 tag runs five README examples and 18 public API cases on wasm-gc, wasm and JS. The 0.4.1 script adds three patch cases for use when that version reaches Mooncakes. See the [GitHub Release](https://github.com/jojochensmart-lab/moonfeed/releases/tag/v0.4.1) for the 0.4.1 source-package verification.

## Limits and safety

- String input is already decoded Unicode; no arbitrary encoding conversion. CLI/file upload validates UTF-8.
- XML external DTD/entity/file/network loading is prohibited. Small internal **text** entities are supported; internal markup and parameter-entity expansion remain explicitly unsupported. No schema, XPath, full DTD validation or XML 1.1.
- Shared entity budgets: depth 32, 65,536 references, 16,777,216 work units, 8,388,608 output bytes; input 16,777,216 bytes, element depth 256 and per-value 1,048,576 characters. Empty expansion is charged. Unsupported input and limits return errors.
- MIME comparison implements verified general/selected registered rules; arbitrary registry defaults and specialized equivalence remain outside the full conformance claim.
- Unknown extensions are isolated or retained by the appropriate document API; normalization does not promise lossless source reserialization.
- No remote downloader, HTML discovery, Atom Publishing Protocol or signature verification. No performance/user-adoption claims without measurement.

## License and standards

[Apache-2.0](LICENSE). No third-party MoonBit dependencies. MoonBit compiler/core are build/runtime prerequisites, not vendored libraries. UI examples are original and use system fonts; no external assets or analytics. Standards references: [RSS 2.0](https://www.rssboard.org/rss-specification), [JSON Feed 1.1](https://www.jsonfeed.org/version/1.1/), [RFC 4287](https://www.rfc-editor.org/rfc/rfc4287.html), [XML Namespaces](https://www.w3.org/TR/REC-xml-names/).

Historical fixes and immutable prior releases are documented in [CHANGELOG](CHANGELOG.md), [0.3.2 acceptance](https://github.com/jojochensmart-lab/moonfeed/blob/main/docs/FINAL_ACCEPTANCE_0.3.2.md), and the dated audit documents under `docs/`.
