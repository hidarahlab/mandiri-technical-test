//
//  MovieDetailContract.swift
//  mandiri-technical-test
//
//  Created by Rahmad Hidayat on 20/12/26.
//

import Foundation
import RxSwift
import RxCocoa

protocol MovieDetailPresenterProtocol: AnyObject {
    var movieDetail: Driver<MovieDetail?> { get }
    var isLoading: Driver<Bool> { get }
    var errorMessage: Signal<String> { get }

    func viewDidLoad()
    func didTapReviews()
    func didTapTrailer()
}

protocol MovieDetailInteractorProtocol: AnyObject {
    func fetchMovieDetail(movieId: Int) async throws -> MovieDetail
}

protocol MovieDetailRouterProtocol: AnyObject {
    func navigateToReviews(movieId: Int)
    func navigateToTrailer(movieId: Int)
}
