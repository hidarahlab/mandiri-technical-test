import Foundation

enum MovieDetailEndpoint: APIEndpoint {
    case getDetail(movieId: Int)

    var path: String {
        switch self {
        case .getDetail(let movieId):
            return "/movie/\(movieId)"
        }
    }

    var queryItems: [URLQueryItem] {
        [
            URLQueryItem(name: "language", value: "en")
        ]
    }
}
