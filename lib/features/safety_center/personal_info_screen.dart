import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:safesolo_app/features/profile/edit_profile_screen.dart';

class PersonalInfoScreen extends StatelessWidget {
  final int tier;

  const PersonalInfoScreen({super.key, required this.tier});

  @override
  Widget build(BuildContext context) {
    if (tier == 0) {
      return Scaffold(
        appBar: AppBar(title: const Text("Personal Info")),
        body: const Center(
          child: Text("Login required to access personal information."),
        ),
      );
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Personal Info")),
        body: const Center(child: Text("User not logged in.")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Personal Info"),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const EditProfileScreen()),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("No personal information found."));
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;

          final String name = data['name'] ?? '-';
          final String email = data['email'] ?? '-';
          final String country = data['country'] ?? '-';
          final String language = data['language'] ?? '-';
          final String displayId = data['displayId'] ?? '-';
          final String verificationStatus = data['verificationStatus'] ?? '-';
          final int tierValue = data['tier'] ?? 0;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _InfoCard(
                title: "Account Details",
                children: [
                  _InfoTile(label: "Name", value: name),
                  _InfoTile(label: "Email", value: email),
                  _InfoTile(label: "Country", value: country),
                  _InfoTile(label: "Language", value: language),
                  _InfoTile(label: "Display ID", value: displayId),
                ],
              ),
              const SizedBox(height: 16),
              _InfoCard(
                title: "Verification",
                children: [
                  _InfoTile(
                    label: "Verification Status",
                    value: verificationStatus,
                  ),
                  _InfoTile(label: "Current Tier", value: _tierText(tierValue)),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  String _tierText(int tier) {
    switch (tier) {
      case 2:
        return "Tier 2 Trusted";
      case 1:
        return "Tier 1 Verified";
      default:
        return "Tier 0 Guest";
    }
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _InfoCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;

  const _InfoTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
