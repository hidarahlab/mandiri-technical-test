import UIKit
import RxSwift
import RxCocoa

class MovieListViewController: UIViewController {
    
    @IBOutlet weak var movieListTV: UITableView!
    @IBOutlet private weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet private weak var emptyLabel: UILabel!
    
    var presenter: MovieListPresenterProtocol!
    
    private let disposeBag = DisposeBag()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupUI()
        bindPresenter()
        
        presenter.viewDidLoad()
    }
    
    private func setupUI() {
        title = presenter.title
        
        activityIndicator.hidesWhenStopped = true
        emptyLabel.isHidden = true
        
        let nib = UINib(
            nibName: "MovieTableViewCell",
            bundle: nil
        )
        
        movieListTV.register(
            nib,
            forCellReuseIdentifier: "MovieCell"
        )
        
        movieListTV.rowHeight = 144
    }
    
    private func bindPresenter() {
        presenter.movies
            .drive(movieListTV.rx.items(
                cellIdentifier: "MovieCell",
                cellType: MovieTableViewCell.self
            )) { _, movie, cell in
                cell.configure(with: movie)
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
        
        movieListTV.rx.modelSelected(Movie.self)
            .subscribe(onNext: { [weak self] movie in
                self?.presenter.didSelectMovie(movie)
            })
            .disposed(by: disposeBag)
        
        movieListTV.rx.willDisplayCell
            .subscribe(onNext: { [weak self] event in
                guard let self else { return }
                
                let totalRows = self.movieListTV.numberOfRows(inSection: 0)
                
                if event.indexPath.row >= totalRows - 3 {
                    self.presenter.loadNextPage()
                }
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
        
        alert.addAction(UIAlertAction(
            title: "Retry",
            style: .default,
            handler: { [weak self] _ in
                self?.presenter.loadNextPage()
            }
        ))
        
        present(alert, animated: true)
    }
}
