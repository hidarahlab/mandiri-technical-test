//
//  MovieTrailerPresenter.swift
//  mandiri-technical-test
//
//  Created by Rahmad Hidayat on 21/12/26.
//

import Foundation
import RxSwift
import RxCocoa
import RxRelay

final class MovieTrailerPresenter: MovieTrailerPresenterProtocol {

    private let interactor: MovieTrailerInteractorProtocol
    private let router: MovieTrailerRouterProtocol
    private let movieId: Int

    private let trailerRelay = BehaviorRelay<MovieTrailer?>(value: nil)
    private let isLoadingRelay = BehaviorRelay<Bool>(value: false)
    private let isEmptyRelay = BehaviorRelay<Bool>(value: false)
    private let errorRelay = PublishRelay<String>()

    var trailer: Driver<MovieTrailer?> {
        trailerRelay.asDriver()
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
        interactor: MovieTrailerInteractorProtocol,
        router: MovieTrailerRouterProtocol,
        movieId: Int
    ) {
        self.interactor = interactor
        self.router = router
        self.movieId = movieId
    }

    func viewDidLoad() {
        fetchTrailer()
    }

    @MainActor
    private func fetchTrailer() {
        guard !isLoadingRelay.value else { return }

        isLoadingRelay.accept(true)
        isEmptyRelay.accept(false)

        Task {
            defer {
                isLoadingRelay.accept(false)
            }

            do {
                let trailer = try await interactor.fetchTrailer(
                    movieId: movieId
                )

                trailerRelay.accept(trailer)
                isEmptyRelay.accept(trailer == nil)

            } catch {
                errorRelay.accept(error.localizedDescription)
            }
        }
    }
}
