# MoonFeed — December 2026 final acceptance

This is a technical evidence report. Personal application originals are neither modified nor included in distribution packages. The deadline supplied for this task is December 31, 2026, 23:59 Asia/Shanghai. This work began December 30. Release/remote evidence below must be completed with actual service results; local passes alone do not establish publication.

## Nine requirements

| Requirement | Implementation / reproducible evidence | Status at preparation |
| --- | --- | --- |
| MoonBit primary; compiler at least RC3 | Actual official `moonc v1.0.0-rc3+59b6157b9 (2026-12-22)`, CLI `0.1.20261218 (6ec65ea)`; matching core; strict CI version guard | Local PASS; remote pending |
| Public GitHub and clear history | [Repository](https://github.com/jojochensmart-lab/moonfeed); ordinary non-force pushes; protected prior versions | Existing public repo; final commit pending |
| Core features and structure | Three formats, normalized Feed, strict Atom Feed/Entry, scoped XML namespaces, dates, Podcast; shared output package | Local PASS |
| Reproducible README | Installation command, five executable code blocks, models/errors/CLI, safety limits, real Playground | Source updated; registry reproduction pending |
| CI check/build/test | RC3 pin; three OSes, portable targets debug/release, native Linux/macOS, examples/CLI/browser/package audit | Remote pending |
| Runnable example | Six existing examples run on all three portable targets in release mode | Local PASS |
| Core path tests | 226 existing cases retained, one invalid-namespace expectation corrected; 21 independent new tests, total 247 | Three targets × debug/release: 247/247 each, 0 warnings |
| Mooncakes publication | Intended minor `joanna/moonfeed@0.4.0`; immutable 0.3.2 preserved | Pending publication and registry installation |
| OSI license / provenance | Apache-2.0 LICENSE; no third-party MoonBit dependencies; original UI/examples, system fonts only | PASS |

## Actual defects and changes

1. RSS used raw qualified strings and a special `xmlns:itunes` tracker. Alternate/default Apple bindings were silently ignored; undeclared prefixes/expanded duplicate attributes were accepted by direct RSS. It now uses the same NamespaceReader as Atom. Seven of the initial nine independent namespace cases failed before repair; all now pass. Unqualified attributes remain separate from foreign same-local-name attributes.
2. JSON Feed 1.1 deprecated singular author was silently ignored despite its continued validity. Feed/item fallback, inheritance and plural-array precedence now share the person parser. Two independent tests failed before repair. Null/type checks, extensions, duplicate ID and UInt64 overflow regressions remain strict.
3. Atom MIME equivalence missed the registered no-effect application/json charset rule. The direct RFC 8259 §11 case failed before repair. The exception is confined to that media type/parameter; unknown/private charset and profile case distinctions remain intact.
4. XML syntax failures had no location in user-facing output. Additive `xmlmini.diagnose` returns a bounded excerpt and normalized reader cursor. CLI/browser append this while original typed variants and messages remain intact. It is a cursor estimate for some compound constructs, not a guaranteed byte/source-span range.
5. Browser experience was absent. A real MoonBit ESM bridge and static Worker UI now provide original examples, text/file input, auto/manual formats, items/metadata/attachments, exact JSON copy/download and true parser errors. Feed HTML is never executed and remote resources are never fetched.

## Local verification

- Actual RC3 official archives were installed in a separate ignored SDK on the data drive; existing SDKs and login homes remain intact. Compiler SHA-256: `185E2D51D0E8F64FBD08B78927F5F3EF10C88B7207ADCB3771ECD3222EDAE1B2`; core archive SHA-256: `C296C4CC51AD9F683C655687C7675AF5AEE628D781F499FE08B64330D9DC01FF` (download integrity identifiers, not claimed vendor signatures).
- `moon info` and `moon fmt` ran on RC3. Existing generated interfaces differ only in the generator header except the additive XML diagnostic. Formatter changes to Int32 preserve the existing 32-bit type and do not introduce numeric conversion changes. New output/bridge packages are additive. The development/acceptance requirement is now RC3; older tooling statements remain historical release evidence.
- `node scripts/verify-targets.mjs wasm-gc wasm js`: debug/release check/test/build, each 247/247, warnings denied; all six examples pass on all three targets.
- `node scripts/verify.mjs --cli-only`: positive/negative, optional RSS identity, malformed document boundaries, entities, invalid UTF-8 and version/output assertions PASS.
- `node scripts/build-playground.mjs` and `node scripts/verify-playground.mjs`: actual compiled parser, all formats in auto/manual mode, namespace-correct Podcast duration, invalid trailing XML, exact UInt64 output and inert HTML PASS.
- Native type-check locally passed. A pre-existing MinGW GCC 4.9.2 was later found, but cannot compile the RC3 runtime's current Windows APIs. This is not counted as a native runtime pass. Native Linux/macOS CI must succeed before delivery. A native file-I/O CLI is not claimed.
- `moon tree`: no third-party dependencies. Official `moon package` and byte-by-byte source audit passed before commit. Final release ZIP count/hash will be recorded after the release-source snapshot is finalized.

## Standards and remaining work

RFC 4287 matrix remains **25 PASS / 2 PARTIAL / 0 FAIL**, for the narrow rows actually tested. A05: internal markup/parameter entities and arbitrary XML serializations remain unsupported. A20: universal registered/private MIME defaults, aliases and special equivalence remain unsupported. These are real conformance limits, not closed by the test count. XML entity expansion still has cumulative reference/work/output/depth/input limits; empty expansion is charged; no external entity, DTD, network or local file loading is added. [Matrix](ATOM_RFC4287_COMPLIANCE.md), [release notes](RELEASE_0.4.0.md).

## Reference-project comparison

Reference: [abc2midi](https://github.com/Milky2018/abc2midi). Its README and workflow were inspected for engineering capabilities only; no music material/code was copied. The supplied approximate 70-point assessment is the committee's statement, not an independently measured score. Different domains do not support an honest numeric ranking from LOC or test counts.

| Dimension | Reference engineering capability | MoonFeed concrete evidence / limit |
| --- | --- | --- |
| Core technical depth | Notation compilation and multiple output pipelines | Three feed grammars, strict document semantics, IRI/base/lang/date processing, bounded XML entities; two disclosed broad conformance gaps |
| Functional completeness | Library, command line and browser tooling | Library + Node CLI + actual browser parser; no native file-I/O CLI or downloader claim |
| Code quality | Native MoonBit, zero package dependencies | Shared NamespaceReader, model and JSON output; typed errors; generated API review |
| Standards | Domain-specific notation/MIDI behavior | Independent RSS/Namespaces/JSON Feed/RFC vectors, strict negative cases, explicit 25/2 matrix |
| Stability | Regression-driven reference project | Before/after failures for actual defects, all 226 old tests retained, deterministic entity-budget tests |
| Test quality | CI checks/tests | Concrete fields/paths/numeric bounds, cross-format and debug/release checks; no weakened assertions |
| Cross-platform | Native + browser delivery | Linux/Windows/macOS portable CI; native Linux/macOS; Windows native runtime not verified |
| Ease of use | Browser Studio, CLI, installation | No-install Playground, file/stdin CLI, five README code examples, exact registry consumer |
| Delivery | Public repo/registry/site | CI-gated Pages, audited official package, exact-version registry/source checks, tag/Release required below |

These measures improve comparable engineering dimensions without claiming a score, adoption, performance or superiority not demonstrated by evidence.

## Final remote evidence

Preparation status: main/CI, formal publish, exact registry consumer, tag/Release and live browser checks are still pending. Replace this section only with actual observed results. A failed or blocked external step must remain disclosed.
