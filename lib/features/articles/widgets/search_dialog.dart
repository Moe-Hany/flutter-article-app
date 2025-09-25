import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../articles_controller.dart';

class SearchDialog extends StatelessWidget {
  final ArticlesController controller;

  const SearchDialog({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final TextEditingController searchController = TextEditingController();
    
    return AlertDialog(
      title: Text('search'.tr),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: searchController,
            decoration: InputDecoration(
              hintText: 'enterSearchTerm'.tr,
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'popularTopics'.tr,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: controller.popularQueries.map((query) => 
              ActionChip(
                label: Text(query),
                onPressed: () {
                  searchController.text = query;
                },
              ),
            ).toList(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('cancel'.tr),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop();
            if (searchController.text.isNotEmpty) {
              controller.searchArticles(searchController.text);
            }
          },
          child: Text('search'.tr),
        ),
      ],
    );
  }

  static void show(BuildContext context, ArticlesController controller) {
    showDialog(
      context: context,
      builder: (context) => SearchDialog(controller: controller),
    );
  }
}
