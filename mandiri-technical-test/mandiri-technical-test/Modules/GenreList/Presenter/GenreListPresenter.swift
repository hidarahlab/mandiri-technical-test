//
//  GenreListPresenter.swift
//  mandiri-technical-test
//
//  Created by Rahmad Hidayat on 20/12/26.
//

import Foundation
import RxSwift
import RxCocoa
import RxRelay

final class GenreListPresenter: GenreListPresenterProtocol {

    private let interactor: GenreListInteractorProtocol
    private let router: GenreListRouterProtocol

    private let genresRelay = BehaviorRelay<[Genre]>(value: [])
    private let isLoadingRelay = BehaviorRelay<Bool>(value: false)
    private let errorRelay = PublishRelay<String>()

    var genres: Driver<[Genre]> {
        genresRelay.asDriver()
    }

    var isLoading: Driver<Bool> {
        isLoadingRelay.asDriver()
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

        Task {
            defer {
                isLoadingRelay.accept(false)
            }

            do {
                let genres = try await interactor.fetchGenres()
                genresRelay.accept(genres)
            } catch {
                errorRelay.accept(error.localizedDescription)
            }
        }
    }
}
