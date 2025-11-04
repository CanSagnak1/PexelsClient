//
//  PhotoSrc.swift
//  PexelsClient
//
//  Created by Celal Can Sağnak on 4.11.2025.
//

import Foundation

public struct PhotoSrc: Codable, Equatable {
    public let original: URL
    public let large2x: URL
    public let large: URL
    public let medium: URL
    public let small: URL
    public let portrait: URL
    public let landscape: URL
    public let tiny: URL
}
