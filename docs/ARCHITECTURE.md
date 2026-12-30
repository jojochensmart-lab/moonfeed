# Architecture

## Boundaries

- Root package `joanna/moonfeed`: existing normalization APIs plus `parse_atom_document` / `parse_atom_document_with_base` and re-exported Atom document types.
- `src/detect`: JSON/RSS/Atom classification using the XML reader's expanded root name.
- `src/model`: shared `Feed`, `FeedItem`, `Author`, `Attachment`, and `FeedLink` types.
- `src/jsonfeed`: JSON decoding, supported-field validation, and normalization.
- `src/rss`: RSS XML event consumption, RSS-specific raw types, typed validation, and normalization.
- `src/atom`: Atom 1.0 XML event consumption, field validation, and normalization.
- `src/output`: shared normalized JSON serialization for CLI and browser, retaining exact integer lexemes.
- `playground/bridge`: real MoonBit foreign-library ESM frontend; `playground/web` is a static UI using a disposable Worker, never a second feed parser.
- `examples/basic`: executable JSON Feed example with typed error handling.
- `cli`: Node.js-hosted executable frontend for detect, inspect, and normalized JSON output; it delegates parsing to the public unified entry point.
- `fixtures/jsonfeed`, `fixtures/rss`, and `fixtures/malformed`: small inputs used by tests and review.

RSS and Atom XML parsing share `src/xmlmini.NamespaceReader`; names are expanded once using scoped namespace URI/local name rules. Podcast's canonical Apple URI is recognized regardless of prefix/default binding; unqualified core RSS attributes cannot be impersonated by foreign attributes. `moon.mod` has no non-core dependency. Development/acceptance compiler and core are pinned to `1.0.0-rc3+59b6157b9`, CLI `0.1.20261218`. Earlier minimum/toolchain records below are historical. Native library/examples are verified on Linux/macOS; the Node CLI remains the supported file-I/O interface.

## CLI data flow

`File or stdin -> CLI -> parse(input) -> Detection -> Format Parser -> Normalization -> Unified Feed -> Inspect or core JSON serialization`

The CLI contains no format parser. It reads bytes/text through Node.js host APIs, calls the same library parser used by applications, and serializes its result with the MoonBit core JSON AST/stringifier.

## Data flow

`RSS/XML String -> src/xmlmini events -> RSS Node view -> RSS Channel/Item -> unified Feed`
`Atom/XML String -> src/xmlmini events -> Atom node view -> Atom normalization -> unified Feed`

`Atom/XML String -> namespace/base/language-scoped node view -> document validation -> AtomDocument(FeedDocument | EntryDocument)`

`JSON String -> core/json AST -> validated fields -> unified Feed`

`src/xmlmini` is a deliberately small internal event reader for the feed formats. Its original event API preserves qualified names for RSS. A namespace-aware event API expands element and attribute names to `(namespace URI, local name)`, tracks inherited and rebound prefix scopes, handles default namespace reset, applies the implicit `xml` binding and reserved-prefix constraints, leaves unprefixed attributes outside the default namespace, and rejects duplicate expanded attribute names. It also handles XML declarations, start/end/self-closing tags, quoted attributes, text, CDATA, comments, the five predefined XML entities, decimal/hex numeric entities, and mismatched or unclosed tags. An internal DTD subset can declare text-only general entities and default attributes; entity expansion uses explicit frames and document-wide depth/reference/work/UTF-8-output budgets, plus input and element-depth limits. The reader does not process parameter entities, external DTDs/entities, markup entity replacement, content-model validation, XML 1.1, schemas, XPath, streaming I/O, encoding conversion, or all XML well-formedness constraints. See [XML parsing scope](XML_PARSING_SCOPE.md).

## Format detection and unified parser

Input is lightly classified by `src/detect` before the selected format parser runs:

Input
  ↓
Format Detection
  ├ JSON Feed candidate
  ├ RSS
  └ Atom
  ↓
Format-specific parser
  ↓
Normalizer
  ↓
Unified Feed Model

The detector skips a leading UTF-8 BOM and XML whitespace, then uses the namespace-aware reader to consume comments and the XML declaration before inspecting the root element. A leading opening brace selects a JSON Feed candidate; it does not validate JSON or the Feed schema. An unqualified `rss` root selects RSS. `feed` or `entry` selects Atom only when its expanded namespace URI is `http://www.w3.org/2005/Atom`, independent of the chosen prefix. Other roots or namespace URIs are UnknownFormat; malformed namespace bindings are MalformedPrefix.

Detection is deliberately not complete format validation and does not parse the full document. Each existing parser owns syntax and schema validation. The unified ParseError preserves a DetectError or the corresponding JSON Feed, RSS, or Atom typed parser error. Maintenance/0.3.1 passes the original input through dispatch: the XML Reader consumes exactly one leading BOM and JSON parsing handles its own leading BOM. Redundant XML builder/wrapper removal is eliminated so repeated signatures cannot disappear across layers. Explicit format-specific entry points remain public.
## RSS parser layer

`src/rss/parser.mbt` consumes `src/xmlmini` events and builds a small private element view. RSS core fields are matched by their full unprefixed names; prefixed extension names remain intact and are ignored by core mapping. Text and CDATA are combined; surrounding XML whitespace is trimmed; entities are decoded by the internal reader; repeated `category` children remain ordered; self-closing elements are valid empty elements.

The raw public RSS types retain channel metadata such as generator, docs, ttl, image, comments, source, guid permalink state, and enclosure attributes. The parser requires RSS root version `2.0`, one channel, channel `title` / `link` / `description`, and item `title` or `description`. An enclosure must be empty and have nonempty `url`, `type`, and unsigned decimal `length` attributes.

## RSS normalization layer

`src/rss/normalize.mbt` maps RSS raw values into the existing unified model:

- channel title and description map to `Feed.title` and `Feed.description`;
- channel link maps to `Feed.home_page_url`;
- channel categories map to `Feed.categories`;
- `lastBuildDate`, falling back to `pubDate`, maps to `Feed.updated`;
- item guid maps to `FeedItem.id`; if absent, nonempty item link is the stable fallback;
- an item with neither guid nor nonempty link has `id = ""` to represent an absent source identity without changing the public String field or generating a value; missing link remains `url = None`, and raw guid/link remain optional;
- item title and link map to `title` and `url`;
- item description is retained as both `summary` and `content_html` because RSS does not declare its markup semantics;
- author becomes an `Author` with `name`; repeated categories become `FeedItem.categories`;
- enclosure maps to one `Attachment` with url, MIME type, and byte length.

RSS `source`, comments, guid permalink metadata, generator, docs, ttl, and image are retained in the raw RSS API. Fields with no unified-model slot are not silently used to invent semantics. The RSS parser also recognizes the standard Apple Podcasts/iTunes namespace for enclosure duration in the common model; `parse_podcast_rss` returns a separate `PodcastFeed` wrapper for show and episode metadata.

## Atom document API and semantic retention

The new document API returns distinct Feed and standalone Entry variants. It validates the implemented RFC 4287 requirements without constructing a synthetic Feed for an Entry. The root module exports AtomDocument, AtomFeed, AtomEntry, AtomMetadata, AtomPerson, AtomLink, AtomCategory, AtomText, AtomContent, AtomDate, IriReference and expanded markup types.

Each Atom node carries inherited xml:lang and xml:base. Base resolution parses scheme/authority/path/query/fragment and implements RFC 3986 path merging and dot-segment removal. Empty and fragment XML bases are resolved normally; XML Base LEIRI spaces remain unescaped in returned bases. Reference values carry raw/resolved/is_absolute; a caller may supply a retrieval URI. IDs are absolute and preserved character-for-character rather than base-resolved or normalized.

Feed/entry singletons, required values, structural placement, author conditions, alternate-link tuples, content/link presence and mandatory summaries are checked. Source uses optional feed metadata rules. Effective authors follow entry, then source, then feed; rights inherit from the containing feed. Source, contributors/email, all links/categories, generator, rights, icon/logo and expanded-name extension trees remain accessible. Metadata/source IDs are retained.

Text and HTML reject child elements. XHTML requires a single div in the XHTML namespace and preserves mixed content; the wrapper is excluded from AtomContent.markup while retained in raw. XML media types retain expanded markup, text media types retain text, binary types validate/decode Base64, and external src content must be empty. Missing external type remains unknown. Link length_raw preserves arbitrary-size decimal integers even when UInt64 conversion is unavailable.

AtomDate applies uppercase T/Z and RFC 3339 calendar rules, preserves fractional digits and -00:00, supports Gregorian year 0000 and recorded positive leap seconds. Leap transitions use public-domain IANA/IERS data through 2017-01-01; the latest announcement review and maintenance process are in [LEAP_SECONDS.md](LEAP_SECONDS.md). POSIX seconds cannot distinguish a leap second from the next second, so raw/leap_second/fractional_digits remain explicit.

The retained XML tree is semantic, not a byte-preserving serializer: comments, processing instructions and original namespace prefixes are not retained. XML declarations (syntax/order/strict placement), general PI skipping, XML Name, physical line endings and literal attribute whitespace are processed. Character references are decoded after physical normalization. Internal DTD text entities and declared default attributes are processed within documented safety and syntax limits; external/parameter entities, replacement markup and full validity checking are not. Namespace URI-reference and Atom IRI checks validate RFC 3986/3987 component grammar, including IPv6/IPvFuture IP-literals; XML Base preserves and resolves LEIRI characters. The email parser accepts common obsolete addr-spec forms and XML-representable DEL; obsolete quoted CR/LF remains unsupported (A13). Arbitrary registered media-type parameter comparison semantics remain incomplete. See [XML_PARSING_SCOPE.md](XML_PARSING_SCOPE.md) and the [Atom compatibility matrix](ATOM_RFC4287_COMPLIANCE.md).

Strict document validation recursively checks explicit xml:lang using RFC3066 syntax without a registry lookup. hreflang uses the same grammar without the XML empty-reset exception. `media.mbt` parses MIME tokens/comments/FWS/quoted parameters and compares parameter multisets while retaining raw values; charset and the RFC 2046 case-insensitive `message/external-body` parameters are normalized, while other parameter values remain case-sensitive by default. Both content dispatch and summary requirements use parsed MIME essence. `src/xmlmini/ip_literal.mbt` validates IPv6/IPvFuture for both namespace references and Atom IRIs; Atom IRI Unicode component ranges are also checked. These are implementation checks, not third-party conformance certification.

See [API_COMPATIBILITY](API_COMPATIBILITY.md) for strict versus legacy behavior and published/source release boundaries. Only internal reader constructors gain an optional strict_declaration argument; root package signatures and document models are unchanged.

## Legacy Atom normalization and migration

src/atom consumes the shared src/xmlmini event stream. It requires feed id, title, and updated, and requires entry id, title, and updated. Feed id is validated but the shared model has no feed-id field. Entry ids are copied verbatim and are never synthesized. Original date strings remain available; successfully parsed dates also carry normalized UTC instants. Invalid required updated dates return typed errors.

Feed subtitle maps to Feed.description; feed self and alternate links map to feed_url and home_page_url. Entry alternate links map to FeedItem.url; enclosure links map to attachments. An omitted rel defaults to alternate. The first alternate and first self link are used. Link type, hreflang, and title metadata outside enclosure attachments are not retained. Unknown rel values are ignored because Feed has no link-collection slot.

Atom person names and URIs map to Author.name and Author.url. Multiple authors are retained. An entry with no author inherits feed authors; an entry with its own author list uses that list. `xml:lang` is inherited by feed and entry and an empty value clears the inherited language. Contributors and person emails have no shared-model fields and are not placed in authors. Atom category term attributes populate categories; a missing term raises a path-specific error.

Text constructs default to type=text: text maps to content_text, html maps to content_html, and xhtml is reduced to readable descendant text and mapped to content_html. Other media types are not mapped to content fields yet. XML event order is retained while extracting nested XHTML so mixed text stays in order. Feed/entry rights, generator, icon, logo, entry source, feed id, and unsupported person/link details have no slots in the shared model and are discarded during normalization.

Every field lookup compares the Atom namespace URI and local name. The legacy normalization APIs retain their Feed return type and historical permissive common-field behavior, including legacy inputs lacking constraints now checked by the document API. They still accept Feed Documents only and discard values without unified-model fields. Their links now use the shared base resolver. Callers requiring standalone Entry semantics, validation or retained Atom metadata should migrate to the document API; a full-conformance claim does not apply to either API until the audited gaps are closed.
## Dates and errors

Parser output follows the path Format parser -> raw date -> src/datetime -> normalized UTC representation -> unified Feed model. The existing String? date fields remain available as extracted by their format parsers. Feed.updated_at, FeedItem.published_at, and FeedItem.updated_at hold an optional DateTime { raw, unix_seconds }; Unix seconds use Int64, giving a comparable and serializable UTC instant. The MoonBit v0.10.14 core library has no calendar parser suitable for these feed formats, so src/datetime implements only the constrained feed-date subset.

RFC 3339 requires Z or a numeric ±HH:MM offset. RSS accepts an optional abbreviated weekday, English three-letter month names, GMT, UTC, or numeric ±HHMM / ±HH:MM offsets. Weekdays are syntax only and are not verified against the calendar date. Ambiguous abbreviations such as EST, PST, and CST return UnsupportedTimezone; no DST database or abbreviation guessing is used.

Calendar fields, Gregorian leap years, clock fields, and offsets are validated. Supported years are 0001–9999. The general date parser rejects leap seconds; the strict Atom document API accepts only recorded positive leap seconds and retains their identity in AtomDate. Announcement sources and the update procedure are documented in [LEAP_SECONDS.md](LEAP_SECONDS.md). RFC 3339 fractional digits must be nonempty and are truncated to whole seconds in the general date parser; the Unix value denotes the beginning of that second.

Invalid optional JSON Feed/RSS dates and Atom published values do not reject the Feed: raw remains intact and the parsed field is None. Atom feed/entry updated values are required; an invalid value returns InvalidDateTime with its field path and typed DateTimeError. A missing required Atom updated retains the existing missing-field error.

Atom also raises InvalidXml, InvalidAtomRoot, and InvalidRequiredField errors with paths such as feed.entry[2].link[1].href or feed.entry[1].category[0].term.

RSS raises typed errors with paths such as `channel.item[2].enclosure.url`. Invalid XML, unsupported versions, missing channel/title/link/description, invalid enclosure attributes, and items missing both title and description are distinguished. Both parse_raw and direct normalize enforce item content presence. The operation is atomic and does not return partial feeds; identity absence alone is valid RSS.

## Verification and growth

Released 0.3.0 has 180 tests; maintenance/0.3.1 preserves them and adds 16 compatibility, 22 security/declaration/MIME and 4 final-review cases (222 total). Local v0.10.14/v0.10.18/v0.10.22 each pass default/JS tests, check/build, six examples and CLI smoke with zero compiler warnings. Explicit Eq/Debug implementations replace deprecated derives while preserving public traits, and integer conversion semantics are unchanged. See RFC4287_REMAINING_GAPS_AUDIT.md. CI checks default/JS, examples and CLI; local acceptance is `node scripts/verify.mjs`. For 0.3.1 delivery, validate main CI and registry installation against the exact release commit; historical runs cannot establish that result. See RELEASE_0.3.1.md.

The internal XML reader's DTD and entity policy is documented in [XML_PARSING_SCOPE.md](XML_PARSING_SCOPE.md). It never resolves external identifiers; its internal-subset support is limited to text entities and default attributes and does not amount to complete DTD processing.

Atom consumes the same internal XML event reader and normalizes into the shared model. Podcast RSS metadata is exposed through a separate wrapper so existing Feed and FeedItem layouts stay stable. Datetime normalization preserves source strings and stores normalized UTC instants in adjacent parsed fields.

## Current proposal-driven acceptance (2026-11-01)

Local verification now uses D:\MoonBit, moon 0.1.20261028 / moonc v0.10.18; the stated minimum remains v0.10.14. Root type re-exports are additive. JSON attachment decoding maps ordered resources into existing Attachment fields, validates sizes/durations and retains large-integer representations supplied by core/json. RSS keeps its raw QName reader for historical unbound-prefix behavior, tracking only inherited default and canonical itunes bindings to avoid foreign-field collisions and binding leakage; this is not a new generic namespace processor. Atom continues using NamespaceReader.

The previous 147-test baseline received 13 targeted additions (160 total); the later formal RSS/XML remediation adds 20 more (180 total). JSON attachment/version expectations were upgraded, and seven malformed Podcast fixture suffixes were corrected; no field assertions were removed. Six executable examples cover JSON, RSS, Atom Feed, Entry, auto detection and errors. `node scripts/verify.mjs` checks both targets and CLI positive/negative behavior; `scripts/verify-registry.mjs` separately validates the exact published 0.2.0 in a fresh consumer, not these Unreleased fixes.

Current matrix is 24 PASS / 3 PARTIAL / 0 FAIL. The prior A13 email completeness claim is corrected for unsupported obsolete quoted CR/LF. Full DTD validity validation is optional, not a parsing feature promised by the proposal. Final source acceptance and release boundaries: [FINAL_ACCEPTANCE](FINAL_ACCEPTANCE.md).
