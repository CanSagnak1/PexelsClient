//
//  PaginatedResponse.swift
//  PexelsClient
//
//  Created by Celal Can Sağnak on 4.11.2025.
//

import Foundation

public struct PaginatedResponse: Codable, Equatable {
    public let page: Int
    public let perPage: Int
    public let totalResults: Int
    public let nextPage: URL?
    public let prevPage: URL?
    public let photos: [Photo]

    enum CodingKeys: String, CodingKey {
        case page, photos
        case perPage = "per_page"
        case totalResults = "total_results"
        case nextPage = "next_page"
        case prevPage = "prev_page"
    }
}
