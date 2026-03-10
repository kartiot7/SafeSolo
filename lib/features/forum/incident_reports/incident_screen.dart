import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../forum_filter_screen.dart';
import '../rules/forum_rules_screen.dart';
import '../widgets/structured_post_screen.dart';
import '../widgets/forum_category.dart';
import '../widgets/forum_post_card.dart';

class IncidentScreen extends StatefulWidget {
  final int tier;

  const IncidentScreen({super.key, required this.tier});

  @override
  State<IncidentScreen> createState() => _IncidentScreenState();
}

class _IncidentScreenState extends State<IncidentScreen> {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String selectedCity = "All";
  String selectedTime = "Any";
  int selectedRisk = 0;

  Query _buildQuery() {
    Query query = _firestore.collection("incident_reports");

    if (selectedCity != "All") {
      query = query.where("city", isEqualTo: selectedCity);
    }

    if (selectedTime != "Any") {
      query = query.where("time", isEqualTo: selectedTime);
    }

    if (selectedRisk != 0) {
      query = query.where("risk", isEqualTo: selectedRisk);
    }

    query = query.orderBy("createdAt", descending: true);
    return query;
  }

  Future<void> _openFilters() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ForumFilterScreen()),
    );

    if (!mounted) return;

    if (result != null) {
      setState(() {
        selectedCity = result["city"] ?? "All";
        selectedTime = result["time"] ?? "Any";
        selectedRisk = result["risk"] ?? 0;
      });
    }
  }

  Future<void> _reactToPost(String postId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final reactionRef = _firestore
        .collection("incident_reports")
        .doc(postId)
        .collection("reactions")
        .doc(user.uid);

    final reactionDoc = await reactionRef.get();

    if (!mounted) return;

    if (reactionDoc.exists) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("You already reacted to this post.")),
      );
      return;
    }

    await reactionRef.set({
      "userId": user.uid,
      "createdAt": FieldValue.serverTimestamp(),
    });

    await _firestore.collection("incident_reports").doc(postId).update({
      "reactionsCount": FieldValue.increment(1),
    });

    if (!mounted) return;
  }

  Future<void> _showReplyDialog(String postId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final controller = TextEditingController();

    await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Reply"),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: const InputDecoration(hintText: "Write your reply"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.trim().isEmpty) return;

              await _firestore
                  .collection("incident_reports")
                  .doc(postId)
                  .collection("replies")
                  .add({
                    "replyText": controller.text.trim(),
                    "userId": user.uid,
                    "createdAt": FieldValue.serverTimestamp(),
                  });

              if (!dialogContext.mounted) return;
              Navigator.pop(dialogContext);
            },
            child: const Text("Send"),
          ),
        ],
      ),
    );
  }

  Future<void> _showReportDialog(String postId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    String selectedReason = "False";
    final otherController = TextEditingController();

    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          return AlertDialog(
            title: const Text("Report Post"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedReason,
                  items: const [
                    DropdownMenuItem(value: "False", child: Text("False")),
                    DropdownMenuItem(value: "Spam", child: Text("Spam")),
                    DropdownMenuItem(value: "Other", child: Text("Other")),
                  ],
                  onChanged: (value) {
                    setDialogState(() {
                      selectedReason = value!;
                    });
                  },
                ),
                const SizedBox(height: 12),
                if (selectedReason == "Other")
                  TextField(
                    controller: otherController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: "Explain briefly",
                    ),
                  ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () async {
                  final reportRef = _firestore
                      .collection("incident_reports")
                      .doc(postId)
                      .collection("reports")
                      .doc(user.uid);

                  final reportDoc = await reportRef.get();

                  if (!dialogContext.mounted) return;

                  if (reportDoc.exists) {
                    Navigator.pop(dialogContext);

                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("You already reported this post."),
                      ),
                    );
                    return;
                  }

                  await reportRef.set({
                    "reportedBy": user.uid,
                    "reason": selectedReason == "Other"
                        ? otherController.text.trim()
                        : selectedReason,
                    "createdAt": FieldValue.serverTimestamp(),
                  });

                  if (!dialogContext.mounted) return;
                  Navigator.pop(dialogContext);

                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Post reported.")),
                  );
                },
                child: const Text("Submit"),
              ),
            ],
          );
        },
      ),
    );
  }

  Color _riskColor(int risk) {
    switch (risk) {
      case 3:
        return Colors.red;
      case 2:
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ForumCategory(
      title: "Incident Reports",
      onAddTap: () {
        if (widget.tier == 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Login required to post.")),
          );
          return;
        }
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                StructuredPostScreen(tier: widget.tier, category: "Incident"),
          ),
        );
      },
      onFilterTap: _openFilters,
      onRulesTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ForumRulesScreen()),
        );
      },
      filterSummary:
          "City: $selectedCity   •   Time: $selectedTime   •   Risk: ${selectedRisk == 0 ? 'Any' : selectedRisk}",
      child: StreamBuilder<QuerySnapshot>(
        stream: _buildQuery().snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No incident reports yet"));
          }

          final posts = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: posts.length,
            itemBuilder: (context, index) {
              final doc = posts[index];
              final data = doc.data() as Map<String, dynamic>;
              final risk = data["risk"] ?? 1;

              return StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection("incident_reports")
                    .doc(doc.id)
                    .collection("replies")
                    .snapshots(),
                builder: (context, replySnapshot) {
                  final repliesCount = replySnapshot.data?.docs.length ?? 0;

                  return ForumPostCard(
                    location: data["city"] ?? "",
                    title: "Incident report",
                    description: data["description"] ?? "",
                    time: data["time"] ?? "",
                    badgeText: "Risk $risk",
                    badgeColor: _riskColor(risk),
                    reactionsCount: data["reactionsCount"] ?? 0,
                    repliesCount: repliesCount,
                    onReactTap: () => _reactToPost(doc.id),
                    onReplyTap: () => _showReplyDialog(doc.id),
                    onReportTap: () => _showReportDialog(doc.id),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
