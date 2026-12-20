//
//  MovieTrailerViewController.swift
//  mandiri-technical-test
//
//  Created by Rahmad Hidayat on 21/12/26.
//

import UIKit
import WebKit
import RxSwift
import RxCocoa

class MovieTrailerViewController: UIViewController {

    @IBOutlet weak var openYouTubeButton: UIButton!
    @IBOutlet weak var webView: WKWebView!
    @IBOutlet weak var emptyLabel: UILabel!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    
    var presenter: MovieTrailerPresenterProtocol!

        private let disposeBag = DisposeBag()
        private var youtubeURL: URL?

        override func viewDidLoad() {
            super.viewDidLoad()

            setupUI()
            bindPresenter()

            presenter.viewDidLoad()
        }

        private func setupUI() {
            title = "Movie Trailer"

            emptyLabel.isHidden = true
            webView.isHidden = true
            openYouTubeButton.isHidden = true

            activityIndicator.hidesWhenStopped = true
            webView.navigationDelegate = self
        }

        private func bindPresenter() {
            presenter.trailer
                .compactMap { $0 }
                .drive(onNext: { [weak self] trailer in
                    self?.playTrailer(trailer)
                })
                .disposed(by: disposeBag)

            presenter.isLoading
                .drive(activityIndicator.rx.isAnimating)
                .disposed(by: disposeBag)

            presenter.isEmpty
                .drive(onNext: { [weak self] isEmpty in
                    self?.emptyLabel.isHidden = !isEmpty
                })
                .disposed(by: disposeBag)

            presenter.errorMessage
                .emit(onNext: { [weak self] message in
                    self?.showError(message)
                })
                .disposed(by: disposeBag)

            openYouTubeButton.rx.tap
                .subscribe(onNext: { [weak self] in
                    self?.openYouTube()
                })
                .disposed(by: disposeBag)
        }

        private func playTrailer(_ trailer: MovieTrailer) {
            var components = URLComponents(
                string: "https://www.youtube.com/watch"
            )

            components?.queryItems = [
                URLQueryItem(name: "v", value: trailer.key)
            ]

            guard let url = components?.url else { return }

            youtubeURL = url

            emptyLabel.isHidden = true
            webView.isHidden = false
            openYouTubeButton.isHidden = false

            webView.load(URLRequest(url: url))
        }

        private func openYouTube() {
            guard let youtubeURL else { return }

            UIApplication.shared.open(youtubeURL)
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

    extension MovieTrailerViewController: WKNavigationDelegate {

        func webView(
            _ webView: WKWebView,
            didFailProvisionalNavigation navigation: WKNavigation!,
            withError error: Error
        ) {
            webView.isHidden = true
            emptyLabel.text = "Unable to load trailer"
            emptyLabel.isHidden = false
        }
    }
