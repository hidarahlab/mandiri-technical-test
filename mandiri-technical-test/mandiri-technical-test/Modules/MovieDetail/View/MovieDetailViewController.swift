//
//  MovieDetailViewController.swift
//  mandiri-technical-test
//
//  Created by Rahmad Hidayat on 20/12/26.
//

import UIKit
import RxSwift
import RxCocoa

class MovieDetailViewController: UIViewController {
    
    @IBOutlet weak var backdropImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var ratingLabel: UILabel!
    @IBOutlet weak var runtimeLabel: UILabel!
    @IBOutlet weak var releaseDateLabel: UILabel!
    @IBOutlet weak var genreLabel: UILabel!
    @IBOutlet weak var overviewLabel: UILabel!
    @IBOutlet weak var trailerButton: UIButton!
    @IBOutlet weak var reviewsButton: UIButton!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    
    var presenter: MovieDetailPresenterProtocol!
    
    private let disposeBag = DisposeBag()
    private var imageTask: Task<Void, Never>?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupUI()
        bindPresenter()
        
        presenter.viewDidLoad()
    }
    
    private func setupUI() {
        title = "Movie Detail"
        activityIndicator.hidesWhenStopped = true
        
        titleLabel.numberOfLines = 0
        genreLabel.numberOfLines = 0
        overviewLabel.numberOfLines = 0
        
        backdropImageView.contentMode = .scaleAspectFill
        backdropImageView.clipsToBounds = true
    }
    
    private func bindPresenter() {
        presenter.movieDetail
            .compactMap { $0 }
            .drive(onNext: { [weak self] movie in
                self?.displayMovie(movie)
            })
            .disposed(by: disposeBag)
        
        presenter.isLoading
            .drive(activityIndicator.rx.isAnimating)
            .disposed(by: disposeBag)
        
        presenter.errorMessage
            .emit(onNext: { [weak self] message in
                self?.showError(message)
            })
            .disposed(by: disposeBag)
        
        trailerButton.rx.tap
            .subscribe(onNext: { [weak self] in
                self?.presenter.didTapTrailer()
            })
            .disposed(by: disposeBag)
        
        reviewsButton.rx.tap
            .subscribe(onNext: { [weak self] in
                self?.presenter.didTapReviews()
            })
            .disposed(by: disposeBag)
    }
    
    private func displayMovie(_ movie: MovieDetail) {
        titleLabel.text = movie.title
        overviewLabel.text = movie.overview
        releaseDateLabel.text = movie.releaseDate ?? "-"
        ratingLabel.text = String(format: "%.1f", movie.voteAverage)

        if let runtime = movie.runtime {
            runtimeLabel.text = "\(runtime) min"
        } else {
            runtimeLabel.text = "-"
        }

        genreLabel.text = movie.genres
            .map { $0.name }
            .joined(separator: ", ")

        loadBackdrop(path: movie.backdropPath)
    }
    
    private func loadBackdrop(path: String?) {
        imageTask?.cancel()

        backdropImageView.image = UIImage(systemName: "photo")

        guard let path,
              let url = URL(string: "https://image.tmdb.org/t/p/w780\(path)")
        else {
            return
        }

        imageTask = Task { [weak self] in
            do {
                let (data, response) = try await URLSession.shared.data(from: url)

                guard !Task.isCancelled,
                      let httpResponse = response as? HTTPURLResponse,
                      (200...299).contains(httpResponse.statusCode),
                      let image = UIImage(data: data)
                else {
                    return
                }

                self?.backdropImageView.image = image
            } catch {
                // Keep placeholder when image loading fails.
            }
        }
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

        alert.addAction(UIAlertAction(
            title: "Retry",
            style: .default,
            handler: { [weak self] _ in
                self?.presenter.viewDidLoad()
            }
        ))

        present(alert, animated: true)
    }
}
