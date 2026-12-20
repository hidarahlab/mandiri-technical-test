import Foundation

struct MovieReview: Decodable {
    let id: String
    let author: String
    let content: String
    let createdAt: String
    let authorDetails: AuthorDetails

    enum CodingKeys: String, CodingKey {
        case id
        case author
        case content
        case createdAt = "created_at"
        case authorDetails = "author_details"
    }
}

struct AuthorDetails: Decodable {
    let rating: Double?
    let avatarPath: String?

    enum CodingKeys: String, CodingKey {
        case rating
        case avatarPath = "avatar_path"
    }
}
