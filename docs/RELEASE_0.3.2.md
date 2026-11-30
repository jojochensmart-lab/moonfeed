# MoonFeed 0.3.2

**Status: released.** Registry timestamp: 11/30/2026 15:20:35. Published source: `1a54f4972c6b178c8e1b72fc21e4e18e6022618d`, annotated tag `v0.3.2`. Official publishing returned 200 OK once; the independent registry installation and all three targets passed. See [final acceptance](https://github.com/jojochensmart-lab/moonfeed/blob/main/docs/FINAL_ACCEPTANCE_0.3.2.md).

## Changes

- Fix Atom XML content classification: RFC 4287 section 4.1.3.3 requires XML media processing before generic text/*. `text/xml` and `text/*+xml` can contain XML children; mixed text, markup and original media type are preserved. Plain text and HTML restrictions remain intact.
- Keep all 222 previous tests and add four focused public API regressions, for 226 source tests. This is a test count, not a claim that all RFC requirements are implemented.
- Exclude historical machine-path audit files and application material from distributable ZIPs, retaining originals on GitHub. Audit required source/examples/resources, source hashes, credentials, paths and forbidden entries.
- Pin both compiler and matching core to `1.0.0-rc1+3c0520448` in Linux/Windows CI, enforce the actual compiler version, and run default/JS/wasm checks, tests, builds, six examples, CLI positive/negative cases and package audit.
- Complete exact registry installation verification for 0.3.2, including independent JSON Feed, RSS, Atom Feed, standalone Entry, XML-content precedence, namespaces, XML Base, entity budgets and MIME cases.

## Compatibility

Public functions, models and error variants remain unchanged. Historical minimum compatibility remains MoonBit v0.10.14; **competition acceptance requires moonc >= 1.0.0-rc1**, and uses the pinned RC1 above. Old toolchain compatibility does not satisfy that acceptance requirement.

The current scoped RFC matrix is **25 PASS / 2 PARTIAL / 0 FAIL**. A05 retains XML-input coverage gaps, including markup-producing/parameter entities and encoding conversion; A20 retains incomplete arbitrary registered MIME-parameter semantics. No complete RFC 4287 claim is made. The independent audit found published 0.3.1 to be 24/2/1 due to the repaired A22 case; the old version and its records remain immutable.

## Reproduce the published version

```sh
moon new moonfeed-final-check
cd moonfeed-final-check
moon add joanna/moonfeed@0.3.2
```

Add `import { "joanna/moonfeed" }` to `moon.pkg`, then use the README public API examples. From the source checkout, `node scripts/verify-registry.mjs <new-directory-outside-checkout>` creates a fresh registry consumer and checks/tests/builds wasm, wasm-gc and JS. This exact command installed registry 0.3.2 and passed all 15 scripted cases; two extra JSON error cases in the independent consumer brought its verified suite to 17 per target.

The immutable ZIP contains the preparation-time README/release-note snapshot. These describe their pre-publication state explicitly; this later GitHub documentation confirms the actual release. The final acceptance record is excluded from the ZIP. Tag v0.3.2 stays on the published source commit; later main changes are documentation-only, not a republished package.


## Verified release artifact

147 files; 211008 bytes; SHA-256: `BF1E306039FA46C70BF5E971496924F54D5FDABA4A1F9960367FC9E2A52EFD2B`. The registry checksum and all 147 installed files match. The package matches the Windows release CI audit; platform line endings can change ZIP hashes, and no cross-platform byte-identical archive claim is made.
