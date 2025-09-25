import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../articles_controller.dart';

class QuickSearchBar extends StatelessWidget {
  final ArticlesController controller;

  const QuickSearchBar({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).dividerColor,
            width: 0.5,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'quickSearch'.tr,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Obx(() => Row(
              children: controller.popularQueries.map((query) => 
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    label: Text(query),
                    onPressed: () => controller.searchPopularQuery(query),
                    backgroundColor: controller.searchQuery.value == query 
                        ? Theme.of(context).colorScheme.primaryContainer
                        : null,
                    labelStyle: TextStyle(
                      color: controller.searchQuery.value == query 
                          ? Theme.of(context).colorScheme.onPrimaryContainer
                          : null,
                    ),
                  ),
                ),
              ).toList(),
            )),
          ),
        ],
      ),
    );
  }
}
