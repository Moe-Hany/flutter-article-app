import '../models/article.dart';
import '../repo/article_repo.dart';

class GetArticlesUseCase {
  final ArticleRepository _repository;

  GetArticlesUseCase(this._repository);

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
    return await _repository.getEverything(
      query: query,
      page: page,
      sortBy: sortBy,
      searchIn: searchIn,
      sources: sources,
      domains: domains,
      excludeDomains: excludeDomains,
      from: from,
      to: to,
      language: language,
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
    return await _repository.getTopHeadlines(
      country: country,
      category: category,
      sources: sources,
      query: query,
      page: page,
    );
  }

  // Get available news sources
  Future<SourcesResponse> getSources({
    String? category,
    String? language,
    String? country,
  }) async {
    return await _repository.getSources(
      category: category,
      language: language,
      country: country,
    );
  }

  // Convenience method that uses everything endpoint by default
  Future<ArticlesResponse> call({
    String query = 'technology',
    int page = 1,
    String sortBy = 'publishedAt',
  }) async {
    return await _repository.getArticles(
      query: query,
      page: page,
      sortBy: sortBy,
    );
  }
}
