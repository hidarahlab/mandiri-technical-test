//
//  MovieListRouter.swift
//  mandiri-technical-test
//
//  Created by Rahmad Hidayat on 20/12/26.
//

import UIKit

final class MovieListRouter: MovieListRouterProtocol {

    private weak var viewController: UIViewController?

    static func createModule(genre: Genre) -> UIViewController {
        let view = MovieListViewController(
            nibName: "MovieListViewController",
            bundle: nil
        )

        let apiClient = APIClient()
        let interactor = MovieListInteractor(apiClient: apiClient)
        let router = MovieListRouter()

        let presenter = MovieListPresenter(
            interactor: interactor,
            router: router,
            genre: genre
        )

        view.presenter = presenter
        router.viewController = view

        return view
    }

    func navigateToMovieDetail(movieId: Int) {
        let movieDetail = MovieDetailRouter.createModule(
            movieId: movieId
        )

        viewController?.navigationController?.pushViewController(
            movieDetail,
            animated: true
        )
    }
}
