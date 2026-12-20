//
//  GenreEndpoint.swift
//  mandiri-technical-test
//
//  Created by Rahmad Hidayat on 20/12/26.
//

import Foundation

enum GenreEndpoint: APIEndpoint {
    case getGenres

    var path: String {
        switch self {
        case .getGenres:
            return "/genre/movie/list"
        }
    }

    var queryItems: [URLQueryItem] {
        switch self {
        case .getGenres:
            return [
                URLQueryItem(name: "language", value: "en")
            ]
        }
    }
}
