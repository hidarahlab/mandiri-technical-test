//
//  MovieListInteractor.swift
//  mandiri-technical-test
//
//  Created by Rahmad Hidayat on 20/12/26.
//

import Foundation

final class MovieListInteractor: MovieListInteractorProtocol {

    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol) {
        self.apiClient = apiClient
    }

    func fetchMovies(
        genreId: Int,
        page: Int
    ) async throws -> NetworkResponse<Movie> {
        try await apiClient.request(
            MovieEndpoint.discoverMovies(
                genreId: genreId,
                page: page
            )
        )
    }
}
