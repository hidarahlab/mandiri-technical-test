//
//  MovieDetailRouter.swift
//  mandiri-technical-test
//
//  Created by Rahmad Hidayat on 20/12/26.
//

import UIKit

final class MovieDetailRouter: MovieDetailRouterProtocol {

    private weak var viewController: UIViewController?

    static func createModule(movieId: Int) -> UIViewController {
        let view = MovieDetailViewController(
            nibName: "MovieDetailViewController",
            bundle: nil
        )

        let apiClient = APIClient()
        let interactor = MovieDetailInteractor(apiClient: apiClient)
        let router = MovieDetailRouter()

        let presenter = MovieDetailPresenter(
            interactor: interactor,
            router: router,
            movieId: movieId
        )

        view.presenter = presenter
        router.viewController = view

        return view
    }

    func navigateToReviews(movieId: Int) {
        // TODO: Integrate MovieReview module
    }

    func navigateToTrailer(movieId: Int) {
        // TODO: Integrate MovieTrailer module
    }
}
