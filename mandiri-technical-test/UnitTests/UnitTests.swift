import Foundation
import Testing
import RxSwift
import RxCocoa
@testable import mandiri_technical_test

@MainActor
struct InteractorTests {

    @Test func genreRequestReturnsGenres() async throws {
        let client = StubAPIClient(json: """
        {"genres":[{"id":28,"name":"Action"}]}
        """)
        let interactor = GenreListInteractor(apiClient: client)

        let genres = try await interactor.fetchGenres()

        #expect(genres.count == 1)
        #expect(genres.first?.name == "Action")
        #expect(client.lastPath == "/genre/movie/list")
    }

    @Test func genreRequestPropagatesFailure() async {
        let client = StubAPIClient(error: NetworkError.httpError(statusCode: 401))
        let interactor = GenreListInteractor(apiClient: client)

        do {
            _ = try await interactor.fetchGenres()
            Issue.record("Expected the request to fail")
        } catch NetworkError.httpError(let code) {
            #expect(code == 401)
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }

    @Test func movieRequestUsesGenreAndPage() async throws {
        let client = StubAPIClient(json: """
        {"page":2,"results":[{"id":10,"title":"Movie","overview":"Story","poster_path":null,"backdrop_path":null,"release_date":null,"vote_average":8.5}],"total_pages":3,"total_results":1}
        """)
        let interactor = MovieListInteractor(apiClient: client)

        let response = try await interactor.fetchMovies(genreId: 28, page: 2)

        #expect(response.page == 2)
        #expect(response.totalPages == 3)
        #expect(response.results.first?.posterPath == nil)
        #expect(client.lastQuery.contains(URLQueryItem(name: "with_genres", value: "28")))
        #expect(client.lastQuery.contains(URLQueryItem(name: "page", value: "2")))
    }

    @Test func trailerPrefersOfficialYouTubeVideo() async throws {
        let client = StubAPIClient(json: """
        {"id":10,"results":[
          {"id":"1","name":"Other","key":"other","site":"Vimeo","type":"Trailer","official":true},
          {"id":"2","name":"Teaser","key":"teaser","site":"YouTube","type":"Teaser","official":true},
          {"id":"3","name":"Trailer","key":"unofficial","site":"YouTube","type":"Trailer","official":false},
          {"id":"4","name":"Official","key":"official","site":"YouTube","type":"Trailer","official":true}
        ]}
        """)

        let trailer = try await MovieTrailerInteractor(apiClient: client).fetchTrailer(movieId: 10)

        #expect(trailer?.key == "official")
        #expect(client.lastPath == "/movie/10/videos")
    }

    @Test func trailerReturnsNilWhenNoPlayableVideoExists() async throws {
        let client = StubAPIClient(json: """
        {"id":10,"results":[{"id":"1","name":"Teaser","key":"teaser","site":"YouTube","type":"Teaser","official":true},{"id":"2","name":"Trailer","key":"","site":"YouTube","type":"Trailer","official":true}]}
        """)

        let trailer = try await MovieTrailerInteractor(apiClient: client).fetchTrailer(movieId: 10)

        #expect(trailer == nil)
    }

    @Test func trailerFallsBackToUnofficialVideo() async throws {
        let client = StubAPIClient(json: """
        {"id":10,"results":[{"id":"1","name":"Trailer","key":"trailer","site":"YouTube","type":"Trailer","official":false}]}
        """)

        let trailer = try await MovieTrailerInteractor(apiClient: client).fetchTrailer(movieId: 10)

        #expect(trailer?.key == "trailer")
    }
}

@MainActor
struct PresenterTests {

    @Test func genreEmptyResponseShowsEmptyState() async throws {
        let client = StubAPIClient(json: #"{"genres":[]}"#)
        let presenter = GenreListPresenter(interactor: GenreListInteractor(apiClient: client), router: GenreRouterStub())
        let empty = presenter.isEmpty.asObservable().filter { $0 }.timeout(.seconds(3), scheduler: MainScheduler.instance).values

        presenter.viewDidLoad()

        let isEmpty = try await empty.first(where: { _ in true })
        #expect(isEmpty == true)
    }

    @Test func movieEmptyResponseShowsEmptyState() async throws {
        let client = StubAPIClient(json: #"{"page":1,"results":[],"total_pages":0,"total_results":0}"#)
        let presenter = MovieListPresenter(interactor: MovieListInteractor(apiClient: client), router: MovieRouterStub(), genre: Genre(id: 28, name: "Action"))
        let empty = presenter.isEmpty.asObservable().filter { $0 }.timeout(.seconds(3), scheduler: MainScheduler.instance).values

        presenter.viewDidLoad()

        let isEmpty = try await empty.first(where: { _ in true })
        #expect(isEmpty == true)
    }

    @Test func failedGenreRequestEmitsError() async throws {
        let client = StubAPIClient(error: NetworkError.invalidResponse)
        let presenter = GenreListPresenter(interactor: GenreListInteractor(apiClient: client), router: GenreRouterStub())
        let errors = presenter.errorMessage.asObservable().timeout(.seconds(3), scheduler: MainScheduler.instance).values

        presenter.viewDidLoad()

        let message = try await errors.first(where: { _ in true })
        #expect(message == NetworkError.invalidResponse.localizedDescription)
    }

    @Test func paginationAppendsMoviesAndStopsAtLastPage() async throws {
        let interactor = MovieInteractorStub()
        let presenter = MovieListPresenter(interactor: interactor, router: MovieRouterStub(), genre: Genre(id: 28, name: "Action"))
        let firstPage = presenter.movies.asObservable().filter { $0.count == 1 }.timeout(.seconds(3), scheduler: MainScheduler.instance).values

        presenter.viewDidLoad()
        presenter.loadNextPage()

        let first = try await firstPage.first(where: { _ in true })
        #expect(first?.map(\.id) == [1])
        #expect(interactor.requestedPages == [1])

        let secondPage = presenter.movies.asObservable().filter { $0.count == 2 }.timeout(.seconds(3), scheduler: MainScheduler.instance).values
        presenter.loadNextPage()

        let second = try await secondPage.first(where: { _ in true })
        #expect(second?.map(\.id) == [1, 2])
        presenter.loadNextPage()
        #expect(interactor.requestedPages == [1, 2])
    }

    @Test func paginationRetriesFailedPage() async throws {
        let interactor = MovieInteractorStub(failingPage: 2)
        let presenter = MovieListPresenter(interactor: interactor, router: MovieRouterStub(), genre: Genre(id: 28, name: "Action"))
        let firstPage = presenter.movies.asObservable().filter { $0.count == 1 }.timeout(.seconds(3), scheduler: MainScheduler.instance).values
        presenter.viewDidLoad()
        _ = try await firstPage.first(where: { _ in true })

        let errors = presenter.errorMessage.asObservable().timeout(.seconds(3), scheduler: MainScheduler.instance).values
        presenter.loadNextPage()
        let error = try await errors.first(where: { _ in true })
        #expect(error != nil)

        let nextPage = presenter.movies.asObservable().filter { $0.count == 2 }.timeout(.seconds(3), scheduler: MainScheduler.instance).values
        presenter.loadNextPage()
        let movies = try await nextPage.first(where: { _ in true })
        #expect(movies?.map(\.id) == [1, 2])
        #expect(interactor.requestedPages == [1, 2, 2])
    }

    @Test func emptyReviewResponseShowsEmptyState() async throws {
        let client = StubAPIClient(json: #"{"page":1,"results":[],"total_pages":0,"total_results":0}"#)
        let presenter = MovieReviewPresenter(interactor: MovieReviewInteractor(apiClient: client), router: ReviewRouterStub(), movieId: 10)
        let empty = presenter.isEmpty.asObservable().filter { $0 }.timeout(.seconds(3), scheduler: MainScheduler.instance).values

        presenter.viewDidLoad()

        let isEmpty = try await empty.first(where: { _ in true })
        #expect(isEmpty == true)
    }

    @Test func unavailableTrailerShowsEmptyState() async throws {
        let client = StubAPIClient(json: #"{"id":10,"results":[]}"#)
        let presenter = MovieTrailerPresenter(interactor: MovieTrailerInteractor(apiClient: client), router: TrailerRouterStub(), movieId: 10)
        let empty = presenter.isEmpty.asObservable().filter { $0 }.timeout(.seconds(3), scheduler: MainScheduler.instance).values

        presenter.viewDidLoad()

        let isEmpty = try await empty.first(where: { _ in true })
        #expect(isEmpty == true)
    }
}

@MainActor
private final class StubAPIClient: APIClientProtocol {
    private let data: Data
    private let error: Error?
    private(set) var lastPath: String?
    private(set) var lastQuery: [URLQueryItem] = []

    init(json: String = "{}", error: Error? = nil) {
        data = Data(json.utf8)
        self.error = error
    }

    func request<T: Decodable>(_ endpoint: APIEndpoint) async throws -> T {
        lastPath = endpoint.path
        lastQuery = endpoint.queryItems
        if let error { throw error }
        return try JSONDecoder().decode(T.self, from: data)
    }
}

@MainActor
private final class MovieInteractorStub: MovieListInteractorProtocol {
    private var failingPage: Int?
    private(set) var requestedPages: [Int] = []

    init(failingPage: Int? = nil) {
        self.failingPage = failingPage
    }

    func fetchMovies(genreId: Int, page: Int) async throws -> NetworkResponse<Movie> {
        requestedPages.append(page)
        if failingPage == page {
            failingPage = nil
            throw NetworkError.invalidResponse
        }
        let movie = Movie(id: page, title: "Movie \(page)", overview: "", posterPath: nil, backdropPath: nil, releaseDate: nil, voteAverage: 0)
        return NetworkResponse(page: page, results: [movie], totalPages: 2, totalResults: 2)
    }
}

@MainActor
private final class GenreRouterStub: GenreListRouterProtocol {
    func navigateToMovieList(genre: Genre) {}
}

@MainActor
private final class MovieRouterStub: MovieListRouterProtocol {
    func navigateToMovieDetail(movieId: Int) {}
}

@MainActor
private final class ReviewRouterStub: MovieReviewRouterProtocol {
    func navigateBack() {}
}

@MainActor
private final class TrailerRouterStub: MovieTrailerRouterProtocol {
    func navigateBack() {}
}

@MainActor
struct APIClientTests {

    @Test func successfulResponseDecodesJSON() async throws {
        let response: GenreResponse = try await makeClient().request(TestEndpoint(path: "/test/success"))
        #expect(response.genres.first?.id == 28)
    }

    @Test func unauthorizedResponseReturnsHTTPError() async {
        do {
            let _: GenreResponse = try await makeClient().request(TestEndpoint(path: "/test/unauthorized"))
            Issue.record("Expected an HTTP error")
        } catch NetworkError.httpError(let statusCode) {
            #expect(statusCode == 401)
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }

    @Test func malformedJSONReturnsDecodingError() async {
        do {
            let _: GenreResponse = try await makeClient().request(TestEndpoint(path: "/test/malformed"))
            Issue.record("Expected a decoding error")
        } catch NetworkError.decodingError {
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }

    @Test func disconnectedNetworkReturnsRequestFailure() async {
        do {
            let _: GenreResponse = try await makeClient().request(TestEndpoint(path: "/test/offline"))
            Issue.record("Expected a network error")
        } catch NetworkError.requestFailed(let error) {
            #expect((error as? URLError)?.code == .notConnectedToInternet)
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
    }

    private func makeClient() -> APIClient {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        return APIClient(session: URLSession(configuration: configuration))
    }
}

private struct TestEndpoint: APIEndpoint {
    let path: String
}

private final class StubURLProtocol: URLProtocol {
    override class func canInit(with request: URLRequest) -> Bool {
        true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override func startLoading() {
        guard let url = request.url else {
            client?.urlProtocol(self, didFailWithError: URLError(.badURL))
            return
        }

        if url.lastPathComponent == "offline" {
            client?.urlProtocol(self, didFailWithError: URLError(.notConnectedToInternet))
            return
        }

        let statusCode = url.lastPathComponent == "unauthorized" ? 401 : 200
        let json = url.lastPathComponent == "malformed" ? "invalid" : #"{"genres":[{"id":28,"name":"Action"}]}"#

        guard let response = HTTPURLResponse(url: url, statusCode: statusCode, httpVersion: nil, headerFields: ["Content-Type": "application/json"]) else {
            client?.urlProtocol(self, didFailWithError: URLError(.badServerResponse))
            return
        }

        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data(json.utf8))
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}
