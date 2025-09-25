import 'package:flutter/material.dart';
import '../articles_controller.dart';
import 'article_item.dart';
import 'error_item.dart';
import 'skeleton_loading.dart';

class ArticlesList extends StatelessWidget {
  final ArticlesController controller;

  const ArticlesList({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => controller.loadArticles(refresh: true),
      child: NotificationListener<ScrollNotification>(
        onNotification: (ScrollNotification scrollInfo) {
          if (scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent &&
              !controller.isLoading.value &&
              controller.hasMorePages.value &&
              !controller.hasError.value) {
            controller.loadArticles();
          }
          return false;
        },
        child: ListView.builder(
          itemCount: controller.articles.length + 
                    (controller.isLoading.value ? 1 : 0) + 
                    (controller.hasError.value ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == controller.articles.length) {
              if (controller.hasError.value) {
                return ErrorItem(controller: controller);
              } else if (controller.isLoading.value) {
                return const SkeletonShimmer(
                  child: SkeletonLoading(),
                );
              }
            }

            if (index < controller.articles.length) {
              final article = controller.articles[index];
              return ArticleItem(article: article);
            }

            return null;
          },
        ),
      ),
    );
  }
}
