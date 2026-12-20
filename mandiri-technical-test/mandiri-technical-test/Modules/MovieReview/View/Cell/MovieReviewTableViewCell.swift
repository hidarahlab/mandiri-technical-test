import UIKit

class MovieReviewTableViewCell: UITableViewCell {

    @IBOutlet weak var authorLabel: UILabel!
    @IBOutlet weak var ratingLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var contentLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }
    
    func configure(with review: MovieReview) {
        authorLabel.text = review.author
        contentLabel.text = review.content
        dateLabel.text = String(review.createdAt.prefix(10))

        if let rating = review.authorDetails.rating {
            ratingLabel.text = String(format: "★ %.1f", rating)
        } else {
            ratingLabel.text = "Not rated"
        }
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

    }
    
}
