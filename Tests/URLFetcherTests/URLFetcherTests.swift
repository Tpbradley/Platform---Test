import XCTest
@testable import URLFetcher

final class URLFetcherTests: XCTestCase {

    func testFetchReturnsNonEmptyString() async throws {
        let url = URL(string: "https://httpbin.org/get")!
        let content = try await URLFetcher.fetch(url: url)
        XCTAssertFalse(content.isEmpty, "Response body should not be empty")
    }

    func testFetchContainsExpectedContent() async throws {
        let url = URL(string: "https://example.com")!
        let content = try await URLFetcher.fetch(url: url)
        XCTAssertTrue(
            content.lowercased().contains("example"),
            "Response body should contain 'example'"
        )
    }

    func testFetchInvalidHostThrows() async {
        let url = URL(string: "https://this.host.does.not.exist.invalid")!
        do {
            _ = try await URLFetcher.fetch(url: url)
            XCTFail("fetch should throw for an unreachable host")
        } catch {
            // Expected path
        }
    }
}
