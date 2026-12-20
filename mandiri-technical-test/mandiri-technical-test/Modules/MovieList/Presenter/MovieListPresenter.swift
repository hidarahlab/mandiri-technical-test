import Foundation
import RxSwift
import RxCocoa
import RxRelay

final class MovieListPresenter: MovieListPresenterProtocol {

    private let interactor: MovieListInteractorProtocol
    private let router: MovieListRouterProtocol
    private let genre: Genre

    private let moviesRelay = BehaviorRelay<[Movie]>(value: [])
    private let isLoadingRelay = BehaviorRelay<Bool>(value: false)
    private let isEmptyRelay = BehaviorRelay<Bool>(value: false)
    private let errorRelay = PublishRelay<String>()

    private var currentPage = 0
    private var totalPages = 1

    var title: String {
        genre.name
    }

    var movies: Driver<[Movie]> {
        moviesRelay.asDriver()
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
        interactor: MovieListInteractorProtocol,
        router: MovieListRouterProtocol,
        genre: Genre
    ) {
        self.interactor = interactor
        self.router = router
        self.genre = genre
    }

    func viewDidLoad() {
        loadNextPage()
    }

    func loadNextPage() {
        fetchMovies()
    }

    func didSelectMovie(_ movie: Movie) {
        router.navigateToMovieDetail(movieId: movie.id)
    }

    @MainActor
    private func fetchMovies() {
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
                let response = try await interactor.fetchMovies(
                    genreId: genre.id,
                    page: nextPage
                )

                currentPage = response.page
                totalPages = min(response.totalPages, 500)

                let updatedMovies = moviesRelay.value + response.results
                moviesRelay.accept(updatedMovies)
                isEmptyRelay.accept(updatedMovies.isEmpty)

            } catch {
                errorRelay.accept(error.localizedDescription)
            }
        }
    }
}
