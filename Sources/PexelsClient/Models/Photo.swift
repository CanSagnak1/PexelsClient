//
//  Photo.swift
//  PexelsClient
//
//  Created by Celal Can Sağnak on 4.11.2025.
//

import Foundation

public struct Photo: Codable, Equatable, Identifiable {
    public let id: Int
    public let width: Int
    public let height: Int
    public let url: URL
    public let photographer: String
    public let photographerUrl: URL
    public let photographerId: Int
    public let avgColor: String
    public let src: PhotoSrc
    public let alt: String

    enum CodingKeys: String, CodingKey {
        case id, width, height, url, photographer, src, alt
        case photographerUrl = "photographer_url"
        case photographerId = "photographer_id"
        case avgColor = "avg_color"
    }

    public func getAttributionHtml() -> String {
        return "This <a href=\"\(self.url.absoluteString)\">Photo</a> was taken by <a href=\"\(self.photographerUrl.absoluteString)\">\(self.photographer)</a> on Pexels."
    }
}
