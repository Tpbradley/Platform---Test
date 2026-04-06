import Foundation

public enum URLFetcherError: Error, Equatable {
    case invalidURL(String)
    case networkError(String)
    case httpError(Int)
    case noData
}

public protocol URLSessionProtocol {
    func data(from url: URL) async throws -> (Data, URLResponse)
}

extension URLSession: URLSessionProtocol {}

public struct URLFetcher {
    private let session: URLSessionProtocol

    public init(session: URLSessionProtocol = URLSession.shared) {
        self.session = session
    }

    public func fetch(_ urlString: String) async throws -> Data {
        guard let url = URL(string: urlString) else {
            throw URLFetcherError.invalidURL(urlString)
        }
        let (data, response) = try await session.data(from: url)
        if let httpResponse = response as? HTTPURLResponse {
            guard (200..<300).contains(httpResponse.statusCode) else {
                throw URLFetcherError.httpError(httpResponse.statusCode)
            }
        }
        return data
    }

    public func fetchString(_ urlString: String, encoding: String.Encoding = .utf8) async throws -> String {
        let data = try await fetch(urlString)
        guard let string = String(data: data, encoding: encoding) else {
            throw URLFetcherError.noData
        }
        return string
    }

    public func fetchJSON<T: Decodable>(
        _ urlString: String,
        as type: T.Type,
        decoder: JSONDecoder = JSONDecoder()
    ) async throws -> T {
        let data = try await fetch(urlString)
        do {
            return try decoder.decode(type, from: data)
        } catch {
            throw URLFetcherError.networkError(error.localizedDescription)
        }
    }
}
