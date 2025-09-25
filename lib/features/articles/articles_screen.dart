import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'articles_controller.dart';
import 'widgets/widgets.dart';

class ArticlesScreen extends StatelessWidget {
  const ArticlesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ArticlesController>();

    return Scaffold(
      appBar: AppBar(
        title: Text('articles'.tr),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => SearchDialog.show(context, controller),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) => _handleMenuSelection(context, controller, value),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'everything',
                child: Text('Everything'),
              ),
              const PopupMenuItem(
                value: 'top-headlines',
                child: Text('Top Headlines'),
              ),
              const PopupMenuItem(
                value: 'top-headlines-us',
                child: Text('Top Headlines (US)'),
              ),
              const PopupMenuItem(
                value: 'top-headlines-tech',
                child: Text('Top Headlines (Technology)'),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.loadArticles(refresh: true),
          ),
        ],
      ),
      body: Column(
        children: [
          QuickSearchBar(controller: controller),
          Expanded(child: Obx(() => _buildBody(controller))),
        ],
      ),
    );
  }

  Widget _buildBody(ArticlesController controller) {
    if (controller.articles.isEmpty && controller.isLoading.value) {
      return const SkeletonShimmer(
        child: SkeletonLoading(),
      );
    }

    if (controller.articles.isEmpty && controller.hasError.value) {
      return ArticlesErrorWidget(controller: controller);
    }

    return ArticlesList(controller: controller);
  }

  void _handleMenuSelection(BuildContext context, ArticlesController controller, String value) {
    switch (value) {
      case 'everything':
        controller.switchToEverything();
        break;
      case 'top-headlines':
        controller.switchToTopHeadlines();
        break;
      case 'top-headlines-us':
        controller.switchToTopHeadlines(country: 'us');
        break;
      case 'top-headlines-tech':
        controller.switchToTopHeadlines(category: 'technology');
        break;
    }
  }
}