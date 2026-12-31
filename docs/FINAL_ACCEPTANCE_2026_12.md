# MoonFeed — December 2026 final acceptance

This is a technical evidence report. Personal application originals are neither modified nor included in distribution packages. The deadline supplied for this task is December 31, 2026, 23:59 Asia/Shanghai. This work began December 30. The links below distinguish the immutable release from subsequent documentation.

## Nine requirements

| Requirement | Implementation / reproducible evidence | Verified result |
| --- | --- | --- |
| MoonBit primary; compiler at least RC3 | Actual official `moonc v1.0.0-rc3+59b6157b9 (2026-12-22)`, CLI `0.1.20261218 (6ec65ea)`; matching core; strict CI version guard | PASS |
| Public GitHub and clear history | [Repository](https://github.com/jojochensmart-lab/moonfeed); ordinary non-force pushes; protected prior versions | PASS |
| Core features and structure | Three formats, normalized Feed, strict Atom Feed/Entry, scoped XML namespaces, dates, Podcast; shared output package | PASS |
| Reproducible README | Installation command, five executable code blocks, models/errors/CLI, safety limits, real Playground | PASS on three registry targets |
| CI check/build/test | RC3 pin; three OSes, portable targets debug/release, native Linux/macOS, examples/CLI/browser/package audit | PASS |
| Runnable example | Six existing examples run on all three portable targets in release mode | PASS |
| Core path tests | 226 existing cases retained, one invalid-namespace expectation corrected; 21 independent new tests, total 247 | Three targets × debug/release: 247/247 each, 0 warnings |
| Mooncakes publication | Minor release `joanna/moonfeed@0.4.0`; immutable 0.3.2 preserved | PASS |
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
- Native type-check locally passed. A pre-existing MinGW GCC 4.9.2 was later found, but cannot compile the RC3 runtime's current Windows APIs. This is not counted as a native runtime pass. Native library and example execution passed on Linux and macOS in CI. A native file-I/O CLI is not claimed.
- `moon tree`: no third-party dependencies. Official `moon package` and byte-by-byte source audit passed before commit. The release archive is identified below.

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
| Delivery | Public repo/registry/site | CI-gated Pages, audited official package, exact-version registry/source checks, annotated release tag and published release |

The comparison establishes which capabilities a reviewer can reproduce. It cannot establish a competition score or an overall ranking.

## Release evidence

- Release source on [main at `a694507c8340af701a73c25404f5c289521c2c87`](https://github.com/jojochensmart-lab/moonfeed/commit/a694507c8340af701a73c25404f5c289521c2c87). [Release CI](https://github.com/jojochensmart-lab/moonfeed/actions/runs/52865198145) passed on Linux, Windows and macOS 26 ARM. All three portable targets were checked, built and tested in debug and release on each OS. Linux and macOS also ran native. Every configuration passed 247/247 tests with compiler warnings denied. All six examples ran per target, alongside CLI positive/negative checks and package audits on all three hosts.
- [Published module](https://mooncakes.io/docs/joanna/moonfeed%400.4.0) · [registry metadata](https://mooncakes.io/api/v0/modules/joanna/moonfeed) · published **2026-12-31 07:57:29 UTC+08:00 (December 30 UTC, as dated in the changelog)**. The registry still lists 0.3.2 without withdrawal. The official ZIP contains 170 files. SHA-256 `98b7264cf55f17b0c731073adc32b87fddc6e64f52f429eaf039d9aaaaedc485`. The ZIP, registry checksum and per-file comparison with the Git export and independent installation agree.
- An independent RC3 consumer using `MOON_REGISTRY_API=1` installed `moon add joanna/moonfeed@0.4.0` from the registry with an isolated home. No path dependency, Git dependency or workspace. All 18 public API cases and five README cases passed on wasm, wasm-gc and JS along with check and build. Reproduce with `node scripts/verify-registry.mjs <unused-directory>`. Windows warned that the scaffold README symlink cannot be created under a standard account. This is independent of the compiler.
- [Tag](https://github.com/jojochensmart-lab/moonfeed/tree/v0.4.0) · [Release](https://github.com/jojochensmart-lab/moonfeed/releases/tag/v0.4.0) · [Playground](https://jojochensmart-lab.github.io/moonfeed/) · [Pages deployment and Chromium proof](https://github.com/jojochensmart-lab/moonfeed/actions/runs/52866251592). Live tests cover all three formats, the invalid document, invalid UTF-8, clipboard and download, inert HTML and mobile width. Public build.json reports 0.4.0. All five static source assets match Git. Compared with the local Windows build, the Linux-built browser module differs only in exponent padding in two compiler-generated numeric tables (`1e+12` and `1e+012` represent the same number).
- This report follows the release and is excluded from the package. The [current main tip](https://github.com/jojochensmart-lab/moonfeed/commits/main) and [current main CI](https://github.com/jojochensmart-lab/moonfeed/actions/workflows/ci.yml?query=branch%3Amain) also include the evidence update. The tag continues to identify the exact release.

## Change inventory

[Full 82-file comparison](https://github.com/jojochensmart-lab/moonfeed/compare/a5f115d...a694507) includes the following groups.

| Commit | Files and purpose |
| --- | --- |
| `0168ef9` | `src/rss`, `src/jsonfeed`, `src/atom`, `src/xmlmini`, `src/output`, CLI, Playground, independent tests, package metadata, generated interfaces, scripts and documentation |
| `188cc78` | Real browser acceptance in Chromium and Windows setup investigation |
| `03bc551` | PowerShell extraction and SHA-256 checks for matching Windows compiler and core |
| `4cff665` | Explicit URI/local selectors, namespace assertions, Pages permissions, source-archive exclusions and API documentation |
| `4350845`, `a694507` | All four macOS targets share a single official ARM runner. The Intel binary endpoint returned HTTP 403. Earlier macOS runner allocation delays did not count as passes. |

The package and source export exclude application originals. Earlier commits and 0.3.2 remain untouched. There is no native Windows runtime guarantee, browser standalone Entry mode, general XML processor or claim of universal MIME equivalence. Acceptance and ranking remain the organizers' decision.
