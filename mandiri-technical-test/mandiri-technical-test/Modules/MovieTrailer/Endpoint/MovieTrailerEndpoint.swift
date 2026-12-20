//
//  MovieTrailerEndpoint.swift
//  mandiri-technical-test
//
//  Created by Rahmad Hidayat on 21/12/26.
//

import Foundation

enum MovieTrailerEndpoint: APIEndpoint {
    case getVideos(movieId: Int)

    var path: String {
        switch self {
        case .getVideos(let movieId):
            return "/movie/\(movieId)/videos"
        }
    }

    var queryItems: [URLQueryItem] {
        [
            URLQueryItem(name: "language", value: "en")
        ]
    }
}
