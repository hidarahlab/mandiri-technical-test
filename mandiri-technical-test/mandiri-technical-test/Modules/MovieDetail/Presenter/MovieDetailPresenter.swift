//
//  MovieDetailPresenter.swift
//  mandiri-technical-test
//
//  Created by Rahmad Hidayat on 20/12/26.
//

import Foundation
import RxSwift
import RxCocoa
import RxRelay

final class MovieDetailPresenter: MovieDetailPresenterProtocol {

    private let interactor: MovieDetailInteractorProtocol
    private let router: MovieDetailRouterProtocol
    private let movieId: Int

    private let movieDetailRelay = BehaviorRelay<MovieDetail?>(value: nil)
    private let isLoadingRelay = BehaviorRelay<Bool>(value: false)
    private let errorRelay = PublishRelay<String>()

    var movieDetail: Driver<MovieDetail?> {
        movieDetailRelay.asDriver()
    }

    var isLoading: Driver<Bool> {
        isLoadingRelay.asDriver()
    }

    var errorMessage: Signal<String> {
        errorRelay.asSignal()
    }

    init(
        interactor: MovieDetailInteractorProtocol,
        router: MovieDetailRouterProtocol,
        movieId: Int
    ) {
        self.interactor = interactor
        self.router = router
        self.movieId = movieId
    }

    func viewDidLoad() {
        fetchMovieDetail()
    }

    func didTapReviews() {
        router.navigateToReviews(movieId: movieId)
    }

    func didTapTrailer() {
        router.navigateToTrailer(movieId: movieId)
    }

    @MainActor
    private func fetchMovieDetail() {
        guard !isLoadingRelay.value else { return }

        isLoadingRelay.accept(true)

        Task {
            defer {
                isLoadingRelay.accept(false)
            }

            do {
                let detail = try await interactor.fetchMovieDetail(
                    movieId: movieId
                )

                movieDetailRelay.accept(detail)
            } catch {
                errorRelay.accept(error.localizedDescription)
            }
        }
    }
}
