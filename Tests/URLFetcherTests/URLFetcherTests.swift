import XCTest
@testable import URLFetcher

final class MockURLSession: URLSessionProtocol {
    var mockData: Data?
    var mockResponse: URLResponse?
    var mockError: Error?
    private(set) var lastRequestedURL: URL?

    func data(from url: URL) async throws -> (Data, URLResponse) {
        lastRequestedURL = url
        if let error = mockError {
            throw error
        }
        let data = mockData ?? Data()
        let response = mockResponse ?? HTTPURLResponse(
            url: url,
            statusCode: 200,
            httpVersion: nil,
            headerFields: nil
        )!
        return (data, response)
    }
}

final class URLFetcherTests: XCTestCase {

    func testFetchInvalidURLThrows() async {
        let fetcher = URLFetcher(session: MockURLSession())
        do {
            _ = try await fetcher.fetch("not a valid url!!!")
            XCTFail("Expected invalidURL error")
        } catch URLFetcherError.invalidURL(let raw) {
            XCTAssertEqual(raw, "not a valid url!!!")
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testFetchSuccessReturnsData() async throws {
        let expected = Data("hello".utf8)
        let session = MockURLSession()
        session.mockData = expected
        let fetcher = URLFetcher(session: session)
        let result = try await fetcher.fetch("https://example.com")
        XCTAssertEqual(result, expected)
    }

    func testFetchHTTPErrorThrows() async {
        let session = MockURLSession()
        session.mockResponse = HTTPURLResponse(
            url: URL(string: "https://example.com")!,
            statusCode: 404,
            httpVersion: nil,
            headerFields: nil
        )
        let fetcher = URLFetcher(session: session)
        do {
            _ = try await fetcher.fetch("https://example.com")
            XCTFail("Expected httpError")
        } catch URLFetcherError.httpError(let code) {
            XCTAssertEqual(code, 404)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testFetch500Throws() async {
        let session = MockURLSession()
        session.mockResponse = HTTPURLResponse(
            url: URL(string: "https://example.com")!,
            statusCode: 500,
            httpVersion: nil,
            headerFields: nil
        )
        let fetcher = URLFetcher(session: session)
        do {
            _ = try await fetcher.fetch("https://example.com")
            XCTFail("Expected httpError")
        } catch URLFetcherError.httpError(let code) {
            XCTAssertEqual(code, 500)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testFetchStringReturnsDecodedString() async throws {
        let session = MockURLSession()
        session.mockData = Data("Swift rocks".utf8)
        let fetcher = URLFetcher(session: session)
        let result = try await fetcher.fetchString("https://example.com")
        XCTAssertEqual(result, "Swift rocks")
    }

    func testFetchJSONDecodesValue() async throws {
        struct Item: Decodable, Equatable {
            let id: Int
            let name: String
        }
        let session = MockURLSession()
        session.mockData = Data(#"{"id":1,"name":"test"}"#.utf8)
        let fetcher = URLFetcher(session: session)
        let result = try await fetcher.fetchJSON("https://example.com", as: Item.self)
        XCTAssertEqual(result, Item(id: 1, name: "test"))
    }

    func testFetchJSONInvalidPayloadThrows() async {
        let session = MockURLSession()
        session.mockData = Data("not-json".utf8)
        let fetcher = URLFetcher(session: session)
        do {
            _ = try await fetcher.fetchJSON("https://example.com", as: [String: String].self)
            XCTFail("Expected networkError")
        } catch URLFetcherError.networkError {
            // expected
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testFetchPassesCorrectURL() async throws {
        let session = MockURLSession()
        session.mockData = Data()
        let fetcher = URLFetcher(session: session)
        _ = try await fetcher.fetch("https://example.com/path?q=1")
        XCTAssertEqual(session.lastRequestedURL, URL(string: "https://example.com/path?q=1"))
    }
}