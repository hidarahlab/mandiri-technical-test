//
//  AppRouter.swift
//  mandiri-technical-test
//
//  Created by Rahmad Hidayat on 20/12/26.
//

import UIKit

enum AppRouter {

    static func createRootViewController() -> UIViewController {
        let genreList = GenreListRouter.createModule()

        return UINavigationController(
            rootViewController: genreList
        )
    }
}
