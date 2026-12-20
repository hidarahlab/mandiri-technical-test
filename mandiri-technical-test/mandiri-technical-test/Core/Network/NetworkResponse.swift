//
//  NetworkResponse.swift
//  mandiri-technical-test
//
//  Created by Rahmad Hidayat on 20/12/26.
//

import Foundation

struct NetworkResponse<T: Decodable>: Decodable {
    let page: Int
    let results: [T]
    let totalPages: Int
    let totalResults: Int
    
    enum CodingKeys: String, CodingKey {
        case page
        case results
        case totalPages = "total_pages"
        case totalResults = "total_results"
    }
}
