import 'package:get/get.dart';
import 'articles/repo/article_repo.dart';
import 'articles/usecase/get_articles_usecase.dart';
import 'articles/articles_controller.dart';

class AppController {
  static void initialize() {
    Get.lazyPut<ArticleRepository>(() => ArticleRepository());
    Get.lazyPut<GetArticlesUseCase>(() => GetArticlesUseCase(Get.find<ArticleRepository>()));
    Get.lazyPut<ArticlesController>(() => ArticlesController(Get.find<GetArticlesUseCase>()));
  }
}
