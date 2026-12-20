//
//  MovieEndpoint.swift
//  mandiri-technical-test
//
//  Created by Rahmad Hidayat on 20/12/26.
//

import Foundation

enum MovieEndpoint: APIEndpoint {
    case discoverMovies(genreId: Int, page: Int)

    var path: String {
        switch self {
        case .discoverMovies:
            return "/discover/movie"
        }
    }

    var queryItems: [URLQueryItem] {
        switch self {
        case .discoverMovies(let genreId, let page):
            return [
                URLQueryItem(name: "with_genres", value: String(genreId)),
                URLQueryItem(name: "page", value: String(page)),
                URLQueryItem(name: "language", value: "en"),
                URLQueryItem(name: "sort_by", value: "popularity.desc")
            ]
        }
    }
}
