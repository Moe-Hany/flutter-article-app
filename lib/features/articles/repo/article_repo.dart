import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/article.dart';
import '../../../resources/api/dio_service.dart';

part 'article_repo.g.dart';

@RestApi()
abstract class ArticleRepo {
  factory ArticleRepo(Dio dio) = _ArticleRepo;

  @GET('/v2/everything')
  Future<ArticlesResponse> getEverything(
    @Query('q') String query,
    @Query('page') int page,
    @Query('pageSize') int pageSize,
    @Query('sortBy') String sortBy,
    @Query('apiKey') String apiKey,
  );

  @GET('/v2/top-headlines')
  Future<ArticlesResponse> getTopHeadlines(
    @Query('country') String? country,
    @Query('category') String? category,
    @Query('sources') String? sources,
    @Query('q') String? query,
    @Query('page') int page,
    @Query('pageSize') int pageSize,
    @Query('apiKey') String apiKey,
  );

  @GET('/v2/top-headlines/sources')
  Future<SourcesResponse> getSources(
    @Query('category') String? category,
    @Query('language') String? language,
    @Query('country') String? country,
    @Query('apiKey') String apiKey,
  );
}

class ArticleRepository {
  static String get _apiKey => dotenv.env['NEWS_API_KEY'] ?? '';
  static const String _baseUrl = 'https://newsapi.org';
  static const int _pageSize = 20;

  late final ArticleRepo _repo;

  ArticleRepository() {
    final dio = DioService.instance.dio;
    dio.options.baseUrl = _baseUrl;
    _repo = ArticleRepo(dio);
  }

  // Search through millions of articles from over 150,000 sources
  Future<ArticlesResponse> getEverything({
    String query = 'technology',
    int page = 1,
    String sortBy = 'publishedAt',
    String? searchIn,
    String? sources,
    String? domains,
    String? excludeDomains,
    String? from,
    String? to,
    String? language,
  }) async {
    return await _repo.getEverything(
      query,
      page,
      _pageSize,
      sortBy,
      _apiKey,
    );
  }

  // Get live top and breaking headlines
  Future<ArticlesResponse> getTopHeadlines({
    String? country,
    String? category,
    String? sources,
    String? query,
    int page = 1,
  }) async {
    return await _repo.getTopHeadlines(
      country,
      category,
      sources,
      query,
      page,
      _pageSize,
      _apiKey,
    );
  }

  // Get available news sources
  Future<SourcesResponse> getSources({
    String? category,
    String? language,
    String? country,
  }) async {
    return await _repo.getSources(
      category,
      language,
      country,
      _apiKey,
    );
  }

  // Convenience method that uses everything endpoint by default
  Future<ArticlesResponse> getArticles({
    String query = 'technology',
    int page = 1,
    String sortBy = 'publishedAt',
  }) async {
    return await getEverything(
      query: query,
      page: page,
      sortBy: sortBy,
    );
  }
}
