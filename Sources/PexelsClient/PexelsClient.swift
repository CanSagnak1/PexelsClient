//
//  PexelsClient.swift
//  PexelsClient
//
//  Created by Celal Can Sağnak on 4.11.2025.
//

import Foundation

public final class PexelsClient {

    public let photos: PhotoEndpoint
    private let networkService: NetworkService

    public init(apiKey: String) {
        self.networkService = NetworkService(apiKey: apiKey)
        self.photos = PhotoEndpoint(networkService: self.networkService)
    }

    public func getRateLimitStatus() async -> RateLimitStatus? {
        return await networkService.getRateLimitStatus()
    }
}

public class PhotoEndpoint {
    private let networkService: NetworkService
    
    internal init(networkService: NetworkService) {
        self.networkService = networkService
    }

    public func search(
        query: String,
        orientation: String? = nil,
        size: String? = nil,
        color: String? = nil,
        locale: String? = nil,
        page: Int? = nil,
        perPage: Int = 15
    ) async throws -> PaginatedResponse {
        
        var queryParams = ["query": query]
        queryParams["orientation"] = orientation
        queryParams["size"] = size
        queryParams["color"] = color
        queryParams["locale"] = locale
        queryParams["page"] = page.map { String($0) }
        queryParams["per_page"] = String(perPage)

        let finalQuery = queryParams.compactMapValues { $0 }
        
        return try await networkService.request(endpoint: "search", query: finalQuery)
    }

    public func curated(
        page: Int? = nil,
        perPage: Int = 15
    ) async throws -> PaginatedResponse {
        
        var queryParams = [String: String]()
        queryParams["page"] = page.map { String($0) }
        queryParams["per_page"] = String(perPage)
        
        let finalQuery = queryParams.compactMapValues { $0 }

        return try await networkService.request(endpoint: "curated", query: finalQuery)
    }
    

    public func get(id: Int) async throws -> Photo {
        let endpoint = "photos/\(id)"
        return try await networkService.request(endpoint: endpoint)
    }
}

class NetworkService {
    
    private let apiKey: String
    private let baseURL = URL(string: "https://api.pexels.com/v1/")!
    private let session: URLSession
    private let decoder: JSONDecoder
    private let rateLimitCache = RateLimitCache()

    init(apiKey: String) {
        self.apiKey = apiKey
        
        let config = URLSessionConfiguration.default
        
        config.httpAdditionalHeaders = [
            "Authorization": apiKey,
            "Accept": "application/json"
        ]
        
        self.session = URLSession(configuration: config)
        
        self.decoder = JSONDecoder()
        self.decoder.keyDecodingStrategy = .convertFromSnakeCase
        self.decoder.dateDecodingStrategy = .secondsSince1970
    }
    
    func getRateLimitStatus() async -> RateLimitStatus? {
        return await rateLimitCache.currentStatus
    }

    func request<T: Decodable>(
        endpoint: String,
        query: [String: String] = [:]
    ) async throws -> T {
        
        var components = URLComponents(url: baseURL.appendingPathComponent(endpoint), resolvingAgainstBaseURL: false)!
        
        if !query.isEmpty {
            components.queryItems = query.map { URLQueryItem(name: $0.key, value: $0.value) }
        }
        
        guard let url = components.url else {
            throw PexelsApiError.invalidRequest
        }
        
        let (data, response) = try await session.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw PexelsApiError.unknownError(statusCode: 0, rawResponse: data)
        }
        
        if (200...299).contains(httpResponse.statusCode) {
            await rateLimitCache.update(from: httpResponse.allHeaderFields)
        }

        switch httpResponse.statusCode {
        case 200...299:
            do {
                return try decoder.decode(T.self, from: data)
            } catch {
                throw PexelsApiError.decodingError(error)
            }
        case 401:
            throw PexelsApiError.invalidApiKey
        case 403:
            throw PexelsApiError.forbidden
        case 404:
            throw PexelsApiError.notFound
        case 429:
            throw PexelsApiError.rateLimitExceeded
        case 500...599:
            throw PexelsApiError.serverError(statusCode: httpResponse.statusCode)
        default:
            throw PexelsApiError.unknownError(statusCode: httpResponse.statusCode, rawResponse: data)
        }
    }
}


actor RateLimitCache {
    private(set) var currentStatus: RateLimitStatus?
    
    func update(from headers: [AnyHashable: Any]) {
        let lowercasedHeaders = Dictionary(uniqueKeysWithValues:
            headers.map { (key, value) in (String(describing: key).lowercased(), value) }
        )
        
        guard let limitStr = lowercasedHeaders["x-ratelimit-limit"] as? String,
              let limit = Int(limitStr),
              let remainingStr = lowercasedHeaders["x-ratelimit-remaining"] as? String,
              let remaining = Int(remainingStr),
              let resetStr = lowercasedHeaders["x-ratelimit-reset"] as? String,
              let resetTimestamp = TimeInterval(resetStr)
        else {
            return
        }
        
        self.currentStatus = RateLimitStatus(
            limit: limit,
            remaining: remaining,
            resetDate: Date(timeIntervalSince1970: resetTimestamp)
        )
    }
}
