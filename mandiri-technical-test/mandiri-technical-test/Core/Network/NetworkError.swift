//
//  NetworkError.swift
//  mandiri-technical-test
//
//  Created by Rahmad Hidayat on 20/12/26.
//

import Foundation

enum NetworkError: Error {
    case invalidURL
    case invalidResponse
    case httpError(statusCode: Int)
    case decodingError(Error)
    case requestFailed(Error)
}

extension NetworkError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response"
        case .httpError(statusCode: let statusCode):
            return "Server error with status code \(statusCode)."
        case .decodingError:
            return "Failed to process response data."
        case .requestFailed:
            return "Failed to connect to the server."
        }
    }
}
