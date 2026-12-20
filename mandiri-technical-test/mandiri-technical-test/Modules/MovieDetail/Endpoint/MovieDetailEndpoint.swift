//
//  MovieDetailEndpoint.swift
//  mandiri-technical-test
//
//  Created by Rahmad Hidayat on 20/12/26.
//

import Foundation

enum MovieDetailEndpoint: APIEndpoint {
    case getDetail(movieId: Int)

    var path: String {
        switch self {
        case .getDetail(let movieId):
            return "/movie/\(movieId)"
        }
    }

    var queryItems: [URLQueryItem] {
        [
            URLQueryItem(name: "language", value: "en")
        ]
    }
}
