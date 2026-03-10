import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '/features/forum/forum_screen.dart';
import '/features/map/map_screen.dart';
import 'package:safesolo_app/features/sos/sos_screen.dart';
import '../trusted_contact/trusted_contact_screen.dart';

import '../safety_center/personal_info_screen.dart';
import '../safety_center/privacy_security_screen.dart';
import '../safety_center/rules_education_screen.dart';
import '../safety_center/safety_account_screen.dart';

class ProfileScreen extends StatefulWidget {
  final int tier;
  final String displayName;
  final String displayId;

  const ProfileScreen({
    super.key,
    required this.tier,
    required this.displayName,
    required this.displayId,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  late int tier;
  late String displayName;
  late String displayId;

  @override
  void initState() {
    super.initState();
    tier = widget.tier;
    displayName = widget.displayName;
    displayId = widget.displayId;
    _loadLatestUserData();
  }

  Future<void> _loadLatestUserData() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (!doc.exists) return;

    final data = doc.data()!;
    if (!mounted) return;

    setState(() {
      tier = data['tier'] ?? tier;
      displayName = data['name'] ?? displayName;
      displayId = data['displayId'] ?? displayId;
    });
  }

  void _showAccessDenied(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(title: const Text("Profile")),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: _ProfileTopCard(
                tier: tier,
                displayName: displayName,
                displayId: displayId,
                onSettingsTap: () {},
                onSafetyTap: () => _showSafetyCenter(context),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _QuickActionsCard(
                    onSosTap: () {
                      if (tier == 0) {
                        _showAccessDenied(
                          context,
                          "Login required to use SOS.",
                        );
                        return;
                      }

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SosScreen(),
                        ),
                      );
                    },
                    onMapTap: () {
                      if (tier == 0) {
                        _showAccessDenied(
                          context,
                          "Login required to use map.",
                        );
                        return;
                      }

                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const MapScreen()),
                      );
                    },
                    onForumTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ForumScreen(tier: tier),
                        ),
                      );
                    },
                    onBriefTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const Scaffold(
                            body: Center(child: Text("Safety Brief")),
                          ),
                        ),
                      );
                    },
                  ),
                  _SectionCard(
                    title: "Emergency Readiness",
                    child: tier == 0
                        ? const Column(
                            children: [
                              _StatusRow(
                                icon: Icons.people_outline,
                                label: "Trusted contacts",
                                status: "Login required",
                                isWarning: true,
                              ),
                              SizedBox(height: 10),
                              _StatusRow(
                                icon: Icons.warning_amber_rounded,
                                label: "SOS readiness",
                                status: "Login required",
                                isWarning: true,
                              ),
                            ],
                          )
                        : StreamBuilder<QuerySnapshot>(
                            stream: FirebaseFirestore.instance
                                .collection('users')
                                .doc(FirebaseAuth.instance.currentUser!.uid)
                                .collection('trustedContacts')
                                .snapshots(),
                            builder: (context, snapshot) {
                              final count = snapshot.data?.docs.length ?? 0;

                              final hasContacts = count > 0;

                              return Column(
                                children: [
                                  _StatusRow(
                                    icon: Icons.people_outline,
                                    label: "Trusted contacts",
                                    status: hasContacts
                                        ? "$count contact(s) added"
                                        : "Not added yet",
                                    isWarning: !hasContacts,
                                  ),
                                  const SizedBox(height: 10),
                                  _StatusRow(
                                    icon: Icons.warning_amber_rounded,
                                    label: "SOS readiness",
                                    status: hasContacts
                                        ? "Ready"
                                        : "Setup incomplete",
                                    isWarning: !hasContacts,
                                  ),
                                ],
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 16),
                  _SectionCard(
                    title: "Trusted Contacts",
                    trailing: TextButton(
                      onPressed: () {
                        if (tier == 0) {
                          _showAccessDenied(
                            context,
                            "Login required to manage trusted contacts.",
                          );
                          return;
                        }
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const TrustedContactsScreen(),
                          ),
                        );
                      },
                      child: const Text("Manage"),
                    ),
                    child: tier == 0
                        ? const _InfoRow(label: "Contacts Added", value: "-")
                        : StreamBuilder<QuerySnapshot>(
                            stream: FirebaseFirestore.instance
                                .collection('users')
                                .doc(FirebaseAuth.instance.currentUser!.uid)
                                .collection('trustedContacts')
                                .snapshots(),
                            builder: (context, snapshot) {
                              final count = snapshot.data?.docs.length ?? 0;

                              return _InfoRow(
                                label: "Contacts Added",
                                value: count.toString(),
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSafetyCenter(BuildContext context) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Safety Center",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 18),
                _BottomSheetItem(
                  icon: Icons.person_outline,
                  title: "Personal Info",
                  onTap: () {
                    Navigator.pop(sheetContext);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PersonalInfoScreen(tier: tier),
                      ),
                    );
                  },
                ),
                _BottomSheetItem(
                  icon: Icons.shield_outlined,
                  title: "Safety Account",
                  onTap: () {
                    Navigator.pop(sheetContext);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SafetyAccountScreen(tier: tier),
                      ),
                    );
                  },
                ),
                _BottomSheetItem(
                  icon: Icons.lock_outline,
                  title: "Privacy & Security",
                  onTap: () {
                    Navigator.pop(sheetContext);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PrivacySecurityScreen(tier: tier),
                      ),
                    );
                  },
                ),
                _BottomSheetItem(
                  icon: Icons.menu_book_outlined,
                  title: "Rules & Education",
                  onTap: () {
                    Navigator.pop(sheetContext);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RulesEducationScreen(tier: tier),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ProfileTopCard extends StatelessWidget {
  final int tier;
  final String displayName;
  final String displayId;
  final VoidCallback onSettingsTap;
  final VoidCallback onSafetyTap;

  const _ProfileTopCard({
    required this.tier,
    required this.displayName,
    required this.displayId,
    required this.onSettingsTap,
    required this.onSafetyTap,
  });

  @override
  Widget build(BuildContext context) {
    final purple = Theme.of(context).colorScheme.primary;
    final badgeColor = _tierColor(tier, purple);

    return Card(
      elevation: 0.6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: purple.withValues(alpha: 0.10),
              child: Icon(Icons.person_outline, size: 30, color: purple),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayName,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: badgeColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(_tierIcon(tier), size: 15, color: Colors.white),
                        const SizedBox(width: 6),
                        Text(
                          _tierText(tier),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    displayId,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                IconButton(
                  onPressed: onSafetyTap,
                  icon: const Icon(Icons.favorite_border),
                ),
                IconButton(
                  onPressed: onSettingsTap,
                  icon: const Icon(Icons.settings_outlined),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static IconData _tierIcon(int tier) {
    switch (tier) {
      case 2:
        return Icons.workspace_premium;
      case 1:
        return Icons.military_tech;
      default:
        return Icons.person_outline;
    }
  }

  static Color _tierColor(int tier, Color purple) {
    switch (tier) {
      case 2:
        return const Color(0xFFD4AF37);
      case 1:
        return purple;
      default:
        return Colors.grey;
    }
  }

  static String _tierText(int tier) {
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

class _QuickActionsCard extends StatelessWidget {
  final VoidCallback onSosTap;
  final VoidCallback onMapTap;
  final VoidCallback onForumTap;
  final VoidCallback onBriefTap;

  const _QuickActionsCard({
    required this.onSosTap,
    required this.onMapTap,
    required this.onForumTap,
    required this.onBriefTap,
  });

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: "Quick Safety Actions",
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.2,
        children: [
          _ActionTile(
            icon: Icons.warning_amber_rounded,
            label: "SOS",
            onTap: onSosTap,
          ),
          _ActionTile(icon: Icons.map_outlined, label: "Map", onTap: onMapTap),
          _ActionTile(
            icon: Icons.forum_outlined,
            label: "Forum",
            onTap: onForumTap,
          ),
          _ActionTile(
            icon: Icons.auto_awesome_outlined,
            label: "Safety Brief",
            onTap: onBriefTap,
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final purple = Theme.of(context).colorScheme.primary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        decoration: BoxDecoration(
          color: purple.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 30, color: purple),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? trailing;

  const _SectionCard({required this.title, required this.child, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0.6,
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
                if (trailing != null) trailing!,
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(label, style: TextStyle(color: Colors.grey.shade700)),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class _StatusRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String status;
  final bool isWarning;

  const _StatusRow({
    required this.icon,
    required this.label,
    required this.status,
    this.isWarning = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isWarning ? Colors.orange : Colors.green;

    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 10),
        Expanded(child: Text(label)),
        Flexible(
          child: Text(
            status,
            textAlign: TextAlign.right,
            style: TextStyle(fontWeight: FontWeight.w600, color: color),
          ),
        ),
      ],
    );
  }
}

class _BottomSheetItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _BottomSheetItem({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon),
      title: Text(title),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
    );
  }
}
