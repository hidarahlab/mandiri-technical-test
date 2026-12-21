# Mandiri Technical Test

An iOS movie browser built with Swift, UIKit, XIB, VIPER, RxSwift and the TMDB API.

## Requirements

- Xcode 26.2 or later
- iOS 26.2 simulator or device
- TMDB API Read Access Token

## Run the project

1. Clone the repository and open `mandiri-technical-test/mandiri-technical-test.xcodeproj` in Xcode.
2. Allow Swift Package Manager to resolve RxSwift.
3. Create `mandiri-technical-test/mandiri-technical-test/Resources/Configuration/Secrets.xcconfig` and add the following setting, replacing the placeholder with your own TMDB API Read Access Token.

   ```xcconfig
   TMDB_ACCESS_TOKEN = YOUR_ACCESS_TOKEN
   ```

   The token is entered without quotation marks or the `Bearer` prefix. Obtain one from [TMDB API settings](https://www.themoviedb.org/settings/api). The local secrets file is ignored by Git.

4. Select an iOS simulator and run the app with Command-R.

## Features

- Movie genres and movies filtered by genre
- Movie details, reviews and YouTube trailers
- Pagination for movies and reviews
- Loading indicators, empty states, image placeholders, and request retry

## Tests

Select the `mandiri-technical-test` scheme and press Command-U to run the unit tests. They use local responses and do not require a TMDB token.
