//
//  MovieTrailerContract.swift
//  mandiri-technical-test
//
//  Created by Rahmad Hidayat on 21/12/26.
//

import Foundation
import RxSwift
import RxCocoa

protocol MovieTrailerPresenterProtocol: AnyObject {
    var trailer: Driver<MovieTrailer?> { get }
    var isLoading: Driver<Bool> { get }
    var isEmpty: Driver<Bool> { get }
    var errorMessage: Signal<String> { get }

    func viewDidLoad()
}

protocol MovieTrailerInteractorProtocol: AnyObject {
    func fetchTrailer(movieId: Int) async throws -> MovieTrailer?
}

protocol MovieTrailerRouterProtocol: AnyObject {
    func navigateBack()
}
