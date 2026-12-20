//
//  MovieTableViewCell.swift
//  mandiri-technical-test
//
//  Created by Rahmad Hidayat on 20/12/26.
//

import UIKit

class MovieTableViewCell: UITableViewCell {

    @IBOutlet private weak var posterImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var releaseDateLabel: UILabel!
    @IBOutlet private weak var ratingLabel: UILabel!
    
    private var imageTask: Task<Void, Never>?
    override func awakeFromNib() {
        super.awakeFromNib()
        
    }
    
    func configure(with movie: Movie) {
        titleLabel.text = movie.title
        releaseDateLabel.text = movie.releaseDate
        ratingLabel.text = String(format: "%.1f", movie.voteAverage)

        loadPoster(path: movie.posterPath)
    }
    
    private func loadPoster(path: String?) {
        imageTask?.cancel()

        posterImageView.image = UIImage(systemName: "photo")

        guard let path,
              let url = URL(string: "https://image.tmdb.org/t/p/w342\(path)")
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

                self?.posterImageView.image = image
            } catch {
                // Keep placeholder when image loading fails.
            }
        }
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()

        imageTask?.cancel()
        imageTask = nil
        posterImageView.image = nil
    }
    

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

    }
    
}
