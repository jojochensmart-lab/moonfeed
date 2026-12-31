# Changelog

## 0.4.1 — 2026-12-31

- Preserve attachment byte counts in JSON Feed when integers use decimal or exponent notation, and reject fractional counts at their original precision.
- Keep inline Atom MIME text and HTML in normalized feed items. XML bodies and external content remain accessible through the strict Atom document API.
- Check MoonBit formatting in Linux CI alongside the existing cross-platform check, build and test matrix.
- Extend the independent registry verification to cover both fixes and rejection of fractional attachment sizes through the public API.

## 0.4.0 — 2026-12-30

- Recognize RSS/Podcast extension elements by namespace URI and local name using the shared NamespaceReader; reject undeclared prefixes, duplicate expanded attributes and invalid namespace declarations.
- Accept JSON Feed 1.1 singular author fallback while preserving authors-array precedence and inheritance.
- Apply application/json's registered no-effect charset semantics without changing private MIME parameter comparisons.
- Add bounded XML line/column/context diagnostics to CLI and browser errors without changing typed error payloads.
- Add a static MoonFeed Playground powered by the compiled MoonBit parser, with file/text input, auto/manual format, exact JSON copy/download and safe inert HTML display.
- Share the existing JSON serializer between CLI and Playground; preserve exact UInt64 output.
- Pin compiler/core to 1.0.0-rc3+59b6157b9; add debug/release, macOS and native library CI plus CI-gated GitHub Pages deployment.
- Retain the explicit RFC audit limits: 25 PASS / 2 PARTIAL / 0 FAIL. No external XML resources or third-party parser dependency added.

## 0.3.2 — 2026-11-30

- Documentation: use let-bound inputs in four README examples to avoid RC1 multiline-string deprecation. Independently compile those examples against registry 0.3.2 alongside the retained 17 integration cases (21 per target, zero compiler warnings). The published ZIP and tag remain unchanged.

- Fix RFC 4287 XML content processing before generic text/*, including text/xml and text/*+xml; retain mixed markup and plain text restrictions. Four focused public API regressions bring the retained 222 cases to 226.
- Exclude historical machine-path audit documents and application materials from future ZIPs; retain originals on GitHub. Audit archive contents and source hashes without publishing during CI.
- Pin compiler and matching core to 1.0.0-rc1+3c0520448, with actual-version enforcement on Linux/Windows; cover default/JS/wasm check, test, build, six examples and CLI smoke.
- Align exact registry installation checks with 0.3.2, including the repaired XML content path. Published successfully once under joanna; registry checksum matches the audited archive, and an independent registry consumer passes 17 tests on wasm-gc, JS and wasm.
- Public APIs and historical minimum v0.10.14 remain compatible. RFC 4287 stays 25 PASS / 2 PARTIAL / 0 FAIL; this corrects the independent 0.3.1 result of 24/2/1 (A22). No complete-conformance claim. See [release notes](docs/RELEASE_0.3.2.md).

## 0.3.1 — 2026-11-24

Patch release for XML entity safety, declaration/MIME correctness and toolchain compatibility. Public signatures, model layouts and traits remain compatible; validation/resource-limit behavior tightens. Default and JS each pass 222 tests on v0.10.14, v0.10.18 and v0.10.22, with no compiler warnings. RFC 4287 remains 25 PASS / 2 PARTIAL / 0 FAIL, not complete conformance. See [release notes](docs/RELEASE_0.3.1.md).

- Final review: restrict charset value case-folding to the six verified registrations, retaining unknown/private values instead of conflating their links. Add four public/whitebox regression cases for charset distinctions and cumulative forward empty-entity budgets through Reader and NamespaceReader (222 tests). See docs/MAINTENANCE_0.3.1_FINAL_REVIEW.md.

- Security follow-up: replace recursive entity expansion with explicit frames and shared depth/reference/work/UTF-8-output limits; bound input and element depth, preserve the per-value character ceiling, and retain sticky typed errors. Empty replacements cannot bypass the work/reference budget.
- Reject parameter-entity NDATA declarations, applicable undeclared/cyclic entity dependencies, and attribute defaults referring to entities before declaration; preserve legal general-entity forward references and prohibit external resource loading.
- Compare multipart/related embedded type/subtype case-insensitively while retaining case-sensitive boundary and opaque values. Validate required type/boundary, nested type syntax, boundary grammar and duplicate known related parameters; retain unknown parameter occurrences and original attributes.
- Add 22 focused tests (218 before the final four review tests, original 196 unchanged) and real-process CLI declaration/amplification checks. v0.10.14/v0.10.18/v0.10.22 pass both targets, examples and CLI without warnings. Matrix remains 25 PASS / 2 PARTIAL / 0 FAIL; see docs/SECURITY_0.3.1_FIX.md.

- Add context-specific RFC 2822 quoted CR/LF support for Atom authors/contributors, preserving the source string and strict MIME header rules; matrix A13 is now PASS, with A05/A20 still PARTIAL (25/2/0).
- Add verified RFC 5023 Atom type and RFC 3676 text/plain format/delsp parameter-value comparison rules; preserve case-sensitive boundary/unknown values and repeated-parameter multiplicity.
- Tighten XML BOM, DOCTYPE characters/references, PUBLIC/ATTLIST/ELEMENT/NOTATION syntax, entity-value reference timing and attribute normalization; reject malformed UTF-8 bytes in CLI files/stdin without silently substituting characters.
- Replace 13 deprecated derive declarations with equivalent explicit Eq/Debug implementations and two integer conversions with to_int64, retaining v0.10.14 support and public interfaces. No warnings are suppressed.
- Earlier maintenance step preserved 180 existing cases and added 16 focused tests (196 before the security follow-up), plus real-process UTF-8 CLI smoke. That step made no version bump or publication; published 0.3.0 stays unchanged. See docs/RFC4287_REMAINING_GAPS_AUDIT.md.

## 0.3.0 — 2026-11-23

This release includes the RSS/XML formal-acceptance fixes and the functional improvements previously developed on main. The public model layouts and parser signatures remain unchanged. Local and minimum-version checks cover 180 tests on each target; full RFC 4287 conformance is not claimed (24 PASS / 3 PARTIAL / 0 FAIL).

- Formal RSS acceptance fix (2026-11-23): accept title-only, description-only and mixed items without optional guid/link. Preserve source guid/link priority; represent absent unified IDs as an empty String and missing URLs as None without fabricating identity. Keep the title-or-description requirement in both parsing and direct normalization.
- Enforce the one-root XML document boundary in the shared Reader/NamespaceReader: reject root-external text, references, CDATA, additional roots and missing roots; consume and validate trailing comments/processing instructions while accepting XML whitespace and legal Misc. Existing RSS/Atom entry-point guards remain as a backstop.
- Add 20 independent regression tests (180 total on default/JS), update two obsolete RSS expectations to standard-conforming assertions, and extend real-process CLI smoke for the formal feedback. See `docs/RSS20_FORMAL_ACCEPTANCE_FIX.md`. These fixes, previously delivered to GitHub separately, are included in 0.3.0.

- Final delivery audit (2026-11-02): synchronize technical application supplements without overwriting originals; document three remaining Atom limits, propose 0.3.0 for the functional additions, and exclude the legacy tracked application filename from package archives.

- Complete JSON Feed attachment mapping and validation, align explicit JSON BOM handling, and expose common model/format types from the root package without changing existing model layouts.
- Correct RSS default/itunes namespace scope, reject out-of-document data, inherit channel language, preserve XML error reasons, isolate Atom inherited author arrays and guard date-number overflow.
- Align the CLI version with module 0.3.0 and preserve item language in normalized JSON; add four runnable examples and reproducible source/registry acceptance scripts. The new registry consumer checks latest resolution against exact 0.3.0 and covers the formal acceptance feedback.
- Retain 147 existing tests and add 13 focused cases (160 total). Correct seven Podcast XML fixture suffixes; strengthen attachment and version assertions.
- Admit RFC 2822 DEL in permitted email contexts and correct the audit's unsupported obsolete quoted-CR/LF boundary: 24 PASS / 3 PARTIAL / 0 FAIL. Full RFC 4287 conformance is not claimed.
- Protect the renamed private application document in the package manifest and add a proposal-to-code evidence table. These source changes were absent from 0.2.0 and are included in 0.3.0.

- Add bounded internal DTD support for text-only general entities, `ATTLIST` default attributes, and CDATA/tokenized attribute normalization; reject recursive, external, markup, and over-budget entity expansions with XML errors.
- Apply RFC 2046 case-insensitive parameter-value comparison for `message/external-body` access-type, permission, and mode; retain RFC 2045 case-sensitive defaults for other values.
- Add Atom typed-error path assertions and MIME quoted-pair, DTD namespace-default, entity expansion and rejection tests; this was the 147-test checkpoint, superseded by the 160-test final regression.
- Share RFC 3986 IPv6/IPvFuture literal validation between namespace URI references and Atom IRI parsing; add valid/invalid authority vectors.
- Remove the arbitrary 32-level email-comment nesting cap and cover 64 nested comments in the Atom conformance tests.
- Validate RFC 3987 IRI characters by component, cover Unicode/private-use boundaries, and preserve extended XML Base characters during RFC 3986 resolution.
- Add RFC 2822 obsolete local/domain and folded-address conformance vectors.
- Record the IERS leap-second review and maintenance process; test rejection of the unannounced 2026-12-31 candidate date.
- Record the remaining XML 1.0 DTD and MIME parameter boundaries; do not claim full RFC 4287 conformance.

## 0.2.0 — 2026-10-22

- Validate Atom namespace URI-reference scheme and authority structure, userinfo/port syntax, bracket placement and escape boundaries; keep exact URI spelling and relative namespace support. Add targeted positive/negative vectors (138 tests total).
- Add `.moonignore` so the local untracked application form, including contact details, is excluded from Mooncakes archives.
- Publish additive Atom document APIs as 0.2.0 after CI and clean registry-install verification.

- Validate RFC3066 language-tag syntax in strict Atom document APIs, preserving inheritance, overrides, empty XML reset and legacy API behavior.
- Normalize physical XML line endings and literal attribute whitespace separately from character references; validate declaration syntax/order/strict placement and XML names; skip general processing instructions.
- Validate IPv6/IPvFuture and RFC3987 Unicode/private-use ranges; reject malformed namespace-reference characters without normalizing namespace identity.
- Parse MIME comments/folding/quoted parameters, compare alternate link types/languages without dropping meaningful parameters, and fix summary classification for commented text MIME types; diagnose malformed email folding.
- Third-round baseline: add 20 independent conformance tests (137 total), an API migration policy, nine-row gap audit and October resubmission materials. No version change or Mooncakes publication at that stage.

- Add Atom Feed/Entry document APIs with distinct public result types and retained source, people, links, categories, rights, generator, content and expanded-name extension metadata. Existing normalization signatures remain unchanged.
- Add XML Base scope and RFC 3986 reference resolution, retaining original and resolved references and a caller-supplied retrieval base.
- Validate document cardinality, author conditions, content/link/summary rules and Atom-specific date syntax; retain precision, year 0000, recorded leap seconds and unknown-local-offset markers.
- Preserve XHTML/XML content and decode Base64 content; cover RFC examples, URI resolution vectors and semantic errors with 29 new tests (117 total).
- Add an executable Atom document equivalence example to CI and update the compliance matrix with remaining XML/IRI/language/email/MIME gaps. These Atom document additions were included in the 0.2.0 release; later Unreleased work is listed above.

- Resolve Atom element and attribute names by namespace URI and local name in parsing and format detection; arbitrary prefixes are supported and foreign elements with colliding names are ignored.
- Preserve the existing XML event API for RSS while adding namespace scope, reserved binding, unqualified attribute, and duplicate expanded-attribute handling.
- Add Atom namespace equivalence and XML namespace edge-case tests, and document the remaining RFC 4287 compatibility gaps.

## 0.1.0 — 2026-10-03

- Introduce unified Feed, FeedItem, Author, Attachment, and FeedLink types.
- Parse JSON Feed 1.1 and normalize its initial supported field set.
- Add typed JSON errors, fixtures, runnable example, and initial architecture notes.
- Adopt MoonBit >= v0.10.14 and the internal src/xmlmini reader for XML parsing.
- Remove MoonBit deprecated syntax warnings from the project code.
- Add RSS 2.0 parsing and normalization for channel/item core fields, categories,
  authors, stable guid/link identity fallback, dates, and enclosures.
- Add RSS technical-blog and Podcast-like fixtures plus XML edge-case tests.
- Add Atom 1.0 parsing and normalization for feeds, entries, links, authors, categories, text constructs, and enclosures; retain date strings unchanged.
- Add Atom fixtures for minimal, full, prefixed, enclosure, multiple-entry, release, and technical-blog shapes, plus typed error tests.
- Add lightweight JSON Feed/RSS/Atom format detection and a unified parse entry point that preserves typed parser errors.
- Add typed RFC 3339 and RSS date parsing, timezone offset normalization, and unified UTC Unix-second values while preserving source dates.
- Integrate optional and required parsed dates into Feed / FeedItem; malformed optional dates retain raw values, invalid Atom updated dates return typed errors.
- Publish `joanna/moonfeed@0.1.0` to Mooncakes.

- Add CLI `detect`, `inspect`, and `normalize` commands.
- Add deterministic normalized Feed JSON serialization with the core JSON serializer.

## 0.1.1 — 2026-10-20

- Parse Apple Podcasts/iTunes RSS show and episode metadata through a dedicated API; normalize episode duration into enclosure attachments.
- Add Podcast metadata coverage for show and episode fields, validation errors, and CLI normalized output.
- Document Podcast support, API usage, supported fields, and current XML/extension limitations.

## 0.1.2 — 2026-10-20

- Export `detect_format(...)` from the root package so registry users can call the documented format detection API.
