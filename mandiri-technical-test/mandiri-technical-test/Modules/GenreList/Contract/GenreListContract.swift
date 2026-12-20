//
//  GenreListContract.swift
//  mandiri-technical-test
//
//  Created by Rahmad Hidayat on 20/12/26.
//

import Foundation
import RxSwift
import RxCocoa

protocol GenreListPresenterProtocol: AnyObject {
    var genres: Driver<[Genre]> { get }
    var isLoading: Driver<Bool> { get }
    var errorMessage: Signal<String> { get }

    func viewDidLoad()
    func didSelectGenre(_ genre: Genre)
}

protocol GenreListInteractorProtocol: AnyObject {
    func fetchGenres() async throws -> [Genre]
}

protocol GenreListRouterProtocol: AnyObject {
    func navigateToMovieList(genre: Genre)
}
