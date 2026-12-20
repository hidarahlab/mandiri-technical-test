//
//  MovieTrailerInteractor.swift
//  mandiri-technical-test
//
//  Created by Rahmad Hidayat on 21/12/26.
//

import Foundation

final class MovieTrailerInteractor: MovieTrailerInteractorProtocol {

    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol) {
        self.apiClient = apiClient
    }

    func fetchTrailer(movieId: Int) async throws -> MovieTrailer? {
        let response: MovieTrailerResponse = try await apiClient.request(
            MovieTrailerEndpoint.getVideos(movieId: movieId)
        )

        let trailers = response.results.filter {
            $0.site == "YouTube" && $0.type == "Trailer" && !$0.key.isEmpty
        }

        return trailers.first(where: { $0.official }) ?? trailers.first
    }
}
