# MoonFeed 0.3.2

**Status: candidate / unpublished.** This is the pre-publication source snapshot. Registry availability, the immutable release commit/tag, CI URLs and independent installation results will be recorded in `FINAL_ACCEPTANCE_0.3.2.md` after successful publication. A ZIP built before publication records this preparation state; it must not be read as evidence that an installation has already succeeded.

## Changes

- Fix Atom XML content classification: RFC 4287 section 4.1.3.3 requires XML media processing before generic text/*. `text/xml` and `text/*+xml` can contain XML children; mixed text, markup and original media type are preserved. Plain text and HTML restrictions remain intact.
- Keep all 222 previous tests and add four focused public API regressions, for 226 source tests. This is a test count, not a claim that all RFC requirements are implemented.
- Exclude historical machine-path audit files and application material from distributable ZIPs, retaining originals on GitHub. Audit required source/examples/resources, source hashes, credentials, paths and forbidden entries.
- Pin both compiler and matching core to `1.0.0-rc1+3c0520448` in Linux/Windows CI, enforce the actual compiler version, and run default/JS/wasm checks, tests, builds, six examples, CLI positive/negative cases and package audit.
- Prepare exact registry installation verification for 0.3.2, including independent JSON Feed, RSS, Atom Feed, standalone Entry, XML-content precedence, namespaces, XML Base, entity budgets and MIME cases.

## Compatibility

Public functions, models and error variants remain unchanged. Historical minimum compatibility remains MoonBit v0.10.14; **competition acceptance requires moonc >= 1.0.0-rc1**, and uses the pinned RC1 above. Old toolchain compatibility does not satisfy that acceptance requirement.

The current scoped RFC matrix is **25 PASS / 2 PARTIAL / 0 FAIL**. A05 retains XML-input coverage gaps, including markup-producing/parameter entities and encoding conversion; A20 retains incomplete arbitrary registered MIME-parameter semantics. No complete RFC 4287 claim is made. The independent audit found published 0.3.1 to be 24/2/1 due to the repaired A22 case; the old version and its records remain immutable.

## Reproduce after publication

```sh
moon new moonfeed-final-check
cd moonfeed-final-check
moon add joanna/moonfeed@0.3.2
```

Add `import { "joanna/moonfeed" }` to `moon.pkg`, then use the README public API examples. From the source checkout, `node scripts/verify-registry.mjs <new-directory-outside-checkout>` creates a fresh registry consumer and checks/tests/builds wasm, wasm-gc and JS. Before 0.3.2 is published this command must fail rather than silently use local source or 0.3.1.

The final acceptance record is published on GitHub after the registry and installation gates succeed; it is excluded from the immutable pre-publication ZIP. The package and later documentation-only main commits must be distinguished by their exact SHAs.
