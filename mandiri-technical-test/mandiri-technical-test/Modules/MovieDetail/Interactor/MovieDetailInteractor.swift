//
//  MovieDetailInteractor.swift
//  mandiri-technical-test
//
//  Created by Rahmad Hidayat on 20/12/26.
//

import Foundation

final class MovieDetailInteractor: MovieDetailInteractorProtocol {

    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol) {
        self.apiClient = apiClient
    }

    func fetchMovieDetail(movieId: Int) async throws -> MovieDetail {
        try await apiClient.request(
            MovieDetailEndpoint.getDetail(movieId: movieId)
        )
    }
}
