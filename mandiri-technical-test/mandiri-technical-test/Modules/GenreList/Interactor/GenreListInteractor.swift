//
//  GenreListInteractor.swift
//  mandiri-technical-test
//
//  Created by Rahmad Hidayat on 20/12/26.
//

import Foundation

final class GenreListInteractor: GenreListInteractorProtocol {

    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol) {
        self.apiClient = apiClient
    }

    func fetchGenres() async throws -> [Genre] {
        let response: GenreResponse = try await apiClient.request(
            GenreEndpoint.getGenres
        )

        return response.genres
    }
}
