# Article App

A Flutter application that fetches and displays news articles from NewsAPI with pagination, infinite scroll, retry logic, and caching.

## Features

- **Pagination**: Fetches articles page by page from NewsAPI
- **Infinite Scroll**: Automatically loads more articles when scrolling near the bottom
- **Retry Logic**: Implements exponential backoff for network errors
- **Caching**: In-memory cache to avoid duplicate network calls
- **Error Handling**: Friendly UI for 4xx/5xx errors with retry options
- **Search**: Advanced search functionality with popular topic suggestions
- **Multiple Endpoints**: Support for Everything, Top Headlines, and Sources endpoints
- **Clean Architecture**: Follows clean architecture principles with proper separation of concerns

## Architecture

The app follows clean architecture with the following layers:

- **Model Layer**: DTOs with `@JsonSerializable`, `fromJson`, and `toJson`
- **Service Layer**: Shared DioService with retry logic and exponential backoff
- **Repository Layer**: Retrofit interfaces using shared DioService
- **Use Case Layer**: Business logic without Flutter dependencies
- **Controller Layer**: GetX state management
- **UI Layer**: Reactive UI using GetX observables

## API Integration

- **Base URL**: `https://newsapi.org`
- **API Key**: `452a417d644a4f2d840bcc316d21301e`
- **Endpoints**: 
  - `/v2/everything` - Search through millions of articles
  - `/v2/top-headlines` - Get live top and breaking headlines
  - `/v2/top-headlines/sources` - Get available news sources
- **Page Size**: 20 articles per page

## Implementation Details

### Retry Logic with Exponential Backoff

```dart
void _setupInterceptors() {
  _dio.interceptors.add(
    InterceptorsWrapper(
      onError: (error, handler) async {
        if (_shouldRetry(error)) {
          final retryCount = error.requestOptions.extra['retryCount'] ?? 0;
          if (retryCount < 3) {
            final delay = Duration(seconds: pow(2, retryCount).round());
            await Future.delayed(delay);
            // Retry logic...
          }
        }
        handler.next(error);
      },
    ),
  );
}
```

**Retry Strategy:**
- Maximum 3 retry attempts with exponential backoff (1s, 2s, 4s delays)
- Only retries on network timeouts, connection errors, and 5xx server errors
- No retry on 4xx client errors

### Multi-Layer Caching Strategy

#### 1. **In-Memory Article Caching**
```dart
final Map<int, List<Article>> _cache = {};
final Map<int, bool> _loadingPages = {};
```
- Page-based caching with request deduplication
- Session persistence with smart invalidation

#### 2. **Image Caching**
```dart
CachedNetworkImage(
  imageUrl: article.urlToImage!,
  memCacheWidth: width != null && width != double.infinity ? width!.toInt() : null,
  memCacheHeight: height != null && height != double.infinity ? height!.toInt() : null,
)
```
- Disk caching for offline access
- Memory optimization with LRU eviction
- 7-day cache duration, 100MB limit

## Scalability for Large Datasets

For handling large datasets (10,000+ articles):

### 🗄️ **Database Integration**
- Replace in-memory cache with SQLite/Hive
- Implement data synchronization and conflict resolution
- Add background sync for offline access

### ⚡ **Performance Optimizations**
- Virtual scrolling for large lists
- Lazy loading for images
- Cursor-based pagination
- Data compression

### 🧠 **Memory Management**
- Memory pressure monitoring
- LRU cache eviction
- Weak references for large objects
- Background cleanup tasks

### 🌐 **Network Optimizations**
- Request batching and deduplication
- Compression for API responses
- Offline-first architecture


## Dependencies

- **GetX**: State management and dependency injection
- **Dio**: HTTP client with interceptors
- **Retrofit**: Type-safe API client generation
- **JSON Annotation**: Code generation for models
- **Cached Network Image**: Image caching and optimization

## Running the App

1. Install dependencies:
   ```bash
   flutter pub get
   ```

2. Generate code:
   ```bash
   flutter packages pub run build_runner build
   ```

3. Run the app:
   ```bash
   flutter run
   ```

## Project Structure

```
lib/
├── features/articles/
│   ├── models/article.dart
│   ├── repo/article_repo.dart
│   ├── usecase/get_articles_usecase.dart
│   ├── widgets/
│   │   ├── quick_search_bar.dart
│   │   ├── article_item.dart
│   │   ├── error_widget.dart
│   │   ├── articles_list.dart
│   │   └── skeleton_loading.dart
│   ├── articles_controller.dart
│   └── articles_screen.dart
├── resources/api/dio_service.dart
└── main.dart
```

This architecture ensures maintainability, testability, and scalability while following Flutter and clean architecture best practices.

## Environment Setup

1. Copy `.env.example` to `.env`:
   ```bash
   cp .env.example .env
   ```

2. Edit `.env` and add your NewsAPI key:
   ```
   NEWS_API_KEY=your_news_api_key_here
   ```

3. Get your free API key from [NewsAPI](https://newsapi.org/register)

## Getting Started

1. Clone the repository
2. Set up environment variables (see above)
3. Run `flutter pub get` to install dependencies
4. Run `flutter pub run build_runner build` to generate code
5. Run the app with `flutter run`