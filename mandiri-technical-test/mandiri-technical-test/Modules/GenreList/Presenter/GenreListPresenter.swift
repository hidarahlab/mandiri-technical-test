import Foundation
import RxSwift
import RxCocoa
import RxRelay

final class GenreListPresenter: GenreListPresenterProtocol {

    private let interactor: GenreListInteractorProtocol
    private let router: GenreListRouterProtocol

    private let genresRelay = BehaviorRelay<[Genre]>(value: [])
    private let isLoadingRelay = BehaviorRelay<Bool>(value: false)
    private let isEmptyRelay = BehaviorRelay<Bool>(value: false)
    private let errorRelay = PublishRelay<String>()

    var genres: Driver<[Genre]> {
        genresRelay.asDriver()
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
        interactor: GenreListInteractorProtocol,
        router: GenreListRouterProtocol
    ) {
        self.interactor = interactor
        self.router = router
    }

    func viewDidLoad() {
        fetchGenres()
    }

    func didSelectGenre(_ genre: Genre) {
        router.navigateToMovieList(genre: genre)
    }

    @MainActor
    private func fetchGenres() {
        guard !isLoadingRelay.value else { return }

        isLoadingRelay.accept(true)
        isEmptyRelay.accept(false)

        Task {
            defer {
                isLoadingRelay.accept(false)
            }

            do {
                let genres = try await interactor.fetchGenres()
                genresRelay.accept(genres)
                isEmptyRelay.accept(genres.isEmpty)
            } catch {
                errorRelay.accept(error.localizedDescription)
            }
        }
    }
}
