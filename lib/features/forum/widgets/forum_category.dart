import 'package:flutter/material.dart';

class ForumCategory extends StatelessWidget {
  final String title;
  final Widget child;
  final VoidCallback onAddTap;
  final VoidCallback onFilterTap;
  final VoidCallback onRulesTap;
  final String? filterSummary;

  const ForumCategory({
    super.key,
    required this.title,
    required this.child,
    required this.onAddTap,
    required this.onFilterTap,
    required this.onRulesTap,
    this.filterSummary,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [IconButton(onPressed: onAddTap, icon: const Icon(Icons.add))],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onFilterTap,
                    icon: const Icon(Icons.filter_list),
                    label: const Text("Filters"),
                  ),
                ),
                const SizedBox(width: 10),
                OutlinedButton(
                  onPressed: onRulesTap,
                  child: const Text("Rules"),
                ),
              ],
            ),
          ),
          if (filterSummary != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  filterSummary!,
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
                ),
              ),
            ),
          Expanded(child: child),
        ],
      ),
    );
  }
}
