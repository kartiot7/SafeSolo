import 'package:flutter/material.dart';

import 'route_reports/route_screen.dart';
import 'incident_reports/incident_screen.dart';
import 'place_reports/place_screen.dart';
import 'ask_before_go/ask_screen.dart';
import 'travel_buddy/travel_buddy_screen.dart';
import 'chat/community_chat_screen.dart';
import 'rules/forum_rules_screen.dart';
import '../safety_breif/safety_brief_screen.dart';
import 'forum_filter_screen.dart';

class ForumScreen extends StatelessWidget {
  final int tier;

  const ForumScreen({super.key, required this.tier});

  @override
  Widget build(BuildContext context) {
    final purple = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Forum"),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SafetyBriefScreen(),
                    ),
                  );
                },
                child: const Text("Safety Brief"),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 14),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ForumFilterScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.filter_list),
                    label: const Text("Filters"),
                  ),
                ),
                const SizedBox(width: 10),
                OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ForumRulesScreen(),
                      ),
                    );
                  },
                  child: const Text("Rules"),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _CategoryTab(
                  label: "Route",
                  isLocked: false,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RouteReportsScreen(tier: tier),
                      ),
                    );
                  },
                ),
                _CategoryTab(
                  label: "Incident",
                  isLocked: false,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => IncidentScreen(tier: tier),
                      ),
                    );
                  },
                ),
                _CategoryTab(
                  label: "Place",
                  isLocked: false,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PlaceScreen(tier: tier),
                      ),
                    );
                  },
                ),
                _CategoryTab(
                  label: "Ask",
                  isLocked: false,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => AskScreen(tier: tier)),
                    );
                  },
                ),
                _CategoryTab(
                  label: "Travel Buddy",
                  isLocked: true,
                  onTap: () {
                    if (tier < 2) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            "Travel Buddy is available only for Tier 2 users.",
                          ),
                        ),
                      );
                      return;
                    }
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TravelBuddyScreen(tier: tier),
                      ),
                    );
                  },
                ),
                _CategoryTab(
                  label: "Chat",
                  isLocked: false,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CommunityChatScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Text(
                  "Highlighted Posts",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Text(
                  "Most verified & high risk",
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _HighlightedPostCard(
                  badgeText: "High Risk",
                  badgeColor: Colors.red,
                  title: "Late-night harassment reports near station road",
                  subtitle:
                      "Multiple community reports flagged this area after 9 PM.",
                  meta: "Colombo • Today",
                  onTap: () {},
                ),
                _HighlightedPostCard(
                  badgeText: "Most Verified",
                  badgeColor: purple,
                  title: "Safer alternate walking route suggested",
                  subtitle:
                      "Community-backed route avoids darker side streets.",
                  meta: "Kandy • Last 7 days",
                  onTap: () {},
                ),
                _HighlightedPostCard(
                  badgeText: "Trending",
                  badgeColor: Colors.orange,
                  title: "Taxi scam pattern reported in city center",
                  subtitle:
                      "Users reported overcharging and route manipulation.",
                  meta: "Jaffna • This week",
                  onTap: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryTab extends StatelessWidget {
  final String label;
  final bool isLocked;
  final VoidCallback onTap;

  const _CategoryTab({
    required this.label,
    required this.isLocked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final purple = Theme.of(context).colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: purple.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
              if (isLocked) ...[
                const SizedBox(width: 6),
                const Icon(Icons.lock_outline, size: 16),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _HighlightedPostCard extends StatelessWidget {
  final String badgeText;
  final Color badgeColor;
  final String title;
  final String subtitle;
  final String meta;
  final VoidCallback onTap;

  const _HighlightedPostCard({
    required this.badgeText,
    required this.badgeColor,
    required this.title,
    required this.subtitle,
    required this.meta,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  badgeText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(subtitle, style: TextStyle(color: Colors.grey.shade700)),
              const SizedBox(height: 10),
              Text(
                meta,
                style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
