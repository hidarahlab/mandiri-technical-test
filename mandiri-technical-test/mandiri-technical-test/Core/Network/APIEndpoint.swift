//
//  APIEndpoint.swift
//  mandiri-technical-test
//
//  Created by Rahmad Hidayat on 20/12/26.
//

import Foundation

protocol APIEndpoint {
    var path : String { get }
    var methods : HTTPMethods { get }
    var queryItems: [URLQueryItem] { get }
    var headers: [String: String] { get }
}

extension APIEndpoint {
    var methods: HTTPMethods { .get }
    var queryItems: [URLQueryItem] { [] }
    var headers: [String: String] { [
        "Authorization": "Bearer \(APIConfiguration.accessToken)",
        "Accept": "application/json"
    ]
    }
}
