//
//  PexelsApiError.swift
//  PexelsClient
//
//  Created by Celal Can Sağnak on 4.11.2025.
//

import Foundation

public enum PexelsApiError: Error, LocalizedError {
    case invalidApiKey
    case forbidden
    case rateLimitExceeded
    case notFound
    case invalidRequest
    case serverError(statusCode: Int)
    case decodingError(Error)
    case unknownError(statusCode: Int, rawResponse: Data?)
    
    public var errorDescription: String? {
        switch self {
        case .invalidApiKey:
            return "Kimlik doğrulama başarısız. Pexels API Anahtarınızı kontrol edin."
        case .forbidden:
            return "Bu kaynağa erişim yetkiniz yok."
        case .rateLimitExceeded:
            return "Hız sınırını aştınız. Lütfen daha sonra tekrar deneyin."
        case .notFound:
            return "İstenen kaynak bulunamadı."
        case .invalidRequest:
            return "Geçersiz API isteği."
        case .serverError(let code):
            return "Pexels sunucusunda hata (HTTP \(code))."
        case .decodingError(let error):
            return "Yanıt 'decode' edilemedi: \(error.localizedDescription)"
        case .unknownError(let code, _):
            return "Bilinmeyen bir hata oluştu (HTTP \(code))."
        }
    }
}
