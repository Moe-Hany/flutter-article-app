import 'package:get/get.dart';
import 'models/article.dart';
import 'usecase/get_articles_usecase.dart';

class ArticlesController extends GetxController {
  final GetArticlesUseCase _getArticlesUseCase;

  ArticlesController(this._getArticlesUseCase);

  final RxList<Article> articles = <Article>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;
  final RxInt currentPage = 1.obs;
  final RxBool hasMorePages = true.obs;
  final RxString searchQuery = 'technology'.obs;
  final RxList<String> popularQueries = <String>[
    'technology',
    'business',
    'health',
    'science',
    'sports',
    'entertainment',
    'politics',
    'crypto',
    'AI',
    'climate',
    'space',
    'gaming',
  ].obs;
  final RxString articleType = 'everything'.obs; // 'everything' or 'top-headlines'
  final RxnString selectedCountry = RxnString();
  final RxnString selectedCategory = RxnString();
  final RxnString selectedSources = RxnString();

  final Map<int, List<Article>> _cache = {};
  final Map<int, bool> _loadingPages = {};

  @override
  void onInit() {
    super.onInit();
    loadArticles();
  }

  Future<void> loadArticles({bool refresh = false}) async {
    if (isLoading.value || (!hasMorePages.value && !refresh)) return;

    if (refresh) {
      currentPage.value = 1;
      articles.clear();
      _cache.clear();
      _loadingPages.clear();
      hasMorePages.value = true;
      hasError.value = false;
      errorMessage.value = '';
    }

    final page = currentPage.value;

    if (_cache.containsKey(page)) {
      articles.addAll(_cache[page]!);
      currentPage.value++;
      return;
    }

    if (_loadingPages[page] == true) {
      while (_loadingPages[page] == true) {
        await Future.delayed(const Duration(milliseconds: 100));
      }
      
      if (_cache.containsKey(page)) {
        articles.addAll(_cache[page]!);
        currentPage.value++;
        return;
      }
    }

    _loadingPages[page] = true;
    isLoading.value = true;
    hasError.value = false;
    errorMessage.value = '';

    try {
      ArticlesResponse response;
      
      if (articleType.value == 'everything') {
        response = await _getArticlesUseCase.getEverything(
          query: searchQuery.value,
          page: page,
        );
      } else {
        response = await _getArticlesUseCase.getTopHeadlines(
          country: selectedCountry.value,
          category: selectedCategory.value,
          sources: selectedSources.value,
          query: searchQuery.value.isNotEmpty ? searchQuery.value : null,
          page: page,
        );
      }

      _cache[page] = response.articles;
      articles.addAll(response.articles);
      currentPage.value++;
      hasMorePages.value = response.articles.isNotEmpty;
    } catch (e) {
      hasError.value = true;
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
      _loadingPages[page] = false;
    }
  }

  Future<void> searchArticles(String query) async {
    searchQuery.value = query;
    await loadArticles(refresh: true);
  }

  Future<void> searchPopularQuery(String query) async {
    searchQuery.value = query;
    articleType.value = 'everything'; // Switch to everything for custom queries
    selectedCountry.value = null;
    selectedCategory.value = null;
    selectedSources.value = null;
    await loadArticles(refresh: true);
  }

  Future<void> switchToEverything() async {
    articleType.value = 'everything';
    selectedCountry.value = null;
    selectedCategory.value = null;
    selectedSources.value = null;
    await loadArticles(refresh: true);
  }

  Future<void> switchToTopHeadlines({
    String? country,
    String? category,
    String? sources,
  }) async {
    articleType.value = 'top-headlines';
    selectedCountry.value = country;
    selectedCategory.value = category;
    selectedSources.value = sources;
    await loadArticles(refresh: true);
  }

  Future<void> retry() async {
    hasError.value = false;
    errorMessage.value = '';
    await loadArticles();
  }

  void clearCache() {
    _cache.clear();
    _loadingPages.clear();
  }
}
