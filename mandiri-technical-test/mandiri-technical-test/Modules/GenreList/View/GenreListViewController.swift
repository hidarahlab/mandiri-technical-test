//
//  GenreListViewController.swift
//  mandiri-technical-test
//
//  Created by Rahmad Hidayat on 20/12/26.
//

import UIKit
import RxSwift
import RxCocoa

final class GenreListViewController: UIViewController {

    @IBOutlet private weak var genreListTV: UITableView!
    @IBOutlet private weak var activityIndicator: UIActivityIndicatorView!

    var presenter: GenreListPresenterProtocol!

    private let disposeBag = DisposeBag()

    override func viewDidLoad() {
        super.viewDidLoad()

        setupUI()
        bindPresenter()

        presenter.viewDidLoad()
    }

    private func setupUI() {
        title = "Movie Genres"

        activityIndicator.hidesWhenStopped = true

        let nib = UINib(
            nibName: "GenreTableViewCell",
            bundle: nil
        )

        genreListTV.register(
            nib,
            forCellReuseIdentifier: "GenreCell"
        )

        genreListTV.rowHeight = 64
    }

    private func bindPresenter() {
        presenter.genres
            .drive(genreListTV.rx.items(
                cellIdentifier: "GenreCell",
                cellType: GenreTableViewCell.self
            )) { _, genre, cell in
                cell.configure(with: genre)
            }
            .disposed(by: disposeBag)

        presenter.isLoading
            .drive(activityIndicator.rx.isAnimating)
            .disposed(by: disposeBag)

        presenter.errorMessage
            .emit(onNext: { [weak self] message in
                self?.showError(message)
            })
            .disposed(by: disposeBag)

        genreListTV.rx.modelSelected(Genre.self)
            .subscribe(onNext: { [weak self] genre in
                self?.presenter.didSelectGenre(genre)
            })
            .disposed(by: disposeBag)
    }

    private func showError(_ message: String) {
        let alert = UIAlertController(
            title: "Error",
            message: message,
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(
            title: "OK",
            style: .default
        ))

        present(alert, animated: true)
    }
}
