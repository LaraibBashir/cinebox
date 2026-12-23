# CineBox

**A Flutter movie app built on a REST API, with accounts, search, reviews and a personal watchlist.**

CineBox was a final exam project for a Flutter course at Ashrei Tech Academy. The brief supplied an interface design and an existing API, and allowed only three packages beyond the Flutter basics. The interest is in how much structure fits inside those limits.

**Status:** feature-complete exam project. It depends on a server I do not control.

**Stack:** Flutter · Dart · GetX · `http` · GetStorage

## Features

- Register, sign in and stay signed in between launches
- Browse trending and popular movies, and filter popular ones by genre
- Search by title, actor or director
- View movie details, cast, director and reviews
- Write a review with a 1–5 star rating
- Add and remove watchlist movies from any screen
- Edit the display name and view account statistics

## Interface design

These are the Figma designs supplied by Ashrei Tech Academy for the exam, not screenshots of the running app. The movies and people shown are sample content.

<table>
<tr>
<td align="center" valign="top"><img src="docs/design/home.jpg" alt="Design: Home with trending and popular movies" width="200"><br><em>Home with trending and popular movies</em></td>
<td align="center" valign="top"><img src="docs/design/search.jpg" alt="Design: Search results" width="200"><br><em>Search results</em></td>
<td align="center" valign="top"><img src="docs/design/movie-detail.jpg" alt="Design: Movie detail with cast and reviews" width="200"><br><em>Movie detail with cast and reviews</em></td>
</tr>
<tr>
<td align="center" valign="top"><img src="docs/design/watchlist.jpg" alt="Design: Watchlist" width="200"><br><em>Watchlist</em></td>
<td align="center" valign="top"><img src="docs/design/profile.jpg" alt="Design: Profile" width="200"><br><em>Profile</em></td>
<td align="center" valign="top"><img src="docs/design/register.jpg" alt="Design: Create account" width="200"><br><em>Create account</em></td>
</tr>
</table>

## Architecture

```mermaid
flowchart LR
    V["Views"] --> C["GetX controllers"]
    C --> D["AuthService and MovieService"]
    D --> A["ApiService"]
    A --> T["GetStorage: token"]
    A --> R["CineBox REST API"]
```

| Layer | Responsibility |
|---|---|
| Views | Layout only; rebuild when a controller updates |
| Controllers | Screen state, form validation and user actions |
| `AuthService`, `MovieService` | One method per endpoint; turn JSON into models |
| `ApiService` | Base URL, headers, token, timeout, decoding and errors |

### Start-up

```mermaid
flowchart TD
    S["Splash"] --> Q{"Token saved?"}
    Q -->|No| L["Login"]
    Q -->|Yes| M["GET /auth/me"]
    M -->|Valid| H["Home"]
    M -->|401| X["Delete token"] --> L
    M -->|No connection| E["Show error and Retry"]
```

A network failure does not sign the user out; only a `401` does.

## Engineering decisions

**One class talks to the server.** `ApiService` adds the token, applies the timeout and turns every failure into an `ApiException` with a readable message. No other class imports the HTTP package.

**One widget handles loading, error, empty and success.** `ApiStateWidget` gives every data screen the same behaviour, including a Retry button.

**The timeout is 60 seconds.** The API runs on a hosting plan that sleeps when idle, and its first response can take about a minute.

**Main-screen controllers are tied to the route.** Signing out clears the navigation stack, which disposes of them, so the next user cannot see the previous user's data.

**One movie model covers three response shapes.** Lists, details and watchlist items share a class with defaults for missing fields.

## API

| Area | Endpoints |
|---|---|
| Auth | `POST /auth/login` · `POST /auth/register` · `GET /auth/me` |
| Movies | `GET /genres` · `/movies` · `/movies/trending` · `/movies/search` · `/movies/{id}` |
| Reviews | `GET` and `POST /movies/{id}/reviews` |
| Watchlist | `GET` and `POST /watchlist` · `DELETE /watchlist/{id}` |
| Profile | `GET` and `PUT /profile` |

The address is set in `lib/services/api_service.dart`.

## Setup

**You need:** Flutter with Dart 3.

```bash
git clone https://github.com/LaraibBashir/cinebox.git
cd cinebox
flutter create --platforms=android,ios .
flutter pub get
flutter run
```

The repository holds only the Dart source, so `flutter create` generates the platform folders and leaves existing files alone. Delete the sample `test/widget_test.dart` it adds, because it refers to a class this app does not have. For an Android release build, add the `INTERNET` permission to `android/app/src/main/AndroidManifest.xml`.

## Known limitations

- If the course API is taken offline, the app cannot load data.
- Search shows the first page of results only.
- "See all" stops at 50 movies.
- The token is kept in GetStorage, which is not encrypted. `flutter_secure_storage` would be the better choice outside the exam rules.
- There are no automated tests.

## Author

**Laraib Bashir**, Software Engineering student, Sir Syed University of Engineering & Technology, Karachi. Built in December 2026. The API and interface design were provided by the course.
