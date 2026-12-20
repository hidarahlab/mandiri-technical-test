import Foundation

enum GenreEndpoint: APIEndpoint {
    case getGenres

    var path: String {
        switch self {
        case .getGenres:
            return "/genre/movie/list"
        }
    }

    var queryItems: [URLQueryItem] {
        switch self {
        case .getGenres:
            return [
                URLQueryItem(name: "language", value: "en")
            ]
        }
    }
}
