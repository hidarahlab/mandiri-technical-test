//
//  MovieListContract.swift
//  mandiri-technical-test
//
//  Created by Rahmad Hidayat on 20/12/26.
//

import Foundation
import RxSwift
import RxCocoa

protocol MovieListPresenterProtocol: AnyObject {
    var title: String { get }
    var movies: Driver<[Movie]> { get }
    var isLoading: Driver<Bool> { get }
    var errorMessage: Signal<String> { get }

    func viewDidLoad()
    func loadNextPage()
    func didSelectMovie(_ movie: Movie)
}

protocol MovieListInteractorProtocol: AnyObject {
    func fetchMovies(
        genreId: Int,
        page: Int
    ) async throws -> NetworkResponse<Movie>
}

protocol MovieListRouterProtocol: AnyObject {
    func navigateToMovieDetail(movieId: Int)
}
