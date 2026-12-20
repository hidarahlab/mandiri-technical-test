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
        let movieReview = MovieReviewRouter.createModule(
            movieId: movieId
        )

        viewController?.navigationController?.pushViewController(
            movieReview,
            animated: true
        )
    }

    func navigateToTrailer(movieId: Int) {
        let movieTrailer = MovieTrailerRouter.createModule(
            movieId: movieId
        )

        viewController?.navigationController?.pushViewController(
            movieTrailer,
            animated: true
        )
    }
}
