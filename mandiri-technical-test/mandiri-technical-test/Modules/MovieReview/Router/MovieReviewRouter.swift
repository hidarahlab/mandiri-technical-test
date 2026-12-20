//
//  MovieReviewRouter.swift
//  mandiri-technical-test
//
//  Created by Rahmad Hidayat on 21/12/26.
//

import UIKit

final class MovieReviewRouter: MovieReviewRouterProtocol {

    private weak var viewController: UIViewController?

    static func createModule(movieId: Int) -> UIViewController {
        let view = MovieReviewViewController(
            nibName: "MovieReviewViewController",
            bundle: nil
        )

        let apiClient = APIClient()
        let interactor = MovieReviewInteractor(apiClient: apiClient)
        let router = MovieReviewRouter()

        let presenter = MovieReviewPresenter(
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
