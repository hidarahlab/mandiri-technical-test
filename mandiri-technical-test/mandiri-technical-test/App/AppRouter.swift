import UIKit

enum AppRouter {

    static func createRootViewController() -> UIViewController {
        let genreList = GenreListRouter.createModule()

        return UINavigationController(
            rootViewController: genreList
        )
    }
}
