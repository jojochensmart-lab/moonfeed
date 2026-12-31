# MoonFeed 0.4.1

This patch release fixes JSON Feed attachment sizes and Atom entry bodies. It uses the same public API and typed model as 0.4.0. The patch is distributed through GitHub, and the current Mooncakes package is 0.4.0.

- **JSON Feed.** Integer byte counts retain full UInt64 precision when written as decimal or exponent notation. Nonintegral values and values outside the UInt64 range return a field error.
- **Atom.** Inline MIME text reaches `content_text` and inline `text/html` reaches `content_html`. Use the strict Atom document API for XML content and external content metadata.
- **Verification.** A Linux format check runs in CI. The registry smoke test exercises the patch through a fresh consumer project alongside the README examples.

## December acceptance checklist

| Requirement | Evidence and reproduction |
| --- | --- |
| 1. MoonBit and RC3 | Library, CLI and browser bridge are written in MoonBit. CI pins and checks compiler `v1.0.0-rc3+59b6157b9` with matching core. |
| 2. Public GitHub repository | [Source history](https://github.com/jojochensmart-lab/moonfeed/commits/main) and [0.4.1 changes](https://github.com/jojochensmart-lab/moonfeed/compare/v0.4.0...v0.4.1) document the release. |
| 3. Core functions | RSS 2.0, Atom 1.0 and JSON Feed 1.1 converge on the typed Feed model. RSS/Atom share the bounded XML reader. The CLI and Playground share the serializer. |
| 4. Reproducible README | The [README](../README.md) provides a working Mooncakes install, instructions for running the 0.4.1 source, an initial parse, all three formats, typed errors and CLI/Playground use. |
| 5. Continuous integration | [MoonBit CI](https://github.com/jojochensmart-lab/moonfeed/actions/workflows/ci.yml) checks formatting and runs check/build/test in debug and release. It audits the package and runs Chromium on Linux. |
| 6. Runnable examples | Six examples in [examples](../examples/) run on the supported targets. Try `moon run examples/rss` or open the [live Playground](https://jojochensmart-lab.github.io/moonfeed/). |
| 7. Core tests | The suite has 250 tests per target and mode, including exact byte counts, Atom MIME bodies, scoped XML, date parsing and typed errors. |
| 8. Mooncakes | [`joanna/moonfeed@0.4.0`](https://mooncakes.io/docs/joanna/moonfeed%400.4.0) is the published package. Reproduce its independent installation with `node scripts/verify-registry.mjs <new-directory>` from v0.4.0. The 0.4.1 source package is available through GitHub. |
| 9. License | [Apache-2.0](../LICENSE) is [OSI approved](https://opensource.org/license/apache-2.0). The project contains no third-party MoonBit dependencies. Reference-project comparison used public engineering evidence. |

See the [GitHub Release](https://github.com/jojochensmart-lab/moonfeed/releases/tag/v0.4.1) for release-specific verification results. The [0.4.0 acceptance report](https://github.com/jojochensmart-lab/moonfeed/blob/main/docs/FINAL_ACCEPTANCE_2026_12.md) records the earlier release and its abc2midi comparison.

## Comparison and scope

[abc2midi](https://github.com/Milky2018/abc2midi) provides a native command line and browser interface as well as multi-platform CI. MoonFeed offers a typed library, a Node.js CLI, a browser interface driven by the same parser, and a registry installation test. MoonFeed adopts the reference’s formatting check and additionally runs explicit build and package verification. Windows CI covers the portable targets. Native runtime coverage is Linux and macOS.

The [Atom conformance matrix](ATOM_RFC4287_COMPLIANCE.md) retains 25 PASS and 2 PARTIAL rows within its documented scope. The partial rows cover XML entity/serialization support and general MIME registration equivalence.
