---
schema_version: 1
module: URLFetcher
purpose: Swift macOS library that downloads a URL via HTTP GET and returns the response body as a UTF-8 String.
owns:
  - Sources/URLFetcher/
  - Tests/URLFetcherTests/
does_not_own: []
scripts:
  build: swift build
  test: swift test
dependencies:
  allowed:
    - Foundation
  forbidden: []
risk_class: 1
auto_merge:
  enabled: true
  conditions: all tests pass and diff is limited to Sources/URLFetcher/
known_failure_modes:
  - fatalError stub left unimplemented
  - network unavailable during integration tests
---

# Module: URLFetcher

Swift macOS library. Provides a single public entry point for downloading a URL and returning its response body.

## Public API

```swift
public struct URLFetcher {
    public static func fetch(url: URL) async throws -> String
}
```

## Contracts / Invariants

- `fetch(url:)` performs a real HTTP GET using `URLSession.shared`.
- On success it returns the response body decoded as UTF-8. If decoding fails, throw an appropriate error rather than returning corrupted data.
- On network failure (bad host, timeout, non-2xx status) it throws; it never returns an empty string silently.
- The function must be `async throws`; no callback or completion-handler variants.
- No third-party dependencies — Foundation only.
- Must compile and pass `swift test` on macOS 12+.

## Out of scope

- Authentication / headers
- Redirect control
- Response metadata (headers, status code)
