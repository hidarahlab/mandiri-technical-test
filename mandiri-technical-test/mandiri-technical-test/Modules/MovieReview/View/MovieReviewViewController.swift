import UIKit
import RxSwift
import RxCocoa

final class MovieReviewViewController: UIViewController {

    @IBOutlet private weak var reviewListTV: UITableView!
    @IBOutlet private weak var emptyLabel: UILabel!
    @IBOutlet private weak var activityIndicator: UIActivityIndicatorView!

    var presenter: MovieReviewPresenterProtocol!

    private let disposeBag = DisposeBag()

    override func viewDidLoad() {
        super.viewDidLoad()

        setupUI()
        bindPresenter()
        presenter.viewDidLoad()
    }

    private func setupUI() {
        title = "Movie Reviews"
        emptyLabel.isHidden = true
        activityIndicator.hidesWhenStopped = true

        let nib = UINib(nibName: "MovieReviewTableViewCell", bundle: nil)
        reviewListTV.register(nib, forCellReuseIdentifier: "ReviewCell")
        reviewListTV.rowHeight = UITableView.automaticDimension
        reviewListTV.estimatedRowHeight = 154
    }

    private func bindPresenter() {
        presenter.reviews
            .drive(reviewListTV.rx.items(
                cellIdentifier: "ReviewCell",
                cellType: MovieReviewTableViewCell.self
            )) { _, review, cell in
                cell.configure(with: review)
            }
            .disposed(by: disposeBag)

        presenter.isLoading
            .drive(activityIndicator.rx.isAnimating)
            .disposed(by: disposeBag)

        Driver.combineLatest(presenter.isEmpty, presenter.isLoading) { isEmpty, isLoading in
            !isEmpty || isLoading
        }
        .drive(emptyLabel.rx.isHidden)
        .disposed(by: disposeBag)

        presenter.errorMessage
            .emit(onNext: { [weak self] message in
                self?.showError(message)
            })
            .disposed(by: disposeBag)

        reviewListTV.rx.willDisplayCell
            .subscribe(onNext: { [weak self] event in
                guard let self else { return }

                let totalRows = self.reviewListTV.numberOfRows(inSection: 0)
                if event.indexPath.row >= totalRows - 3 {
                    self.presenter.loadNextPage()
                }
            })
            .disposed(by: disposeBag)
    }

    private func showError(_ message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)

        alert.addAction(UIAlertAction(title: "OK", style: .default))
        alert.addAction(UIAlertAction(title: "Retry", style: .default) { [weak self] _ in
            self?.presenter.loadNextPage()
        })

        present(alert, animated: true)
    }
}
