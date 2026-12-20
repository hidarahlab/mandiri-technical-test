import Foundation
import RxSwift
import RxCocoa

protocol MovieReviewPresenterProtocol: AnyObject {
    var reviews: Driver<[MovieReview]> { get }
    var isLoading: Driver<Bool> { get }
    var isEmpty: Driver<Bool> { get }
    var errorMessage: Signal<String> { get }

    func viewDidLoad()
    func loadNextPage()
}

protocol MovieReviewInteractorProtocol: AnyObject {
    func fetchReviews(
        movieId: Int,
        page: Int
    ) async throws -> NetworkResponse<MovieReview>
}

protocol MovieReviewRouterProtocol: AnyObject {
    func navigateBack()
}
