//
//  MovieTrailerRouter.swift
//  mandiri-technical-test
//
//  Created by Rahmad Hidayat on 21/12/26.
//

import UIKit

final class MovieTrailerRouter: MovieTrailerRouterProtocol {

    private weak var viewController: UIViewController?

    static func createModule(movieId: Int) -> UIViewController {
        let view = MovieTrailerViewController(
            nibName: "MovieTrailerViewController",
            bundle: nil
        )

        let apiClient = APIClient()
        let interactor = MovieTrailerInteractor(apiClient: apiClient)
        let router = MovieTrailerRouter()

        let presenter = MovieTrailerPresenter(
            interactor: interactor,
            router: router,
            movieId: movieId
        )

        view.presenter = presenter
        router.viewController = view

        return view
    }

    func navigateBack() {
        viewController?.navigationController?
            .popViewController(animated: true)
    }
}
