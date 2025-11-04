//
//  RateLimitStatus.swift
//  PexelsClient
//
//  Created by Celal Can Sağnak on 4.11.2025.
//

import Foundation

public struct RateLimitStatus: Equatable, Sendable {
    public let limit: Int
    public let remaining: Int
    public let resetDate: Date
}
