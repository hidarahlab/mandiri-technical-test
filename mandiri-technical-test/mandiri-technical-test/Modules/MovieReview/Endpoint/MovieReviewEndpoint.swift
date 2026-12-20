import Foundation

enum MovieReviewEndpoint: APIEndpoint {
    case getReviews(movieId: Int, page: Int)

    var path: String {
        switch self {
        case .getReviews(let movieId, _):
            return "/movie/\(movieId)/reviews"
        }
    }

    var queryItems: [URLQueryItem] {
        switch self {
        case .getReviews(_, let page):
            return [
                URLQueryItem(name: "language", value: "en"),
                URLQueryItem(name: "page", value: String(page))
            ]
        }
    }
}
