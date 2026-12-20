import UIKit
import WebKit
import RxSwift
import RxCocoa

final class MovieTrailerViewController: UIViewController {

    @IBOutlet private weak var openYouTubeButton: UIButton!
    @IBOutlet private weak var webView: WKWebView!
    @IBOutlet private weak var emptyLabel: UILabel!
    @IBOutlet private weak var activityIndicator: UIActivityIndicatorView!

    var presenter: MovieTrailerPresenterProtocol!

    private let disposeBag = DisposeBag()
    private var youtubeURL: URL?
    private var isFetchingTrailer = false
    private var isLoadingVideo = false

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
            .drive(onNext: { [weak self] isLoading in
                self?.isFetchingTrailer = isLoading
                self?.updateLoadingIndicator()
            })
            .disposed(by: disposeBag)

        presenter.isEmpty
            .drive(onNext: { [weak self] isEmpty in
                guard let self, isEmpty else { return }
                self.webView.stopLoading()
                self.isLoadingVideo = false
                self.updateLoadingIndicator()
                self.youtubeURL = nil
                self.webView.isHidden = true
                self.openYouTubeButton.isHidden = true
                self.emptyLabel.text = "No trailer available"
                self.emptyLabel.isHidden = false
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
        var components = URLComponents(string: "https://www.youtube.com/watch")
        components?.queryItems = [URLQueryItem(name: "v", value: trailer.key)]

        guard let url = components?.url else {
            showPlaybackError()
            return
        }

        youtubeURL = url
        emptyLabel.isHidden = true
        webView.isHidden = false
        openYouTubeButton.isHidden = false
        isLoadingVideo = true
        updateLoadingIndicator()
        webView.load(URLRequest(url: url))
    }

    private func openYouTube() {
        guard let youtubeURL else { return }

        UIApplication.shared.open(youtubeURL) { [weak self] success in
            if !success {
                self?.showPlaybackError()
            }
        }
    }

    private func updateLoadingIndicator() {
        if isFetchingTrailer || isLoadingVideo {
            activityIndicator.startAnimating()
        } else {
            activityIndicator.stopAnimating()
        }
    }

    private func showPlaybackError() {
        isLoadingVideo = false
        updateLoadingIndicator()
        webView.isHidden = true
        emptyLabel.text = "Unable to load trailer"
        emptyLabel.isHidden = false
    }

    private func showError(_ message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)

        alert.addAction(UIAlertAction(title: "OK", style: .default))
        alert.addAction(UIAlertAction(title: "Retry", style: .default) { [weak self] _ in
            self?.presenter.viewDidLoad()
        })

        present(alert, animated: true)
    }
}

extension MovieTrailerViewController: WKNavigationDelegate {

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        isLoadingVideo = true
        updateLoadingIndicator()
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        isLoadingVideo = false
        updateLoadingIndicator()
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        guard (error as? URLError)?.code != .cancelled else { return }
        showPlaybackError()
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        guard (error as? URLError)?.code != .cancelled else { return }
        showPlaybackError()
    }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        showPlaybackError()
    }
}
