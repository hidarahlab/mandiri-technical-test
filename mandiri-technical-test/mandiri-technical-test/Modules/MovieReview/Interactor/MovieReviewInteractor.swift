import Foundation

final class MovieReviewInteractor: MovieReviewInteractorProtocol {

    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol) {
        self.apiClient = apiClient
    }

    func fetchReviews(
        movieId: Int,
        page: Int
    ) async throws -> NetworkResponse<MovieReview> {
        try await apiClient.request(
            MovieReviewEndpoint.getReviews(
                movieId: movieId,
                page: page
            )
        )
    }
}
