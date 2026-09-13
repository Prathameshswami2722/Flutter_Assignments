# Pulse — Flutter REST API and Local Cache

## Project overview

Pulse is a Flutter application written in **Dart**. It loads a feed of posts from the public JSONPlaceholder REST API and displays them as a mobile-friendly list. The application also saves the most recently fetched response on the device. This means that, if the user opens the app without internet access after a successful online load, they can still read the last saved posts.

The project demonstrates four important Flutter concepts:

1. Calling a public REST API with the `http` package.
2. Showing asynchronous data with `FutureBuilder`.
3. Persisting simple local data with `SharedPreferences`.
4. Providing a graceful offline fallback and a way to refresh the content.

## Technology used

| Technology | Purpose in this project |
| --- | --- |
| Flutter | Cross-platform UI framework used to build the application. |
| Dart | Programming language used by Flutter. |
| `http` | Makes the HTTP GET request to the REST API. |
| `shared_preferences` | Stores the latest successful API result locally. |
| JSONPlaceholder | Free public fake REST API used as the data source. |

The packages are declared in `pubspec.yaml`:

```yaml
dependencies:
  http: ^1.5.0
  shared_preferences: ^2.5.3
```

## REST API data fetching

The app requests the following endpoint:

```text
https://jsonplaceholder.typicode.com/posts?_limit=20
```

JSONPlaceholder returns an array of post objects. Each object includes an `id`, `title`, and `body`. A small `Post` model converts each JSON object into a typed Dart object:

```dart
factory Post.fromJson(Map<String, dynamic> json) => Post(
  id: json['id'] as int,
  title: json['title'] as String,
  body: json['body'] as String,
);
```

The `PostsRepository.getPosts()` method sends the GET request:

```dart
final response = await http
    .get(_uri)
    .timeout(const Duration(seconds: 10));
```

`await` pauses only this asynchronous operation until the response arrives; it does not freeze the app UI. The ten-second timeout avoids waiting indefinitely when the network is unavailable. If the server returns a status other than `200`, the request is treated as unsuccessful.

When the response is successful, `jsonDecode(response.body)` converts the JSON text into a Dart list. Each item is then mapped into a `Post` object and returned to the screen.

## Displaying data with FutureBuilder

Network requests are asynchronous, so the app stores the request in a `Future<PostsResult>` named `_future`. The `FutureBuilder` listens to that future and rebuilds the UI as its state changes:

```dart
FutureBuilder<PostsResult>(
  future: _future,
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const _LoadingView();
    }
    if (snapshot.hasError) {
      return _ErrorView(onRetry: _refresh);
    }
    return _PostsList(
      result: snapshot.requireData,
      onRefresh: _refresh,
    );
  },
)
```

The three UI states are:

| FutureBuilder state | What the user sees |
| --- | --- |
| Request is running | A loading indicator and “Finding the latest stories…” message. |
| Request fails and there is no saved result | An error message with a **Try again** button. |
| Request succeeds, or a saved result is available | The scrollable list of post cards. |

The post cards are built from the returned list. Tapping a card opens a detail screen that shows the full title and body.

## Caching with SharedPreferences

`SharedPreferences` is suitable for small, simple key-value data. It is used here to preserve the last successful list of posts and the time at which it was saved.

After a successful API response, the application serializes the Dart objects back to JSON and saves them:

```dart
final prefs = await SharedPreferences.getInstance();
await prefs.setString(
  _postsKey,
  jsonEncode(posts.map((post) => post.toJson()).toList()),
);
await prefs.setString(_cachedAtKey, DateTime.now().toIso8601String());
```

Two values are stored:

| Preference key | Stored value |
| --- | --- |
| `cached_posts` | A JSON string containing the latest successful array of posts. |
| `cached_posts_at` | The ISO-8601 time at which those posts were saved. |

When the network request fails, the app attempts to read `cached_posts`. If the value exists and can be decoded, it is converted back into `Post` objects and returned as cached data:

```dart
final rawPosts = prefs.getString(_postsKey);
final posts = (jsonDecode(rawPosts) as List<dynamic>)
    .map((item) => Post.fromJson(item as Map<String, dynamic>))
    .toList();
```

This cached result is marked with `isCached: true`. The screen then displays the orange offline notice, such as “Saved 5m ago,” so the user knows the content is not a newly downloaded response.

## Offline behaviour

The app follows this sequence each time it loads or refreshes:

```text
Open app / refresh
        |
        v
Request JSONPlaceholder API
   |                    |
   | success            | fails / times out
   v                    v
Display fresh posts    Look for saved posts
Save posts locally        |              |
                         found          none found
                           |                |
                           v                v
                    Display cached feed   Show error + retry
```

Therefore, the first app launch needs an internet connection to create a cache. Later launches can show the last successful response even when offline.

## Refreshing the feed

The circular refresh icon in the top-right corner and the pull-to-refresh gesture both call `_refresh()`:

```dart
Future<void> _refresh() async {
  setState(() => _future = _repository.getPosts());
  await _future;
}
```

Changing `_future` inside `setState` tells Flutter to rebuild the `FutureBuilder`. It displays the loading state while the new request runs. A successful response replaces the displayed content and overwrites the previous cache with the newest result. If the refresh fails, the previous saved result remains available.

## How to run the project

From the project folder, run:

```bash
flutter pub get
flutter run
```

Use `flutter devices` to see connected targets. This project was verified with:

```bash
flutter analyze
flutter test
```

## Source code guide

Most application logic is in `lib/main.dart`:

| Component | Responsibility |
| --- | --- |
| `Post` | Typed representation of a JSONPlaceholder post. |
| `PostsResult` | Holds the post list plus cache-status information. |
| `PostsRepository` | Fetches API data, saves it, and retrieves cached data. |
| `PostsPage` | Owns the future and supplies it to `FutureBuilder`. |
| `_PostsList` and `_PostCard` | Render the fetched post feed. |
| `PostDetailPage` | Shows the full selected post. |
| `_LoadingView` and `_ErrorView` | Provide clear feedback while loading or when no data is available. |

## UI screenshots

The screenshots below show the completed feed after the JSONPlaceholder response has loaded.

![Pulse feed screenshot 1](<Screenshot 2026-09-14 at 12.24.53 AM.png>)

![Pulse feed screenshot 2](<Screenshot 2026-09-14 at 12.25.03 AM.png>)
