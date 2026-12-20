//
//  GenreListRouter.swift
//  mandiri-technical-test
//
//  Created by Rahmad Hidayat on 20/12/26.
//

import UIKit

final class GenreListRouter: GenreListRouterProtocol {

    private weak var viewController: UIViewController?

    static func createModule() -> UIViewController {
        let view = GenreListViewController(
            nibName: "GenreListViewController",
            bundle: nil
        )

        let apiClient = APIClient()
        let interactor = GenreListInteractor(apiClient: apiClient)
        let router = GenreListRouter()

        let presenter = GenreListPresenter(
            interactor: interactor,
            router: router
        )

        view.presenter = presenter
        router.viewController = view

        return view
    }

    func navigateToMovieList(genre: Genre) {
        let movieList = MovieListRouter.createModule(genre: genre)

        viewController?.navigationController?.pushViewController(
            movieList,
            animated: true
        )
    }
}
