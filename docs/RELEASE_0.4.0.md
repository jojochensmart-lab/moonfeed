# MoonFeed 0.4.0

0.4.0 adds a real, locally processing browser Playground, namespace-correct RSS/Podcast handling and source-located XML diagnostics. This is a minor feature release. Existing published versions remain immutable.

- RSS and Podcast now share Atom's `NamespaceReader`. Apple extension identity uses its namespace URI and local name, with arbitrary prefixes, default namespaces and nested scope. RSS core elements and attributes remain unnamespaced.
- Undeclared prefixes, duplicate expanded attributes and reserved namespace rebinding are rejected by direct RSS APIs as well as the unified entry point. One former test accepted an undeclared prefix; its expectation now requires a typed XML error, as Namespaces in XML requires.
- JSON Feed 1.1 accepts the deprecated singular `author`, including inheritance and item overrides. An `authors` array takes precedence even when empty. Unsupported custom extensions stay ignored, and explicit `null` remains a field-type error.
- RFC 8259's `application/json` charset registration exception is applied narrowly in Atom MIME equivalence. Private types and unrelated opaque parameter values retain case distinctions.
- The CLI and browser share one MoonBit JSON serializer. Downloads preserve UInt64 lexemes without rounding through JavaScript Number.
- XML diagnostics add a bounded excerpt and the reader's normalized Unicode-scalar cursor line/column. Existing typed error variants and message payloads remain unchanged. Namespace and document syntax use the same checks in both consumers.
- Acceptance compiler and matching core are pinned to `1.0.0-rc3+59b6157b9`. Debug/release CI covers wasm-gc, wasm and JS on Linux, Windows and macOS. Native library and runnable examples are additionally tested on Linux/macOS. The existing Node CLI remains the supported file-I/O command line; native CLI I/O is not claimed.

The Playground is entirely static. Parsing runs in a disposable worker with a 5-second browser execution limit; uploaded text has a 2 MiB UI limit. It does not fetch feed URLs, render feed HTML, or load remote attachments. XML library resource budgets and the no-external-resource policy are unchanged.

RFC 4287 audit: **25 PASS / 2 PARTIAL / 0 FAIL** within the matrix's stated scopes. A05 still excludes internal markup/parameter-entity expansion and arbitrary XML encodings; A20 still excludes universal media-registration semantics. This release does not claim complete RFC 4287 or XML conformance.

Specification sources: [RSS 2.0](https://www.rssboard.org/rss-specification), [Namespaces in XML §§6.1–6.3](https://www.w3.org/TR/REC-xml-names/), [JSON Feed 1.1 deprecations](https://www.jsonfeed.org/version/1.1/#deprecations), [RFC 8259 §11](https://www.rfc-editor.org/rfc/rfc8259.html#section-11).
