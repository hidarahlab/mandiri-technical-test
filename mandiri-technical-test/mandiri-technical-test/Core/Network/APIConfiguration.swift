//
//  APIConfiguration.swift
//  mandiri-technical-test
//
//  Created by Rahmad Hidayat on 20/12/26.
//

import Foundation

enum APIConfiguration {
    static let baseURL = "https://api.themoviedb.org/3"
    
    static var accessToken: String {
        Bundle.main.object(
            forInfoDictionaryKey: "TMDB_ACCESS_TOKEN"
        ) as? String ?? ""
    }
}
