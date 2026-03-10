import 'package:flutter/material.dart';
import '../widgets/structured_post_form.dart';

class StructuredPostScreen extends StatelessWidget {
  final int tier;
  final String category;

  const StructuredPostScreen({
    super.key,
    required this.tier,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    if (tier == 0) {
      return Scaffold(
        appBar: AppBar(title: const Text("Create Post")),
        body: const Center(
          child: Text(
            "Login required to create posts.",
            style: TextStyle(fontSize: 16),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text("New $category Post")),
      body: StructuredPostForm(category: category),
    );
  }
}
