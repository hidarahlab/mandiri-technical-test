import Foundation
import RxSwift
import RxCocoa
import RxRelay

final class MovieReviewPresenter: MovieReviewPresenterProtocol {

    private let interactor: MovieReviewInteractorProtocol
    private let router: MovieReviewRouterProtocol
    private let movieId: Int

    private let reviewsRelay = BehaviorRelay<[MovieReview]>(value: [])
    private let isLoadingRelay = BehaviorRelay<Bool>(value: false)
    private let isEmptyRelay = BehaviorRelay<Bool>(value: false)
    private let errorRelay = PublishRelay<String>()

    private var currentPage = 0
    private var totalPages = 1

    var reviews: Driver<[MovieReview]> {
        reviewsRelay.asDriver()
    }

    var isLoading: Driver<Bool> {
        isLoadingRelay.asDriver()
    }

    var isEmpty: Driver<Bool> {
        isEmptyRelay.asDriver()
    }

    var errorMessage: Signal<String> {
        errorRelay.asSignal()
    }

    init(
        interactor: MovieReviewInteractorProtocol,
        router: MovieReviewRouterProtocol,
        movieId: Int
    ) {
        self.interactor = interactor
        self.router = router
        self.movieId = movieId
    }

    func viewDidLoad() {
        loadNextPage()
    }

    func loadNextPage() {
        fetchReviews()
    }

    @MainActor
    private func fetchReviews() {
        guard !isLoadingRelay.value else { return }
        guard currentPage < totalPages else { return }

        isLoadingRelay.accept(true)
        isEmptyRelay.accept(false)

        let nextPage = currentPage + 1

        Task {
            defer {
                isLoadingRelay.accept(false)
            }

            do {
                let response = try await interactor.fetchReviews(
                    movieId: movieId,
                    page: nextPage
                )

                currentPage = response.page
                totalPages = min(response.totalPages, 500)

                let updatedReviews = reviewsRelay.value + response.results
                reviewsRelay.accept(updatedReviews)
                isEmptyRelay.accept(updatedReviews.isEmpty)

            } catch {
                errorRelay.accept(error.localizedDescription)
            }
        }
    }
}
