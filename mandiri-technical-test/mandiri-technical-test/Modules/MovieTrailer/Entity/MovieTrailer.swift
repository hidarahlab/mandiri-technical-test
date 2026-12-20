//
//  MovieTrailer.swift
//  mandiri-technical-test
//
//  Created by Rahmad Hidayat on 21/12/26.
//

import Foundation

struct MovieTrailer: Decodable {
    let id: String
    let name: String
    let key: String
    let site: String
    let type: String
    let official: Bool
}

struct MovieTrailerResponse: Decodable {
    let id: Int
    let results: [MovieTrailer]
}
